import 'dart:async';

import 'package:rain/core/utils/debug_log.dart';

void fireAndForget(Future<void> future, String tag) {
  unawaited(
    future.catchError((Object error, StackTrace stackTrace) {
      debugLogError(tag, error, stackTrace);
    }),
  );
}
