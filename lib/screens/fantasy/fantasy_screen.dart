import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../features/players/presentation/widgets/player_jersey_avatar.dart';
import 'fantasy_models.dart';
import 'fantasy_provider.dart';

const _laneRoles = <String, String>{
  'EXP_LANER': 'EXP',
  'JUNGLER': 'Jungler',
  'MID_LANER': 'Mid',
  'GOLD_LANER': 'Gold',
  'ROAMER': 'Roamer',
};

const _chipLabels = <String, String>{
  'WILDCARD': 'Wildcard',
  'TRIPLE_CAPTAIN': 'Triple Captain',
  'BENCH_BOOST': 'Bench Boost',
};

class FantasyScreen extends ConsumerStatefulWidget {
  const FantasyScreen({super.key});

  @override
  ConsumerState<FantasyScreen> createState() => _FantasyScreenState();
}

class _FantasyScreenState extends ConsumerState<FantasyScreen> {
  String? _seasonId;
  int? _week;
  String? _draftKey;
  final Map<String, String?> _starters = {
    for (final role in _laneRoles.keys) role: null,
  };
  final List<String?> _bench = [null, null];
  String? _captainId;
  String? _viceCaptainId;
  String? _chip;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final seasons = ref.watch(fantasySeasonsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fantasy League',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppConstants.fantasyLeaguesRoute),
            icon: const Icon(Icons.groups_outlined),
            tooltip: 'Liga Fantasy',
          ),
          IconButton(
            onPressed: () => ref.invalidate(fantasySeasonsProvider),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: seasons.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _errorState(error),
        data: (items) {
          if (items.isEmpty) {
            return _messageState(
              icon: Icons.sports_esports_outlined,
              title: 'Fantasy belum tersedia',
              message:
                  'Belum ada season MPL dengan jadwal week yang terdaftar.',
            );
          }

          final seasonId = items.any((season) => season.id == _seasonId)
              ? _seasonId!
              : items.first.id;
          final query = (seasonId: seasonId, week: _week);
          final dataAsync = ref.watch(fantasySeasonDataProvider(query));

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                child: DropdownButtonFormField<String>(
                  key: ValueKey('fantasy-season-$seasonId'),
                  initialValue: seasonId,
                  decoration: const InputDecoration(
                    labelText: 'Season',
                    prefixIcon: Icon(Icons.emoji_events_outlined),
                  ),
                  items: items
                      .map(
                        (season) => DropdownMenuItem(
                          value: season.id,
                          child: Text('${season.name} • ${season.year}'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _seasonId = value;
                      _week = null;
                      _draftKey = null;
                    });
                  },
                ),
              ),
              Expanded(
                child: dataAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => _errorState(error),
                  data: (data) => _buildSeason(data, query),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSeason(
    FantasySeasonData data,
    ({String seasonId, int? week}) query,
  ) {
    final key = '${query.seasonId}:${query.week ?? 'auto'}';
    if (_draftKey != key) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadDraft(key, data);
      });
      return const Center(child: CircularProgressIndicator());
    }

    final playerById = {for (final player in data.players) player.id: player};
    final selected = _selectedIds;
    final selectedPlayers = selected
        .map((id) => playerById[id])
        .whereType<FantasyPlayer>()
        .toList();
    final usedBudget = data.isLocked && data.squad != null
        ? data.squad!.players.fold<double>(
            0,
            (total, pick) => total + pick.price,
          )
        : selectedPlayers.fold<double>(
            0,
            (total, player) => total + (player.price ?? 0),
          );
    final canEdit = !data.isLocked;
    final captainChoices = _starters.values
        .whereType<String>()
        .map((id) => playerById[id])
        .whereType<FantasyPlayer>()
        .toList();

    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .refresh(fantasySeasonDataProvider(query).future)
            .then<void>((_) {});
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          _heroCard(data),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('fantasy-week-${data.week}'),
                  initialValue: data.week,
                  decoration: const InputDecoration(
                    labelText: 'Fantasy week',
                    prefixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                  items: data.weeks
                      .map(
                        (week) => DropdownMenuItem(
                          value: week.week,
                          child: Text('Week ${week.week}'),
                        ),
                      )
                      .toList(),
                  onChanged: canEdit
                      ? (value) {
                          if (value == null) return;
                          setState(() {
                            _week = value;
                            _draftKey = null;
                          });
                        }
                      : (value) {
                          if (value == null) return;
                          setState(() {
                            _week = value;
                            _draftKey = null;
                          });
                        },
                ),
              ),
              const SizedBox(width: 10),
              _deadlineBadge(data),
            ],
          ),
          const SizedBox(height: 16),
          _budgetCard(data, selectedPlayers, usedBudget),
          const SizedBox(height: 18),
          _sectionTitle('Starting 5'),
          const SizedBox(height: 10),
          ..._laneRoles.entries.map(
            (entry) => _slotCard(
              context: context,
              data: data,
              playerById: playerById,
              slot: entry.key,
              title: entry.value,
              playerId: _starters[entry.key],
              canEdit: canEdit,
            ),
          ),
          const SizedBox(height: 8),
          _sectionTitle('Substitutes'),
          const SizedBox(height: 10),
          for (var index = 0; index < _bench.length; index++)
            _slotCard(
              context: context,
              data: data,
              playerById: playerById,
              slot: 'BENCH_$index',
              title: 'Reserve ${index + 1} • any lane',
              playerId: _bench[index],
              canEdit: canEdit,
            ),
          const SizedBox(height: 14),
          _captainSelector(
            choices: captainChoices,
            playerById: playerById,
            canEdit: canEdit,
          ),
          const SizedBox(height: 14),
          _chipSelector(data, canEdit),
          if (data.squad != null) ...[
            const SizedBox(height: 18),
            _pointsCard(data.squad!, playerById),
          ],
          if (data.isLocked) ...[
            const SizedBox(height: 16),
            _notice(
              data.lockReason ??
                  'Week ini sudah dikunci; skuad hanya dapat dilihat.',
            ),
          ] else if (selectedPlayers.any((player) => player.price == null)) ...[
            const SizedBox(height: 16),
            _notice(
              'Pemain tanpa harga masih dapat dipilih sebagai draft. Admin harus mengatur harga pemain terpilih sebelum skuad dapat disimpan.',
            ),
          ],
          if (canEdit) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed:
                  _saving ||
                      selected.length != 7 ||
                      selectedPlayers.length != 7 ||
                      selectedPlayers.any((player) => player.price == null) ||
                      usedBudget > data.budget
                  ? null
                  : () => _saveSquad(data, selected),
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Menyimpan...' : 'Simpan skuad'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Set<String> get _selectedIds => {
    ..._starters.values.whereType<String>(),
    ..._bench.whereType<String>(),
  };

  void _loadDraft(String key, FantasySeasonData data) {
    if (!mounted || _draftKey == key) return;
    setState(() {
      _draftKey = key;
      for (final role in _laneRoles.keys) {
        _starters[role] = null;
      }
      _bench[0] = null;
      _bench[1] = null;
      _captainId = data.squad?.captainPlayerId;
      _viceCaptainId = data.squad?.viceCaptainPlayerId;
      _chip = data.squad?.chip;

      var benchIndex = 0;
      for (final pick in data.squad?.players ?? const <FantasySavedPick>[]) {
        if (pick.isStarter && pick.slot != null) {
          _starters[pick.slot!] = pick.playerId;
        } else if (benchIndex < _bench.length) {
          _bench[benchIndex++] = pick.playerId;
        }
      }
    });
  }

  Widget _heroCard(FantasySeasonData data) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6639C7), Color(0xFF291C57), Color(0xFF151426)],
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MPL FANTASY',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Susun skuad\nterbaikmu',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 8),
                Text(
                  '5 starter • 2 cadangan • budget 100.0 DM',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.emoji_events_rounded,
            size: 62,
            color: Color(0x55FFFFFF),
          ),
        ],
      ),
    );
  }

  Widget _deadlineBadge(FantasySeasonData data) {
    final deadline = data.deadline?.toUtc().add(const Duration(hours: 7));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: data.isLocked
            ? AppColors.warning.withValues(alpha: 0.12)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.isLocked ? 'LOCKED' : 'DEADLINE WIB',
            style: TextStyle(
              color: data.isLocked
                  ? AppColors.warning
                  : AppColors.textSecondary,
              fontSize: 8,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            deadline == null
                ? '-'
                : DateFormat('dd MMM, HH:mm').format(deadline),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _budgetCard(
    FantasySeasonData data,
    List<FantasyPlayer> players,
    double usedBudget,
  ) {
    final remaining = data.budget - usedBudget;
    final progress = (usedBudget / data.budget).clamp(0.0, 1.0).toDouble();
    final unpricedPlayers = players
        .where((player) => player.price == null)
        .length;
    final teamCounts = <String, int>{};
    for (final player in players) {
      teamCounts.update(player.teamId, (count) => count + 1, ifAbsent: () => 1);
    }
    final teamLimitReached = teamCounts.values.any(
      (count) => count > data.maximumPlayersPerTeam,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                unpricedPlayers == 0 ? 'Budget tersisa' : 'Budget sementara',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              Text(
                '${remaining.toStringAsFixed(1)} / ${data.budget.toStringAsFixed(1)} DM',
                style: TextStyle(
                  color: remaining < 0 ? AppColors.warning : AppColors.accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          if (unpricedPlayers > 0) ...[
            const SizedBox(height: 8),
            Text(
              '$unpricedPlayers pemain belum memiliki harga; sisa budget belum final.',
              style: const TextStyle(color: AppColors.warning, fontSize: 10),
            ),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceLight,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${players.length} / 7 pemain',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
              Text(
                teamLimitReached
                    ? 'Batas 2 pemain/tim terlampaui'
                    : 'Maks. 2 pemain per tim',
                style: TextStyle(
                  color: teamLimitReached
                      ? AppColors.warning
                      : AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _slotCard({
    required BuildContext context,
    required FantasySeasonData data,
    required Map<String, FantasyPlayer> playerById,
    required String slot,
    required String title,
    required String? playerId,
    required bool canEdit,
  }) {
    final player = playerId == null ? null : playerById[playerId];
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
      ),
      child: ListTile(
        onTap: canEdit
            ? () => _choosePlayer(
                context,
                data: data,
                playerById: playerById,
                slot: slot,
              )
            : null,
        leading: player == null
            ? CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.18),
                child: const Icon(Icons.add, color: AppColors.secondary),
              )
            : PlayerJerseyAvatar(
                width: 48,
                height: 48,
                photoUrl: player.photoUrl,
                teamName: player.teamName,
                teamLogoUrl: player.teamLogoUrl,
                borderRadius: BorderRadius.circular(24),
              ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.secondary,
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Text(
          player == null
              ? 'Pilih pemain'
              : '${player.nickname} • ${player.teamShortName.isEmpty ? player.teamName : player.teamShortName}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        trailing: player == null
            ? const Icon(Icons.chevron_right, color: AppColors.textSecondary)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    player.price == null
                        ? 'Harga belum ada'
                        : '${player.price!.toStringAsFixed(1)} DM',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (canEdit)
                    const Text(
                      'UBAH',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 8,
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _choosePlayer(
    BuildContext context, {
    required FantasySeasonData data,
    required Map<String, FantasyPlayer> playerById,
    required String slot,
  }) async {
    final oldId = slot.startsWith('BENCH_')
        ? _bench[int.parse(slot.substring('BENCH_'.length))]
        : _starters[slot];
    final otherIds = _selectedIds..remove(oldId);
    final currentTeamCount = <String, int>{};
    var currentBudget = 0.0;
    for (final id in otherIds) {
      final player = playerById[id];
      if (player == null) continue;
      currentBudget += player.price ?? 0;
      currentTeamCount.update(
        player.teamId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    final isBench = slot.startsWith('BENCH_');
    final eligible = data.players.where((player) {
      if (otherIds.contains(player.id)) return false;
      if (!isBench && player.role != slot) return false;
      if ((currentTeamCount[player.teamId] ?? 0) >= 2) return false;
      return player.price == null ||
          currentBudget + player.price! <= data.budget;
    }).toList();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.75,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pilih ${isBench ? 'cadangan' : _laneRoles[slot]}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: eligible.isEmpty
                    ? const Center(
                        child: Text(
                          'Tidak ada pemain yang memenuhi budget, lane, dan batas tim.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        itemCount: eligible.length,
                        itemBuilder: (context, index) {
                          final player = eligible[index];
                          return ListTile(
                            leading: PlayerJerseyAvatar(
                              width: 42,
                              height: 42,
                              photoUrl: player.photoUrl,
                              teamName: player.teamName,
                              teamLogoUrl: player.teamLogoUrl,
                              borderRadius: BorderRadius.circular(21),
                            ),
                            title: Text(player.nickname),
                            subtitle: Text(
                              '${_laneRoles[player.role] ?? player.role} • ${player.teamName}',
                            ),
                            trailing: Text(
                              player.price == null
                                  ? 'Belum ada harga'
                                  : '${player.price!.toStringAsFixed(1)} DM',
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onTap: () {
                              setState(() {
                                if (isBench) {
                                  _bench[int.parse(
                                        slot.substring('BENCH_'.length),
                                      )] =
                                      player.id;
                                } else {
                                  _starters[slot] = player.id;
                                }
                                if (_captainId == oldId) _captainId = null;
                                if (_viceCaptainId == oldId) {
                                  _viceCaptainId = null;
                                }
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
              if (oldId != null)
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (isBench) {
                        _bench[int.parse(slot.substring('BENCH_'.length))] =
                            null;
                      } else {
                        _starters[slot] = null;
                      }
                      if (_captainId == oldId) _captainId = null;
                      if (_viceCaptainId == oldId) _viceCaptainId = null;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('HAPUS PILIHAN'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _captainSelector({
    required List<FantasyPlayer> choices,
    required Map<String, FantasyPlayer> playerById,
    required bool canEdit,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CAPTAIN & VICE-CAPTAIN',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          _captainDropdown(
            title: 'Captain • x2',
            value: _captainId,
            choices: choices,
            enabled: canEdit,
            onChanged: (value) => setState(() {
              _captainId = value;
              if (_viceCaptainId == value) _viceCaptainId = null;
            }),
          ),
          const SizedBox(height: 8),
          _captainDropdown(
            title: 'Vice-captain • pengganti captain',
            value: _viceCaptainId,
            choices: choices
                .where((player) => player.id != _captainId)
                .toList(),
            enabled: canEdit,
            onChanged: (value) => setState(() => _viceCaptainId = value),
          ),
          if (_captainId != null && playerById[_captainId] == null)
            const Text(
              'Pemain captain tidak tersedia pada roster week ini.',
              style: TextStyle(color: AppColors.warning, fontSize: 10),
            ),
        ],
      ),
    );
  }

  Widget _captainDropdown({
    required String title,
    required String? value,
    required List<FantasyPlayer> choices,
    required bool enabled,
    required ValueChanged<String?> onChanged,
  }) {
    final safeValue = choices.any((player) => player.id == value)
        ? value
        : null;
    return DropdownButtonFormField<String>(
      key: ValueKey('$title-$safeValue'),
      initialValue: safeValue,
      decoration: InputDecoration(labelText: title),
      items: choices
          .map(
            (player) => DropdownMenuItem(
              value: player.id,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlayerJerseyAvatar(
                    width: 30,
                    height: 30,
                    photoUrl: player.photoUrl,
                    teamName: player.teamName,
                    teamLogoUrl: player.teamLogoUrl,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  const SizedBox(width: 8),
                  Text(player.nickname),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: enabled ? onChanged : null,
    );
  }

  Widget _chipSelector(FantasySeasonData data, bool canEdit) {
    final usedByOtherWeek = data.chipsUsed
        .where((chip) => chip != data.squad?.chip)
        .toSet();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: DropdownButtonFormField<String?>(
        key: ValueKey('fantasy-chip-${_chip ?? 'none'}'),
        initialValue: _chip,
        decoration: const InputDecoration(
          labelText: 'Chip season ini (opsional)',
          prefixIcon: Icon(Icons.bolt_outlined),
        ),
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('Tanpa chip'),
          ),
          ..._chipLabels.entries.map(
            (entry) => DropdownMenuItem<String?>(
              value: entry.key,
              enabled: !usedByOtherWeek.contains(entry.key),
              child: Text(
                usedByOtherWeek.contains(entry.key)
                    ? '${entry.value} • sudah digunakan'
                    : entry.value,
              ),
            ),
          ),
        ],
        onChanged: canEdit ? (value) => setState(() => _chip = value) : null,
      ),
    );
  }

  Widget _pointsCard(
    FantasySquad squad,
    Map<String, FantasyPlayer> playerById,
  ) {
    final pointsByPlayer = {
      for (final item in squad.playerPoints) item.playerId: item,
    };
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: AppColors.warning,
                size: 28,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Fantasy points',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                squad.totalPoints.toStringAsFixed(2),
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            squad.pointsComplete
                ? 'Statistik per-game sudah lengkap.'
                : 'Poin sementara; Admin belum menandai seluruh statistik per-game lengkap.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
          const Divider(height: 22),
          for (final player in squad.players)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${playerById[player.playerId]?.nickname ?? 'Pemain'}'
                      '${player.slot != null ? ' • ${_laneRoles[player.slot] ?? player.slot}' : ' • cadangan'}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  if (pointsByPlayer[player.playerId]?.autoSubstitute == true)
                    const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Text(
                        'AUTO SUB',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  Text(
                    (pointsByPlayer[player.playerId]?.points ?? 0)
                        .toStringAsFixed(2),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          if (squad.transferPenalty > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Penalty transfer: -${squad.transferPenalty} poin',
                style: const TextStyle(color: AppColors.warning, fontSize: 10),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Transfer: ${squad.transferCount} • free transfer dipakai: ${squad.freeTransfersUsed} • tersisa: ${squad.freeTransfersCarry}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSquad(FantasySeasonData data, Set<String> selected) async {
    if (_laneRoles.keys.any((role) => _starters[role] == null) ||
        _bench.any((id) => id == null) ||
        selected.length != 7 ||
        _captainId == null ||
        _viceCaptainId == null) {
      _showMessage(
        'Lengkapi 5 starter, 2 cadangan, captain, dan vice-captain.',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final players = <Map<String, dynamic>>[
        for (final entry in _starters.entries)
          {'playerId': entry.value, 'isStarter': true, 'slot': entry.key},
        for (final id in _bench)
          {'playerId': id, 'isStarter': false, 'slot': null},
      ];
      await ref
          .read(fantasyRepositoryProvider)
          .saveSquad(
            seasonId: data.season.id,
            week: data.week,
            players: players,
            captainPlayerId: _captainId!,
            viceCaptainPlayerId: _viceCaptainId!,
            chip: _chip,
          );
      if (!mounted) return;
      ref.invalidate(
        fantasySeasonDataProvider((seasonId: data.season.id, week: _week)),
      );
      _showMessage('Skuad berhasil disimpan.');
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
  );

  Widget _notice(String message) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.warning.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, color: AppColors.warning, size: 18),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _errorState(Object error) => _messageState(
    icon: Icons.cloud_off_outlined,
    title: 'Fantasy tidak dapat dimuat',
    message: error.toString().replaceFirst('Exception: ', ''),
    retry: () {
      ref.invalidate(fantasySeasonsProvider);
      if (_seasonId != null) {
        ref.invalidate(
          fantasySeasonDataProvider((seasonId: _seasonId!, week: _week)),
        );
      }
    },
  );

  Widget _messageState({
    required IconData icon,
    required String title,
    required String message,
    VoidCallback? retry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.secondary),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            if (retry != null)
              TextButton(onPressed: retry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
