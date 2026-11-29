import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_match_model.dart';
import '../../models/admin_player_model.dart';
import '../../models/admin_team_model.dart';
import '../../providers/admin_match_provider.dart';
import '../../providers/admin_player_provider.dart';
import '../../providers/admin_statistics_provider.dart';
import '../../providers/admin_team_provider.dart';

class MatchPlayerStatFormScreen extends ConsumerStatefulWidget {
  const MatchPlayerStatFormScreen({super.key});

  @override
  ConsumerState<MatchPlayerStatFormScreen> createState() =>
      _MatchPlayerStatFormScreenState();
}

class _MatchPlayerStatFormScreenState
    extends ConsumerState<MatchPlayerStatFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _killsController = TextEditingController(text: '0');
  final _deathsController = TextEditingController(text: '0');
  final _assistsController = TextEditingController(text: '0');

  String? _selectedMatchId;
  String? _selectedPlayerId;
  bool _isMvp = false;
  bool _isSaving = false;

  static const purple = Color(0xFF9B83FF);
  static const background = Color(0xFF0D0E17);
  static const cardColor = Color(0xFF191A27);

  @override
  void dispose() {
    _killsController.dispose();
    _deathsController.dispose();
    _assistsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matchesState = ref.watch(adminMatchesProvider);
    final playersState = ref.watch(adminPlayersProvider);
    final teamsState = ref.watch(adminTeamsProvider);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text(
          'Input Match Statistics',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: matchesState.when(
        loading: _loading,
        error: (error, stack) => _message('Gagal memuat pertandingan: $error'),
        data: (matches) {
          final eligibleMatches = matches.where((match) {
            final status = match.status.toUpperCase();
            return status == 'LIVE' || status == 'COMPLETED';
          }).toList();

          if (eligibleMatches.isEmpty) {
            return _message(
              'Belum ada pertandingan LIVE atau COMPLETED yang dapat '
              'diinput statistiknya.',
            );
          }

          final selectedMatchExists = eligibleMatches.any(
            (match) => match.id == _selectedMatchId,
          );

          final matchId = selectedMatchExists
              ? _selectedMatchId!
              : eligibleMatches.first.id;

          if (_selectedMatchId != matchId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _selectedMatchId = matchId);
            });
          }

          return teamsState.when(
            loading: _loading,
            error: (error, stack) => _message('Gagal memuat tim: $error'),
            data: (teams) => playersState.when(
              loading: _loading,
              error: (error, stack) => _message('Gagal memuat pemain: $error'),
              data: (players) {
                final activePlayers = players
                    .where((player) => player.isActive)
                    .toList();

                if (activePlayers.isEmpty) {
                  return _message('Belum ada pemain aktif.');
                }

                final selectedPlayerExists = activePlayers.any(
                  (player) => player.id == _selectedPlayerId,
                );

                final playerId = selectedPlayerExists
                    ? _selectedPlayerId!
                    : activePlayers.first.id;

                if (_selectedPlayerId != playerId) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() => _selectedPlayerId = playerId);
                    }
                  });
                }

                return _buildForm(
                  eligibleMatches,
                  activePlayers,
                  teams,
                  matchId,
                  playerId,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildForm(
    List<AdminMatchModel> matches,
    List<AdminPlayerModel> players,
    List<AdminTeamModel> teams,
    String matchId,
    String playerId,
  ) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _sectionTitle('MATCH INFORMATION'),
          const SizedBox(height: 10),
          _dropdown<String>(
            label: 'Pilih pertandingan',
            value: matchId,
            items: matches.map((match) {
              return DropdownMenuItem(
                value: match.id,
                child: Text(
                  '${_teamName(match.homeTeamId, teams)} vs '
                  '${_teamName(match.awayTeamId, teams)}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedMatchId = value);
              }
            },
          ),
          const SizedBox(height: 22),
          _sectionTitle('PLAYER'),
          const SizedBox(height: 10),
          _dropdown<String>(
            label: 'Pilih pemain',
            value: playerId,
            items: players.map((player) {
              return DropdownMenuItem(
                value: player.id,
                child: Text(player.nickname, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedPlayerId = value);
              }
            },
          ),
          const SizedBox(height: 10),
          const Text(
            'Pilih pemain yang terdaftar pada roster season dan tim '
            'di pertandingan tersebut. Backend akan memvalidasi roster.',
            style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 22),
          _sectionTitle('PLAYER PERFORMANCE'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _numberField(
                  controller: _killsController,
                  label: 'KILLS',
                  icon: Icons.flash_on,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _numberField(
                  controller: _deathsController,
                  label: 'DEATHS',
                  icon: Icons.close,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _numberField(
                  controller: _assistsController,
                  label: 'ASSISTS',
                  icon: Icons.handshake_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: purple,
              title: const Text(
                'MVP PLAYER',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              subtitle: const Text(
                'Tandai pemain sebagai MVP pertandingan',
                style: TextStyle(color: Colors.white54, fontSize: 10),
              ),
              value: _isMvp,
              onChanged: (value) {
                setState(() => _isMvp = value);
              },
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _isSaving ? 'MENYIMPAN...' : 'SIMPAN STATISTIK',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                disabledBackgroundColor: purple.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Menyimpan ulang pemain pada pertandingan yang sama akan '
            'memperbarui statistik sebelumnya.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: purple,
        fontSize: 11,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
      ),
    );
  }

  String _teamName(String teamId, List<AdminTeamModel> teams) {
    for (final team in teams) {
      if (team.id == teamId) return team.name;
    }
    return teamId;
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      dropdownColor: cardColor,
      style: const TextStyle(color: Colors.white, fontSize: 12),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        final number = int.tryParse(value ?? '');
        if (number == null || number < 0) {
          return 'Invalid';
        }
        return null;
      },
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 10),
        prefixIcon: Icon(icon, color: purple, size: 17),
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final matchId = _selectedMatchId;
    final playerId = _selectedPlayerId;

    if (matchId == null || playerId == null) return;

    setState(() => _isSaving = true);

    try {
      await ref
          .read(adminStatisticsRepositoryProvider)
          .saveMatchPlayerStatistic(
            matchId: matchId,
            playerId: playerId,
            kills: int.parse(_killsController.text),
            deaths: int.parse(_deathsController.text),
            assists: int.parse(_assistsController.text),
            isMvp: _isMvp,
          );

      ref.invalidate(adminPlayerStatisticsProvider);
      ref.invalidate(adminTeamStatisticsProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Statistik pemain berhasil disimpan'),
          backgroundColor: Color(0xFF168B68),
        ),
      );

      _killsController.text = '0';
      _deathsController.text = '0';
      _assistsController.text = '0';
      setState(() => _isMvp = false);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _loading() {
    return const Center(child: CircularProgressIndicator(color: purple));
  }

  Widget _message(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white60, height: 1.5),
        ),
      ),
    );
  }
}
