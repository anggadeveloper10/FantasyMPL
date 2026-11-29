import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_theme.dart';
import '../../providers/home_provider.dart';
import '../widgets/standings_table.dart';

class StandingsScreen extends ConsumerWidget {
  const StandingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standings = ref.watch(standingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Standings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => ref.invalidate(standingsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: standings.when(
        data: (items) => items.isEmpty
            ? const _StandingsMessage('Klasemen belum tersedia.')
            : RefreshIndicator(
                onRefresh: () => ref.refresh(standingsProvider.future),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'KLASEMEN MUSIM BERJALAN',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    StandingsTable(standings: items, limit: items.length),
                  ],
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _StandingsMessage(
          'Klasemen gagal dimuat.\n$error',
          action: TextButton(
            onPressed: () => ref.invalidate(standingsProvider),
            child: const Text('Coba lagi'),
          ),
        ),
      ),
    );
  }
}

class _StandingsMessage extends StatelessWidget {
  const _StandingsMessage(this.message, {this.action});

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
              Icons.leaderboard_outlined,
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
