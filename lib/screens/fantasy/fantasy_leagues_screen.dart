import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import 'fantasy_models.dart';
import 'fantasy_provider.dart';
import 'fantasy_repository.dart';

class FantasyLeaguesScreen extends ConsumerStatefulWidget {
  const FantasyLeaguesScreen({super.key});

  @override
  ConsumerState<FantasyLeaguesScreen> createState() =>
      _FantasyLeaguesScreenState();
}

class _FantasyLeaguesScreenState extends ConsumerState<FantasyLeaguesScreen> {
  String? _seasonId;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final seasons = ref.watch(fantasySeasonsProvider);
    return seasons.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Liga Fantasy')),
        body: _message('Season Fantasy gagal dimuat.\n$error'),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Liga Fantasy')),
            body: _message('Belum ada season MPL dengan jadwal Fantasy.'),
          );
        }

        final seasonId = items.any((season) => season.id == _seasonId)
            ? _seasonId!
            : items.first.id;
        final leagues = ref.watch(fantasyLeaguesProvider(seasonId));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Liga Fantasy'),
            actions: [
              IconButton(
                tooltip: 'Gabung dengan undangan',
                onPressed: _busy ? null : _joinByInvite,
                icon: const Icon(Icons.group_add_outlined),
              ),
              IconButton(
                tooltip: 'Buat liga teman',
                onPressed: _busy ? null : _createLeague,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: DropdownButtonFormField<String>(
                  key: ValueKey('fantasy-leagues-season-$seasonId'),
                  initialValue: seasonId,
                  decoration: const InputDecoration(
                    labelText: 'Season MPL',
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
                  onChanged: (value) => setState(() => _seasonId = value),
                ),
              ),
              Expanded(
                child: leagues.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) =>
                      _message('Daftar liga gagal dimuat.\n$error'),
                  data: (leagueItems) => RefreshIndicator(
                    onRefresh: () async {
                      await ref
                          .refresh(fantasyLeaguesProvider(seasonId).future)
                          .then<void>((_) {});
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      children: [
                        _introCard(),
                        const SizedBox(height: 14),
                        if (leagueItems.isEmpty)
                          _message('Belum ada liga untuk season ini.'),
                        ...leagueItems.map(
                          (league) => _LeagueCard(
                            league: league,
                            onJoin: _busy ? null : () => _joinPublic(league),
                            onOpen: () =>
                                context.push('/fantasy/leagues/${league.id}'),
                            onCopyInvite: league.inviteCode == null
                                ? null
                                : () => _copyInvite(league.inviteCode!),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _introCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        colors: [Color(0xFF3B246E), Color(0xFF19152F)],
      ),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MAIN BARENG KOMUNITAS',
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Pilih liga umum atau tantang temanmu.',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        SizedBox(height: 6),
        Text(
          'Buat liga privat, bagikan kode undangan, dan pasang logo untuk tim Fantasy-mu.',
          style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.45),
        ),
      ],
    ),
  );

  Future<void> _createLeague() async {
    final seasonId =
        _seasonId ?? ref.read(fantasySeasonsProvider).value?.firstOrNull?.id;
    if (seasonId == null) return;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat liga teman'),
        content: TextField(
          controller: controller,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nama liga',
            hintText: 'Contoh: Squad kantor',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Buat liga'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().length < 3) return;

    setState(() => _busy = true);
    try {
      final league = await ref
          .read(fantasyRepositoryProvider)
          .createFriendsLeague(seasonId: seasonId, name: name.trim());
      if (!mounted) return;
      ref.invalidate(fantasyLeaguesProvider(seasonId));
      if (league.inviteCode != null) {
        await _showInviteCode(league.name, league.inviteCode!);
      }
    } catch (error) {
      if (mounted) _showMessage('Gagal membuat liga: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinByInvite() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gabung liga teman'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Kode undangan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Gabung'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (code == null || code.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      final seasonId = await ref
          .read(fantasyRepositoryProvider)
          .joinLeague(inviteCode: code.trim());
      if (!mounted) return;
      setState(() => _seasonId = seasonId);
      ref.invalidate(fantasyLeaguesProvider(seasonId));
      _showMessage('Berhasil bergabung dengan liga.');
    } catch (error) {
      if (mounted) _showMessage('Tidak dapat bergabung: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinPublic(FantasyLeagueOption league) async {
    setState(() => _busy = true);
    try {
      final seasonId = await ref
          .read(fantasyRepositoryProvider)
          .joinLeague(leagueId: league.id);
      if (!mounted) return;
      ref.invalidate(fantasyLeaguesProvider(seasonId));
      _showMessage('Berhasil bergabung dengan Liga Umum.');
    } catch (error) {
      if (mounted) _showMessage('Tidak dapat bergabung: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyInvite(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) _showMessage('Kode undangan disalin.');
  }

  Future<void> _showInviteCode(String name, String code) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Liga berhasil dibuat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bagikan kode ini agar teman bisa bergabung ke "$name".'),
            const SizedBox(height: 16),
            SelectableText(
              code,
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Salin kode'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _message(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    ),
  );
}

class _LeagueCard extends StatelessWidget {
  const _LeagueCard({
    required this.league,
    required this.onJoin,
    required this.onOpen,
    required this.onCopyInvite,
  });

  final FantasyLeagueOption league;
  final VoidCallback? onJoin;
  final VoidCallback onOpen;
  final VoidCallback? onCopyInvite;

  @override
  Widget build(BuildContext context) {
    final isGeneral = league.type == 'GENERAL';
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.18),
                  child: Icon(
                    isGeneral ? Icons.public : Icons.groups_rounded,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        league.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${isGeneral ? 'Liga umum' : 'Liga teman'} • ${league.memberCount} peserta',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                if (league.isMember)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.accent,
                    size: 19,
                  ),
              ],
            ),
            if (league.teamName != null) ...[
              const SizedBox(height: 9),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tim kamu: ${league.teamName}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 9),
            Row(
              children: [
                if (league.isMember)
                  TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.leaderboard_outlined, size: 17),
                    label: const Text('Klasemen'),
                  )
                else
                  TextButton.icon(
                    onPressed: onJoin,
                    icon: const Icon(Icons.login_rounded, size: 17),
                    label: const Text('Gabung'),
                  ),
                const Spacer(),
                if (onCopyInvite != null)
                  IconButton(
                    tooltip: 'Salin kode undangan',
                    onPressed: onCopyInvite,
                    icon: const Icon(Icons.share_outlined, size: 19),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FantasyLeagueDetailScreen extends ConsumerWidget {
  const FantasyLeagueDetailScreen({super.key, required this.leagueId});

  final String leagueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboard = ref.watch(fantasyLeagueLeaderboardProvider(leagueId));
    final repository = ref.read(fantasyRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Klasemen Liga'),
        actions: [
          IconButton(
            tooltip: 'Atur tim dan logo',
            onPressed: () async {
              final data = await ref.read(
                fantasyLeagueLeaderboardProvider(leagueId).future,
              );
              if (!context.mounted) return;
              final member = data.members
                  .where((item) => item.isCurrentUser)
                  .firstOrNull;
              if (member == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kamu belum menjadi anggota liga ini.'),
                  ),
                );
                return;
              }
              await _editTeamProfile(context, ref, repository, member);
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () =>
                ref.invalidate(fantasyLeagueLeaderboardProvider(leagueId)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: leaderboard.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _message('Klasemen liga gagal dimuat.\n$error'),
        data: (data) => RefreshIndicator(
          onRefresh: () async {
            await ref
                .refresh(fantasyLeagueLeaderboardProvider(leagueId).future)
                .then<void>((_) {});
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _leagueHeader(context, data),
              const SizedBox(height: 12),
              Text(
                data.pointsComplete
                    ? 'Poin Fantasy sudah lengkap untuk seluruh pertandingan.'
                    : 'Poin dapat berubah sampai statistik semua pertandingan dilengkapi.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 12),
              if (data.members.isEmpty)
                _message('Belum ada peserta di liga ini.')
              else
                ...data.members.map(
                  (member) => _LeaderboardRow(
                    member: member,
                    imageUrl: member.teamLogoUrl == null
                        ? null
                        : repository.absoluteImageUrl(member.teamLogoUrl!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leagueHeader(BuildContext context, FantasyLeagueLeaderboard data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF3A236E), Color(0xFF19152F)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.type == 'GENERAL' ? 'LIGA UMUM' : 'LIGA TEMAN',
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.name,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
          if (data.inviteCode != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.key_outlined, size: 16, color: Colors.white70),
                const SizedBox(width: 6),
                Expanded(
                  child: SelectableText(
                    data.inviteCode!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Salin kode undangan',
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: data.inviteCode!),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kode undangan disalin.')),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _message(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    ),
  );

  Future<void> _editTeamProfile(
    BuildContext context,
    WidgetRef ref,
    FantasyRepository repository,
    FantasyLeagueMember member,
  ) async {
    final nameController = TextEditingController(text: member.teamName);
    var logoPath = member.teamLogoUrl;
    var uploading = false;

    final profile = await showDialog<(String, String?)>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Profil tim Fantasy'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                maxLength: 32,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama tim'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                    child: logoPath == null
                        ? const Icon(
                            Icons.shield_outlined,
                            color: AppColors.secondary,
                          )
                        : ClipOval(
                            child: Image.network(
                              repository.absoluteImageUrl(logoPath!),
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.shield_outlined,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploading
                          ? null
                          : () async {
                              final file = await FilePicker.pickFile(
                                type: FileType.image,
                              );
                              if (!context.mounted) return;
                              final path = file?.path;
                              if (path == null) return;
                              if (!RegExp(
                                r'\.(jpe?g|png)$',
                                caseSensitive: false,
                              ).hasMatch(path)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Pilih file JPG atau PNG.'),
                                  ),
                                );
                                return;
                              }
                              setDialogState(() => uploading = true);
                              try {
                                logoPath = await repository.uploadLeagueLogo(
                                  path,
                                );
                                setDialogState(() {});
                              } catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Upload logo gagal: $error',
                                      ),
                                    ),
                                  );
                                }
                              } finally {
                                if (context.mounted) {
                                  setDialogState(() => uploading = false);
                                }
                              }
                            },
                      icon: uploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_outlined),
                      label: Text(uploading ? 'Mengunggah' : 'Upload JPG/PNG'),
                    ),
                  ),
                  if (logoPath != null)
                    IconButton(
                      tooltip: 'Hapus logo',
                      onPressed: () => setDialogState(() => logoPath = null),
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: uploading
                  ? null
                  : () => Navigator.pop(dialogContext, (
                      nameController.text.trim(),
                      logoPath,
                    )),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    if (!context.mounted) return;
    if (profile == null) return;
    if (profile.$1.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tim minimal 2 karakter.')),
      );
      return;
    }

    try {
      await repository.updateLeagueTeam(
        leagueId: leagueId,
        teamName: profile.$1,
        teamLogoUrl: profile.$2,
      );
      ref.invalidate(fantasyLeagueLeaderboardProvider(leagueId));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan profil tim: $error')),
        );
      }
    }
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.member, required this.imageUrl});

  final FantasyLeagueMember member;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(15),
      border: member.isCurrentUser
          ? Border.all(color: AppColors.secondary.withValues(alpha: 0.6))
          : null,
    ),
    child: Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(
            '#${member.position}',
            style: const TextStyle(
              color: AppColors.secondary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        CircleAvatar(
          radius: 21,
          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
          child: imageUrl == null
              ? const Icon(Icons.shield_outlined, color: AppColors.secondary)
              : ClipOval(
                  child: Image.network(
                    imageUrl!,
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.shield_outlined,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.teamName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 3),
              Text(
                member.userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              member.totalPoints.toStringAsFixed(1),
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Text(
              'POIN',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
