import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/features/auth/providers/auth_provider.dart';
import '../../models/weekly_award_poll_model.dart';
import '../../providers/weekly_award_provider.dart';
import '../../../players/presentation/widgets/player_jersey_avatar.dart';

class WeeklyAwardPollWidget extends ConsumerStatefulWidget {
  const WeeklyAwardPollWidget({super.key, required this.pollId});

  final String pollId;

  @override
  ConsumerState<WeeklyAwardPollWidget> createState() =>
      _WeeklyAwardPollWidgetState();
}

class _WeeklyAwardPollWidgetState extends ConsumerState<WeeklyAwardPollWidget> {
  static const _roles = [
    'EXP_LANER',
    'JUNGLER',
    'MID_LANER',
    'GOLD_LANER',
    'ROAMER',
  ];

  String? _playerOfWeek;
  final Map<String, String> _teamOfWeek = {};
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final pollState = ref.watch(weeklyAwardPollProvider(widget.pollId));
    return pollState.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Card(
        color: AppColors.surface,
        child: ListTile(
          leading: const Icon(Icons.error_outline, color: Colors.orangeAccent),
          title: const Text('Voting could not be loaded'),
          subtitle: Text(error.toString()),
          trailing: IconButton(
            onPressed: () =>
                ref.invalidate(weeklyAwardPollProvider(widget.pollId)),
            icon: const Icon(Icons.refresh),
            tooltip: 'Retry',
          ),
        ),
      ),
      data: _buildPoll,
    );
  }

  Widget _buildPoll(WeeklyAwardPollModel poll) {
    final authState = ref.watch(authProvider);
    final user = authState.value?.user;
    final candidates = poll.candidates;
    final playerOfWeekCandidates = candidates
        .where((candidate) => _roles.contains(candidate.role))
        .toList(growable: false);

    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.how_to_vote, color: AppColors.secondary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'WEEKLY AWARDS VOTING',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              _statusChip(poll.isOpen),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${poll.seasonName} • Week ${poll.week}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            poll.isOpen
                ? 'Pilih Player of the Week dan satu pemain untuk setiap role Team of the Week.'
                : 'Voting ditutup • ${poll.totalVotes} suara masuk',
            style: const TextStyle(color: AppColors.textPrimary, height: 1.5),
          ),
          const SizedBox(height: 18),
          if (poll.isOpen) ...[
            _sectionTitle('PLAYER OF THE WEEK'),
            const SizedBox(height: 6),
            for (final candidate in playerOfWeekCandidates)
              _candidateOption(
                candidate,
                selected: _playerOfWeek == candidate.playerId,
                onSelected: () =>
                    setState(() => _playerOfWeek = candidate.playerId),
                showPlayerVotes: true,
              ),
            const SizedBox(height: 12),
            for (final role in _roles) ...[
              _sectionTitle(_roleLabel(role)),
              const SizedBox(height: 6),
              for (final candidate in candidates.where(
                (item) => item.role == role,
              ))
                _candidateOption(
                  candidate,
                  selected: _teamOfWeek[role] == candidate.playerId,
                  onSelected: () =>
                      setState(() => _teamOfWeek[role] = candidate.playerId),
                ),
              const SizedBox(height: 12),
            ],
            if (user == null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push(AppConstants.loginRoute),
                  icon: const Icon(Icons.login),
                  label: const Text('Sign in to vote'),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _canSubmit(candidates) && !_submitting
                      ? () => _submit(poll)
                      : null,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.how_to_vote),
                  label: const Text('Submit / update vote'),
                ),
              ),
            const SizedBox(height: 8),
            const Text(
              'Your ballot can be updated until the poll closes.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ] else ...[
            _buildResults(candidates),
            if (poll.resultArticleSlug != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => context.push(
                  AppConstants.articleDetailPath(poll.resultArticleSlug!),
                ),
                icon: const Icon(Icons.article_outlined),
                label: const Text('Read the published results'),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _statusChip(bool isOpen) {
    final color = isOpen ? Colors.greenAccent : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOpen ? 'OPEN' : 'CLOSED',
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      title,
      style: const TextStyle(
        color: AppColors.secondary,
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.8,
      ),
    ),
  );

  Widget _candidateOption(
    WeeklyAwardCandidateModel candidate, {
    required bool selected,
    required VoidCallback onSelected,
    bool showPlayerVotes = false,
  }) {
    final stats =
        '${candidate.teamShortName} • ${candidate.gamesPlayed} games • '
        '${candidate.kills}/${candidate.deaths}/${candidate.assists} K/D/A'
        '${candidate.mvpCount > 0 ? ' • ${candidate.mvpCount} MVP' : ''}';
    final votes = showPlayerVotes
        ? candidate.playerOfWeekVotes
        : candidate.votes;

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      color: selected ? AppColors.primary.withValues(alpha: 0.25) : null,
      child: ListTile(
        dense: true,
        onTap: onSelected,
        leading: _candidateAvatar(candidate),
        title: Text(
          candidate.nickname,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '$stats${votes == null ? '' : ' • $votes votes'}',
          style: const TextStyle(fontSize: 10),
        ),
        trailing: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? AppColors.secondary : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _candidateAvatar(WeeklyAwardCandidateModel candidate) {
    return PlayerJerseyAvatar(
      width: 42,
      height: 42,
      photoUrl: candidate.photoUrl,
      teamName: candidate.teamName,
      teamLogoUrl: candidate.teamLogoUrl,
      borderRadius: BorderRadius.circular(21),
    );
  }

  Widget _buildResults(List<WeeklyAwardCandidateModel> candidates) {
    final topPlayerVotes = candidates.fold<int>(
      0,
      (top, candidate) => (candidate.playerOfWeekVotes ?? 0) > top
          ? candidate.playerOfWeekVotes!
          : top,
    );
    final playerWinners = candidates
        .where(
          (candidate) =>
              topPlayerVotes > 0 &&
              candidate.playerOfWeekVotes == topPlayerVotes,
        )
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('PLAYER OF THE WEEK'),
        const SizedBox(height: 6),
        if (playerWinners.isEmpty)
          const Text('No votes were submitted.')
        else
          for (final winner in playerWinners)
            _resultLine(winner, winner.playerOfWeekVotes ?? 0),
        const SizedBox(height: 12),
        for (final role in _roles) ...[
          _sectionTitle(_roleLabel(role)),
          const SizedBox(height: 6),
          _buildRoleWinner(candidates, role),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildRoleWinner(
    List<WeeklyAwardCandidateModel> candidates,
    String role,
  ) {
    final roleCandidates = candidates
        .where((candidate) => candidate.role == role)
        .toList(growable: false);
    final topVotes = roleCandidates.fold<int>(
      0,
      (top, candidate) => (candidate.votes ?? 0) > top ? candidate.votes! : top,
    );
    if (topVotes == 0) {
      return const Text('No votes were submitted.');
    }
    return Column(
      children: [
        for (final winner in roleCandidates.where(
          (candidate) => candidate.votes == topVotes,
        ))
          _resultLine(winner, topVotes),
      ],
    );
  }

  Widget _resultLine(WeeklyAwardCandidateModel candidate, int votes) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: _candidateAvatar(candidate),
      title: Text(candidate.nickname),
      subtitle: Text(candidate.teamShortName),
      trailing: Text(
        '$votes votes',
        style: const TextStyle(
          color: AppColors.secondary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  bool _canSubmit(List<WeeklyAwardCandidateModel> candidates) =>
      _playerOfWeek != null &&
      _roles.every(
        (role) =>
            _teamOfWeek[role] != null &&
            candidates.any(
              (candidate) =>
                  candidate.playerId == _teamOfWeek[role] &&
                  candidate.role == role,
            ),
      );

  Future<void> _submit(WeeklyAwardPollModel poll) async {
    final playerOfWeekPlayerId = _playerOfWeek;
    if (playerOfWeekPlayerId == null) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(weeklyAwardRepositoryProvider)
          .castVote(
            pollId: poll.id,
            playerOfWeekPlayerId: playerOfWeekPlayerId,
            teamOfWeek: Map<String, String>.from(_teamOfWeek),
          );
      ref.invalidate(weeklyAwardPollProvider(widget.pollId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vote saved successfully')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _roleLabel(String role) => role.replaceAll('_', ' ').toUpperCase();
}
