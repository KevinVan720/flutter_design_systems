/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a list at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'glyphs.dart';
import 'parts/caps.dart';
import 'parts/common.dart';
import 'parts/list_lines.dart';
import 'theme.dart';
import 'tokens.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes
/// it for this word. What is chosen is one piece of the text, framed in its colour:
/// one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces,
/// with their places in the text.
///
/// ```dart
/// RetroDesktopMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: RetroDesktopTextField(labelText: 'Comment', controller: comment))
/// ```
class RetroDesktopMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const RetroDesktopMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour; null: the highlight's.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// Its list's style, over [RetroDesktopThemeData.mentionsTheme] and
  /// [RetroDesktopThemeData.menuTheme].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final RetroDesktopStyle? style;

  // The list's width at the reader's normal text size.
  static const double _width = 280;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    // In dark mode the lighter tone, a link's.
    final own = c.brightness == Brightness.dark ? c.highlight : c.highlightDark;
    Color ink(RawMention mention) => colorOf?.call(mention) ?? own;
    Color paper(RawMention mention) => Color.lerp(c.paper, ink(mention), .12)!;
    return RawMentions(
      triggers: triggers,
      // One lit row, as in every list of the look: the pointer moves it and
      // the keys go on from there.
      highlightFollowsPointer: true,
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          ink(mention),
          on: [paper(mention)],
          ratio: 4.5,
        ),
      ),
      // A word framed by hand, as a field of a letter is.
      pieceDecoration: (mention) => BoxDecoration(
        color: paper(mention),
        border: Border.all(
          color: ink(mention).withValues(alpha: .55),
          width: t.strokes.hairline,
        ),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * RetroDesktopSpacing.s16,
        ),
        child: retroDesktopPanel(
          context,
          style: style,
          component: t.mentionsTheme.over(t.menuTheme),
          padding: const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s4),
          child: list,
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          RetroDesktopSpacing.s8 * t.density.horizontal,
          RetroDesktopSpacing.s4,
          RetroDesktopSpacing.s8,
          RetroDesktopSpacing.s4,
        ),
        child: Text(
          label,
          style: t.textTheme.caption.copyWith(color: c.textSecondary),
        ),
      ),
      loadingBuilder: retroDesktopSearching,
      errorBuilder: retroDesktopSearchFailed,
      optionBuilder: (context, option, states) =>
          _Line(option: option, states: states),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('triggers', [
          for (final trigger in triggers) trigger.sign,
        ]),
      )
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A line of the list: what leads it, its name, what is said under it, and an
// arrow where it opens a list of its own. The chosen one stands in the
// highlight from edge to edge.
class _Line extends StatelessWidget {
  const _Line({required this.option, required this.states});

  final RawMentionOption option;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.pressed);
    final said = option.subtitle;
    return retroDesktopHighlightRow(
      context,
      highlighted: lit,
      shape: const RoundedRectangleBorder(),
      padding: retroDesktopOptionPadding(t)
          .add(EdgeInsets.symmetric(vertical: said == null ? 0 : -2)),
      child: Row(
        spacing: RetroDesktopSpacing.s8,
        children: [
          ?option.leading,
          Expanded(
            child: said == null
                ? RetroDesktopCaps(Text(option.title))
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.title),
                      Text(
                        said,
                        style: t.textTheme.caption.copyWith(
                          color: lit
                              ? t.colors.onHighlight
                              : t.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
          ),
          if (option.isList)
            const RetroDesktopGlyph(RawGlyph.chevronEnd, size: 14),
        ],
      ),
    );
  }
}
