import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:rain/core/constants/app_constants.dart';

/// Heavy children wait until the enclosing route's push animation finishes.
class DeferUntilRouteTransition extends StatefulWidget {
  const DeferUntilRouteTransition({
    super.key,
    required this.child,
    required this.placeholder,
  });

  final Widget child;
  final Widget placeholder;

  @override
  State<DeferUntilRouteTransition> createState() =>
      _DeferUntilRouteTransitionState();
}

class _DeferUntilRouteTransitionState extends State<DeferUntilRouteTransition> {
  bool _ready = false;
  Animation<double>? _animation;
  AnimationStatusListener? _statusListener;
  Completer<void>? _transitionDone;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _waitForTransition());
  }

  @override
  void dispose() {
    final listener = _statusListener;
    if (listener != null) {
      _animation?.removeStatusListener(listener);
    }
    final pending = _transitionDone;
    if (pending != null && !pending.isCompleted) pending.complete();
    super.dispose();
  }

  Future<void> _waitForTransition() async {
    if (!mounted) return;

    final animation = ModalRoute.of(context)?.animation;
    if (animation != null && animation.status != AnimationStatus.completed) {
      final completer = Completer<void>();
      _transitionDone = completer;
      _animation = animation;
      void listener(AnimationStatus status) {
        if (status == AnimationStatus.completed) {
          animation.removeStatusListener(listener);
          _statusListener = null;
          if (!completer.isCompleted) completer.complete();
        }
      }

      _statusListener = listener;
      animation.addStatusListener(listener);
      if (animation.status == AnimationStatus.completed &&
          !completer.isCompleted) {
        animation.removeStatusListener(listener);
        _statusListener = null;
        completer.complete();
      }
      await completer.future;
    } else if (animation == null) {
      await Future<void>.delayed(AppConstants.animationDuration);
    }

    if (mounted) {
      setState(() => _ready = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return widget.placeholder;

    return widget.child;
  }
}
