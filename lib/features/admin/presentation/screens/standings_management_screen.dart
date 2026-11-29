import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/admin_competition_model.dart';
import '../../providers/admin_competition_provider.dart';
import '../../providers/admin_standing_provider.dart';
import '../widgets/admin_standing_row.dart';

class StandingsManagementScreen extends ConsumerStatefulWidget {
  const StandingsManagementScreen({super.key});

  @override
  ConsumerState<StandingsManagementScreen> createState() =>
      _StandingsManagementScreenState();
}

class _StandingsManagementScreenState
    extends ConsumerState<StandingsManagementScreen> {
  String? _selectedSeasonId;
  bool _recalculating = false;

  static const purple = Color(0xFF9B83FF);

  Future<void> _recalculateStandings(String seasonId, String seasonName) async {
    if (_recalculating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hitung ulang klasemen?'),
        content: Text(
          'Klasemen $seasonName akan dihitung dari pertandingan yang sudah '
          'selesai di database.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('HITUNG'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _recalculating = true);

    try {
      final standings = await ref
          .read(adminStandingRepositoryProvider)
          .recalculateStandings(seasonId);
      ref.invalidate(adminStandingsProvider(seasonId));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Klasemen diperbarui: ${standings.length} tim.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghitung ulang klasemen: $error')),
      );
    } finally {
      if (mounted) setState(() => _recalculating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tournamentsState = ref.watch(adminTournamentsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text(
          'Standings Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: tournamentsState.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: purple)),
        error: (error, stack) => _error(error),
        data: (tournaments) {
          final seasons = tournaments
              .expand((tournament) => tournament.seasons)
              .toList();
          if (seasons.isEmpty) {
            return _empty('Belum ada season. Buat season terlebih dahulu.');
          }

          final selectedExists = seasons.any(
            (season) => season.id == _selectedSeasonId,
          );

          final selectedId = selectedExists
              ? _selectedSeasonId!
              : seasons.first.id;

          if (_selectedSeasonId != selectedId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() => _selectedSeasonId = selectedId);
              }
            });
          }

          return _buildContent(seasons, selectedId);
        },
      ),
    );
  }

  Widget _buildContent(List<AdminSeasonModel> seasons, String seasonId) {
    final selectedSeason = seasons.firstWhere(
      (season) => season.id == seasonId,
    );

    final standingsState = ref.watch(adminStandingsProvider(seasonId));

    return RefreshIndicator(
      color: purple,
      onRefresh: () async {
        ref.invalidate(adminStandingsProvider(seasonId));
        await ref.read(adminStandingsProvider(seasonId).future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'SELECT SEASON',
            style: TextStyle(
              color: purple,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: seasonId,
            dropdownColor: const Color(0xFF191A27),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF191A27),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
            items: seasons.map((season) {
              return DropdownMenuItem(
                value: season.id,
                child: Text(season.name),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedSeasonId = value);
              }
            },
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF191A27),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events_outlined,
                  color: purple,
                  size: 27,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CURRENT SEASON',
                        style: TextStyle(
                          color: Color(0xFF9293A5),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedSeason.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.verified_outlined, color: Color(0xFF00D9A5)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _recalculating
                  ? null
                  : () => _recalculateStandings(seasonId, selectedSeason.name),
              icon: _recalculating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.calculate_outlined),
              label: Text(
                _recalculating
                    ? 'MENGHITUNG KLASemen...'
                    : 'HITUNG ULANG DARI PERTANDINGAN',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'TEAM STANDINGS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 15,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          _tableHeader(),
          const SizedBox(height: 9),
          standingsState.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: CircularProgressIndicator(color: purple)),
            ),
            error: (error, stack) => _error(error),
            data: (standings) {
              if (standings.isEmpty) {
                return _empty('Belum ada data klasemen untuk season ini.');
              }

              return Column(
                children: standings
                    .map((standing) => AdminStandingRow(standing: standing))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: purple.withValues(alpha: 0.2)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: purple, size: 19),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Klasemen dihitung dari pertandingan COMPLETED yang '
                    'tersimpan untuk season ini. Pastikan hasil pertandingan '
                    'sudah dicatat sebelum menghitung ulang.',
                    style: TextStyle(
                      color: Color(0xFFB8B5CA),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF252638),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              '#',
              style: TextStyle(color: Color(0xFF9293A5), fontSize: 10),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              'TEAM',
              style: TextStyle(color: Color(0xFF9293A5), fontSize: 10),
            ),
          ),
          _HeaderCell('MP'),
          _HeaderCell('W'),
          _HeaderCell('L'),
          SizedBox(
            width: 35,
            child: Text(
              'PTS',
              textAlign: TextAlign.end,
              style: TextStyle(color: purple, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _error(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Gagal memuat data: $error',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFFF6878)),
        ),
      ),
    );
  }

  Widget _empty(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.leaderboard_outlined,
              size: 45,
              color: Color(0xFF9293A5),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9293A5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;

  const _HeaderCell(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF9293A5), fontSize: 10),
      ),
    );
  }
}
