import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/admin_fantasy_repository.dart';
import '../../models/admin_competition_model.dart';
import '../../models/admin_match_model.dart';
import '../../providers/admin_competition_provider.dart';
import '../../providers/admin_match_provider.dart';

class _FantasyStatDraft {
  final AdminFantasyGamePlayerStat player;
  final TextEditingController kills;
  final TextEditingController deaths;
  final TextEditingController assists;
  bool played;
  bool isMvp;

  _FantasyStatDraft(this.player)
    : kills = TextEditingController(text: '${player.kills}'),
      deaths = TextEditingController(text: '${player.deaths}'),
      assists = TextEditingController(text: '${player.assists}'),
      played = player.played,
      isMvp = player.isMvp;

  void dispose() {
    kills.dispose();
    deaths.dispose();
    assists.dispose();
  }
}

class FantasyManagementScreen extends ConsumerStatefulWidget {
  const FantasyManagementScreen({super.key});

  @override
  ConsumerState<FantasyManagementScreen> createState() =>
      _FantasyManagementScreenState();
}

class _FantasyManagementScreenState
    extends ConsumerState<FantasyManagementScreen> {
  static const _background = Color(0xFF0D0E17);
  static const _panel = Color(0xFF191A27);
  static const _muted = Color(0xFF9293A5);
  static const _purple = Color(0xFF9B83FF);

  final _repository = AdminFantasyRepository();
  String? _seasonId;
  Future<AdminFantasyPrices>? _pricesFuture;
  Future<List<AdminMatchModel>>? _matchesFuture;
  Future<AdminFantasyGameData>? _gameFuture;
  String? _selectedMatchId;
  String? _selectedGameId;
  String? _priceDraftSeasonId;
  String? _statDraftGameId;
  final Map<String, TextEditingController> _priceControllers = {};
  final Map<String, _FantasyStatDraft> _statDrafts = {};
  bool _statsComplete = false;
  bool _savingPrices = false;
  bool _savingTestingAccess = false;
  bool _savingStats = false;

  @override
  void dispose() {
    _disposePriceControllers();
    _disposeStatDrafts();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tournaments = ref.watch(adminTournamentsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          title: const Text('Fantasy MPL Management'),
          bottom: const TabBar(
            indicatorColor: _purple,
            tabs: [
              Tab(icon: Icon(Icons.payments_outlined), text: 'Harga DM'),
              Tab(icon: Icon(Icons.bar_chart_outlined), text: 'Statistik game'),
            ],
          ),
        ),
        body: tournaments.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: _purple)),
          error: (error, _) => _error('Gagal mengambil daftar season: $error'),
          data: (items) {
            final seasons = items
                .where((tournament) => tournament.type == 'MPL')
                .expand((tournament) => tournament.seasons)
                .toList();
            if (seasons.isEmpty) {
              return _error('Buat season MPL terlebih dahulu.');
            }

            final selectedSeasonId = _seasonId ?? seasons.first.id;
            final selectedSeason = seasons.firstWhere(
              (season) => season.id == selectedSeasonId,
              orElse: () => seasons.first,
            );
            if (_seasonId != selectedSeason.id) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _selectSeason(selectedSeason);
              });
              return const Center(
                child: CircularProgressIndicator(color: _purple),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('admin-fantasy-season-${selectedSeason.id}'),
                    initialValue: selectedSeason.id,
                    decoration: const InputDecoration(
                      labelText: 'Season MPL',
                      prefixIcon: Icon(Icons.emoji_events_outlined),
                    ),
                    items: seasons
                        .map(
                          (season) => DropdownMenuItem(
                            value: season.id,
                            child: Text('${season.name} • ${season.year}'),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
                      final season = seasons
                          .where((item) => item.id == id)
                          .firstOrNull;
                      if (season != null) _selectSeason(season);
                    },
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _priceTab(selectedSeason),
                      _statsTab(selectedSeason),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _selectSeason(AdminSeasonModel season) {
    _disposePriceControllers();
    _disposeStatDrafts();
    setState(() {
      _seasonId = season.id;
      _priceDraftSeasonId = null;
      _statDraftGameId = null;
      _selectedMatchId = null;
      _selectedGameId = null;
      _statsComplete = false;
      _pricesFuture = _repository.getPrices(season.id).then((data) {
        if (mounted && _seasonId == season.id) {
          _priceDraftSeasonId = season.id;
          for (final player in data.players) {
            _priceControllers[player.playerId] = TextEditingController(
              text: player.price?.toStringAsFixed(1) ?? '',
            );
          }
        }
        return data;
      });
      _matchesFuture = ref
          .read(adminMatchRepositoryProvider)
          .getMatches(seasonId: season.id);
    });
  }

  Widget _priceTab(AdminSeasonModel season) {
    final future = _pricesFuture;
    if (future == null) {
      return const Center(child: CircularProgressIndicator(color: _purple));
    }

    return FutureBuilder<AdminFantasyPrices>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _error('${snapshot.error}');
        if (!snapshot.hasData || _priceDraftSeasonId != season.id) {
          return const Center(child: CircularProgressIndicator(color: _purple));
        }
        final prices = snapshot.data!;
        return Column(
          children: [
            SwitchListTile(
              value: prices.fantasyOpenForTesting,
              onChanged: _savingTestingAccess
                  ? null
                  : (open) => _setTestingAccess(season.id, open),
              title: const Text(
                'Buka testing retrospektif',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              subtitle: Text(
                prices.fantasyOpenForTesting
                    ? 'Pemain dapat membuat dan mengubah skuad meski season/deadline sudah selesai.'
                    : 'Season selesai dan deadline tetap mengunci perubahan skuad.',
                style: TextStyle(color: _muted, fontSize: 10),
              ),
              activeThumbColor: _purple,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Masukkan harga resmi setiap pemain. Gunakan satu angka desimal; data tidak diisi otomatis.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: prices.players.length,
                itemBuilder: (context, index) {
                  final player = prices.players[index];
                  final controller = _priceControllers[player.playerId];
                  if (controller == null) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _panel,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                player.nickname,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${_roleLabel(player.role)} • ${player.teamName}',
                                style: TextStyle(color: _muted, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 90,
                          child: TextField(
                            controller: controller,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textAlign: TextAlign.end,
                            decoration: const InputDecoration(
                              labelText: 'DM',
                              suffixText: 'DM',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _savingPrices
                      ? null
                      : () => _savePrices(season.id, prices.players),
                  icon: _savingPrices
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _savingPrices ? 'Menyimpan...' : 'Simpan semua harga',
                  ),
                  style: FilledButton.styleFrom(backgroundColor: _purple),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _savePrices(
    String seasonId,
    List<AdminFantasyPlayerPrice> players,
  ) async {
    final prices = <Map<String, dynamic>>[];
    for (final player in players) {
      final text = _priceControllers[player.playerId]?.text.trim() ?? '';
      final price = double.tryParse(text.replaceAll(',', '.'));
      if (price == null ||
          price < 0.1 ||
          price > 100 ||
          (price * 10 - (price * 10).round()).abs() > 0.000001) {
        _showMessage(
          'Harga ${player.nickname} harus 0.1 sampai 100.0 DM dengan satu desimal.',
        );
        return;
      }
      prices.add({'playerId': player.playerId, 'price': price});
    }

    setState(() => _savingPrices = true);
    try {
      await _repository.savePrices(seasonId, prices);
      if (!mounted) return;
      _showMessage('Harga Fantasy berhasil disimpan.');
      _refreshPrices(seasonId);
    } catch (error) {
      _showMessage('Gagal menyimpan harga: $error');
    } finally {
      if (mounted) setState(() => _savingPrices = false);
    }
  }

  Future<void> _setTestingAccess(String seasonId, bool open) async {
    setState(() => _savingTestingAccess = true);
    try {
      await _repository.setTestingAccess(seasonId, open);
      if (!mounted) return;
      _showMessage(
        open
            ? 'Testing retrospektif berhasil dibuka.'
            : 'Testing retrospektif berhasil ditutup.',
      );
      _refreshPrices(seasonId);
    } catch (error) {
      _showMessage('Gagal mengubah akses testing: $error');
    } finally {
      if (mounted) setState(() => _savingTestingAccess = false);
    }
  }

  void _refreshPrices(String seasonId) {
    _disposePriceControllers();
    setState(() {
      _priceDraftSeasonId = null;
      _pricesFuture = _repository.getPrices(seasonId).then((data) {
        if (mounted && _seasonId == seasonId) {
          _priceDraftSeasonId = seasonId;
          for (final player in data.players) {
            _priceControllers[player.playerId] = TextEditingController(
              text: player.price?.toStringAsFixed(1) ?? '',
            );
          }
        }
        return data;
      });
    });
  }

  Widget _statsTab(AdminSeasonModel season) {
    final matchesFuture = _matchesFuture;
    if (matchesFuture == null) {
      return const Center(child: CircularProgressIndicator(color: _purple));
    }

    return FutureBuilder<List<AdminMatchModel>>(
      future: matchesFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _error('${snapshot.error}');
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: _purple));
        }
        final matches = snapshot.data!;
        if (matches.isEmpty) {
          return _error('Belum ada pertandingan pada season ini.');
        }

        final match = matches
            .where((item) => item.id == _selectedMatchId)
            .firstOrNull;
        final shownMatch =
            match ??
            matches.where((item) => item.games.isNotEmpty).firstOrNull ??
            matches.first;
        if (_selectedMatchId != shownMatch.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _selectMatch(shownMatch);
          });
        }

        final selectedGame = shownMatch.games
            .where((game) => game.id == _selectedGameId)
            .firstOrNull;
        final shownGame = selectedGame ?? shownMatch.games.firstOrNull;
        if (shownGame != null && _selectedGameId != shownGame.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _selectGame(shownGame.id);
          });
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              key: ValueKey('fantasy-match-${shownMatch.id}'),
              initialValue: shownMatch.id,
              decoration: const InputDecoration(labelText: 'Pertandingan'),
              items: matches
                  .map(
                    (item) => DropdownMenuItem(
                      value: item.id,
                      child: Text(
                        'Match ${item.matchNumber ?? item.id.substring(0, 6)} • Week ${item.week ?? '-'}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (id) {
                final next = matches.where((item) => item.id == id).firstOrNull;
                if (next != null) _selectMatch(next);
              },
            ),
            const SizedBox(height: 10),
            if (shownMatch.games.isEmpty)
              _error('Tambahkan game dan tentukan pemenang terlebih dahulu.')
            else ...[
              DropdownButtonFormField<String>(
                key: ValueKey('fantasy-game-${shownGame?.id}'),
                initialValue: shownGame?.id,
                decoration: const InputDecoration(labelText: 'Game'),
                items: shownMatch.games
                    .map(
                      (game) => DropdownMenuItem(
                        value: game.id,
                        child: Text('Game ${game.gameNumber}'),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id != null) _selectGame(id);
                },
              ),
              const SizedBox(height: 12),
              if (shownGame != null)
                _gameStatsEditor(shownGame.id, shownGame.winnerTeamId),
            ],
          ],
        );
      },
    );
  }

  Widget _gameStatsEditor(String gameId, String? winnerTeamId) {
    final future = _gameFuture;
    if (future == null || _selectedGameId != gameId) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: CircularProgressIndicator(color: _purple),
        ),
      );
    }

    return FutureBuilder<AdminFantasyGameData>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _error('${snapshot.error}');
        if (!snapshot.hasData || _statDraftGameId != gameId) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: CircularProgressIndicator(color: _purple),
            ),
          );
        }
        final game = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tandai pemain yang benar-benar bermain. Statistik dan MVP dicatat untuk setiap game.',
              style: TextStyle(color: _muted, fontSize: 11),
            ),
            const SizedBox(height: 10),
            for (final draft in _statDrafts.values)
              _statPlayerCard(draft, winnerTeamId),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Statistik game sudah lengkap',
                style: TextStyle(fontSize: 12),
              ),
              subtitle: Text(
                'Pemenang: ${winnerTeamId == null ? 'belum ditentukan' : 'sudah ditentukan'}',
                style: TextStyle(color: _muted, fontSize: 10),
              ),
              value: _statsComplete,
              onChanged: winnerTeamId == null
                  ? null
                  : (value) => setState(() => _statsComplete = value),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _savingStats
                    ? null
                    : () => _saveGameStats(game, winnerTeamId),
                icon: _savingStats
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _savingStats ? 'Menyimpan...' : 'Simpan statistik game',
                ),
                style: FilledButton.styleFrom(backgroundColor: _purple),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statPlayerCard(_FantasyStatDraft draft, String? winnerTeamId) {
    final canBeMvp = draft.played && draft.player.teamId == winnerTeamId;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: draft.played,
            title: Text(
              draft.player.nickname,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              '${_roleLabel(draft.player.role)} • ${draft.player.teamName}',
              style: TextStyle(color: _muted, fontSize: 10),
            ),
            onChanged: (value) => setState(() {
              draft.played = value ?? false;
              if (!draft.played) draft.isMvp = false;
            }),
          ),
          Row(
            children: [
              _statField('Kills', draft.kills, draft.played),
              const SizedBox(width: 8),
              _statField('Deaths', draft.deaths, draft.played),
              const SizedBox(width: 8),
              _statField('Assists', draft.assists, draft.played),
            ],
          ),
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: draft.isMvp,
            title: const Text('MVP game', style: TextStyle(fontSize: 11)),
            onChanged: canBeMvp || draft.isMvp
                ? (value) => setState(() {
                    if (value == true) {
                      for (final item in _statDrafts.values) {
                        item.isMvp = false;
                      }
                    }
                    draft.isMvp = value ?? false;
                  })
                : null,
          ),
        ],
      ),
    );
  }

  Widget _statField(
    String label,
    TextEditingController controller,
    bool enabled,
  ) {
    return Expanded(
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Future<void> _saveGameStats(
    AdminFantasyGameData game,
    String? winnerTeamId,
  ) async {
    final stats = <Map<String, dynamic>>[];
    for (final draft in _statDrafts.values) {
      final kills = int.tryParse(draft.kills.text.trim()) ?? -1;
      final deaths = int.tryParse(draft.deaths.text.trim()) ?? -1;
      final assists = int.tryParse(draft.assists.text.trim()) ?? -1;
      if ([kills, deaths, assists].any((value) => value < 0)) {
        _showMessage(
          'Kills, deaths, dan assists harus berupa bilangan bulat non-negatif.',
        );
        return;
      }
      if (draft.isMvp &&
          (!draft.played || draft.player.teamId != winnerTeamId)) {
        _showMessage('MVP harus bermain dan berasal dari tim pemenang.');
        return;
      }
      stats.add({
        'playerId': draft.player.playerId,
        'kills': draft.played ? kills : 0,
        'deaths': draft.played ? deaths : 0,
        'assists': draft.played ? assists : 0,
        'played': draft.played,
        'isMvp': draft.isMvp,
      });
    }

    setState(() => _savingStats = true);
    try {
      await _repository.saveGameStats(
        gameId: game.id,
        stats: stats,
        complete: _statsComplete,
      );
      if (!mounted) return;
      _showMessage('Statistik per-game berhasil disimpan.');
      _selectGame(game.id);
      ref.invalidate(adminMatchesProvider);
    } catch (error) {
      _showMessage('Gagal menyimpan statistik: $error');
    } finally {
      if (mounted) setState(() => _savingStats = false);
    }
  }

  void _selectMatch(AdminMatchModel match) {
    final gameId = match.games.firstOrNull?.id;
    setState(() {
      _selectedMatchId = match.id;
      _selectedGameId = gameId;
      if (gameId == null) {
        _gameFuture = null;
      } else {
        _loadGame(gameId);
      }
    });
  }

  void _selectGame(String gameId) {
    setState(() {
      _selectedGameId = gameId;
      _loadGame(gameId);
    });
  }

  void _loadGame(String gameId) {
    _disposeStatDrafts();
    _statDraftGameId = null;
    _gameFuture = _repository.getGameStats(gameId).then((game) {
      if (mounted && _selectedGameId == gameId) {
        _statDraftGameId = gameId;
        _statsComplete = game.statsComplete;
        for (final player in game.players) {
          _statDrafts[player.playerId] = _FantasyStatDraft(player);
        }
      }
      return game;
    });
  }

  void _disposePriceControllers() {
    for (final controller in _priceControllers.values) {
      controller.dispose();
    }
    _priceControllers.clear();
  }

  void _disposeStatDrafts() {
    for (final draft in _statDrafts.values) {
      draft.dispose();
    }
    _statDrafts.clear();
  }

  Widget _error(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: _muted),
      ),
    ),
  );

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

String _roleLabel(String role) {
  switch (role) {
    case 'EXP_LANER':
      return 'EXP';
    case 'JUNGLER':
      return 'Jungler';
    case 'MID_LANER':
      return 'Mid';
    case 'GOLD_LANER':
      return 'Gold';
    case 'ROAMER':
      return 'Roamer';
    default:
      return 'Flex';
  }
}
