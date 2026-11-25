/// Identitas kapal dari endpoint `GET /v3/vessels/search`.
class Vessel {
  const Vessel({
    required this.id,
    required this.name,
    this.flag,
    this.ssvid,
    this.callsign,
    this.imo,
    this.gear,
  });

  final String id;
  final String name;
  final String? flag;

  /// Nomor MMSI. GFW menamainya `ssvid`.
  final String? ssvid;
  final String? callsign;
  final String? imo;
  final String? gear;

  factory Vessel.fromSearchJson(Map<String, dynamic> json) {
    final selfReported = _first(json['selfReportedInfo']);
    final combined = _first(json['combinedSourcesInfo']);
    final gearTypes = combined['geartypes'] as List<dynamic>?;
    final firstGear = (gearTypes == null || gearTypes.isEmpty)
        ? null
        : (gearTypes.first as Map<String, dynamic>)['name'] as String?;

    return Vessel(
      id: (selfReported['id'] as String?) ?? '',
      name: (selfReported['shipname'] as String?) ?? 'Tanpa nama',
      flag: selfReported['flag'] as String?,
      ssvid: selfReported['ssvid'] as String?,
      callsign: selfReported['callsign'] as String?,
      imo: selfReported['imo'] as String?,
      gear: firstGear,
    );
  }
}

Map<String, dynamic> _first(Object? list) {
  if (list is List && list.isNotEmpty) return list.first as Map<String, dynamic>;
  return const {};
}
