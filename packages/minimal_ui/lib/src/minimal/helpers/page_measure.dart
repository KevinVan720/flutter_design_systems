import 'package:flutter/widgets.dart';

/// How wide a `MinimalScaffold` makes its page, so that its bars line up with
/// it.
class MinimalPageMeasure extends InheritedWidget {
  /// [maxWidth] for everything in [child].
  const MinimalPageMeasure({
    super.key,
    required this.maxWidth,
    required super.child,
  });

  /// The widest the page gets, with its padding.
  final double maxWidth;

  /// The width at [context], or null when the page isn't limited.
  static double? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<MinimalPageMeasure>()
      ?.maxWidth;

  /// [child] at most [maxWidth] wide and in the middle. [inset] is how much
  /// narrower than the page its place already is; a null [maxWidth] changes
  /// nothing.
  static Widget hold(
    Widget child, {
    required double? maxWidth,
    double inset = 0,
  }) {
    final measure = maxWidth;
    if (measure == null) return child;
    return LayoutBuilder(
      builder: (context, constraints) {
        final excess = constraints.hasBoundedWidth
            ? (constraints.maxWidth + inset - measure).clamp(
                0.0,
                double.infinity,
              )
            : 0.0;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: excess / 2),
          child: child,
        );
      },
    );
  }

  @override
  bool updateShouldNotify(MinimalPageMeasure oldWidget) =>
      maxWidth != oldWidget.maxWidth;
}
