/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a list at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/list_option.dart';
import '../../parts/menu_row.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, on a tint: one
/// Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// CivicMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: CivicTextArea(semanticLabel: 'Comment', controller: comment))
/// ```
class CivicMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const CivicMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour, made to read on its own tint; null: the action's.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// The list's style, over [CivicThemeData.mentionsStyle] and
  /// [CivicThemeData.menuStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle` and `shadows`.
  final CivicStyle? style;

  // The list's width at the reader's normal text size.
  static const double _width = 320;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final panel = style?.merge(t.mentionsStyle) ?? t.mentionsStyle;
    final width = math.min(
      MediaQuery.textScalerOf(context).scale(_width),
      MediaQuery.sizeOf(context).width - 2 * CivicSpacing.s16,
    );
    Color ink(RawMention mention) => colorOf?.call(mention) ?? t.action;
    Color tint(RawMention mention) => Color.alphaBlend(
      ink(mention).withValues(alpha: t.isDark ? .28 : .14),
      t.background,
    );
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      // As bold as a label, on a square-cut tint of the action's colour.
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          ink(mention),
          on: [tint(mention)],
          ratio: 4.5,
        ),
      ),
      pieceDecoration: (mention) => ShapeDecoration(
        color: tint(mention),
        shape: t.shapeScheme.corners.border(RawCorner.small),
      ),
      surfaceBuilder: (context, list) => CivicMenuPanel(
        style: panel,
        minWidth: width,
        maxWidth: width,
        child: list,
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          CivicSpacing.s16,
          CivicSpacing.s8,
          CivicSpacing.s16,
          CivicSpacing.s4,
        ),
        child: Text(
          label,
          style: text.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            color: t.textSecondary,
          ),
        ),
      ),
      // The words say it is looking: nothing spins.
      loadingBuilder: (context) =>
          _Note(RawWidgetsLocalizations.of(context).loadingLabel),
      errorBuilder: (context, failure) {
        final words = RawWidgetsLocalizations.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The list's own node says it as it appears.
            ExcludeSemantics(
              child: _Note(words.searchFailedMessage, color: t.danger),
            ),
            ExcludeFocus(
              child: RawButton(
                onPressed: failure.retry,
                semanticLabel: words.retryButtonLabel,
                builder: (context, states, _) => CivicListOption(
                  label: words.retryButtonLabel,
                  chosen: false,
                  hovered: states.contains(WidgetState.hovered),
                  pressed: states.contains(WidgetState.pressed),
                  focused: failure.focused,
                ),
              ),
            ),
          ],
        );
      },
      optionBuilder: (context, option, states) => _Line(option, states, panel),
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// A row of the list, as a menu's: what leads it, its name and what is said
// under it, and an arrow where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states, this.style);

  final RawMentionOption option;
  final Set<WidgetState> states;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // The row the arrow keys are on shows as the keyboard's anywhere.
    final reached =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.selected);
    final quiet = reached ? t.onFocus : t.textSecondary;
    final subtitle = option.subtitle;
    return CivicMenuRow(
      label: option.title,
      icon: option.leading,
      style: style,
      states: {...states, if (reached) WidgetState.focused},
      labelWidget: subtitle == null && !option.isList
          ? null
          : Row(
              spacing: CivicSpacing.s8,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option.title),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: context.civicText.bodySmall.copyWith(
                            color: quiet,
                          ),
                        ),
                    ],
                  ),
                ),
                if (option.isList)
                  CivicGlyph(RawGlyph.chevronEnd, size: 20, color: quiet),
              ],
            ),
    );
  }
}

// What the list says in place of its rows.
class _Note extends StatelessWidget {
  const _Note(this.words, {this.color});

  final String words;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: CivicSpacing.s16,
      vertical: CivicSpacing.s12,
    ),
    child: civicText(
      Text(words),
      context.civicText.body.copyWith(
        color: color ?? context.civicTheme.textSecondary,
      ),
    ),
  );
}
