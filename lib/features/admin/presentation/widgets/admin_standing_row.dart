import 'package:flutter/material.dart';

import '../../../home/models/standing_model.dart';

class AdminStandingRow extends StatelessWidget {
  final StandingModel standing;

  const AdminStandingRow({super.key, required this.standing});

  static const purple = Color(0xFF9B83FF);

  @override
  Widget build(BuildContext context) {
    final positionColor = standing.position <= 3
        ? purple
        : const Color(0xFF9293A5);

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.045)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              standing.position.toString().padLeft(2, '0'),
              style: TextStyle(
                color: positionColor,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  standing.team.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Game ${standing.gameWins} - ${standing.gameLosses}',
                  style: const TextStyle(color: Color(0xFF9293A5), fontSize: 9),
                ),
              ],
            ),
          ),
          _number(standing.played),
          _number(standing.won),
          _number(standing.lost),
          SizedBox(
            width: 35,
            child: Text(
              standing.points.toString(),
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: purple,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _number(int value) {
    return Expanded(
      flex: 1,
      child: Text(
        value.toString(),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFFD4D4E0),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
