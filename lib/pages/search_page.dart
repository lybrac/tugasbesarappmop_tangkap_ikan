import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/load_status.dart';
import '../providers/search_provider.dart';
import '../widgets/flag_image.dart';
import '../widgets/state_views.dart';
import 'vessel_detail_page.dart';

/// Cari kapal berdasarkan nama, MMSI, IMO, atau callsign.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Cari kapal')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Nama kapal, MMSI, atau IMO',
                helperText: 'Minimal 3 huruf',
              ),
              onChanged: context.read<SearchProvider>().onQueryChanged,
            ),
          ),
          Expanded(child: _body(context, search)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, SearchProvider search) {
    switch (search.status) {
      case LoadStatus.initial:
        return const EmptyView(
          icon: Icons.directions_boat_outlined,
          title: 'Cari kapal',
          message: 'Ketik minimal 3 huruf nama kapal, atau nomor MMSI/IMO.',
        );
      case LoadStatus.loading:
        return const LoadingView(count: 4);
      case LoadStatus.empty:
        return EmptyView(
          icon: Icons.search_off,
          title: 'Kapal tidak ditemukan',
          message: 'Tidak ada kapal untuk "${search.query}". Periksa ejaannya.',
        );
      case LoadStatus.error:
        return ErrorView(
          message: search.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: context.read<SearchProvider>().retry,
        );
      case LoadStatus.data:
        final results = search.results;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          itemCount: results.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final v = results[i];
            return Card(
              child: ListTile(
                minVerticalPadding: 12,
                leading: Hero(
                    tag: 'vessel-${v.id}', child: FlagImage(iso3: v.flag)),
                title: Text(v.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text([
                  if (v.ssvid != null) 'MMSI ${v.ssvid}',
                  if (v.gear != null) v.gear!,
                ].join(' · ')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => VesselDetailPage(vessel: v)),
                ),
              ),
            );
          },
        );
    }
  }
}
