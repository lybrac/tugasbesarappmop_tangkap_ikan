import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/events_provider.dart';
import '../providers/load_status.dart';
import '../services/auth_service.dart';
import '../widgets/event_card.dart';
import '../widgets/state_views.dart';
import 'event_detail_page.dart';

/// Beranda: daftar aktivitas dari API dengan filter, tarik-untuk-muat-ulang,
/// dan infinite scroll.
class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Saat sisa gulir kurang dari 300 px, ambil halaman berikutnya.
  void _onScroll() {
    if (_scroll.position.extentAfter < 300) {
      context.read<EventsProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventsProvider>();
    final email = context.read<AuthService>().currentUser?.email ?? '';
    final name = email.split('@').first;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, $name',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFC9D8E0))),
            Text('Aktivitas ${events.rangeDays} hari'),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              children: [
                for (final f in EventFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.label),
                      selected: events.filter == f,
                      onSelected: (_) =>
                          context.read<EventsProvider>().setFilter(f),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<EventsProvider>().refresh(),
        // AnimatedSwitcher memberi transisi pudar saat status berganti.
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(
            key: ValueKey(events.status),
            child: _body(events),
          ),
        ),
      ),
    );
  }

  Widget _body(EventsProvider events) {
    switch (events.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return ErrorView(
          message: events.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: () => context.read<EventsProvider>().load(),
        );
      case LoadStatus.empty:
        return EmptyView(
          title: 'Belum ada aktivitas',
          message: 'Tidak ada aktivitas untuk filter ini. Coba jenis lain '
              'atau perpanjang rentang data di Profil.',
          actionLabel: 'Muat ulang',
          onAction: () => context.read<EventsProvider>().load(),
        );
      case LoadStatus.data:
        final items = events.items;
        return ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: items.length + (events.hasMore ? 1 : 0),
          itemBuilder: (context, i) {
            if (i == items.length) return _footer(events);
            final e = items[i];
            final tag = 'home-${e.id}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventCard(
                event: e,
                heroTag: tag,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailPage(event: e, heroTag: tag),
                  ),
                ),
              ),
            );
          },
        );
    }
  }

  Widget _footer(EventsProvider events) {
    if (events.loadMoreFailed) {
      return TextButton.icon(
        onPressed: () => context.read<EventsProvider>().loadMore(),
        icon: const Icon(Icons.refresh),
        label: const Text('Gagal memuat lagi. Ketuk untuk coba lagi.'),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
