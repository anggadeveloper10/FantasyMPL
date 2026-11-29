import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/admin_competition_model.dart';
import '../providers/admin_competition_provider.dart';
import 'screens/season_form_screen.dart';
import 'screens/tournament_form_screen.dart';

class TournamentsManagementScreen extends ConsumerWidget {
  const TournamentsManagementScreen({super.key});

  static const purple = Color(0xFF9B83FF);

  Future<void> _openTournamentForm(
    BuildContext context,
    WidgetRef ref, {
    AdminTournamentModel? tournament,
  }) async {
    final result = await Navigator.push<AdminTournamentModel>(
      context,
      MaterialPageRoute(
        builder: (_) => TournamentFormScreen(tournament: tournament),
      ),
    );

    if (result == null || !context.mounted) return;

    try {
      final repository = ref.read(adminCompetitionRepositoryProvider);

      if (tournament == null) {
        await repository.createTournament(result);
      } else {
        await repository.updateTournament(result);
      }

      ref.invalidate(adminTournamentsProvider);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data turnamen berhasil disimpan')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan turnamen: $e')));
    }
  }

  Future<void> _openSeasonForm(
    BuildContext context,
    WidgetRef ref,
    String tournamentId, {
    AdminSeasonModel? season,
  }) async {
    final result = await Navigator.push<AdminSeasonModel>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SeasonFormScreen(tournamentId: tournamentId, season: season),
      ),
    );

    if (result == null || !context.mounted) return;

    try {
      final repository = ref.read(adminCompetitionRepositoryProvider);

      if (season == null) {
        await repository.createSeason(result);
      } else {
        await repository.updateSeason(result);
      }

      ref.invalidate(adminTournamentsProvider);
      ref.invalidate(adminSeasonsProvider(tournamentId));

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data season berhasil disimpan')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan season: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournaments = ref.watch(adminTournamentsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text(
          'Tournament Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTournamentForm(context, ref),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('ADD TOURNAMENT'),
      ),
      body: tournaments.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: purple)),
        error: (error, stack) => _error(ref, error),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'Belum ada turnamen. Tambahkan turnamen pertama.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9293A5)),
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: purple,
            onRefresh: () => ref.refresh(adminTournamentsProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              children: items.map((tournament) {
                return _tournamentCard(context, ref, tournament);
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  Widget _tournamentCard(
    BuildContext context,
    WidgetRef ref,
    AdminTournamentModel tournament,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: purple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.emoji_events_outlined, color: purple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tournament.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tournament.type} • ${tournament.slug}',
                      style: const TextStyle(
                        color: Color(0xFF9293A5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () =>
                    _openTournamentForm(context, ref, tournament: tournament),
                icon: const Icon(Icons.edit_outlined, color: purple),
              ),
            ],
          ),
          if (tournament.description?.isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Text(
              tournament.description!,
              style: const TextStyle(color: Color(0xFF9293A5), fontSize: 12),
            ),
          ],
          const Divider(color: Color(0xFF303142), height: 25),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'SEASONS',
                  style: TextStyle(
                    color: Color(0xFF9293A5),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _openSeasonForm(context, ref, tournament.id),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('ADD SEASON'),
                style: TextButton.styleFrom(foregroundColor: purple),
              ),
            ],
          ),
          if (tournament.seasons.isEmpty)
            const Text(
              'Belum ada season yang ditambahkan.',
              style: TextStyle(color: Color(0xFF77788A), fontSize: 12),
            )
          else
            ...tournament.seasons.map(
              (season) => _seasonTile(context, ref, tournament.id, season),
            ),
        ],
      ),
    );
  }

  Widget _seasonTile(
    BuildContext context,
    WidgetRef ref,
    String tournamentId,
    AdminSeasonModel season,
  ) {
    final statusColor = switch (season.status) {
      'ONGOING' => const Color(0xFF00D9A5),
      'COMPLETED' => const Color(0xFF9293A5),
      _ => const Color(0xFFFFC66D),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            color: Color(0xFF9B83FF),
            size: 17,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${season.name} (${season.year})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_date(season.startDate)} — ${_date(season.endDate)}',
                  style: const TextStyle(
                    color: Color(0xFF9293A5),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            season.status,
            style: TextStyle(
              color: statusColor,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
          IconButton(
            onPressed: () =>
                _openSeasonForm(context, ref, tournamentId, season: season),
            icon: const Icon(
              Icons.edit_outlined,
              color: Color(0xFF9B83FF),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _error(WidgetRef ref, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: Color(0xFFFF6878),
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9293A5), fontSize: 12),
            ),
            TextButton(
              onPressed: () => ref.invalidate(adminTournamentsProvider),
              child: const Text('Coba Lagi', style: TextStyle(color: purple)),
            ),
          ],
        ),
      ),
    );
  }

  String _date(DateTime? date) {
    if (date == null) return '-';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
