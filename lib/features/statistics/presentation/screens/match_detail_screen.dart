import 'package:flutter/material.dart';

import '../../../home/models/match_model.dart';

class MatchDetailScreen extends StatelessWidget {
  final MatchModel match;

  const MatchDetailScreen({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final live = match.status.toUpperCase() == 'LIVE';
    final completed = match.status.toUpperCase() == 'COMPLETED';
    final winner = match.homeScore > match.awayScore
        ? match.homeTeam
        : match.awayScore > match.homeScore
        ? match.awayTeam
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF090A12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF11111B),
        foregroundColor: Colors.white,
        title: const Text(
          'MATCH DETAILS',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF4A1028),
                  Color(0xFF211525),
                  Color(0xFF191A27),
                ],
              ),
            ),
            child: Column(
              children: [
                Text(
                  match.stage ?? 'MPL INDONESIA',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: live
                        ? const Color(0xFFB32642)
                        : Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    match.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: _MatchTeam(
                        name: match.homeTeam.name,
                        logo: match.homeTeam.logoUrl,
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '${match.homeScore} : ${match.awayScore}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'BEST OF ${match.bestOf ?? '-'}',
                          style: const TextStyle(
                            color: Color(0xFFFFC4D5),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: _MatchTeam(
                        name: match.awayTeam.name,
                        logo: match.awayTeam.logoUrl,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (completed && winner != null)
                  Text(
                    'WINNER: ${winner.name}',
                    style: const TextStyle(
                      color: Color(0xFF00D6A0),
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'MATCH INFORMATION',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 13),
          _DetailRow(label: 'Match Number', value: match.matchNumber ?? '-'),
          _DetailRow(label: 'Stage', value: match.stage ?? '-'),
          _DetailRow(label: 'Week', value: match.week?.toString() ?? '-'),
          _DetailRow(label: 'Format', value: 'Best of ${match.bestOf ?? '-'}'),
          _DetailRow(label: 'Schedule', value: _formatDate(match.scheduledAt)),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF191A27),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Game-by-game results will be displayed here when the match game data is available from the API.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/${local.year} $hour:$minute';
  }
}

class _MatchTeam extends StatelessWidget {
  final String name;
  final String? logo;

  const _MatchTeam({required this.name, required this.logo});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 65,
          height: 65,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(17),
          ),
          child: logo == null || logo!.isEmpty
              ? const Icon(
                  Icons.shield_rounded,
                  color: Color(0xFFB69CFF),
                  size: 42,
                )
              : Image.network(
                  logo!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.shield_rounded,
                    color: Color(0xFFB69CFF),
                  ),
                ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
