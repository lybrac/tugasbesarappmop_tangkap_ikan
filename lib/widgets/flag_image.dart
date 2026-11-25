import 'package:material_ui/material_ui.dart';

import '../utils/country_codes.dart';

/// Bendera negara kapal dari flagcdn.com (gambar network, syarat W2).
class FlagImage extends StatelessWidget {
  const FlagImage({super.key, required this.iso3, this.width = 48});

  final String? iso3;
  final double width;

  double get _height => width * 2 / 3;

  @override
  Widget build(BuildContext context) {
    final iso2 = iso3ToIso2(iso3);
    return Semantics(
      label: 'Bendera ${iso3 ?? 'tidak diketahui'}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: width,
          height: _height,
          child: iso2 == null
              ? _placeholder(context)
              : Image.network(
                  'https://flagcdn.com/w160/$iso2.png',
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return _placeholder(context, loading: true);
                  },
                  errorBuilder: (context, error, stack) =>
                      _placeholder(context),
                ),
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context, {bool loading = false}) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ColoredBox(
      color: color,
      child: Center(
        child: loading
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(Icons.flag_outlined, size: width / 3),
      ),
    );
  }
}
