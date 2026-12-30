// The measure a StudioScreen holds its parts to, for the bar over it.
import 'package:flutter/widgets.dart';

/// The largest width of a page's content, which the app bar above it keeps to
/// as well.
class StudioPageMeasure extends InheritedWidget {
  /// Sets [maxWidth] for [child].
  const StudioPageMeasure({
    super.key,
    required this.maxWidth,
    required super.child,
  });

  /// The largest width.
  final double maxWidth;

  /// The largest width at [context]; null when the page sets none.
  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudioPageMeasure>()?.maxWidth;

  /// [child] in the middle, at most as wide as the page's content.
  static Widget hold(BuildContext context, Widget child) {
    final measure = maybeOf(context);
    if (measure == null) return child;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: measure),
        child: child,
      ),
    );
  }

  @override
  bool updateShouldNotify(StudioPageMeasure oldWidget) =>
      maxWidth != oldWidget.maxWidth;
}
