import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'searching.dart';
import 'select.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, on a grey of its own:
/// one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// NothingMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: NothingTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class NothingMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const NothingMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a piece's words, to tell people from commands; null: the
  /// ink.
  final Color Function(RawMention mention)? colorOf;

  /// The look of the list over [NothingThemeData.mentionsStyle], and that over
  /// [NothingThemeData.menuStyle]: the piece, the words and the icons.
  final NothingStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 280;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final c = theme.colors;
    final round = theme.corners.control;
    return RawMentions(
      triggers: triggers,
      gap: 10,
      pieceStyle: (mention) =>
          TextStyle(color: colorOf?.call(mention) ?? c.ink),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      pieceDecoration: (mention) => BoxDecoration(
        color: c.ink.withValues(alpha: c.isDark ? 0.16 : 0.11),
        borderRadius: BorderRadius.circular(math.min(round, 7)),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => NothingMenuPanel(
            animation: RawMentions.placeOf(context)?.animation,
            alignment: AlignmentDirectional.topStart,
            style: own,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: list,
            ),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = NothingTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 4),
          child: Text(
            label,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: nothingSearching,
      errorBuilder: nothingSearchFailed,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      optionBuilder: (context, option, states) => NothingMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        leading: option.leading,
        trailing: option.isList
            ? IconTheme.merge(
                data: const IconThemeData(size: 20),
                child: NothingTheme.glyph(context, RawGlyph.chevronEnd),
              )
            : null,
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final second = option.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (second != null)
          Text(
            second,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
      ],
    );
  }
}
