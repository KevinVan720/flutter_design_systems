import 'package:flutter/widgets.dart';

/// The black island in the status bar of the phone that the documentation draws
/// round the app. It is drawn over the app.
///
/// An app that shows there what runs lets a black piece of its own grow out of
/// [place], and says so ([onGrown]).
class StintIsland extends InheritedWidget {
  const StintIsland({
    super.key,
    required this.place,
    required this.onGrown,
    required super.child,
  });

  /// Where it stands on the screen. Null while no phone is drawn.
  final Rect? place;

  /// Hears whether a piece of the app's stands round it: the phone's signs
  /// beside it then make room.
  final ValueChanged<bool> onGrown;

  /// The island over [context]'s app, or null where no phone is drawn.
  static StintIsland? maybeOf(BuildContext context) {
    final island = context.dependOnInheritedWidgetOfExactType<StintIsland>();
    return island?.place == null ? null : island;
  }

  @override
  bool updateShouldNotify(StintIsland oldWidget) => oldWidget.place != place;
}
