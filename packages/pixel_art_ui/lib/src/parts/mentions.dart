import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../icons/icons.dart';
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
/// Typing one of the [triggers]' signs unrolls a menu's window at that line.
/// Typing on narrows it; the arrow keys and Enter, Tab or a press choose, Escape
/// closes it for this word. What is chosen is one piece of the text, on a block
/// of its colour: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// PixelMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: PixelTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Forms}
class PixelMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const PixelMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The colour a piece is written in; null: a link's.
  final Color Function(RawMention mention)? colorOf;

  /// Overrides, over [PixelThemeData.mentionsStyle] and
  /// [PixelThemeData.menuStyle], for the list: its window
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its frame
  /// (`sideColor`), the words (`foregroundColor`) and the lit row's face
  /// (`overlayColor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `overlayColor`,
  /// `sideColor` and `slots`.
  final PixelStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 300;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final c = theme.colors;
    final look = style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle;
    Color colour(RawMention mention) => colorOf?.call(mention) ?? c.linkText;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      pieceStyle: (mention) => TextStyle(color: colour(mention)),
      // A step of the well's own colour, never a veil over it.
      pieceDecoration: (mention) => BoxDecoration(
        color: Color.lerp(c.well.face, colour(mention), c.isDark ? .24 : .16),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: grid.floorExtent(
          math.min(
            _wide * PixelTheme.textScaleOf(context),
            MediaQuery.sizeOf(context).width - 32,
          ),
        ),
        child: Builder(
          builder: (context) => PixelMenuWindow(
            animation: RawMentions.placeOf(context)?.animation,
            style: look,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: grid.art(3)),
              child: list,
            ),
          ),
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: EdgeInsets.fromLTRB(
          grid.art(6),
          grid.art(3),
          grid.art(6),
          grid.art(2),
        ),
        child: pixelLabel(
          Text(label),
          style: theme.textTheme.caption,
          color: c.textMuted,
        ),
      ),
      loadingBuilder: pixelSearching,
      errorBuilder: (context, error) =>
          pixelSearchFailed(context, error, style: look),
      optionBuilder: (context, option, states) => PixelMenuRow(
        label: _Option(option),
        states: states,
        trailing: option.isList
            ? PixelIcon(PixelIcons.chevronEnd, color: c.textMuted)
            : null,
        style: look,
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
      ..add(DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null))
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
    final theme = PixelTheme.of(context);
    final second = option.subtitle;
    final sign = option.leading;
    return Row(
      children: [
        if (sign != null) ...[sign, const PixelGapX(4)],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PixelText(
                option.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (second != null)
                PixelText(
                  second,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.caption.copyWith(
                    color: theme.colors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
