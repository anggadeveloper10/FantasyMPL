import 'package:flutter/material.dart';

import '../../../players/presentation/widgets/player_jersey_avatar.dart';
import '../../models/admin_player_model.dart';

class AdminPlayerCard extends StatelessWidget {
  final AdminPlayerModel player;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminPlayerCard({
    super.key,
    required this.player,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF191A27),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          _avatar(),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.nickname,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  player.roleLabel,
                  style: const TextStyle(
                    color: Color(0xFF9B83FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: player.isActive
                            ? const Color(0xFF00D9A5)
                            : const Color(0xFFFF6878),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      player.isActive ? 'Active' : 'Inactive',
                      style: const TextStyle(
                        color: Color(0xFF9293A5),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF9B83FF)),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Color(0xFFFF6878)),
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    return PlayerJerseyAvatar(
      width: 54,
      height: 54,
      photoUrl: player.photoUrl,
      teamName: player.teamName,
      teamLogoUrl: player.teamLogoUrl,
      borderRadius: BorderRadius.circular(14),
    );
  }
}
