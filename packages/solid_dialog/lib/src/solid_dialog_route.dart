import 'package:flutter/material.dart';

/// Route used by every dialog of this package.
///
/// It is a [PopupRoute] (not a Material `DialogRoute`) so the card, barrier,
/// and transition are fully owned by the package. The route is intentionally
/// not exported from the package's public library; consumers open dialogs
/// through [showSolidDialog] and its helpers.
class SolidDialogRoute<T> extends PopupRoute<T> {
  SolidDialogRoute({
    required this.builder,
    required this.dismissible,
    required this.modalBarrierColor,
    required this.modalBarrierLabel,
    required this.enterDuration,
    required this.exitDuration,
  });

  /// Builds the dialog page rendered by this route.
  final WidgetBuilder builder;

  /// Whether the barrier or the system back gesture can pop the route.
  final bool dismissible;

  /// Color painted behind the dialog page.
  final Color modalBarrierColor;

  /// Semantics label describing the barrier.
  final String? modalBarrierLabel;

  /// Forward transition duration.
  final Duration enterDuration;

  /// Reverse transition duration.
  final Duration exitDuration;

  @override
  bool get barrierDismissible => dismissible;

  @override
  Color? get barrierColor => modalBarrierColor;

  @override
  String? get barrierLabel => modalBarrierLabel;

  @override
  Duration get transitionDuration => enterDuration;

  @override
  Duration get reverseTransitionDuration => exitDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return PopScope(canPop: dismissible, child: builder(context));
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Reduced-motion users get the final frame immediately.
    if (enterDuration == Duration.zero && exitDuration == Duration.zero) {
      return child;
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
        child: child,
      ),
    );
  }
}
