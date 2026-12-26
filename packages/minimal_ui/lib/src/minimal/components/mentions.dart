/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a panel at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/searching.dart';
import '../helpers/styled.dart';
import '../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a panel at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, on a tint: one
/// Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// MinimalMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: MinimalTextArea(labelText: 'Comment', controller: comment))
/// ```
class MinimalMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const MinimalMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour, made to read on its own tint; null: the accent.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// The panel's style, over `components.mentions` and `components.menu`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  // The panel's width at the reader's normal text size.
  static const double _width = 280;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final own = t.components.mentions;
    final panel = style == null
        ? own
        : own == null
        ? style
        : own.merge(style);
    Color tint(RawMention mention) => switch (colorOf?.call(mention)) {
      null => Color.alphaBlend(t.primarySubtle, t.card),
      final given => Color.lerp(
        t.card,
        given,
        t.isLightAppearance ? .12 : .24,
      )!,
    };
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          colorOf?.call(mention) ?? t.primaryText,
          on: [tint(mention)],
          ratio: 4.5,
        ),
        fontWeight: FontWeight.w500,
      ),
      pieceDecoration: (mention) =>
          minimalFrame(t.shapes.mark, fill: tint(mention)),
      surfaceBuilder: (context, list) => MinimalKitPanel(
        style: panel,
        padding: const EdgeInsets.all(MinimalSpacing.s4),
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * MinimalSpacing.s12,
        ),
        child: list,
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          MinimalSpacing.s8,
          MinimalSpacing.s4,
          MinimalSpacing.s8,
          MinimalSpacing.s4,
        ),
        child: Text(label, style: t.caption.c(t.mutedForeground)),
      ),
      loadingBuilder: minimalSearching,
      errorBuilder: (context, failed) =>
          minimalSearchFailed(context, failed, style: panel),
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// A row of the panel: what leads it, its name and what is said under it, and a
// chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states, this.style);

  final RawMentionOption option;
  final Set<WidgetState> states;
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final subtitle = option.subtitle;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minimalTapTargetHeight(context)),
      child: MinimalKitRow(
        states: states,
        style: style,
        leading: option.leading,
        trailing: option.isList
            ? MinimalGlyph(
                RawGlyph.chevronEnd,
                size: MinimalIconSize.i16,
                color: t.textTertiary,
              )
            : null,
        label: subtitle == null
            ? Text(option.title)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title),
                  Text(subtitle, style: t.caption.c(t.mutedForeground)),
                ],
              ),
      ),
    );
  }
}
