import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'searching.dart';
import 'select.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, in the accent on a pale
/// tint of it: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// HyperMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: HyperTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class HyperMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const HyperMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The colour of a piece, to tell people from commands; null: the accent.
  final Color Function(RawMention mention)? colorOf;

  /// The look of the list and the accent of the pieces over
  /// [HyperThemeData.mentionsStyle], and that over
  /// [HyperThemeData.menuStyle]: the feel, the face, the words and the
  /// icons.
  final HyperStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 300;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    final part = HyperPart(context, [own], const {});
    final c = part.colors;
    Color colorOf(RawMention mention) =>
        this.colorOf?.call(mention) ?? part.accent;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: 10,
      pieceStyle: (mention) => TextStyle(color: colorOf(mention)),
      piecePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      pieceDecoration: (mention) => BoxDecoration(
        color: colorOf(mention).withValues(alpha: c.isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(part.feel.corners == 0 ? 0 : 7),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) => HyperMenuPanel(
            animation: RawMentions.placeOf(context)?.animation,
            style: own,
            child: Padding(padding: const EdgeInsets.all(6), child: list),
          ),
        ),
      ),
      headerBuilder: (context, label) {
        final theme = HyperTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Text(
            label,
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: hyperSearching,
      errorBuilder: hyperSearchFailed,
      optionBuilder: (context, option, states) => HyperMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        leading: option.leading,
        trailing: option.isList
            ? IconTheme.merge(
                data: const IconThemeData(size: 16),
                child: HyperTheme.glyph(context, RawGlyph.chevronEnd),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// An option's words over their second line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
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
