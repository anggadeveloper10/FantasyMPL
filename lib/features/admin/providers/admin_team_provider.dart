import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/mpl_data_refresh_provider.dart';
import '../data/admin_team_repository.dart';
import '../models/admin_team_model.dart';

final adminTeamRepositoryProvider = Provider<AdminTeamRepository>((ref) {
  return AdminTeamRepository();
});

final adminTeamsProvider = FutureProvider<List<AdminTeamModel>>((ref) {
  ref.watch(mplDataRefreshProvider);
  return ref.read(adminTeamRepositoryProvider).getTeams();
});
