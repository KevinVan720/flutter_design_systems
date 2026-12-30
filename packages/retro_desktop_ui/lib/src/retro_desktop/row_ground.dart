// What a list row stands on, for its held fill in dark mode: the sunken box
// sets it, a row reads it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells rows which colour they are on, for a list panel of your own.
///
/// A row takes from it the colour it has while it is held.
///
/// ```dart
/// RetroDesktopRowGround(
///   color: RetroDesktopTheme.of(context).colors.paper,
///   child: RetroDesktopListTile(title: const Text('Inbox')),
/// )
/// ```
///
/// {@category Theme}
class RetroDesktopRowGround extends InheritedWidget {
  /// Tells the rows in [child] that they are on [color].
  const RetroDesktopRowGround({
    super.key,
    required this.color,
    required super.child,
  });

  /// The colour behind the rows.
  final Color color;

  /// The colour that the rows at [context] are on, or null on a window.
  static Color? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RetroDesktopRowGround>()?.color;

  /// The nearest one, or null.
  static RetroDesktopRowGround? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RetroDesktopRowGround>();

  @override
  bool updateShouldNotify(RetroDesktopRowGround old) => old.color != color;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color));
  }
}
