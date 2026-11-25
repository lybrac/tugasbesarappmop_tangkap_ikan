import 'package:cariikan_2017/widgets/state_views.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('ErrorView menampilkan pesan dan memanggil onRetry', (tester) async {
    var retries = 0;
    await tester.pumpWidget(_wrap(ErrorView(
      message: 'Tidak ada koneksi internet.',
      onRetry: () => retries++,
    )));

    expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(retries, 1);
  });

  testWidgets('EmptyView menampilkan judul dan tombol aksi', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_wrap(EmptyView(
      title: 'Belum ada aktivitas',
      message: 'Coba filter lain.',
      actionLabel: 'Ubah rentang data',
      onAction: () => tapped = true,
    )));

    expect(find.text('Belum ada aktivitas'), findsOneWidget);
    await tester.tap(find.text('Ubah rentang data'));
    expect(tapped, isTrue);
  });
}
