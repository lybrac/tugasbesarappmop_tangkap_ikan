const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// "8 Des 2026" dalam waktu lokal HP.
String formatDate(DateTime date) {
  final d = date.toLocal();
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// "8 Des, 02.10".
String formatDateTime(DateTime date) {
  final d = date.toLocal();
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${_months[d.month - 1]}, $hh.$mm';
}

/// "14 jam", "45 menit", atau "2 hari 3 jam".
String formatDuration(Duration? duration) {
  if (duration == null) return '-';
  if (duration.inDays >= 1) {
    final hours = duration.inHours % 24;
    return hours == 0
        ? '${duration.inDays} hari'
        : '${duration.inDays} hari $hours jam';
  }
  if (duration.inHours >= 1) return '${duration.inHours} jam';
  return '${duration.inMinutes} menit';
}
