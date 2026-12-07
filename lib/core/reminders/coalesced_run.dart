/// Runs [task] one at a time. A request that arrives while it is running makes
/// it run once more afterwards, because the running pass may already have read
/// the data that has just changed.
class CoalescedRun {
  CoalescedRun(this.task);

  final Future<void> Function() task;

  Future<void>? _running;
  bool _again = false;

  /// Completes when a pass that started after this call has finished.
  Future<void> call() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _loop();
  }

  Future<void> _loop() async {
    try {
      do {
        _again = false;
        await Future<void>.sync(task).catchError((Object _) {});
      } while (_again);
    } finally {
      _running = null;
    }
  }
}
