import 'package:flutter/material.dart';

import '../../models/admin_team_model.dart';

class AdminTeamCard extends StatelessWidget {
  final AdminTeamModel team;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminTeamCard({
    super.key,
    required this.team,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          _buildLogo(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  team.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  team.shortName,
                  style: const TextStyle(
                    color: Color(0xFF999AAC),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              color: Color(0xFF9B83FF),
              size: 20,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFFFF6878),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    final logo = team.logo;

    if (logo != null && logo.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Image.network(
          logo,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackLogo(),
        ),
      );
    }

    return _fallbackLogo();
  }

  Widget _fallbackLogo() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF29263C),
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Icon(
        Icons.shield_outlined,
        color: Color(0xFF9B83FF),
        size: 27,
      ),
    );
  }
}
