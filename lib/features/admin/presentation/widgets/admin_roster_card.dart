import 'package:flutter/material.dart';

import '../../models/admin_roster_model.dart';

class AdminRosterCard extends StatelessWidget {
  final AdminRosterModel roster;

  const AdminRosterCard({super.key, required this.roster});

  @override
  Widget build(BuildContext context) {
    final date = roster.joinedAt;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          _logo(),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  roster.teamName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  roster.tournamentName == null
                      ? roster.seasonName
                      : '${roster.tournamentName} • ${roster.seasonName}',
                  style: const TextStyle(
                    color: Color(0xFF9B83FF),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Joined: ${date == null ? '-' : _formatDate(date)}',
                  style: const TextStyle(
                    color: Color(0xFF9293A5),
                    fontSize: 10,
                  ),
                ),
                if (roster.jerseyName != null && roster.jerseyName!.isNotEmpty)
                  Text(
                    'Jersey: ${roster.jerseyName}',
                    style: const TextStyle(
                      color: Color(0xFF9293A5),
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: roster.isActive
                  ? const Color(0xFF00D9A5).withValues(alpha: 0.12)
                  : const Color(0xFFFF6878).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              roster.isActive ? 'ACTIVE' : 'ENDED',
              style: TextStyle(
                color: roster.isActive
                    ? const Color(0xFF00D9A5)
                    : const Color(0xFFFF6878),
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _logo() {
    final url = roster.teamLogo;

    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        ),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF29263C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.shield_outlined, color: Color(0xFF9B83FF)),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }
}
