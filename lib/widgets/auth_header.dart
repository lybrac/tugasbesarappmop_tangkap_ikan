import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Kepala biru tua dengan logo (aset lokal) di Login dan Daftar.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, this.showBack = false});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(28, top + 24, 28, 36),
      decoration: const BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showBack)
            IconButton(
              tooltip: 'Kembali',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset('assets/images/logo.png',
                width: 56, height: 56, semanticLabel: 'Logo CariIkan'),
          ),
          const SizedBox(height: 16),
          const Text(
            'CariIkan 2017',
            style: TextStyle(
                color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pantau aktivitas kapal ikan di perairan Indonesia dari data '
            'Global Fishing Watch.',
            style: TextStyle(color: Color(0xFFC9D8E0), fontSize: 15, height: 1.5),
          ),
        ],
      ),
    );
  }
}
