/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a list at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'menus.dart';
import 'select.dart';
import 'shared/glyphs.dart';
import 'shared/search_lines.dart';
import 'shared/slot.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes
/// it for this word. What is chosen is one piece of the text, printed on a
/// label in its colour: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces,
/// with their places in the text.
///
/// ```dart
/// ApplianceMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: const ApplianceTextField(labelText: 'Comment'))
/// ```
class ApplianceMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const ApplianceMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour, for one kind of mention from another; null: the signal's.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// This part's style, over [ApplianceThemeData.mentionsStyle]: `fill`, `foreground`,
  /// `textStyle`, `edge`, `side`, `shape`, `borderRadius` and `corners`, for the list.
  /// Under it, [ApplianceThemeData.menuStyle].
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    return RawMentions(
      triggers: triggers,
      pieceStyle: (mention) => TextStyle(
        color: colorOf?.call(mention) ?? c.signalText,
        fontWeight: FontWeight.w600,
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: (colorOf?.call(mention) ?? c.signal).withValues(alpha: .16),
        borderRadius: const BorderRadius.all(Radius.circular(3)),
      ),
      highlightFollowsPointer: true,
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * ApplianceSpacing.regular,
        ),
        child: ApplianceMenuPlate(scroll: false, style: own, child: list),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ApplianceSpacing.medium,
          ApplianceSpacing.small,
          ApplianceSpacing.medium,
          ApplianceSpacing.tight,
        ),
        child: applianceSlot(
          Text(label),
          theme.textTheme.legend.copyWith(color: c.textMuted),
          (words, style) => Text(words, style: style),
        ),
      ),
      loadingBuilder: applianceSearching,
      errorBuilder: applianceSearchFailed,
      optionBuilder: (context, option, states) => ApplianceMenuRow(
        style: own,
        // One of a list, as a suggestion under a field is.
        selected: false,
        states: states,
        leading: option.leading,
        trailing: option.isList
            ? applianceGlyph(context, RawGlyph.chevronEnd, size: 16)
            : null,
        label: option.subtitle == null
            ? Text(option.title)
            : Padding(
                // Two lines, with room over and under them.
                padding: const EdgeInsets.symmetric(
                  vertical: ApplianceSpacing.tight,
                ),
                child: Column(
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the list is at the reader's normal text size.
const double _width = 300;
