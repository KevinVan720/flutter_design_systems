import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import 'cap_center.dart';
import 'corners.dart';
import 'face.dart';
import 'content.dart';

import 'end_glyph.dart';
import 'pointer_wash.dart';
import 'styled.dart';

/// The raised paper a suggestion list stands on, as the select's: the
/// surface in the rule, the small radius, the menu's shadow. Plumbing of
/// the combobox and the tag input.
Widget ledgerOptionPaper(BuildContext context, Widget list, {RawStyle? style}) {
  final t = context.ledgerTheme;
  final so = RawStyleOf([style, t.components.menu], const {});
  final paper = ledgerMenuPaper(t, so);
  return so.bounded(
    ledgerOnPaper(
      paper,
      Padding(
        padding:
            so.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(vertical: LedgerSpacing.s4),
        child: list,
      ),
    ),
  );
}

/// [list] on [paper], cut to its corners. The paper's line lies over the list:
/// the tone of a chosen or a pointed row reaches the paper's edge, and under it
/// the line would be gone beside that row. Plumbing of the lists.
Widget ledgerOnPaper(BoxDecoration paper, Widget list) => DecoratedBox(
  decoration: RawBoxDecoration(
    color: paper.color,
    image: paper.image,
    borderRadius: paper.borderRadius,
    boxShadow: paper.boxShadow,
    gradient: paper.gradient,
    backgroundBlendMode: paper.backgroundBlendMode,
    shape: paper.shape,
  ),
  child: DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: paper.border,
      borderRadius: paper.borderRadius,
      shape: paper.shape,
    ),
    child: ClipRRect(
      borderRadius: paper.borderRadius ?? BorderRadius.zero,
      child: list,
    ),
  ),
);

/// [ledgerOptionPaper] under a field that is typed in, or over it: as far from
/// the field as a select's list.
Widget ledgerFieldPaper(BuildContext context, Widget list) => Padding(
  padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s6),
  child: ledgerOptionPaper(context, list),
);

/// The menu's paper under [so] (over `components.menu`): the surface in the
/// rule, the medium corners, the menu's shadow, each as the style sets it.
BoxDecoration ledgerMenuPaper(LedgerThemeData t, RawStyleOf so) => so.paper(
  RawBoxDecoration(
    color: t.surface,
    borderRadius: ledgerRadius(t, so, RawCorner.medium),
    border: Border.all(color: t.border),
    boxShadow: t.menuShadow,
  ),
);

/// One suggestion on the paper, 48 tall: its text in the medium, a
/// hairline over it after the first. The one that is the value stands on
/// the menu's paper, its text semibold, the green tick at its end; the
/// pointer's or the keyboard's marks run under its text alone
/// ([LedgerOptionLabel]), and its row takes the light impression that any
/// surface takes there, as a select's rows do.
class LedgerOptionRow extends StatelessWidget {
  /// A suggestion worded [label] for [states].
  const LedgerOptionRow({
    required this.label,
    required this.states,
    this.leading,
    this.note,
    this.trailing,
    super.key,
  });

  /// Its text.
  final Widget label;

  /// What stands before the text: a command's icon.
  final Widget? leading;

  /// The note at its end, in the mono (a balance, a count).
  final Widget? note;

  /// What stands past all of it, at the row's very end: a command's keys.
  final Widget? trailing;

  /// Highlighted (focused), hovered, pressed, selected.
  final Set<WidgetState> states;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ledgerSlotProperty('leading', leading, defaultValue: null))
      ..add(ledgerSlotProperty('note', note, defaultValue: null))
      ..add(ledgerSlotProperty('trailing', trailing, defaultValue: null))
      ..add(IterableProperty<WidgetState>('states', states));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = t.rowTitle.copyWith(
      leadingDistribution: TextLeadingDistribution.even,
    );
    final chosen = states.contains(WidgetState.selected);
    final row = LedgerSurface(
      style: LedgerSurfaceStyle(
        foregroundColor: t.textPrimary,
        decoration: BoxDecoration(color: chosen ? t.menuSelected : null),
      ),
      builder: (context, s, _) => Container(
        constraints: BoxConstraints(
          minHeight: t.density.height(_row, least: 24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: _pad),
        decoration: s.decoration,
        child: Row(
          spacing: _gap,
          children: [
            if (leading case final sign?)
              IconTheme.merge(
                data: IconThemeData(color: t.textPrimary, size: _glyph),
                child: sign,
              ),
            Expanded(
              child: ledgerCapCenter(
                words,
                LedgerOptionLabel(
                  label,
                  states: states,
                  style: words.colored(t.textPrimary),
                  maxLines: 2,
                ),
              ),
            ),
            if (note case final n?)
              ledgerText(n, upper: true, style: t.meta.colored(t.textTertiary)),
            if (chosen)
              LedgerRoleGlyph(
                RawGlyph.check,
                LucideIcons.check,
                size: _glyph,
                color: t.accent,
              )
            else
              const SizedBox(width: _glyph),
            ?trailing,
          ],
        ),
      ),
    );
    return LedgerOptionWash(states: states, child: row);
  }

  static const double _row = 48;
  static const double _pad = LedgerSpacing.s16;
  static const double _glyph = 18;
  static const double _gap = LedgerSpacing.s12;
}

/// The light impression a list's row takes for its [states], as deep as a
/// [LedgerPressable]'s, which a select's rows are: under the pointer, where the
/// keyboard is, and deeper under a press. Plumbing of the lists.
class LedgerOptionWash extends StatelessWidget {
  /// [child], a row, in [states].
  const LedgerOptionWash({
    required this.states,
    required this.child,
    super.key,
  });

  /// Highlighted (focused), hovered, pressed.
  final Set<WidgetState> states;

  /// The row.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<WidgetState>('states', states));
  }

  @override
  Widget build(BuildContext context) => LedgerEase(
    value:
        (states.contains(WidgetState.pressed) ? LedgerImpression.pressed : 0) +
        (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)
            ? LedgerPointerWash.depth
            : 0),
    builder: (context, depth, row) => LedgerImpression(
      color: context.ledgerTheme.textPrimary,
      depth: depth,
      borderRadius: BorderRadius.zero,
      child: row,
    ),
    child: child,
  );
}

/// An option's text in an open list (a select's, a menu's, a combobox's or
/// a tag field's), marked for its [states] on its own row: semibold when
/// it is the chosen one (its row on the menu's paper, the green tick at
/// its end); under a pointer or a finger they take the text colour underline, as a
/// frameless action's text does, drawn twice as heavy while the pointer is
/// held down; while the keyboard is on the option they stand on the
/// accountant's double rule, Ledger's focus. The marks run
/// under the text alone, inside their row, so neither reads as a rule
/// between options or as a second choice, and each comes and goes in
/// Ledger's one motion. Plumbing of the lists.
class LedgerOptionLabel extends StatelessWidget {
  /// [label] marked for [states].
  const LedgerOptionLabel(
    this.label, {
    required this.states,
    required this.style,
    this.maxLines = 1,
    super.key,
  });

  /// The text.
  final Widget label;

  /// Highlighted (focused, the keyboard's), hovered, pressed, selected.
  final Set<WidgetState> states;

  /// The text's style, in their text colour.
  final TextStyle style;

  /// The most lines the text takes before they end in an ellipsis; null
  /// lets them wrap whole.
  final int? maxLines;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(IntProperty('maxLines', maxLines));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final ink = style.color ?? t.textPrimary;
    final focused = states.contains(WidgetState.focused);
    final held = states.contains(WidgetState.pressed);
    final marked =
        focused ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    final words = states.contains(WidgetState.selected)
        ? style.semibold
        : style;
    return LedgerSurface(
      style: LedgerSurfaceStyle(
        foregroundColor: ink,
        rule: marked ? ink : null,
      ),
      builder: (context, s, _) => LedgerEase(
        value: held && !focused ? _heldRule : 1,
        builder: (context, weight, _) => ledgerText(
          label,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: words.copyWith(
            color: s.foregroundColor,
            decoration: s.rule == null ? null : TextDecoration.underline,
            decorationColor: s.rule,
            decorationStyle: focused
                ? TextDecorationStyle.double
                : TextDecorationStyle.solid,
            decorationThickness: weight,
          ),
        ),
      ),
    );
  }

  // The held pointer's underline, as a multiple of the font's own.
  static const double _heldRule = 2;
}

/// The paper's line when nothing matches: the text in the tertiary text colour.
class LedgerNoOption extends StatelessWidget {
  /// The line worded [label].
  const LedgerNoOption(this.label, {super.key});

  /// What it says.
  final Widget label;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ledgerSlotProperty('label', label));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: LedgerSpacing.s16,
        vertical: LedgerSpacing.s12,
      ),
      child: ledgerText(label, style: t.bodySmall.colored(t.textTertiary)),
    );
  }
}
