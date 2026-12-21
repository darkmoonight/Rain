import 'package:rain/core/utils/debug_log.dart';

/// Runs async work over a list with a bounded concurrency limit.
class ParallelRunner {
  const ParallelRunner._();

  /// Runs [run] on each item with at most [concurrency] in-flight calls, returning bool results.
  static Future<List<bool>> mapLimited<T>({
    required List<T> items,
    required Future<bool> Function(T item) run,
    int concurrency = 3,
  }) async {
    if (items.isEmpty) return const [];

    final results = List<bool>.filled(items.length, true);
    for (var start = 0; start < items.length; start += concurrency) {
      final end = start + concurrency > items.length
          ? items.length
          : start + concurrency;
      final batch = items.sublist(start, end);
      final batchResults = await Future.wait(
        batch.map(
          (item) => run(item).catchError((Object error, StackTrace stackTrace) {
            debugLogError('ParallelRunner', error, stackTrace);
            return false;
          }),
        ),
      );
      for (var i = 0; i < batchResults.length; i++) {
        results[start + i] = batchResults[i];
      }
    }
    return results;
  }
}
