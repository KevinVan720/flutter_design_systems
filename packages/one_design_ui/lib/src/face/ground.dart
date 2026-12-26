import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// What a part stands on: its grey fits the ground.
///
/// {@category Surfaces}
enum OneGroundKind {
  /// The page itself.
  page,

  /// A card, a group of rows, a menu.
  card,

  /// A sheet, a dialog.
  sheet;

  /// A card's colour on this ground, among [colors].
  Color cardColor(OneColors colors) =>
      this == sheet ? colors.cardOnSheet : colors.card;

  /// A grey button's on this ground, among [colors].
  Color fillColor(OneColors colors) =>
      this == sheet ? colors.fillOnSheet : colors.fill;
}

/// Tells the parts in [child] what they stand on. One UI's own cards, sheets
/// and dialogs say it; put one round a surface of your own.
///
/// ```dart
/// OneGround(
///   kind: OneGroundKind.card,
///   child: ColoredBox(color: colors.card, child: form),
/// )
/// ```
///
/// {@category Surfaces}
class OneGround extends InheritedWidget {
  /// [child] on a ground of [kind].
  const OneGround({super.key, required this.kind, required super.child});

  /// What it is.
  final OneGroundKind kind;

  /// What the parts at [context] stand on: the page when nothing says so.
  static OneGroundKind of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneGround>()?.kind ??
      OneGroundKind.page;

  @override
  bool updateShouldNotify(OneGround old) => kind != old.kind;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<OneGroundKind>('kind', kind));
  }
}
