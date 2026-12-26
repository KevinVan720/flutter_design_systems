import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// What a part stands on: its grey fits the ground.
///
/// {@category Surfaces}
enum OneGroundKind {
  /// The page itself.
  page,

  /// A page with a soft colour behind it, which its cards let through.
  glow,

  /// A card, a group of rows, a menu.
  card,

  /// A sheet, a dialog.
  sheet;

  /// Whether it is a page, plain or with a soft colour.
  bool get isPage => this == page || this == glow;

  /// A card's colour on this ground, among [colors]. On a page with a soft
  /// colour it lets some of it through.
  Color cardColor(OneColors colors) => switch (this) {
    sheet => colors.cardOnSheet,
    glow => _veil(colors.card, colors.page, colors.isDark ? 0.5 : 0.84),
    _ => colors.card,
  };

  /// A grey button's on this ground, among [colors].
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
