import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';
import 'menu.dart';
import 'searching.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs builds a panel of light at that line.
/// Typing on narrows it; the arrow keys and Enter, Tab or a press choose, Escape
/// closes it for this word. What is chosen is one piece of the text, in light of
/// its colour: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// HologramMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: HologramTextField(labelText: 'Comment', controller: comment))
/// ```
///
/// {@category Inputs}
class HologramMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const HologramMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The light a piece is written in; null: the theme's.
  final Color Function(RawMention mention)? colorOf;

  /// The list's style over [HologramThemeData.mentionsStyle], and that over
  /// [HologramThemeData.menuStyle]: `sideColor` (its light),
  /// `foregroundColor` and `textStyle` (its words), `borderRadius`.
  final RawStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 296;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    Color colour(RawMention mention) =>
        colorOf?.call(mention) ?? theme.colors.light;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      pieceStyle: (mention) => TextStyle(
        color: colour(mention),
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation.weight(600)],
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: colour(mention).withValues(alpha: theme.isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.all(
          Radius.circular(hologramCorner(theme, 4)),
        ),
        // Its own emitter: the light rises from its foot.
        border: Border(
          bottom: BorderSide(color: colour(mention).withValues(alpha: 0.7)),
        ),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: Builder(
          builder: (context) {
            final place = RawMentions.placeOf(context);
            return HologramPanel(
              animation: place?.animation,
              buildDown: place?.side != RawPopoverSide.above,
              style: own,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: list,
              ),
            );
          },
        ),
      ),
      headerBuilder: (context, label) {
        final theme = HologramTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          child: Text(
            label,
            style: theme.textTheme.caption.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
        );
      },
      loadingBuilder: hologramSearching,
      errorBuilder: hologramSearchFailed,
      optionBuilder: (context, option, states) => HologramMenuRow(
        label: _Option(option),
        states: states,
        style: own,
        trailing: option.isList
            ? IconTheme.merge(
                data: IconThemeData(
                  color: theme.colors.inkMuted,
                  size: hologramGlyphSize(context, 16),
                ),
                child: HologramTheme.glyph(context, RawGlyph.chevronEnd),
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('child', child));
  }
}

// An option's sign or face at its own size, then its words over their second
// line.
class _Option extends StatelessWidget {
  const _Option(this.option);

  final RawMentionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final second = option.subtitle;
    final words = Column(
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
    final sign = option.leading;
    if (sign == null) return words;
    return Row(
      children: [
        IconTheme.merge(
          data: IconThemeData(
            color: theme.colors.inkMuted,
            size: hologramGlyphSize(context, 18),
          ),
          child: sign,
        ),
        const SizedBox(width: 10),
        Expanded(child: words),
      ],
    );
  }
}
