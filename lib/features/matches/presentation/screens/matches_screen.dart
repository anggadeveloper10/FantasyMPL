import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../home/models/match_model.dart';
import '../../../home/presentation/widgets/match_card.dart';
import '../../../home/providers/home_provider.dart';

class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen> {
  String _statusFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final matches = ref.watch(matchesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Matches',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => ref.invalidate(matchesProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: matches.when(
        data: (items) {
          final filtered = _filterMatches(items);
          return Column(
            children: [
              _buildFilters(),
              Expanded(
                child: filtered.isEmpty
                    ? _MatchesMessage(
                        items.isEmpty
                            ? 'Belum ada data pertandingan.'
                            : 'Tidak ada pertandingan dengan status ini.',
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(matchesProvider.future),
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) => MatchCard(
                            match: filtered[index],
                            onTap: () => context.push(
                              AppConstants.matchDetailRoute,
                              extra: filtered[index],
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _MatchesMessage(
          'Pertandingan gagal dimuat.\n$error',
          action: TextButton(
            onPressed: () => ref.invalidate(matchesProvider),
            child: const Text('Coba lagi'),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const filters = {
      'ALL': 'Semua',
      'UPCOMING': 'Mendatang',
      'LIVE': 'Live',
      'COMPLETED': 'Selesai',
    };
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: filters.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: _statusFilter == entry.key,
              onSelected: (_) => setState(() => _statusFilter = entry.key),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<MatchModel> _filterMatches(List<MatchModel> matches) {
    if (_statusFilter == 'ALL') return matches;
    return matches.where((match) => match.status == _statusFilter).toList();
  }
}

class _MatchesMessage extends StatelessWidget {
  const _MatchesMessage(this.message, {this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.sports_esports_outlined,
              color: AppColors.secondary,
              size: 44,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
