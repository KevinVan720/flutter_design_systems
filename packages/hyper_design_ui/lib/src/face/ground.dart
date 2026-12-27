import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// What a part stands on: its grey fits the ground.
///
/// {@category Surfaces}
enum HyperGroundKind {
  /// The page itself.
  page,

  /// A card, a group of rows, a dialog.
  card,

  /// A sheet.
  sheet,

  /// Glass that floats: a menu, a dialog, a bar.
  glass;

  /// A card's colour on this ground, among [colors].
  Color cardColor(HyperColors colors) => switch (this) {
    page || card => colors.card,
    sheet => colors.cardOnSheet,
    glass => colors.veil,
  };

  /// A field's grey on this ground, among [colors].
  Color fillColor(HyperColors colors) => switch (this) {
    page => colors.fill,
    card => colors.fillOnCard,
    sheet => colors.fillOnSheet,
    glass => colors.veil,
  };

  /// The empty part of a slider or a progress bar on this ground, among
  /// [colors].
  Color trackColor(HyperColors colors) => switch (this) {
    page => colors.fill,
    card => colors.track,
    sheet => colors.fillOnSheet,
    glass => colors.veil,
  };

  /// A line between two rows on this ground, among [colors].
  Color ruleColor(HyperColors colors) => switch (this) {
    glass when colors.veil.a < 0.5 => colors.veil.withValues(
      alpha: colors.veil.a * 1.8,
    ),
    _ => colors.rule,
  };

  /// A grey button's on this ground, among [colors].
  Color buttonColor(HyperColors colors) => switch (this) {
    page => colors.button,
    card => colors.buttonOnCard,
    sheet => colors.fillOnSheet,
    glass => colors.veil,
  };
}

/// Tells the parts in [child] what they stand on. Hyper's own cards, sheets
/// and dialogs say it; put one round a surface of your own.
///
/// ```dart
/// HyperGround(
///   kind: HyperGroundKind.card,
///   child: ColoredBox(color: colors.card, child: form),
/// )
/// ```
///
/// {@category Surfaces}
class HyperGround extends InheritedWidget {
  /// [child] on a ground of [kind].
  const HyperGround({super.key, required this.kind, required super.child});

  /// What it is.
  final HyperGroundKind kind;

  /// What the parts at [context] stand on: the page when nothing says so.
  static HyperGroundKind of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperGround>()?.kind ??
      HyperGroundKind.page;

  @override
  bool updateShouldNotify(HyperGround old) => kind != old.kind;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<HyperGroundKind>('kind', kind));
  }
}
