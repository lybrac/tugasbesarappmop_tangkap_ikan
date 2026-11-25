/// Jenis aktivitas kapal yang dipakai aplikasi, beserta dataset GFW-nya.
enum EventType {
  fishing('Penangkapan', 'public-global-fishing-events:latest'),
  encounter('Pertemuan kapal', 'public-global-encounters-events:latest'),
  portVisit('Kunjungan pelabuhan', 'public-global-port-visits-events:latest'),
  loitering('Berhenti lama', 'public-global-loitering-events:latest'),
  other('Aktivitas lain', '');

  const EventType(this.label, this.datasetId);

  final String label;
  final String datasetId;

  /// GFW mengirim `type` dalam huruf kecil, misalnya `port_visit`.
  static EventType fromApi(String? value) {
    switch (value) {
      case 'fishing':
        return EventType.fishing;
      case 'encounter':
        return EventType.encounter;
      case 'port_visit':
        return EventType.portVisit;
      case 'loitering':
        return EventType.loitering;
      default:
        return EventType.other;
    }
  }
}

/// Satu aktivitas kapal dari endpoint `GET /v3/events`.
class FishingEvent {
  const FishingEvent({
    required this.id,
    required this.type,
    required this.start,
    required this.end,
    required this.vesselId,
    required this.vesselName,
    this.lat,
    this.lon,
    this.eez,
    this.distanceFromShoreKm,
    this.vesselFlag,
    this.vesselSsvid,
  });

  final String id;
  final EventType type;
  final DateTime start;
  final DateTime? end;
  final double? lat;
  final double? lon;
  final String? eez;
  final double? distanceFromShoreKm;
  final String vesselId;
  final String vesselName;
  final String? vesselFlag;
  final String? vesselSsvid;

  Duration? get duration => end?.difference(start);

  factory FishingEvent.fromJson(Map<String, dynamic> json) {
    final position = json['position'] as Map<String, dynamic>?;
    final vessel = (json['vessel'] as Map<String, dynamic>?) ?? const {};
    final regions = json['regions'] as Map<String, dynamic>?;
    final eezList = regions?['eez'] as List<dynamic>?;
    final distances = json['distances'] as Map<String, dynamic>?;

    return FishingEvent(
      id: json['id'] as String,
      type: EventType.fromApi(json['type'] as String?),
      start: DateTime.parse(json['start'] as String),
      end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
      lat: _toDouble(position?['lat']),
      lon: _toDouble(position?['lon']),
      eez: (eezList == null || eezList.isEmpty) ? null : '${eezList.first}',
      distanceFromShoreKm: _toDouble(distances?['startDistanceFromShoreKm']),
      vesselId: (vessel['id'] as String?) ?? '',
      vesselName: (vessel['name'] as String?) ?? 'Tanpa nama',
      vesselFlag: vessel['flag'] as String?,
      vesselSsvid: vessel['ssvid'] as String?,
    );
  }
}

/// GFW kadang mengirim angka sebagai string ("-1.5"), kadang sebagai angka.
double? _toDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
