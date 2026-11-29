import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_theme.dart';
import '../../../teams/models/player_model.dart';
import '../../../teams/providers/team_provider.dart';
import '../widgets/player_card.dart';

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playersProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Players',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => ref.invalidate(playersProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Cari pemain...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      ),
              ),
            ),
          ),
          Expanded(
            child: players.when(
              data: (items) {
                final filtered = _filterPlayers(items);
                if (filtered.isEmpty) {
                  return _Message(
                    message: items.isEmpty
                        ? 'Data pemain belum tersedia.'
                        : 'Tidak ada pemain yang cocok dengan pencarian.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(playersProvider.future),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        PlayerCard(player: filtered[index]),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _Message(
                message: 'Data pemain gagal dimuat.\n$error',
                action: TextButton(
                  onPressed: () => ref.invalidate(playersProvider),
                  child: const Text('Coba lagi'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PlayerModel> _filterPlayers(List<PlayerModel> players) {
    if (_query.isEmpty) return players;
    final query = _query.toLowerCase();
    return players.where((player) {
      return player.nickname.toLowerCase().contains(query) ||
          (player.realName?.toLowerCase().contains(query) ?? false) ||
          (player.teamName?.toLowerCase().contains(query) ?? false) ||
          player.role.toLowerCase().contains(query);
    }).toList();
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.message, this.action});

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
              Icons.groups_rounded,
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
