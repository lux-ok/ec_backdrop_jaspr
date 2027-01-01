// ec_backdrop_canvas.dart

import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'ec_backdrop_controller.dart';

/// Shared SSR-safe client runtime mixin for `<canvas>`-backed animated
/// backdrops in Jaspr.
///
/// Manages:
/// - Playback lifecycle backed by [EcBackdropController] (or an internal
///   default controller when omitted).
/// - CSS `opacity` transitions for `fadeInDuration` / `fadeOutDuration`,
///   unmounting the `<canvas>` cleanly once stopped and faded out.
/// - `kIsWeb`-guarded `GlobalNodeKey<web.HTMLCanvasElement>`,
///   `ResizeObserver` backing-buffer DPR scaling, and `requestAnimationFrame`
///   loop teardown whenever paused, stopped, at `opacity == 0.0`, or without
///   an active rate parameter.
mixin EcBackdropCanvasMixin<T extends StatefulComponent> on State<T> {
  final GlobalNodeKey<web.HTMLCanvasElement> _canvasKey = GlobalNodeKey();

  EcBackdropController? _ownedController;
  EcBackdropController? _attachedController;
  web.ResizeObserver? _resizeObserver;
  web.CanvasRenderingContext2D? _context;
  int? _rafId;
  int? _bindRetryRafId;
  double? _lastTimestampMs;
  int _lastResetRevision = 0;
  double _logicalWidth = 0.0;
  double _logicalHeight = 0.0;
  int _pixelWidth = 0;
  int _pixelHeight = 0;
  double _dpr = 1.0;
  bool _canvasMounted = false;
  double _cssOpacity = 0.0;
  Duration _activeTransition = Duration.zero;
  Timer? _fadeOutTimer;
  Timer? _fadeInTimer;

  /// Optional external controller supplied by the component.
  EcBackdropController? get backdropController;

  /// Whether playback starts automatically on mount when no explicit status
  /// exists.
  bool get backdropAutoStart;

  /// Whether at least one animation rate parameter (such as `speed`) is
  /// strictly positive.
  bool get backdropHasActiveRate;

  /// Target global opacity multiplier in `[0.0, 1.0]`.
  double get backdropOpacity;

  /// Fade-in duration when transitioning from stopped to visible.
  Duration get backdropFadeInDuration;

  /// Fade-out duration when transitioning from visible to stopped.
  Duration get backdropFadeOutDuration;

  /// Current effective playback controller (external or internally owned).
  EcBackdropController get effectiveBackdropController => _attachedController!;

  /// Whether the `<canvas>` element should currently be mounted in the DOM.
  bool get isBackdropCanvasMounted => _canvasMounted;

  /// Whether the animation loop should currently be running.
  bool get _shouldAnimate =>
      kIsWeb &&
      _canvasMounted &&
      backdropOpacity > 0.0 &&
      backdropHasActiveRate &&
      effectiveBackdropController.isRunning;

  /// Called on each animation frame with clamped elapsed seconds (`<= 0.05`).
  void onBackdropTick(double dt);

  /// Called when playback resets to frame 0 (on stop completion or restart).
  void onBackdropReset();

  /// Called when the canvas logical size changes (or is first measured).
  void onBackdropResize(double width, double height);

  /// Called to paint the current simulation state onto [context].
  void onBackdropPaint(
    web.CanvasRenderingContext2D context,
    double width,
    double height,
  );

  /// Initializes playback state and attaches controller listeners.
  ///
  /// Call from `State.initState()`.
  void initBackdropPlayback() {
    _attachController(backdropController);
    effectiveBackdropController.resolveInitialStatus(
      autoStart: backdropAutoStart,
    );
    _lastResetRevision = effectiveBackdropController.resetRevision;

    if (effectiveBackdropController.isStopped || backdropOpacity <= 0.0) {
      _canvasMounted = false;
      _cssOpacity = 0.0;
    } else {
      _canvasMounted = true;
      _cssOpacity = backdropOpacity;
      if (kIsWeb) {
        Future.microtask(_bindCanvasIfNeeded);
      }
    }
  }

  /// Synchronizes playback, controller attachment, and opacity updates.
  ///
  /// Call from `State.didUpdateWidget()` or `State.didUpdateComponent()`.
  void updateBackdropPlayback({
    required EcBackdropController? oldController,
    required double oldOpacity,
  }) {
    if (oldController != backdropController) {
      _attachController(backdropController);
      effectiveBackdropController.resolveInitialStatus(
        autoStart: backdropAutoStart,
      );
      _lastResetRevision = effectiveBackdropController.resetRevision;
    }

    if (backdropOpacity <= 0.0) {
      _cancelPendingTimers();
      _stopLoop();
      _detachCanvas();
      _canvasMounted = false;
      _cssOpacity = 0.0;
      _activeTransition = Duration.zero;
      return;
    }

    if (!effectiveBackdropController.isStopped && !_canvasMounted) {
      _mountAndFadeIn(useSetState: false);
      return;
    }

    if (oldOpacity != backdropOpacity && _canvasMounted) {
      _cssOpacity = effectiveBackdropController.isStopped
          ? 0.0
          : backdropOpacity;
      _activeTransition = Duration.zero;
    }

    if (_canvasMounted && kIsWeb && _context == null) {
      Future.microtask(_bindCanvasIfNeeded);
    }

    if (_shouldAnimate) {
      _startLoop();
    } else {
      _stopLoop();
      _paintNow();
    }
  }

  /// Releases observers, animation frames, timers, and owned controller.
  ///
  /// Call from `State.dispose()`.
  void disposeBackdropPlayback() {
    _cancelPendingTimers();
    _stopLoop();
    _detachCanvas();
    _detachController();
    _ownedController?.dispose();
    _ownedController = null;
  }

  /// Builds the SSR-safe `<canvas>` backdrop component (or empty fragment
  /// while stopped and unmounted).
  Component buildBackdropCanvas() {
    if (!_canvasMounted) {
      return const Component.empty();
    }

    final transitionMs = _activeTransition.inMilliseconds;
    return Component.element(
      tag: 'canvas',
      key: _canvasKey,
      // Keep reflected width/height attributes present in the virtual DOM so
      // Jaspr's attribute diffing does not strip them on parent rebuilds and
      // reset the canvas bitmap to 300x150.
      attributes: {
        'aria-hidden': 'true',
        if (_pixelWidth > 0) 'width': '$_pixelWidth',
        if (_pixelHeight > 0) 'height': '$_pixelHeight',
      },
      styles: Styles(
        position: const Position.absolute(
          top: Unit.zero,
          left: Unit.zero,
          right: Unit.zero,
          bottom: Unit.zero,
        ),
        width: 100.percent,
        height: 100.percent,
        display: Display.block,
        pointerEvents: PointerEvents.none,
        opacity: _cssOpacity,
        transition: transitionMs > 0
            ? Transition(
                'opacity',
                duration: _activeTransition,
                curve: Curve.ease,
              )
            : null,
      ),
    );
  }

  void _attachController(EcBackdropController? external) {
    if (identical(_attachedController, external) && external != null) {
      return;
    }
    _detachController();
    if (external != null) {
      _ownedController?.dispose();
      _ownedController = null;
      _attachedController = external;
    } else {
      _ownedController ??= EcBackdropController();
      _attachedController = _ownedController;
    }
    _attachedController!.addStatusListener(_handleStatusChange);
    _attachedController!.addCommandListener(_handleCommand);
  }

  void _detachController() {
    final prev = _attachedController;
    if (prev != null) {
      prev.removeStatusListener(_handleStatusChange);
      prev.removeCommandListener(_handleCommand);
      _attachedController = null;
    }
  }

  void _handleStatusChange(EcBackdropStatus status) {
    if (!mounted) return;
    switch (status) {
      case EcBackdropStatus.stopped:
        _handleStopRequested();
      case EcBackdropStatus.paused:
        _stopLoop();
        if (_canvasMounted && backdropOpacity > 0.0) {
          _paintNow();
        }
      case EcBackdropStatus.running:
        if (backdropOpacity <= 0.0) return;
        if (!_canvasMounted) {
          _mountAndFadeIn();
        } else if (_fadeOutTimer != null) {
          _cancelPendingTimers();
          final fadeIn = backdropFadeInDuration;
          setState(() {
            _activeTransition = fadeIn > Duration.zero ? fadeIn : Duration.zero;
            _cssOpacity = backdropOpacity;
          });
          _startLoop();
        } else {
          _startLoop();
        }
    }
  }

  void _handleCommand() {
    if (!mounted) return;
    final ctrl = effectiveBackdropController;
    if (ctrl.resetRevision != _lastResetRevision) {
      _lastResetRevision = ctrl.resetRevision;
      if (!ctrl.isStopped) {
        onBackdropReset();
        if (_canvasMounted && backdropOpacity > 0.0) {
          _paintNow();
          if (_shouldAnimate) {
            _startLoop();
          }
        }
      }
    }
  }

  void _mountAndFadeIn({bool useSetState = true}) {
    _cancelPendingTimers();
    final fadeIn = backdropFadeInDuration;
    if (kIsWeb && fadeIn > Duration.zero) {
      void applyMount() {
        _canvasMounted = true;
        _activeTransition = fadeIn;
        _cssOpacity = 0.0;
      }

      if (useSetState) {
        setState(applyMount);
      } else {
        applyMount();
      }
      Future.microtask(_bindCanvasIfNeeded);
      _fadeInTimer = Timer(const Duration(milliseconds: 16), () {
        _fadeInTimer = null;
        if (!mounted || effectiveBackdropController.isStopped) return;
        setState(() => _cssOpacity = backdropOpacity);
      });
    } else {
      void applyImmediate() {
        _canvasMounted = true;
        _activeTransition = Duration.zero;
        _cssOpacity = backdropOpacity;
      }

      if (useSetState) {
        setState(applyImmediate);
      } else {
        applyImmediate();
      }
      if (kIsWeb) {
        Future.microtask(_bindCanvasIfNeeded);
      }
    }
  }

  void _handleStopRequested() {
    _cancelPendingTimers();
    _stopLoop();
    final fadeOut = backdropFadeOutDuration;
    if (!kIsWeb || !_canvasMounted || fadeOut <= Duration.zero) {
      _detachCanvas();
      onBackdropReset();
      setState(() {
        _canvasMounted = false;
        _cssOpacity = 0.0;
        _activeTransition = Duration.zero;
      });
      return;
    }

    setState(() {
      _activeTransition = fadeOut;
      _cssOpacity = 0.0;
    });
    _fadeOutTimer = Timer(fadeOut, () {
      _fadeOutTimer = null;
      if (!mounted || !effectiveBackdropController.isStopped) return;
      _detachCanvas();
      onBackdropReset();
      setState(() {
        _canvasMounted = false;
        _activeTransition = Duration.zero;
      });
    });
  }

  void _cancelPendingTimers() {
    _fadeInTimer?.cancel();
    _fadeInTimer = null;
    _fadeOutTimer?.cancel();
    _fadeOutTimer = null;
  }

  void _bindCanvasIfNeeded() {
    if (!kIsWeb || !mounted || !_canvasMounted) return;
    final canvas = _canvasKey.currentNode;
    if (canvas == null) {
      _bindRetryRafId ??= web.window.requestAnimationFrame(
        ((num _) {
          _bindRetryRafId = null;
          _bindCanvasIfNeeded();
        }).toJS,
      );
      return;
    }

    _context ??= canvas.getContext('2d') as web.CanvasRenderingContext2D?;
    _syncCanvasSize(canvas);

    if (_resizeObserver == null) {
      final observer = web.ResizeObserver(
        ((JSArray<web.ResizeObserverEntry> _, web.ResizeObserver _) {
          if (!mounted || !_canvasMounted) return;
          final current = _canvasKey.currentNode;
          if (current == null) return;
          _syncCanvasSize(current);
          _paintNow();
          if (_shouldAnimate) {
            _startLoop();
          }
        }).toJS,
      );
      observer.observe(canvas);
      _resizeObserver = observer;
    }

    _paintNow();
    if (_shouldAnimate) {
      _startLoop();
    }
  }

  void _syncCanvasSize(web.HTMLCanvasElement canvas) {
    final rect = canvas.getBoundingClientRect();
    final width = rect.width;
    final height = rect.height;
    final dpr = web.window.devicePixelRatio;
    final effectiveDpr = dpr > 0.0 ? dpr : 1.0;

    final pixelWidth = (width * effectiveDpr).round();
    final pixelHeight = (height * effectiveDpr).round();

    if (pixelWidth > 0 && pixelHeight > 0) {
      _pixelWidth = pixelWidth;
      _pixelHeight = pixelHeight;
    }

    if (canvas.width != pixelWidth) {
      canvas.width = pixelWidth;
    }
    if (canvas.height != pixelHeight) {
      canvas.height = pixelHeight;
    }

    final sizeChanged = width != _logicalWidth || height != _logicalHeight;
    _logicalWidth = width;
    _logicalHeight = height;
    _dpr = effectiveDpr;

    if (sizeChanged && width > 0.0 && height > 0.0) {
      onBackdropResize(width, height);
    }
  }

  void _detachCanvas() {
    final retryId = _bindRetryRafId;
    if (retryId != null && kIsWeb) {
      web.window.cancelAnimationFrame(retryId);
    }
    _bindRetryRafId = null;
    _resizeObserver?.disconnect();
    _resizeObserver = null;
    _context = null;
    _logicalWidth = 0.0;
    _logicalHeight = 0.0;
    _pixelWidth = 0;
    _pixelHeight = 0;
  }

  void _startLoop() {
    if (!kIsWeb || _rafId != null) return;
    _lastTimestampMs = null;
    _rafId = web.window.requestAnimationFrame(_onAnimationFrame.toJS);
  }

  void _stopLoop() {
    final id = _rafId;
    if (id != null && kIsWeb) {
      web.window.cancelAnimationFrame(id);
    }
    _rafId = null;
    _lastTimestampMs = null;
  }

  void _onAnimationFrame(num timestampMs) {
    _rafId = null;
    if (!mounted || !_shouldAnimate) return;

    final currentMs = timestampMs.toDouble();
    final prevMs = _lastTimestampMs;
    _lastTimestampMs = currentMs;

    if (prevMs != null) {
      final rawDt = (currentMs - prevMs) / 1000.0;
      if (rawDt > 0.0) {
        final dt = rawDt > 0.05 ? 0.05 : rawDt;
        onBackdropTick(dt);
      }
    }

    _paintNow();
    if (_shouldAnimate) {
      _rafId = web.window.requestAnimationFrame(_onAnimationFrame.toJS);
    }
  }

  /// Requests an immediate repaint of the canvas when mounted and visible.
  void requestBackdropRepaint() => _paintNow();

  void _paintNow() {
    if (!kIsWeb || !_canvasMounted || backdropOpacity <= 0.0) return;
    final canvas = _canvasKey.currentNode;
    if (canvas != null &&
        (canvas.width != _pixelWidth || canvas.height != _pixelHeight)) {
      _syncCanvasSize(canvas);
    }
    final ctx = _context;
    if (ctx == null || _logicalWidth <= 0.0 || _logicalHeight <= 0.0) return;

    ctx.setTransform(_dpr.toJS, 0.0, 0.0, _dpr, 0.0, 0.0);
    ctx.globalAlpha = 1.0;
    ctx.clearRect(0.0, 0.0, _logicalWidth, _logicalHeight);
    onBackdropPaint(ctx, _logicalWidth, _logicalHeight);
    ctx.globalAlpha = 1.0;
  }
}
