import 'package:material_ui/material_ui.dart';

import '../models/fishing_event.dart';

/// Label kecil berwarna untuk jenis aktivitas.
class TypeBadge extends StatelessWidget {
  const TypeBadge({super.key, required this.type});

  final EventType type;

  ({Color bg, Color fg}) get _colors {
    switch (type) {
      case EventType.fishing:
        return (bg: const Color(0xFFDDF1EE), fg: const Color(0xFF075A52));
      case EventType.encounter:
        return (bg: const Color(0xFFFBE7D6), fg: const Color(0xFF8A3F06));
      case EventType.portVisit:
        return (bg: const Color(0xFFE1EAF6), fg: const Color(0xFF1D4B85));
      case EventType.loitering:
      case EventType.other:
        return (bg: const Color(0xFFE6E8EA), fg: const Color(0xFF3A4650));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type.label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.fg),
      ),
    );
  }
}
