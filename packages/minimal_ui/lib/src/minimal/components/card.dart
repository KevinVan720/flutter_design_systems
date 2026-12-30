import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/face.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../knobs.dart';
import '../theme.dart';
import 'pressable.dart';

/// A card for content that belongs together. With [onPressed] the whole card
/// can be pressed; with [selected] it is one choice of several.
///
/// Rows in a card line up with its padding by themselves. For a group of rows
/// use `MinimalListSection(inset: true)`.
///
/// ```dart
/// MinimalCard(child: summary)
/// ```
class MinimalCard extends StatelessWidget {
  /// A card around [child].
  const MinimalCard({
    super.key,
    required this.child,
    this.padding,
    this.onPressed,
    this.treatment,
    this.selected,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The padding of a card, and of the rows in it.
  static const double inset = MinimalChromeMetrics.sheetPad;

  /// What it holds.
  final Widget child;

  /// The padding inside its border; when null, the style's, or [inset].
  final EdgeInsetsGeometry? padding;

  /// Its style, over [MinimalComponentThemes.card].
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final MinimalStyle? style;

  /// Called when pressed; null for a card that can't be pressed.
  final VoidCallback? onPressed;

  /// How it stands out from the page; [MinimalThemeData.cardTreatment] when
  /// null.
  final MinimalCardTreatment? treatment;

  /// Whether it is the chosen one of several, with a border in the text colour;
  /// null when it isn't one of several.
  final bool? selected;

  /// What a screen reader reads for a card that can be pressed and has no text.
  final String? semanticLabel;

  /// Whether [context] is inside a card.
  static bool contains(BuildContext context) => _scope(context) != null;

  /// The side padding for a row in the card around [context], so that its text
  /// stands [inset] from the edge. Null outside a card.
  static EdgeInsets? rowInsetOf(BuildContext context) {
    final padding = _scope(context)?.padding;
    if (padding == null) return null;
    return EdgeInsets.only(
      left: math.max(0, inset - padding.left),
      right: math.max(0, inset - padding.right),
    );
  }

  /// The background of the card around [context]; null outside a card.
  static Color? backgroundOf(BuildContext context) => _scope(context)?.fill;

  static _MinimalCardScope? _scope(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinimalCardScope>();

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final chosen = selected ?? false;
    final layers = <MinimalStyle?>[style, t.components.card];
    final so = RawStyleOf(layers, minimalStates(selected: chosen));
    final shape = so.outline(t, RawCorner.medium);
    final padding =
        (this.padding ?? so.paddingIn(context))?.resolve(
          Directionality.maybeOf(context),
        ) ??
        const EdgeInsets.all(inset);
    final treatment = this.treatment ?? t.cardTreatment;
    final fill =
        so.backgroundColor ??
        switch (treatment) {
          MinimalCardTreatment.outlined ||
          MinimalCardTreatment.raised => t.card,
          MinimalCardTreatment.flat => t.muted,
          MinimalCardTreatment.tinted => t.primarySubtle,
          MinimalCardTreatment.inset => t.sunken,
        };
    // One keyline region: what stands in the card starts and ends on its
    // padding's lines (ui_core's keyline check reads it).
    final box = _box(padding, shape, fill, so, chosen, t, treatment);
    if (onPressed == null) {
      return selected == null
          ? box
          : Semantics(container: true, selected: selected, child: box);
    }
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      shape: shape,
      style: so.press,
      semanticLabel: semanticLabel,
      selected: selected,
      child: box,
    );
  }

  Widget _box(
    EdgeInsets padding,
    OutlinedBorder shape,
    Color fill,
    RawStyleOf so,
    bool chosen,
    MinimalThemeData t,
    MinimalCardTreatment treatment,
  ) {
    // A raised or tinted card draws no rim until it is chosen; the rim lerps
    // to ink as the card is chosen (Minimal's short fade).
    final rimless =
        treatment == MinimalCardTreatment.raised ||
        treatment == MinimalCardTreatment.tinted;
    final side = rimless && !chosen && so.side == null && so.sideColor == null
        ? BorderSide.none
        : so.borderSide(chosen ? t.foreground : t.border, t.borderWidth);
    return MinimalAnimatedBox(
      // The rim's width is kept clear inside, as a border under the content
      // would keep it.
      padding: padding + EdgeInsets.all(side.strokeInset),
      decoration: minimalFrame(
        shape,
        fill: fill,
        // A raised card's own lift, at a style's `depth` or as its
        // `shadows` give.
        shadows: so.lift(
          t,
          treatment == MinimalCardTreatment.raised ? t.shadowSm : null,
        ),
      ),
      // The rim is drawn over what stands inside: a row's opaque fill at a
      // corner would otherwise cover the inner half of the rim's arc, and
      // the corner read notched.
      foregroundDecoration: minimalFrame(shape, side: side),
      // The rows inside run to the hairline, so the card clips them to its
      // corners (a pressed row's wash, a selected row's tint).
      clipBehavior: Clip.antiAlias,
      builder: (context, _) => _MinimalCardScope(
        padding: padding,
        fill: fill,
        child: MinimalBackgroundFill(fill: fill, child: child),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        EnumProperty<MinimalCardTreatment>(
          'treatment',
          treatment,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// The padding and the background of a card, for what is inside it.
class _MinimalCardScope extends InheritedWidget {
  const _MinimalCardScope({
    required this.padding,
    required this.fill,
    required super.child,
  });

  final EdgeInsets padding;
  final Color fill;

  @override
  bool updateShouldNotify(_MinimalCardScope oldWidget) =>
      padding != oldWidget.padding || fill != oldWidget.fill;
}
