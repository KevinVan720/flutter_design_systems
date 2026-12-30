// The row of an option in the list a field opens: a select's, a combobox's and a tag input's. One drawing, so that the
// three read as one list.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../knobs.dart' show ComicSpace;
import '../press.dart';
import '../raised.dart' show comicFieldListTextStart;
import '../styled.dart';
import '../theme.dart';
import 'cap_label.dart';
import 'content.dart';
import 'corners.dart';
import 'glyph.dart';
import 'glyph_box.dart';
import 'pop.dart';
import 'style_guard.dart';

/// An option of a combobox's or a tag input's list, reading [label] in the [states] ui_core gives it: hovered under the
/// pointer, focused where the keys went.
Widget comicFieldOption(
  BuildContext context,
  Widget label,
  Set<WidgetState> states, {
  bool chosen = false,
  ComicStyle? style,
}) {
  final t = ComicTheme.of(context);
  final look = comicStyleOf([style, t.components.menuStyle], const {});
  final enabled = !states.contains(WidgetState.disabled);
  return ComicOptionRow(
    label: label,
    chosen: chosen,
    lit: enabled && (states.focused || states.contains(WidgetState.hovered)),
    keyed: enabled && states.focused,
    states: states,
    start: comicFieldListTextStart(t, style),
    look: look,
    shape: comicInsetShape(
      comicPartShape(t, look, RawCorner.medium),
      comicBorderSide(t, look, t.colors.darkModeLine, 3).width + 4,
    ),
  );
}

/// An option's row: the caption's yellow and a check where it is [chosen], a shade where the pointer or the keys are
/// on it ([lit]), and a print inside its outline where the keys are ([keyed]).
class ComicOptionRow extends StatelessWidget {
  /// A row reading [label].
  const ComicOptionRow({
    super.key,
    required this.label,
    required this.chosen,
    required this.lit,
    required this.keyed,
    required this.states,
    required this.start,
    required this.look,
    required this.shape,
    this.icon,
  });

  /// Its words.
  final Widget label;

  /// A glyph before them.
  final Widget? icon;

  /// Whether it is the value.
  final bool chosen;

  /// Whether the pointer or the keys are on it.
  final bool lit;

  /// Whether the keys are.
  final bool keyed;

  /// Its states.
  final Set<WidgetState> states;

  /// Where its words start inside it.
  final double start;

  /// The list's look.
  final RawStyleOf look;

  /// Its outline, concentric with the list's.
  final OutlinedBorder shape;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final ink = chosen
        ? t.colors.onCaption
        : states.enabled
        ? t.colors.text
        : t.colors.textSecondary;
    // A row is at least the touch target tall, so the target never centres a shorter row off the list's inset (the row's
    // corner stays concentric with the rim).
    final face = ComicHighlight(
      states: {
        if (lit) WidgetState.hovered,
        if (lit && states.pressed) WidgetState.pressed,
      },
      shape: shape,
      ring: false,
      tintColor: chosen ? t.colors.onCaption : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: comicTargetOf(context)),
        child: ComicStateDecoration(
          decoration: ShapeDecoration(
            shape: shape.copyWith(
              side: comicDisabledRowSide(t, look.at(states)) ?? shape.side,
            ),
            color: chosen ? t.colors.caption : t.colors.card,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(start, 12, 12, 12),
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: Row(
                children: [
                  if (icon case final icon?) ...[
                    ComicGlyphBox(icon, size: look.iconSize ?? 20),
                    const SizedBox(width: ComicSpace.close),
                  ],
                  Expanded(
                    child: ComicCapLabel(
                      child: comicText(label, t.type.body.copyWith(color: ink)),
                    ),
                  ),
                  // The value's mark beside its fill, so it reads without its colour too.
                  if (chosen) ...[
                    const SizedBox(width: ComicSpace.close),
                    ExcludeSemantics(
                      child: ComicGlyph(
                        RawGlyph.check,
                        size: look.iconSize ?? 20,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Rows stand edge to edge, so the keys' row pops inside itself: a hard print along its bottom and end, as a tree's
    // row does. On the chosen row's yellow a band of the card's colour keeps it apart.
    return Stack(
      children: [
        face,
        Positioned.fill(
          child: ComicPopInside(
            child: ComicHighlight(
              states: keyed
                  ? const {WidgetState.focused}
                  : const <WidgetState>{},
              shape: shape,
              tint: false,
              ringGap: t.colors.card,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}
