/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a list at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/search_lines.dart';
import 'select.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes
/// it for this word. What is chosen is one piece of the text, a small
/// light key with its words in its colour: one Backspace takes it, and it is copied
/// as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces,
/// with their places in the text.
///
/// ```dart
/// KeycapMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: const KeycapTextField(labelText: 'Comment'))
/// ```
class KeycapMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const KeycapMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour, for one kind of mention from another; null: the accent's.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// This part's style, over [KeycapThemeData.mentionsStyle]: `fill`, `foreground` and
  /// `textStyle`, for the list. Under it, [KeycapThemeData.menuStyle].
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layer = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.accentText,
        fontWeight: FontWeight.w500,
      ),
      // A small light key, its front edge under it.
      pieceDecoration: (mention) => BoxDecoration(
        color: c.alpha.top,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        boxShadow: [
          BoxShadow(color: c.alpha.front, offset: const Offset(0, 1.5)),
        ],
      ),
      highlightFollowsPointer: true,
      surfaceBuilder: (context, list) => KeycapMenuLayer(
        style: layer,
        child: SizedBox(
          width: math.min(
            MediaQuery.textScalerOf(context).scale(_width),
            MediaQuery.sizeOf(context).width - 2 * KeycapSpacing.regular,
          ),
          child: KeycapMenuPanel(scroll: false, child: list),
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          KeycapSpacing.medium,
          KeycapSpacing.small,
          KeycapSpacing.medium,
          KeycapSpacing.tight,
        ),
        child: keycapText(
          Text(label),
          style: theme.textTheme.secondary.copyWith(
            color: c.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      loadingBuilder: keycapSearching,
      errorBuilder: keycapSearchFailed,
      optionBuilder: (context, option, states) => KeycapMenuRow(
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered),
        height: option.subtitle == null
            ? 40
            : KeycapMetrics.grown(context, 56, theme.textTheme.secondary),
        leading: option.leading,
        trailing: option.isList
            ? keycapGlyph(context, RawGlyph.chevronEnd, size: 16)
            : null,
        label: option.subtitle == null
            ? Text(option.title)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title),
                  Text(
                    option.subtitle!,
                    style: theme.textTheme.secondary.copyWith(
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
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
      ..add(
        ObjectFlagProperty<Color Function(RawMention mention)>.has(
          'colorOf',
          colorOf,
        ),
      )
      ..add(
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the list is at the reader's normal text size.
const double _width = 300;
