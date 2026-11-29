import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_team_model.dart';
import '../../providers/admin_team_provider.dart';
import '../widgets/admin_team_card.dart';
import 'team_form_screen.dart';

class TeamsManagementScreen extends ConsumerWidget {
  const TeamsManagementScreen({super.key});

  static const purple = Color(0xFF9B83FF);

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    AdminTeamModel? team,
  }) async {
    final result = await Navigator.push<AdminTeamModel>(
      context,
      MaterialPageRoute(builder: (_) => TeamFormScreen(team: team)),
    );

    if (result == null || !context.mounted) return;

    try {
      final repository = ref.read(adminTeamRepositoryProvider);

      if (team == null) {
        await repository.createTeam(result);
      } else {
        await repository.updateTeam(result);
      }

      ref.invalidate(adminTeamsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            team == null
                ? 'Tim berhasil ditambahkan'
                : 'Data tim berhasil diperbarui',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan tim: $e')));
    }
  }

  Future<void> _deleteTeam(
    BuildContext context,
    WidgetRef ref,
    AdminTeamModel team,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF191A27),
        title: const Text('Hapus Tim?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Apakah kamu yakin ingin menghapus ${team.name}?',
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

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(adminTeamRepositoryProvider).deleteTeam(team.id);
      ref.invalidate(adminTeamsProvider);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tim berhasil dihapus')));
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus tim: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(adminTeamsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text(
          'Teams Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('ADD TEAM'),
      ),
      body: RefreshIndicator(
        color: purple,
        onRefresh: () => ref.refresh(adminTeamsProvider.future),
        child: teams.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: purple)),
          error: (error, stack) => _buildError(ref, error),
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(25),
                children: const [
                  SizedBox(height: 100),
                  Icon(
                    Icons.shield_outlined,
                    color: Color(0xFF77788A),
                    size: 65,
                  ),
                  SizedBox(height: 18),
                  Center(
                    child: Text(
                      'Belum Ada Tim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Tambahkan tim MPL Indonesia untuk mulai mengelola data.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF9293A5), fontSize: 13),
                    ),
                  ),
                ],
              );
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              children: [
                Text(
                  '${items.length} REGISTERED TEAMS',
                  style: const TextStyle(
                    color: Color(0xFF9293A5),
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                ...items.map(
                  (team) => AdminTeamCard(
                    team: team,
                    onEdit: () => _openForm(context, ref, team: team),
                    onDelete: () => _deleteTeam(context, ref, team),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildError(WidgetRef ref, Object error) {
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
            const SizedBox(height: 15),
            const Text(
              'Gagal Memuat Tim',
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
              onPressed: () => ref.invalidate(adminTeamsProvider),
              child: const Text('Coba Lagi', style: TextStyle(color: purple)),
            ),
          ],
        ),
      ),
    );
  }
}
