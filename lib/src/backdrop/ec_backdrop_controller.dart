// ec_backdrop_controller.dart

import 'package:ec_sim_dart/ec_sim_dart.dart';

/// Playback state reported by an [EcBackdropController].
enum EcBackdropStatus {
  /// Stopped and hidden (unmounted `<canvas>` layer) with no active animation
  /// loop, reset to frame 0 once any fade-out completes.
  stopped,

  /// Actively animating (when rate parameters such as `speed` are non-zero).
  running,

  /// Paused and frozen at the current frame with no active animation loop.
  paused,
}

/// Callback invoked when [EcBackdropController.status] changes.
typedef EcBackdropStatusListener = void Function(EcBackdropStatus status);

/// Callback invoked on playback commands (for example [EcBackdropController.restart]).
typedef EcBackdropCommandListener = void Function();

EcSimMotionStatus _toMotionStatus(EcBackdropStatus status) => switch (status) {
  EcBackdropStatus.stopped => EcSimMotionStatus.stopped,
  EcBackdropStatus.running => EcSimMotionStatus.running,
  EcBackdropStatus.paused => EcSimMotionStatus.paused,
};

EcBackdropStatus _fromMotionStatus(EcSimMotionStatus status) =>
    switch (status) {
      EcSimMotionStatus.stopped => EcBackdropStatus.stopped,
      EcSimMotionStatus.running => EcBackdropStatus.running,
      EcSimMotionStatus.paused => EcBackdropStatus.paused,
    };

/// Imperative playback controller for [EcAnimatedBackdrop] components.
///
/// Wraps [EcSimMotionState] from `ec_sim_dart` so playback semantics match
/// `ec_backdrop_flutter` across Flutter and Jaspr.
///
/// Dispose the controller inside your `State.dispose()` when you are done with
/// it.
class EcBackdropController {
  /// Creates a controller starting in [initialStatus] (defaults to
  /// [EcBackdropStatus.stopped] until attached to an auto-starting backdrop).
  EcBackdropController({EcBackdropStatus? initialStatus})
    : _state = EcSimMotionState(
        initialStatus: initialStatus == null
            ? null
            : _toMotionStatus(initialStatus),
      ) {
    _state.addStatusListener(_handleStatusChange);
    _state.addCommandListener(_handleCommand);
  }

  final EcSimMotionState _state;
  final List<EcBackdropStatusListener> _statusListeners = [];
  final List<EcBackdropCommandListener> _commandListeners = [];
  bool _disposed = false;

  /// Current playback status.
  EcBackdropStatus get status => _fromMotionStatus(_state.status);

  /// Whether playback is currently active.
  bool get isRunning => _state.isRunning;

  /// Whether playback is currently paused.
  bool get isPaused => _state.isPaused;

  /// Whether playback is currently stopped and hidden.
  bool get isStopped => _state.isStopped;

  /// Monotonically increasing counter bumped whenever a reset is requested.
  int get resetRevision => _state.resetRevision;

  /// Whether this controller has already been disposed.
  bool get isDisposed => _disposed;

  /// Whether an explicit initial status or command has been issued.
  bool get hasExplicitStatus => _state.hasExplicitStatus;

  /// Applies an initial default status only if none has been explicitly set.
  ///
  /// Used internally by animated backdrops when [EcAnimatedBackdrop.autoStart]
  /// is evaluated on mount.
  void resolveInitialStatus({required bool autoStart}) {
    if (_disposed) return;
    _state.applyInitialAutoStart(autoStart);
  }

  /// Starts or resumes playback.
  void start() {
    if (_disposed) return;
    _state.start();
  }

  /// Pauses playback at the current frame.
  void pause() {
    if (_disposed) return;
    _state.pause();
  }

  /// Stops playback, fades out, unmounts the `<canvas>`, and resets to frame 0.
  void stop() {
    if (_disposed) return;
    _state.stop();
  }

  /// Resets the simulation to frame 0 and starts playing.
  void restart() {
    if (_disposed) return;
    _state.restart();
  }

  /// Toggles between [EcBackdropStatus.running] and [EcBackdropStatus.paused]
  /// (starting if [EcBackdropStatus.stopped]).
  void toggle() {
    if (_disposed) return;
    _state.toggle();
  }

  /// Registers a listener notified whenever [status] changes.
  void addStatusListener(EcBackdropStatusListener listener) {
    if (_disposed) return;
    _statusListeners.add(listener);
  }

  /// Removes a previously registered status listener.
  void removeStatusListener(EcBackdropStatusListener listener) {
    _statusListeners.remove(listener);
  }

  /// Registers a listener notified on imperative commands such as [restart].
  void addCommandListener(EcBackdropCommandListener listener) {
    if (_disposed) return;
    _commandListeners.add(listener);
  }

  /// Removes a previously registered command listener.
  void removeCommandListener(EcBackdropCommandListener listener) {
    _commandListeners.remove(listener);
  }

  /// Releases all listeners and internal resources.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _state.removeStatusListener(_handleStatusChange);
    _state.removeCommandListener(_handleCommand);
    _state.dispose();
    _statusListeners.clear();
    _commandListeners.clear();
  }

  void _handleStatusChange(EcSimMotionStatus next) {
    final mapped = _fromMotionStatus(next);
    final snapshot = List<EcBackdropStatusListener>.of(_statusListeners);
    for (final listener in snapshot) {
      listener(mapped);
    }
  }

  void _handleCommand() {
    final snapshot = List<EcBackdropCommandListener>.of(_commandListeners);
    for (final listener in snapshot) {
      listener();
    }
  }
}
