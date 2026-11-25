import 'fishing_event.dart';
import 'vessel.dart';

/// Kapal yang disimpan pengguna ke daftar Pantauan (tabel SQLite `watchlist`).
class SavedVessel {
  const SavedVessel({
    required this.vesselId,
    required this.name,
    required this.savedAt,
    this.flag,
    this.ssvid,
    this.gear,
    this.note = '',
  });

  final String vesselId;
  final String name;
  final String? flag;
  final String? ssvid;
  final String? gear;
  final String note;
  final DateTime savedAt;

  factory SavedVessel.fromVessel(Vessel v, {String note = ''}) => SavedVessel(
        vesselId: v.id,
        name: v.name,
        flag: v.flag,
        ssvid: v.ssvid,
        gear: v.gear,
        note: note,
        savedAt: DateTime.now(),
      );

  factory SavedVessel.fromEvent(FishingEvent e, {String note = ''}) =>
      SavedVessel(
        vesselId: e.vesselId,
        name: e.vesselName,
        flag: e.vesselFlag,
        ssvid: e.vesselSsvid,
        note: note,
        savedAt: DateTime.now(),
      );

  Map<String, Object?> toMap() => {
        'vessel_id': vesselId,
        'name': name,
        'flag': flag,
        'ssvid': ssvid,
        'gear': gear,
        'note': note,
        'saved_at': savedAt.millisecondsSinceEpoch,
      };

  factory SavedVessel.fromMap(Map<String, Object?> map) => SavedVessel(
        vesselId: map['vessel_id'] as String,
        name: map['name'] as String,
        flag: map['flag'] as String?,
        ssvid: map['ssvid'] as String?,
        gear: map['gear'] as String?,
        note: (map['note'] as String?) ?? '',
        savedAt: DateTime.fromMillisecondsSinceEpoch(map['saved_at'] as int),
      );

  SavedVessel copyWith({String? note}) => SavedVessel(
        vesselId: vesselId,
        name: name,
        flag: flag,
        ssvid: ssvid,
        gear: gear,
        note: note ?? this.note,
        savedAt: savedAt,
      );

  @override
  bool operator ==(Object other) =>
      other is SavedVessel &&
      other.vesselId == vesselId &&
      other.name == name &&
      other.flag == flag &&
      other.ssvid == ssvid &&
      other.gear == gear &&
      other.note == note &&
      other.savedAt == savedAt;

  @override
  int get hashCode =>
      Object.hash(vesselId, name, flag, ssvid, gear, note, savedAt);
}
