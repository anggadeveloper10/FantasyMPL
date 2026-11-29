import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/features/auth/providers/auth_provider.dart';
import '../../features/home/models/team_summary_model.dart';
import '../../features/home/providers/home_provider.dart' as home;
import 'profile_preferences.dart';

class PersonalInformationScreen extends ConsumerStatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  ConsumerState<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends ConsumerState<PersonalInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).value?.user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value?.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Personal Information')),
      body: user == null
          ? Center(
              child: FilledButton(
                onPressed: () => context.push(AppConstants.loginRoute),
                child: const Text('Sign in to manage your account'),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      final name = value?.trim() ?? '';
                      if (name.length < 2 || name.length > 100) {
                        return 'Name must be between 2 and 100 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch(email)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save changes'),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authProvider.notifier)
          .updateProfile(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() =>
      _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  final Map<String, bool> _values = {
    ProfilePreferences.newsNotificationsKey: true,
    ProfilePreferences.matchNotificationsKey: true,
    ProfilePreferences.fantasyNotificationsKey: true,
  };
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        for (final key in _values.keys.toList()) {
          _values[key] = preferences.getBool(key) ?? true;
        }
        _loading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error.toString();
      });
    }
  }

  Future<void> _updatePreference(String key, bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(key, value);
      if (mounted) setState(() => _values[key] = value);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save setting: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Could not load settings: $_loadError'),
                  TextButton(
                    onPressed: () {
                      setState(() => _loading = true);
                      _loadPreferences();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'NOTIFICATION PREFERENCES',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                _notificationSwitch(
                  icon: Icons.article_outlined,
                  title: 'News and announcements',
                  subtitle: 'Updates about MPL Indonesia',
                  keyName: ProfilePreferences.newsNotificationsKey,
                ),
                _notificationSwitch(
                  icon: Icons.sports_esports_outlined,
                  title: 'Match reminders',
                  subtitle: 'Upcoming matches and results',
                  keyName: ProfilePreferences.matchNotificationsKey,
                ),
                _notificationSwitch(
                  icon: Icons.emoji_events_outlined,
                  title: 'Fantasy updates',
                  subtitle: 'Fantasy rounds and league activity',
                  keyName: ProfilePreferences.fantasyNotificationsKey,
                ),
                const SizedBox(height: 12),
                const Text(
                  'These preferences are saved on this device. Push notifications '
                  'will require notification delivery to be configured.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 28),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.favorite_outline),
                  title: const Text('Favorite teams'),
                  subtitle: const Text('Choose teams to follow'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppConstants.favoriteTeamsRoute),
                ),
              ],
            ),
    );
  }

  Widget _notificationSwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required String keyName,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: AppColors.secondary),
      title: Text(title),
      subtitle: Text(subtitle),
      value: _values[keyName] ?? true,
      onChanged: (value) => _updatePreference(keyName, value),
    );
  }
}

class FavoriteTeamsScreen extends ConsumerStatefulWidget {
  const FavoriteTeamsScreen({super.key});

  @override
  ConsumerState<FavoriteTeamsScreen> createState() => _FavoriteTeamsScreenState();
}

class _FavoriteTeamsScreenState extends ConsumerState<FavoriteTeamsScreen> {
  final Set<String> _favoriteIds = {};
  bool _loadingFavorites = true;
  String? _favoriteError;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final ids = await ProfilePreferences.getFavoriteTeamIds();
      if (!mounted) return;
      setState(() {
        _favoriteIds
          ..clear()
          ..addAll(ids);
        _loadingFavorites = false;
        _favoriteError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingFavorites = false;
        _favoriteError = error.toString();
      });
    }
  }

  Future<void> _toggleFavorite(TeamSummaryModel team) async {
    final next = Set<String>.from(_favoriteIds);
    if (!next.add(team.id)) next.remove(team.id);
    try {
      await ProfilePreferences.setFavoriteTeamIds(next);
      if (mounted) {
        setState(() {
          _favoriteIds
            ..clear()
            ..addAll(next);
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save favorite team: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(home.teamsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Teams')),
      body: _loadingFavorites
          ? const Center(child: CircularProgressIndicator())
          : _favoriteError != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Could not load favorite teams: $_favoriteError'),
                  TextButton(
                    onPressed: () {
                      setState(() => _loadingFavorites = true);
                      _loadFavorites();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : teams.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load teams: $error'),
                ),
              ),
              data: (items) => items.isEmpty
                  ? const Center(child: Text('No teams are available yet.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final team = items[index];
                        final selected = _favoriteIds.contains(team.id);
                        return Card(
                          child: ListTile(
                            leading: _teamLogo(team),
                            title: Text(team.name),
                            subtitle: Text(team.shortName),
                            trailing: Icon(
                              selected
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: selected
                                  ? Colors.redAccent
                                  : AppColors.textSecondary,
                            ),
                            onTap: () => _toggleFavorite(team),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _teamLogo(TeamSummaryModel team) {
    final logoUrl = team.logoUrl;
    if (logoUrl == null || logoUrl.isEmpty) {
      return const CircleAvatar(child: Icon(Icons.shield_outlined));
    }
    return CircleAvatar(
      backgroundColor: AppColors.surface,
      child: ClipOval(
        child: Image.network(
          logoUrl,
          width: 42,
          height: 42,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) =>
              const Icon(Icons.shield_outlined),
        ),
      ),
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _questions = <(String, String)>[
    (
      'How do I create an account?',
      'Open Profile, choose Sign In, then use the registration link on the sign-in page.',
    ),
    (
      'How do I update my profile?',
      'Open Profile and select Personal Information. Your changes are saved to your account.',
    ),
    (
      'How do Fantasy points work?',
      'Fantasy points are calculated from recorded match-game statistics. Scores appear after the statistics are completed.',
    ),
    (
      'Why can’t I vote in an award poll?',
      'Voting requires a signed-in account and is available only while the poll is open.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently asked questions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final question in _questions)
            Card(
              child: ExpansionTile(
                title: Text(question.$1),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      question.$2,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class AboutMplScreen extends StatelessWidget {
  const AboutMplScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About MPL Indonesia')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.sports_esports_rounded,
                size: 64,
                color: AppColors.secondary,
              ),
              const SizedBox(height: 16),
              const Text(
                AppConstants.appName,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                'Version ${AppConstants.appVersion}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              const Text(
                'Follow MPL Indonesia matches, teams, players, news, and Fantasy.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
