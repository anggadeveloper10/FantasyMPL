import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_match_model.dart';
import '../../models/admin_team_model.dart';
import '../../providers/admin_match_provider.dart';

class MatchGamesScreen extends ConsumerWidget {
  final AdminMatchModel match;
  final List<AdminTeamModel> teams;

  const MatchGamesScreen({super.key, required this.match, required this.teams});

  static const purple = Color(0xFF9B83FF);

  String _teamName(String? id) {
    if (id == null) return 'Not decided';

    for (final team in teams) {
      if (team.id == id) return team.name;
    }

    return 'Unknown Team';
  }

  Future<void> _addGame(BuildContext context, WidgetRef ref) async {
    final nextNumber = match.games.isEmpty
        ? 1
        : match.games
                  .map((game) => game.gameNumber)
                  .reduce((a, b) => a > b ? a : b) +
              1;

    if (nextNumber > match.bestOf) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jumlah game sudah mencapai format pertandingan'),
        ),
      );
      return;
    }

    String? winnerId;
    final durationController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF191A27),
              title: Text(
                'Add Game $nextNumber',
                style: const TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: winnerId,
                    dropdownColor: const Color(0xFF252638),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Winner Team',
                      labelStyle: TextStyle(color: Color(0xFF9293A5)),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: match.homeTeamId,
                        child: Text(_teamName(match.homeTeamId)),
                      ),
                      DropdownMenuItem(
                        value: match.awayTeamId,
                        child: Text(_teamName(match.awayTeamId)),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() => winnerId = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: durationController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Duration (seconds)',
                      labelStyle: TextStyle(color: Color(0xFF9293A5)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: winnerId == null
                      ? null
                      : () => Navigator.pop(dialogContext, true),
                  style: ElevatedButton.styleFrom(backgroundColor: purple),
                  child: const Text('SAVE'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true || !context.mounted) {
      durationController.dispose();
      return;
    }

    try {
      final duration = int.tryParse(durationController.text.trim());

      await ref
          .read(adminMatchRepositoryProvider)
          .addGame(
            match.id,
            AdminMatchGameModel(
              id: '',
              matchId: match.id,
              gameNumber: nextNumber,
              winnerTeamId: winnerId,
              duration: duration,
            ),
          );

      ref.invalidate(adminMatchesProvider);
      ref.invalidate(adminMatchDetailProvider(match.id));

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Game $nextNumber berhasil ditambahkan')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menambahkan game: $e')));
    } finally {
      durationController.dispose();
    }
  }

  Future<void> _deleteGame(
    BuildContext context,
    WidgetRef ref,
    AdminMatchGameModel game,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF191A27),
        title: const Text('Hapus Game?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Game ${game.gameNumber} akan dihapus dari pertandingan ini.',
          style: const TextStyle(color: Color(0xFF9293A5)),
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

    if (confirm != true || !context.mounted) return;

    try {
      await ref
          .read(adminMatchRepositoryProvider)
          .deleteGame(match.id, game.id);

      ref.invalidate(adminMatchesProvider);
      ref.invalidate(adminMatchDetailProvider(match.id));

      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Game berhasil dihapus')));

      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus game: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text('Match Games'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addGame(context, ref),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('ADD GAME'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '${_teamName(match.homeTeamId)} vs '
            '${_teamName(match.awayTeamId)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Best of ${match.bestOf} • ${match.games.length} recorded games',
            style: const TextStyle(color: Color(0xFF9293A5), fontSize: 12),
          ),
          const SizedBox(height: 20),
          if (match.games.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 45),
              child: Center(
                child: Text(
                  'Belum ada game yang dicatat.',
                  style: TextStyle(color: Color(0xFF9293A5)),
                ),
              ),
            )
          else
            ...match.games.map(
              (game) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF191A27),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: purple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${game.gameNumber}',
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'WINNER',
                            style: TextStyle(
                              color: Color(0xFF9293A5),
                              fontSize: 9,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _teamName(game.winnerTeamId),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (game.duration != null)
                            Text(
                              '${game.duration} seconds',
                              style: const TextStyle(
                                color: Color(0xFF9293A5),
                                fontSize: 10,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _deleteGame(context, ref, game),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFFF6878),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
