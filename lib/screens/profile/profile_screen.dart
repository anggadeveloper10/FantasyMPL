import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/features/auth/providers/auth_provider.dart';
import '../../core/features/auth/models/user_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.value?.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppConstants.profileSettingsRoute),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _profileCard(context, user),
          const SizedBox(height: 26),
          if (user?.isAdmin == true) ...[
            const Text('ADMINISTRATION', style: _sectionStyle),
            const SizedBox(height: 12),
            _adminDashboardItem(context),
            const SizedBox(height: 24),
          ],
          const Text('ACCOUNT', style: _sectionStyle),
          const SizedBox(height: 12),
          _menuItem(
            Icons.person_outline,
            'Personal Information',
            'Manage your account',
            onTap: () => context.push(user == null
                ? AppConstants.loginRoute
                : AppConstants.personalInformationRoute),
          ),
          _menuItem(
            Icons.notifications_none,
            'Notifications',
            'Manage notification preferences',
            onTap: () => context.push(AppConstants.profileSettingsRoute),
          ),
          _menuItem(
            Icons.favorite_border,
            'Favorite Teams',
            'Your favorite MPL teams',
            onTap: () => context.push(AppConstants.favoriteTeamsRoute),
          ),
          const SizedBox(height: 24),
          const Text('GENERAL', style: _sectionStyle),
          const SizedBox(height: 12),
          _menuItem(
            Icons.help_outline,
            'Help & Support',
            'Get assistance',
            onTap: () => context.push(AppConstants.helpSupportRoute),
          ),
          _menuItem(
            Icons.info_outline,
            'About MPL Indonesia',
            'App information',
            onTap: () => context.push(AppConstants.aboutRoute),
          ),
          if (user != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    context.go(AppConstants.loginRoute);
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
              ),
            ),
          ],
          const SizedBox(height: 28),
          const Center(
            child: Text(
              'MPL INDONESIA • VERSION ${AppConstants.appVersion}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 9,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileCard(BuildContext context, UserModel? user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF39206F), Color(0xFF19152F)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user == null ? 'Welcome, Guest!' : 'Welcome, ${user.name}! ',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 5),
                Text(
                  user == null
                      ? 'Sign in to personalize your experience.'
                      : user.email,
                  style: TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
          ),
          if (user == null)
            IconButton(
              onPressed: () => context.push(AppConstants.loginRoute),
              icon: const Icon(Icons.login, color: Colors.white),
              tooltip: 'Sign In',
            ),
        ],
      ),
    );
  }

  Widget _menuItem(
    IconData icon,
    String title,
    String subtitle, {
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(icon, color: AppColors.secondary),
        title: Text(
          title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textSecondary,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _adminDashboardItem(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: const Icon(
          Icons.admin_panel_settings_outlined,
          color: AppColors.secondary,
        ),
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        subtitle: const Text(
          'Kelola data MPL Indonesia',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textSecondary,
        ),
        onTap: () => context.push(AppConstants.adminDashboardRoute),
      ),
    );
  }

  static const TextStyle _sectionStyle = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.2,
  );
}
