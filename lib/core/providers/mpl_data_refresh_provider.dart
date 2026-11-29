import 'package:flutter_riverpod/flutter_riverpod.dart';

final mplDataRefreshProvider = StreamProvider<int>((ref) {
  return Stream<int>.periodic(const Duration(minutes: 5), (tick) => tick);
});
