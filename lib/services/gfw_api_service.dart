import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/fishing_event.dart';
import '../models/vessel.dart';

/// Error dari API yang pesannya sudah siap ditampilkan ke pengguna.
class GfwException implements Exception {
  const GfwException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'GfwException($statusCode): $message';
}

/// Satu halaman hasil `GET /v3/events`.
class EventsPage {
  const EventsPage({required this.items, this.nextOffset, this.total = 0});

  final List<FishingEvent> items;

  /// Offset halaman berikutnya; null berarti sudah halaman terakhir.
  final int? nextOffset;

  /// Jumlah seluruh event yang cocok dengan filter.
  final int total;
}

/// Semua kode HTTP ke Global Fishing Watch ada di sini, terpisah dari widget.
///
/// Token dibaca dari `--dart-define=GFW_TOKEN=...` saat build, sehingga
/// tidak pernah tertulis di kode atau di repositori.
class GfwApiService {
  GfwApiService({
    http.Client? client,
    this.token = const String.fromEnvironment('GFW_TOKEN'),
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  static const String _base = 'https://gateway.api.globalfishingwatch.org/v3';
  static const String _vesselDataset = 'public-global-vessel-identity:latest';

  final http.Client _client;
  final String token;
  final Duration timeout;

  /// Aktivitas kapal berbendera Indonesia dalam rentang tanggal.
  /// Ambil event mulai urutan ke-[offset]. API mengurutkan dari yang
  /// paling lama, jadi event terbaru ada di offset paling akhir.
  Future<EventsPage> fetchEvents({
    required List<EventType> types,
    required DateTime start,
    required DateTime end,
    int limit = 20,
    int offset = 0,
  }) async {
    final params = <String, String>{
      for (var i = 0; i < types.length; i++) 'datasets[$i]': types[i].datasetId,
      'flags[0]': 'IDN',
      'start-date': _date(start),
      'end-date': _date(end),
      // Bawaan API adalah OVERLAP: kapal yang tertambat sejak 2016 dan
      // belum selesai ikut terkirim. START-DATE hanya mengambil event yang
      // dimulai di dalam rentang.
      'time-filter-mode': 'START-DATE',
      'limit': '$limit',
      'offset': '$offset',
    };
    final json = await _get('/events', params);
    final entries = (json['entries'] as List<dynamic>? ?? const [])
        .map((e) => FishingEvent.fromJson(e as Map<String, dynamic>))
        .toList();
    return EventsPage(
      items: entries,
      nextOffset: json['nextOffset'] as int?,
      total: json['total'] as int? ?? entries.length,
    );
  }

  /// Jumlah event yang cocok, cukup dengan meminta satu item saja.
  Future<int> countEvents({
    required List<EventType> types,
    required DateTime start,
    required DateTime end,
  }) async {
    final page = await fetchEvents(
      types: types,
      start: start,
      end: end,
      limit: 1,
      offset: 0,
    );
    return page.total;
  }

  /// Cari kapal berdasarkan nama, MMSI, IMO, atau callsign (minimal 3 huruf).
  Future<List<Vessel>> searchVessels(String query, {int limit = 20}) async {
    final json = await _get('/vessels/search', {
      'query': query,
      'datasets[0]': _vesselDataset,
      'limit': '$limit',
    });
    return (json['entries'] as List<dynamic>? ?? const [])
        .map((e) => Vessel.fromSearchJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, String> params,
  ) async {
    if (token.isEmpty) {
      throw const GfwException(
        'Token API belum diatur. Jalankan dengan --dart-define=GFW_TOKEN=...',
      );
    }

    final uri = Uri.parse('$_base$path').replace(queryParameters: params);
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'Authorization': 'Bearer $token'})
          .timeout(timeout);
    } on TimeoutException {
      throw const GfwException('Koneksi terlalu lama. Coba lagi.');
    } on SocketException {
      throw const GfwException(
        'Tidak ada koneksi internet. Periksa Wi-Fi atau data seluler.',
      );
    } on http.ClientException {
      throw const GfwException(
        'Tidak ada koneksi internet. Periksa Wi-Fi atau data seluler.',
      );
    }

    if (response.statusCode != 200) {
      throw GfwException(
        _messageFor(response.statusCode),
        statusCode: response.statusCode,
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static String _messageFor(int status) {
    switch (status) {
      case 401:
        return 'Token API tidak valid. Periksa GFW_TOKEN.';
      case 403:
        return 'Akses ke data ini ditolak.';
      case 404:
        return 'Data tidak ditemukan.';
      case 422:
        return 'Permintaan tidak valid.';
      case 429:
        return 'Batas permintaan harian tercapai. Coba lagi besok.';
      case 503:
        return 'Server Global Fishing Watch sedang sibuk. Coba lagi nanti.';
      default:
        return 'Gagal memuat data (kode $status).';
    }
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
