import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// What a component is on. Its grey depends on that.
///
/// {@category Surfaces}
enum HyperGroundKind {
  /// The page.
  page,

  /// A card, a group of rows or a dialog.
  card,

  /// A sheet.
  sheet,

  /// Glass: a menu, a dialog or a bar.
  glass;

  /// The colour of a card on it, from [colors].
  Color cardColor(HyperColors colors) => switch (this) {
    page || card => colors.card,
    sheet => colors.cardOnSheet,
    glass => colors.veil,
  };

  /// The colour of a field on it, from [colors].
  Color fillColor(HyperColors colors) => switch (this) {
    page => colors.fill,
    card => colors.fillOnCard,
    sheet => colors.fillOnSheet,
    glass => colors.veil,
  };

  /// The colour of the empty part of a slider or a progress bar on it, from
  /// [colors].
  Color trackColor(HyperColors colors) => switch (this) {
    page => colors.fill,
    card => colors.track,
    sheet => colors.fillOnSheet,
    glass => colors.veil,
  };

  /// The colour of a line between two rows on it, from [colors].
  Color ruleColor(HyperColors colors) => switch (this) {
    glass when colors.veil.a < 0.5 => colors.veil.withValues(
      alpha: colors.veil.a * 1.8,
    ),
    _ => colors.rule,
  };

  /// The colour of a grey button on it, from [colors].
  Color buttonColor(HyperColors colors) => switch (this) {
    page => colors.button,
    card => colors.buttonOnCard,
    sheet => colors.fillOnSheet,
    glass => colors.veil,
  };
}

/// Tells the components in [child] what they are on, for their colours.
/// HyperOS's own cards, sheets and dialogs do this; use one around a surface of
/// your own.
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
  /// [child] on a surface of this [kind].
  const HyperGround({super.key, required this.kind, required super.child});

  /// What it is.
  final HyperGroundKind kind;

  /// What the components at [context] are on; the page if nothing says so.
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
