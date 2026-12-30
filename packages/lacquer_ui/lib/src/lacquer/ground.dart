/// What a component stands on: the page, or a frame such as a card's.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'merge.dart';
import 'theme.dart';

/// What a component stands on.
enum LacquerGround {
  /// The page. This is the default.
  page,

  /// The inside of a card, a dialog or a sheet, where components have less
  /// decoration.
  framed,
}

/// Tells the components in it whether they are on the page or in a frame, where
/// they have less decoration.
///
/// [LacquerCard], dialogs and sheets do this for their content; put one round a
/// frame of your own. [LacquerMerge.separate] keeps all the decoration.
///
/// ```dart
/// LacquerGroundScope(ground: LacquerGround.framed, child: LacquerButton(onPressed: save, child: const Text('Save')))
/// ```
class LacquerGroundScope extends InheritedWidget {
  /// Puts [child] on [ground].
  const LacquerGroundScope({
    super.key,
    required this.ground,
    required super.child,
  });

  /// What the components in it stand on.
  final LacquerGround ground;

  /// The scope above [context]; null when there is none, on the page.
  ///
  /// ```dart
  /// final framed = LacquerGroundScope.maybeOf(context)?.ground == LacquerGround.framed;
  /// ```
  static LacquerGroundScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LacquerGroundScope>();

  /// What [context] stands on; [LacquerGround.page] without a scope.
  static LacquerGround of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LacquerGroundScope>()
          ?.ground ??
      LacquerGround.page;

  /// The trim for a component at [context]: all of [trim] on the page, and only
  /// the line inside the border in a frame.
  static LacquerTrim trimOf(BuildContext context, LacquerTrim trim) =>
      of(context) == LacquerGround.framed
      ? LacquerTrim(
          filet: trim.filet,
          equerres: false,
          pins: false,
          ticks: false,
          inset: trim.inset,
        )
      : trim;

  @override
  bool updateShouldNotify(LacquerGroundScope oldWidget) =>
      oldWidget.ground != ground;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<LacquerGround>('ground', ground));
  }
}
