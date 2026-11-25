import 'package:material_ui/material_ui.dart';

/// Kotak-kotak kecil "label: nilai" dua kolom di halaman detail.
class FactGrid extends StatelessWidget {
  const FactGrid({super.key, required this.facts});

  final List<(String label, String value)> facts;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return LayoutBuilder(builder: (context, constraints) {
      final width = (constraints.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final (label, value) in facts)
            SizedBox(
              width: width,
              child: Card(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: text.bodySmall?.copyWith(color: muted)),
                      const SizedBox(height: 2),
                      Text(value,
                          style: text.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
