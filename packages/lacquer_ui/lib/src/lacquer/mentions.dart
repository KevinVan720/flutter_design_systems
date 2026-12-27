/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a panel at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'plate.dart';
import 'searching.dart';
import 'text_field.dart' show LacquerMenuPanel, LacquerMenuRow;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a lacquer panel at that line. Typing
/// on narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, set in a colour of its
/// own over a line of it: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// LacquerMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: LacquerTextField(labelText: 'Comment', controller: comment))
/// ```
class LacquerMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const LacquerMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The colour a piece is set in; null: the theme's brass for text.
  final Color Function(RawMention mention)? colorOf;

  /// Overrides, over [LacquerThemeData.mentionsStyle] and then
  /// [LacquerThemeData.menuStyle]: the panel's `fill`, `side`, outline and
  /// `shadows`; its rows' `foreground`, `iconColor` and `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final LacquerStyle? style;

  /// Holds the field.
  final Widget child;

  // The panel's width at the reader's normal text size.
  static const double _width = 296;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final over = lacquerStyleOver(style, theme.mentionsStyle);
    // A row's own share of the style: its outline and its size are the panel's.
    final row = over == null
        ? null
        : LacquerStyle(
            foregroundColor: over.foregroundColor,
            iconColor: over.iconColor,
            textStyle: over.textStyle,
            iconSize: over.iconSize,
          );
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.accent,
        fontWeight: FontWeight.w500,
      ),
      pieceDecoration: (mention) {
        final color = colorOf?.call(mention) ?? c.accent;
        return BoxDecoration(
          color: color.withValues(alpha: 0.12),
          border: Border(
            bottom: BorderSide(color: color, width: theme.stroke),
          ),
        );
      },
      // The typeface's spaces are narrow: some of each stays clear.
      piecePadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * LacquerSpacing.regular,
        ),
        child: LacquerMenuPanel(style: over, child: list),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, LacquerSpacing.small),
        child: lacquerText(
          Text(label),
          caps: true,
          style: theme.textTheme.label,
        ),
      ),
      loadingBuilder: lacquerSearching,
      errorBuilder: lacquerSearchFailed,
      optionBuilder: (context, option, states) => LacquerMenuRow(
        label: option.subtitle == null
            ? Text(option.title)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title),
                  Text(option.subtitle!, style: theme.textTheme.secondary),
                ],
              ),
        leading: option.leading,
        trailing: option.isList
            ? lacquerGlyph(
                context,
                RawGlyph.chevronEnd,
                size: 16,
                color: c.textMuted,
              )
            : null,
        // What Enter takes always shows, whatever opened the list.
        highlighted: states.contains(WidgetState.focused),
        hovered: states.contains(WidgetState.hovered),
        style: row,
      ),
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
      ..add(ObjectFlagProperty.has('colorOf', colorOf))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
