import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_theme.dart';
import '../../models/team_model.dart';
import '../../providers/team_provider.dart';
import '../widgets/team_card.dart';

class TeamsScreen extends ConsumerStatefulWidget {
  const TeamsScreen({super.key});

  @override
  ConsumerState<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends ConsumerState<TeamsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Teams',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => ref.invalidate(teamsProvider),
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
                hintText: 'Cari tim...',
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
            child: teams.when(
              data: (items) {
                final filtered = _filterTeams(items);
                if (filtered.isEmpty) {
                  return _Message(
                    message: items.isEmpty
                        ? 'Data tim belum tersedia.'
                        : 'Tidak ada tim yang cocok dengan pencarian.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(teamsProvider.future),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        TeamCard(team: filtered[index]),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _Message(
                message: 'Data tim gagal dimuat.\n$error',
                action: TextButton(
                  onPressed: () => ref.invalidate(teamsProvider),
                  child: const Text('Coba lagi'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<TeamModel> _filterTeams(List<TeamModel> teams) {
    if (_query.isEmpty) return teams;
    final query = _query.toLowerCase();
    return teams.where((team) {
      return team.name.toLowerCase().contains(query) ||
          team.shortName.toLowerCase().contains(query) ||
          team.slug.toLowerCase().contains(query);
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
              Icons.shield_outlined,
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
