import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_match_model.dart';
import '../../models/admin_team_model.dart';
import '../../providers/admin_competition_provider.dart';
import '../../providers/admin_match_provider.dart';
import '../../providers/admin_team_provider.dart';

import '../widgets/admin_match_card.dart';
import 'match_form_screen.dart';
import 'match_games_screen.dart';

class MatchesManagementScreen extends ConsumerStatefulWidget {
  const MatchesManagementScreen({super.key});

  @override
  ConsumerState<MatchesManagementScreen> createState() =>
      _MatchesManagementScreenState();
}

class _MatchesManagementScreenState
    extends ConsumerState<MatchesManagementScreen> {
  String _filter = 'ALL';

  static const purple = Color(0xFF9B83FF);

  Future<void> _refresh() async {
    ref.invalidate(adminMatchesProvider);
    ref.invalidate(adminTeamsProvider);
    ref.invalidate(adminTournamentsProvider);

    await Future.wait([
      ref.read(adminMatchesProvider.future),
      ref.read(adminTeamsProvider.future),
      ref.read(adminTournamentsProvider.future),
    ]);
  }

  Future<void> _openForm({AdminMatchModel? match}) async {
    final teams = await ref.read(adminTeamsProvider.future);
    final tournaments = await ref.read(adminTournamentsProvider.future);
    final seasons = tournaments
        .expand((tournament) => tournament.seasons)
        .toList();

    if (!mounted) return;

    if (teams.isEmpty || seasons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            teams.isEmpty
                ? 'Tambahkan data tim terlebih dahulu.'
                : 'Tambahkan season terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    final result = await Navigator.push<AdminMatchModel>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MatchFormScreen(teams: teams, seasons: seasons, match: match),
      ),
    );

    if (result == null || !mounted) return;

    try {
      final repository = ref.read(adminMatchRepositoryProvider);

      if (match == null) {
        await repository.createMatch(result);
      } else {
        await repository.updateMatch(result);
      }

      ref.invalidate(adminMatchesProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            match == null
                ? 'Pertandingan berhasil dibuat.'
                : 'Pertandingan berhasil diperbarui.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pertandingan: $e')),
      );
    }
  }

  Future<void> _changeStatus(AdminMatchModel match, String status) async {
    try {
      await ref
          .read(adminMatchRepositoryProvider)
          .updateStatus(match.id, status);

      ref.invalidate(adminMatchesProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status pertandingan menjadi $status')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
    }
  }

  Future<void> _deleteMatch(AdminMatchModel match) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF191A27),
        title: const Text(
          'Hapus Pertandingan?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Pertandingan beserta data game terkait akan dihapus. '
          'Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(color: Color(0xFF9293A5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('BATAL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'HAPUS',
              style: TextStyle(color: Color(0xFFFF6878)),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await ref.read(adminMatchRepositoryProvider).deleteMatch(match.id);
      ref.invalidate(adminMatchesProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pertandingan berhasil dihapus')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus pertandingan: $e')),
      );
    }
  }

  Future<void> _openGames(
    AdminMatchModel match,
    List<AdminTeamModel> teams,
  ) async {
    final detail = await ref.read(adminMatchDetailProvider(match.id).future);

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MatchGamesScreen(match: detail, teams: teams),
      ),
    );

    ref.invalidate(adminMatchesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final matchesState = ref.watch(adminMatchesProvider);
    final teamsState = ref.watch(adminTeamsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text(
          'Match Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('ADD MATCH'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 62,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                _filterChip('ALL'),
                _filterChip('UPCOMING'),
                _filterChip('LIVE'),
                _filterChip('COMPLETED'),
                _filterChip('POSTPONED'),
                _filterChip('CANCELLED'),
              ],
            ),
          ),
          Expanded(
            child: matchesState.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator(color: purple)),
              error: (error, stack) => _error(error),
              data: (matches) {
                final filtered = _filter == 'ALL'
                    ? matches
                    : matches
                          .where((match) => match.status == _filter)
                          .toList();

                filtered.sort((a, b) {
                  final aDate = a.scheduledAt;
                  final bDate = b.scheduledAt;

                  if (aDate == null && bDate == null) return 0;
                  if (aDate == null) return 1;
                  if (bDate == null) return -1;

                  return aDate.compareTo(bDate);
                });

                if (filtered.isEmpty) {
                  return RefreshIndicator(
                    color: purple,
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 130),
                        Icon(
                          Icons.sports_esports_outlined,
                          size: 55,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        const SizedBox(height: 15),
                        const Center(
                          child: Text(
                            'Belum ada pertandingan.',
                            style: TextStyle(color: Color(0xFF9293A5)),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return teamsState.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: purple),
                  ),
                  error: (error, stack) => _error(error),
                  data: (teams) => RefreshIndicator(
                    color: purple,
                    onRefresh: _refresh,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final match = filtered[index];

                        return AdminMatchCard(
                          match: match,
                          teams: teams,
                          onEdit: () => _openForm(match: match),
                          onManageGames: () => _openGames(match, teams),
                          onStatusChanged: (status) {
                            _changeStatus(match, status);
                          },
                          onDelete: () => _deleteMatch(match),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value) {
    final selected = _filter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(value),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
        selectedColor: purple,
        backgroundColor: const Color(0xFF191A27),
        labelStyle: TextStyle(
          color: selected ? Colors.white : const Color(0xFF9293A5),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
        side: BorderSide.none,
      ),
    );
  }

  Widget _error(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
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
              onPressed: () => ref.invalidate(adminMatchesProvider),
              child: const Text('Coba Lagi', style: TextStyle(color: purple)),
            ),
          ],
        ),
      ),
    );
  }
}
