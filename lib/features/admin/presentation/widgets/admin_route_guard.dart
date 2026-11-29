import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/features/auth/providers/auth_provider.dart';

class AdminRouteGuard extends ConsumerWidget {
  const AdminRouteGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return auth.when(
      data: (state) => state.isAdmin
          ? child
          : Scaffold(
              appBar: AppBar(title: const Text('Akses admin')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 44,
                        color: Color(0xFF9B83FF),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        state.isAuthenticated
                            ? 'Halaman ini hanya dapat diakses oleh admin.'
                            : 'Silakan masuk dengan akun admin untuk melanjutkan.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.go(
                          state.isAuthenticated
                              ? AppConstants.homeRoute
                              : AppConstants.loginRoute,
                        ),
                        child: Text(
                          state.isAuthenticated ? 'Kembali ke Home' : 'Masuk',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Akses admin')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Status akun tidak dapat diverifikasi.'),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(authProvider),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
