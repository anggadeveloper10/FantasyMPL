import 'package:flutter/material.dart';

import '../../models/admin_match_model.dart';
import '../../models/admin_team_model.dart';

class AdminMatchCard extends StatelessWidget {
  final AdminMatchModel match;
  final List<AdminTeamModel> teams;
  final VoidCallback onEdit;
  final VoidCallback onManageGames;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onDelete;

  const AdminMatchCard({
    super.key,
    required this.match,
    required this.teams,
    required this.onEdit,
    required this.onManageGames,
    required this.onStatusChanged,
    required this.onDelete,
  });

  static const purple = Color(0xFF9B83FF);

  String _teamName(String id) {
    for (final team in teams) {
      if (team.id == id) return team.name;
    }
    return 'Unknown Team';
  }

  Color get _statusColor {
    switch (match.status) {
      case 'LIVE':
        return const Color(0xFFFF5268);
      case 'COMPLETED':
        return const Color(0xFF00D9A5);
      case 'POSTPONED':
        return const Color(0xFFFFC66D);
      case 'CANCELLED':
        return const Color(0xFF9293A5);
      default:
        return purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  match.stage?.isNotEmpty == true ? match.stage! : 'MPL MATCH',
                  style: const TextStyle(
                    color: Color(0xFF9293A5),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                color: const Color(0xFF252638),
                onSelected: onStatusChanged,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'UPCOMING', child: Text('Upcoming')),
                  PopupMenuItem(value: 'LIVE', child: Text('Live')),
                  PopupMenuItem(value: 'COMPLETED', child: Text('Completed')),
                  PopupMenuItem(value: 'POSTPONED', child: Text('Postponed')),
                  PopupMenuItem(value: 'CANCELLED', child: Text('Cancelled')),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    match.status,
                    style: TextStyle(
                      color: _statusColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  _teamName(match.homeTeamId),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Column(
                children: [
                  Text(
                    '${match.homeScore} : ${match.awayScore}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'BO${match.bestOf}',
                    style: const TextStyle(
                      color: purple,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Text(
                  _teamName(match.awayTeamId),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: Text(
                  match.scheduledAt == null
                      ? 'Schedule not set'
                      : '${match.scheduledAt!.day}/'
                            '${match.scheduledAt!.month}/'
                            '${match.scheduledAt!.year} '
                            '${match.scheduledAt!.hour.toString().padLeft(2, '0')}:'
                            '${match.scheduledAt!.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Color(0xFF9293A5),
                    fontSize: 11,
                  ),
                ),
              ),
              Text(
                '${match.games.length} GAMES',
                style: const TextStyle(
                  color: purple,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFF303142), height: 25),
          Row(
            children: [
              Expanded(child: _action(Icons.edit_outlined, 'EDIT', onEdit)),
              Expanded(
                child: _action(
                  Icons.sports_esports_outlined,
                  'GAMES',
                  onManageGames,
                ),
              ),
              Expanded(
                child: _action(
                  Icons.delete_outline,
                  'DELETE',
                  onDelete,
                  color: const Color(0xFFFF6878),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color color = purple,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
