import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/admin_match_model.dart';
import '../../models/admin_player_model.dart';
import '../../models/admin_team_model.dart';
import '../../providers/admin_match_provider.dart';
import '../../providers/admin_player_provider.dart';
import '../../providers/admin_roster_provider.dart';
import '../../providers/admin_statistics_provider.dart';
import '../../providers/admin_team_provider.dart';

class BulkMatchStatisticsScreen extends ConsumerStatefulWidget {
  const BulkMatchStatisticsScreen({super.key});

  @override
  ConsumerState<BulkMatchStatisticsScreen> createState() =>
      _BulkMatchStatisticsScreenState();
}

class _BulkMatchStatisticsScreenState
    extends ConsumerState<BulkMatchStatisticsScreen> {
  static const purple = Color(0xFF9B83FF);
  static const background = Color(0xFF0D0E17);
  static const cardColor = Color(0xFF191A27);

  String? _matchId;
  String? _loadedMatchId;

  bool _loadingRoster = false;
  bool _saving = false;

  String? _rosterError;
  List<AdminPlayerModel> _rosterPlayers = [];

  final Map<String, _PlayerDraft> _drafts = {};

  @override
  void dispose() {
    _disposeDrafts();
    super.dispose();
  }

  void _disposeDrafts() {
    for (final draft in _drafts.values) {
      draft.dispose();
    }
    _drafts.clear();
  }

  Future<void> _loadRoster(
    AdminMatchModel match,
    List<AdminPlayerModel> players,
  ) async {
    if (_loadingRoster || _loadedMatchId == match.id) return;

    setState(() {
      _loadingRoster = true;
      _rosterError = null;
      _rosterPlayers = [];
      _loadedMatchId = match.id;
      _disposeDrafts();
    });

    try {
      final seasonId = match.seasonId;

      if (seasonId.isEmpty) {
        throw Exception(
          'seasonId belum tersedia pada data pertandingan. '
          'Periksa data pertandingan.',
        );
      }

      final homeTeamId = match.homeTeamId;
      final awayTeamId = match.awayTeamId;

      final rosterResults = await Future.wait(
        players
            .where((player) => player.isActive)
            .map(
              (player) => ref
                  .read(adminRosterRepositoryProvider)
                  .getPlayerRoster(player.id),
            ),
      );

      final eligiblePlayers = <AdminPlayerModel>[];
      final activePlayers = players.where((player) => player.isActive).toList();

      for (var i = 0; i < activePlayers.length; i++) {
        final player = activePlayers[i];

        final hasEligibleRoster = rosterResults[i].any((roster) {
          final correctTeam =
              roster.teamId == homeTeamId || roster.teamId == awayTeamId;

          return roster.seasonId == seasonId &&
              correctTeam &&
              roster.isActive &&
              roster.leftAt == null;
        });

        if (hasEligibleRoster && player.isActive) {
          eligiblePlayers.add(player);
        }
      }

      eligiblePlayers.sort(
        (a, b) => a.nickname.toLowerCase().compareTo(b.nickname.toLowerCase()),
      );

      if (!mounted) return;

      setState(() {
        _rosterPlayers = eligiblePlayers;

        for (final player in eligiblePlayers) {
          _drafts[player.id] = _PlayerDraft();
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _rosterError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _loadingRoster = false);
      }
    }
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
          'Bulk Match Statistics',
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
            return _message('Belum ada pertandingan LIVE atau COMPLETED.');
          }

          final exists = eligibleMatches.any((match) => match.id == _matchId);

          final selectedMatch = exists
              ? eligibleMatches.firstWhere((match) => match.id == _matchId)
              : eligibleMatches.first;

          if (_matchId != selectedMatch.id) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _matchId = selectedMatch.id;
                  _loadedMatchId = null;
                });
              }
            });
          }

          return teamsState.when(
            loading: _loading,
            error: (error, stack) => _message('Gagal memuat tim: $error'),
            data: (teams) => playersState.when(
              loading: _loading,
              error: (error, stack) => _message('Gagal memuat pemain: $error'),
              data: (players) {
                if (_loadedMatchId != selectedMatch.id && !_loadingRoster) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      _loadRoster(selectedMatch, players);
                    }
                  });
                }

                return _buildContent(
                  eligibleMatches,
                  selectedMatch,
                  teams,
                  players,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(
    List<AdminMatchModel> matches,
    AdminMatchModel selectedMatch,
    List<AdminTeamModel> teams,
    List<AdminPlayerModel> players,
  ) {
    final selectedCount = _drafts.values
        .where((draft) => draft.selected)
        .length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: DropdownButtonFormField<String>(
            initialValue: selectedMatch.id,
            isExpanded: true,
            dropdownColor: cardColor,
            style: const TextStyle(color: Colors.white, fontSize: 12),
            decoration: InputDecoration(
              labelText: 'Pilih pertandingan',
              labelStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: cardColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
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
            onChanged: _saving
                ? null
                : (value) {
                    if (value == null) return;

                    setState(() {
                      _matchId = value;
                      _loadedMatchId = null;
                      _rosterError = null;
                    });

                    final match = matches.firstWhere(
                      (item) => item.id == value,
                    );
                    _loadRoster(match, players);
                  },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _matchSummary(selectedMatch, teams),
        ),
        const SizedBox(height: 10),
        Expanded(child: _buildRosterList()),
        _bottomBar(selectedCount),
      ],
    );
  }

  Widget _matchSummary(AdminMatchModel match, List<AdminTeamModel> teams) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _teamName(match.homeTeamId, teams),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'VS',
              style: TextStyle(color: purple, fontWeight: FontWeight.w900),
            ),
          ),
          Expanded(
            child: Text(
              _teamName(match.awayTeamId, teams),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _teamName(String teamId, List<AdminTeamModel> teams) {
    for (final team in teams) {
      if (team.id == teamId) return team.name;
    }
    return teamId;
  }

  Widget _buildRosterList() {
    if (_loadingRoster) return _loading();

    if (_rosterError != null) {
      return _message(_rosterError!);
    }

    if (_rosterPlayers.isEmpty) {
      return _message(
        'Tidak ditemukan pemain dengan roster aktif '
        'untuk kedua tim pada season pertandingan ini.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 12),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'MATCH PLAYERS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
            Text(
              '${_rosterPlayers.length} pemain',
              style: const TextStyle(color: Colors.white54, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Centang pemain yang benar-benar tampil di pertandingan.',
          style: TextStyle(color: Colors.white54, fontSize: 10),
        ),
        const SizedBox(height: 12),
        ..._rosterPlayers.map((player) {
          final draft = _drafts[player.id]!;
          return _playerEditor(player, draft);
        }),
      ],
    );
  }

  Widget _playerEditor(AdminPlayerModel player, _PlayerDraft draft) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: draft.selected
              ? purple.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Checkbox(
                value: draft.selected,
                activeColor: purple,
                onChanged: _saving
                    ? null
                    : (value) {
                        setState(() {
                          draft.selected = value ?? false;
                          if (!draft.selected) draft.isMvp = false;
                        });
                      },
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player.nickname,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      player.role.isEmpty ? 'Player' : player.role,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              if (draft.isMvp)
                const Text(
                  'MVP',
                  style: TextStyle(
                    color: Color(0xFFFFD166),
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                  ),
                ),
            ],
          ),
          if (draft.selected) ...[
            const Divider(color: Colors.white12, height: 20),
            Row(
              children: [
                Expanded(
                  child: _numberField(controller: draft.kills, label: 'KILLS'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _numberField(
                    controller: draft.deaths,
                    label: 'DEATHS',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _numberField(
                    controller: draft.assists,
                    label: 'ASSISTS',
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: purple,
              title: const Text(
                'MVP pertandingan',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              value: draft.isMvp,
              onChanged: _saving
                  ? null
                  : (value) {
                      setState(() {
                        for (final other in _drafts.values) {
                          other.isMvp = false;
                        }
                        draft.isMvp = value;
                      });
                    },
            ),
          ],
        ],
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_saving,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 9),
        filled: true,
        fillColor: const Color(0xFF252638),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _bottomBar(int selectedCount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
      decoration: const BoxDecoration(
        color: Color(0xFF151622),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$selectedCount pemain dipilih',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _saving || selectedCount == 0 ? null : _saveAll,
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_saving ? 'MENYIMPAN' : 'SIMPAN SEMUA'),
            style: ElevatedButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
              disabledBackgroundColor: purple.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAll() async {
    final selected = _rosterPlayers
        .where((player) => _drafts[player.id]?.selected == true)
        .toList();

    if (selected.isEmpty || _matchId == null) return;

    final mvpCount = selected
        .where((player) => _drafts[player.id]!.isMvp)
        .length;

    if (mvpCount > 1) {
      _showMessage('Hanya satu pemain yang boleh menjadi MVP.');
      return;
    }

    for (final player in selected) {
      final draft = _drafts[player.id]!;

      if (int.tryParse(draft.kills.text) == null ||
          int.tryParse(draft.deaths.text) == null ||
          int.tryParse(draft.assists.text) == null) {
        _showMessage('Periksa kembali input K/D/A ${player.nickname}.');
        return;
      }
    }

    setState(() => _saving = true);

    var successCount = 0;
    final failedPlayers = <String>[];

    try {
      final repository = ref.read(adminStatisticsRepositoryProvider);

      // Gunakan endpoint single-player yang sudah tersedia.
      // Request dikirim berurutan untuk menghindari beban server berlebih.
      for (final player in selected) {
        final draft = _drafts[player.id]!;

        try {
          await repository.saveMatchPlayerStatistic(
            matchId: _matchId!,
            playerId: player.id,
            kills: int.parse(draft.kills.text),
            deaths: int.parse(draft.deaths.text),
            assists: int.parse(draft.assists.text),
            isMvp: draft.isMvp,
          );
          successCount++;
        } catch (_) {
          failedPlayers.add(player.nickname);
        }
      }

      ref.invalidate(adminPlayerStatisticsProvider);
      ref.invalidate(adminTeamStatisticsProvider);
      ref.invalidate(adminMatchesProvider);

      if (!mounted) return;

      if (failedPlayers.isEmpty) {
        _showMessage('$successCount statistik pemain berhasil disimpan.');
      } else {
        _showMessage(
          '$successCount berhasil, ${failedPlayers.length} gagal: '
          '${failedPlayers.join(', ')}',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF292A3A),
      ),
    );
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
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _PlayerDraft {
  final kills = TextEditingController(text: '0');
  final deaths = TextEditingController(text: '0');
  final assists = TextEditingController(text: '0');

  bool selected = false;
  bool isMvp = false;

  void dispose() {
    kills.dispose();
    deaths.dispose();
    assists.dispose();
  }
}
