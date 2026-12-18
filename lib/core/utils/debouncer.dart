import 'dart:async';
import 'dart:ui';

/// Delays execution of an action until [duration] elapses without new calls.
class Debouncer {
  /// Creates a [Debouncer] with the given [duration] (defaults to 300 ms).
  Debouncer({this.duration = const Duration(milliseconds: 300)});

  /// Delay applied before invoking the scheduled callback.
  final Duration duration;

  Timer? _timer;

  /// Whether a callback is currently scheduled and pending execution.
  bool get isActive => _timer?.isActive ?? false;

  /// Cancels any pending callback and schedules [action] after [duration].
  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  /// Shorthand allowing the debouncer instance to be invoked like a function.
  void call(VoidCallback action) => run(action);

  /// Cancels any pending scheduled callback.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Releases timer resources; call from `State.dispose`.
  void dispose() => cancel();
}
