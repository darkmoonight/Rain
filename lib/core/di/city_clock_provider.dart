import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';

/// Shared 30-second tick that avoids per-card 1 Hz streams.
final cityWallClockTickProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    AppConstants.clockTickInterval,
    (_) => DateTime.now(),
  );
});
