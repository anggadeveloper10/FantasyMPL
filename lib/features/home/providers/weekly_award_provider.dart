import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/weekly_award_repository.dart';
import '../models/weekly_award_poll_model.dart';

final weeklyAwardRepositoryProvider = Provider<WeeklyAwardRepository>((ref) {
  return WeeklyAwardRepository();
});

final weeklyAwardPollProvider =
    FutureProvider.family<WeeklyAwardPollModel, String>((ref, pollId) {
      return ref.watch(weeklyAwardRepositoryProvider).getPoll(pollId);
    });
