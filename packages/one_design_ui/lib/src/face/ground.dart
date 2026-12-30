import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// What a component is on. Its grey depends on that.
///
/// {@category Surfaces}
enum OneGroundKind {
  /// The page.
  page,

  /// A page with a `OneGlow`, which shows through its cards.
  glow,

  /// A card, a group of rows or a menu.
  card,

  /// A sheet or a dialog.
  sheet;

  /// Whether it is a page, with or without a `OneGlow`.
  bool get isPage => this == page || this == glow;

  /// The colour of a card on it, from [colors]. On a page with a `OneGlow` some
  /// of that shows through.
  Color cardColor(OneColors colors) => switch (this) {
    sheet => colors.cardOnSheet,
    glow => _veil(colors.card, colors.page, colors.isDark ? 0.5 : 0.84),
    _ => colors.card,
  };

  /// The colour of a grey button on it, from [colors].
  Color fillColor(OneColors colors) => switch (this) {
    sheet => colors.fillOnSheet,
    glow => colors.ink.withValues(alpha: colors.isDark ? 0.22 : 0.075),
    _ => colors.fill,
  };

  // What looks like [card] on a plain [page] and lets the rest of what is
  // behind it through.
  static Color _veil(Color card, Color page, double solid) {
    double own(double card, double page) =>
        ((card - page * (1 - solid)) / solid).clamp(0.0, 1.0);
    return Color.from(
      alpha: card.a * solid,
      red: own(card.r, page.r),
      green: own(card.g, page.g),
      blue: own(card.b, page.b),
    );
  }
}

/// Tells the components in [child] what they are on, for their colours. One
/// UI's own cards, sheets and dialogs do this; use one around a surface of your
/// own.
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
  /// [child] on a surface of this [kind].
  const OneGround({super.key, required this.kind, required super.child});

  /// What it is.
  final OneGroundKind kind;

  /// What the components at [context] are on; the page if nothing says so.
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
