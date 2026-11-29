import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/admin_repository.dart';
import '../models/admin_dashboard_model.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

final adminDashboardProvider = FutureProvider<AdminDashboardModel>((ref) async {
  ref.watch(mplDataRefreshProvider);
  return ref.read(adminRepositoryProvider).getDashboard();
});
