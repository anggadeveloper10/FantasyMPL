import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_competition_model.dart';
import '../../models/admin_player_model.dart';
import '../../models/admin_team_model.dart';
import '../../providers/admin_player_provider.dart';
import '../../providers/admin_roster_provider.dart';
import '../../providers/admin_team_provider.dart';
import '../../providers/admin_competition_provider.dart';

import '../widgets/admin_roster_card.dart';

class RosterManagementScreen extends ConsumerStatefulWidget {
  const RosterManagementScreen({super.key});

  @override
  ConsumerState<RosterManagementScreen> createState() =>
      _RosterManagementScreenState();
}

class _RosterManagementScreenState
    extends ConsumerState<RosterManagementScreen> {
  String? _playerId;
  String? _teamId;
  String? _seasonId;

  final _jerseyController = TextEditingController();

  DateTime _joinedAt = DateTime.now();

  bool _saving = false;

  static const purple = Color(0xFF9B83FF);

  @override
  void dispose() {
    _jerseyController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _joinedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: purple,
              surface: Color(0xFF191A27),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      setState(() => _joinedAt = selected);
    }
  }

  Future<void> _assignPlayer() async {
    if (_playerId == null || _teamId == null || _seasonId == null) {
      _showMessage('Pilih pemain, tim, dan season terlebih dahulu');
      return;
    }

    setState(() => _saving = true);

    try {
      await ref
          .read(adminRosterRepositoryProvider)
          .assignPlayer(
            playerId: _playerId!,
            teamId: _teamId!,
            seasonId: _seasonId!,
            jerseyName: _jerseyController.text.trim().isEmpty
                ? null
                : _jerseyController.text.trim(),
            joinedAt: _joinedAt,
          );

      ref.invalidate(adminPlayerRosterProvider(_playerId!));

      if (!mounted) return;

      _jerseyController.clear();

      _showMessage('Pemain berhasil dimasukkan ke roster');
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(adminPlayersProvider);
    final teams = ref.watch(adminTeamsProvider);
    final tournaments = ref.watch(adminTournamentsProvider);

    final history = _playerId == null
        ? null
        : ref.watch(adminPlayerRosterProvider(_playerId!));

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0E17),
        foregroundColor: Colors.white,
        title: const Text(
          'Roster Management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionTitle('ASSIGN PLAYER TO TEAM'),
          const SizedBox(height: 16),

          players.when(
            loading: _loading,
            error: (error, stack) => _error(error),
            data: (items) => _dropdown<AdminPlayerModel>(
              label: 'Select Player',
              value: _playerId,
              items: items,
              itemId: (item) => item.id,
              itemName: (item) => item.nickname,
              onChanged: (value) {
                setState(() => _playerId = value);
              },
            ),
          ),

          const SizedBox(height: 14),

          teams.when(
            loading: _loading,
            error: (error, stack) => _error(error),
            data: (items) => _dropdown<AdminTeamModel>(
              label: 'Select Team',
              value: _teamId,
              items: items,
              itemId: (item) => item.id,
              itemName: (item) => item.name,
              onChanged: (value) {
                setState(() => _teamId = value);
              },
            ),
          ),

          const SizedBox(height: 14),

          tournaments.when(
            loading: _loading,
            error: (error, stack) => _error(error),
            data: (items) {
              final seasons = items.expand((item) => item.seasons).toList();
              return _dropdown<AdminSeasonModel>(
                label: 'Select Season',
                value: _seasonId,
                items: seasons,
                itemId: (item) => item.id,
                itemName: (item) => '${item.name} (${item.year})',
                onChanged: (value) {
                  setState(() => _seasonId = value);
                },
              );
            },
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _jerseyController,
            style: const TextStyle(color: Colors.white),
            decoration: _decoration('Jersey Name (Optional)'),
          ),

          const SizedBox(height: 14),

          InkWell(
            onTap: _selectDate,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF191A27),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month_outlined, color: purple),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Joined Date: ${_formatDate(_joinedAt)}',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Color(0xFF9293A5),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _saving ? null : _assignPlayer,
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 21,
                      height: 21,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'ASSIGN PLAYER',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 32),
          _sectionTitle('PLAYER ROSTER HISTORY'),
          const SizedBox(height: 15),

          if (_playerId == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 25),
              child: Text(
                'Pilih pemain untuk melihat riwayat roster.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9293A5)),
              ),
            )
          else
            history!.when(
              loading: _loading,
              error: (error, stack) => _error(error),
              data: (items) {
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 25),
                    child: Text(
                      'Belum ada riwayat roster untuk pemain ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF9293A5)),
                    ),
                  );
                }

                return Column(
                  children: items
                      .map((item) => AdminRosterCard(roster: item))
                      .toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required String? value,
    required List<T> items,
    required String Function(T) itemId,
    required String Function(T) itemName,
    required ValueChanged<String?> onChanged,
  }) {
    final validValue = items.any((item) => itemId(item) == value)
        ? value
        : null;

    return DropdownButtonFormField<String>(
      initialValue: validValue,
      dropdownColor: const Color(0xFF191A27),
      style: const TextStyle(color: Colors.white),
      decoration: _decoration(label),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: itemId(item),
          child: Text(itemName(item), overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF9293A5),
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
      ),
    );
  }

  Widget _loading() {
    return const Padding(
      padding: EdgeInsets.all(15),
      child: Center(child: CircularProgressIndicator(color: purple)),
    );
  }

  Widget _error(Object error) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        error.toString(),
        style: const TextStyle(color: Color(0xFFFF6878), fontSize: 12),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF9293A5)),
      filled: true,
      fillColor: const Color(0xFF191A27),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(16),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day-$month-${date.year}';
  }
}
