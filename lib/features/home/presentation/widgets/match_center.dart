import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../providers/home_provider.dart';
import 'home_section_title.dart';
import 'match_card.dart';

class MatchCenter extends ConsumerWidget {
  const MatchCenter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(
          title: 'Match Center',
          subtitle: 'Jadwal dan hasil pertandingan',
          actionLabel: 'Semua',
          onAction: () => context.go(AppConstants.matchesRoute),
        ),
        const SizedBox(height: 12),
        matches.when(
          data: (items) {
            if (items.isEmpty) {
              return const _MatchMessage('Belum ada data pertandingan.');
            }
            return Column(
              children: items
                  .take(3)
                  .map(
                    (match) => MatchCard(
                      match: match,
                      onTap: () => context.push(
                        AppConstants.matchDetailRoute,
                        extra: match,
                      ),
                    ),
                  )
                  .toList(),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => _MatchMessage(
            'Pertandingan gagal dimuat.\n$error',
            action: TextButton(
              onPressed: () => ref.invalidate(matchesProvider),
              child: const Text('Coba lagi'),
            ),
          ),
        ),
      ],
    );
  }
}

class _MatchMessage extends StatelessWidget {
  const _MatchMessage(this.message, {this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          ?action,
        ],
      ),
    );
  }
}
