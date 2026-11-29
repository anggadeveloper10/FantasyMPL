import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_player_model.dart';
import '../../providers/admin_player_provider.dart';
import '../widgets/admin_player_card.dart';
import 'player_form_screen.dart';

class PlayersManagementScreen extends ConsumerStatefulWidget {
  const PlayersManagementScreen({super.key});

  @override
  ConsumerState<PlayersManagementScreen> createState() =>
      _PlayersManagementScreenState();
}

class _PlayersManagementScreenState
    extends ConsumerState<PlayersManagementScreen> {
  final _searchController = TextEditingController();

  String _selectedRole = '';

  static const purple = Color(0xFF9B83FF);

  final Map<String, String> roles = const {
    '': 'All Roles',
    'GOLD_LANER': 'Gold Laner',
    'EXP_LANER': 'EXP Laner',
    'MID_LANER': 'Mid Laner',
    'ROAMER': 'Roamer',
    'JUNGLER': 'Jungler',
    'FLEX': 'Flex',
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({AdminPlayerModel? player}) async {
    final result = await Navigator.push<AdminPlayerModel>(
      context,
      MaterialPageRoute(builder: (_) => PlayerFormScreen(player: player)),
    );

    if (result == null || !mounted) return;

    try {
      final repository = ref.read(adminPlayerRepositoryProvider);

      if (player == null) {
        await repository.createPlayer(result);
      } else {
        await repository.updatePlayer(result);
      }

      ref.invalidate(adminPlayersProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            player == null
                ? 'Pemain berhasil ditambahkan'
                : 'Data pemain berhasil diperbarui',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan pemain: $e')));
    }
  }

  Future<void> _deletePlayer(AdminPlayerModel player) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF191A27),
        title: const Text(
          'Hapus Pemain?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Yakin ingin menghapus ${player.nickname}?',
          style: const TextStyle(color: Color(0xFFB5B5C2)),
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

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(adminPlayerRepositoryProvider).deletePlayer(player.id);

      ref.invalidate(adminPlayersProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pemain berhasil dihapus')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus pemain: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(adminPlayersProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text(
          'Players Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('ADD PLAYER'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search player...',
                hintStyle: const TextStyle(color: Color(0xFF77788A)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF9B83FF)),
                filled: true,
                fillColor: const Color(0xFF191A27),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close, color: Color(0xFF9293A5)),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: roles.entries.map((entry) {
                final selected = _selectedRole == entry.key;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _selectedRole = entry.key);
                    },
                    selectedColor: purple,
                    backgroundColor: const Color(0xFF191A27),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF9293A5),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: players.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator(color: purple)),
              error: (error, stack) => _errorView(error),
              data: (items) {
                final keyword = _searchController.text.trim().toLowerCase();

                final filtered = items.where((player) {
                  final matchesSearch =
                      player.nickname.toLowerCase().contains(keyword) ||
                      (player.realName ?? '').toLowerCase().contains(keyword);

                  final matchesRole =
                      _selectedRole.isEmpty || player.role == _selectedRole;

                  return matchesSearch && matchesRole;
                }).toList();

                if (filtered.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(25),
                    children: const [
                      SizedBox(height: 90),
                      Icon(
                        Icons.person_search_outlined,
                        color: Color(0xFF77788A),
                        size: 60,
                      ),
                      SizedBox(height: 16),
                      Center(
                        child: Text(
                          'Pemain tidak ditemukan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(height: 7),
                      Center(
                        child: Text(
                          'Coba kata kunci atau filter role lainnya.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF9293A5),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return RefreshIndicator(
                  color: purple,
                  onRefresh: () => ref.refresh(adminPlayersProvider.future),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    children: [
                      Text(
                        '${filtered.length} PLAYERS FOUND',
                        style: const TextStyle(
                          color: Color(0xFF9293A5),
                          fontSize: 11,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ...filtered.map(
                        (player) => AdminPlayerCard(
                          player: player,
                          onEdit: () => _openForm(player: player),
                          onDelete: () => _deletePlayer(player),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorView(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: Color(0xFFFF6878),
              size: 45,
            ),
            const SizedBox(height: 14),
            const Text(
              'Gagal Memuat Pemain',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9293A5), fontSize: 12),
            ),
            TextButton(
              onPressed: () => ref.invalidate(adminPlayersProvider),
              child: const Text('Coba Lagi', style: TextStyle(color: purple)),
            ),
          ],
        ),
      ),
    );
  }
}
