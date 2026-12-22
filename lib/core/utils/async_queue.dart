class AsyncQueueCancelled implements Exception {
  const AsyncQueueCancelled();

  @override
  String toString() => 'AsyncQueueCancelled';
}

/// [cancel] skips later [enqueue] work; in-flight actions should still check [isCancelled] after awaits.
class AsyncQueue {
  Future<void> _tail = Future<void>.value();
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
  }

  /// Completes with [AsyncQueueCancelled] when the queue was cancelled.
  Future<T> enqueue<T>(Future<T> Function() action) {
    if (_cancelled) {
      return Future<T>.error(const AsyncQueueCancelled(), StackTrace.current);
    }
    final run = _tail.then((_) {
      if (_cancelled) {
        return Future<T>.error(const AsyncQueueCancelled(), StackTrace.current);
      }
      return action();
    });
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }
}
