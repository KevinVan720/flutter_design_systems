import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/face.dart';
import '../../parts/menu_wake.dart';
import '../../parts/panel.dart';
import '../../parts/searching.dart';
import '../../parts/styled.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after @,
/// something to insert after /.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text: coloured on a round
/// tint, taken by one Backspace, copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// FrostedMentions(triggers: [RawMentionTrigger('@', label: 'People', options: people)], child: FrostedTextArea(labelText: 'Comment', controller: comment))
/// ```
class FrostedMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const FrostedMentions({
    super.key,
    required this.triggers,
    this.hueOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's hue, for its words and the tint under them; null: periwinkle.
  final FrostedHue Function(RawMention mention)? hueOf;

  /// Holds the field.
  final Widget child;

  /// The list's style, over the theme's `components.mentions`: its panel's
  /// fill, edge or side, outline, shadows, depth and space, its text and
  /// glyphs ([FrostedStyled.isSurface]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    FrostedLastInput.watch();
    final t = context.frostedTheme;
    FrostedHue hue(RawMention mention) =>
        hueOf?.call(mention) ?? t.hues.periwinkle;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      pieceStyle: (mention) =>
          TextStyle(color: hue(mention).foreground).semibold,
      pieceDecoration: (mention) => BoxDecoration(
        color: hue(mention).tint,
        borderRadius: BorderRadius.circular(
          t.corner(RawCorner.small, FrostedCorners.r6),
        ),
        border: Border.all(
          color: hue(mention).edge,
          width: FrostedChromeMetrics.outline,
        ),
      ),
      surfaceBuilder: (context, list) => FrostedStyled.surface(
        layers: [style, t.components.mentions],
        child: Builder(
          builder: (context) => FrostedPanel(
            width: math.min(
              MediaQuery.textScalerOf(context).scale(_width),
              MediaQuery.sizeOf(context).width - 2 * FrostedSpacing.s16,
            ),
            child: list,
          ),
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 7, 12, 4),
        child: Text(label, style: t.textTheme.labelSmall),
      ),
      loadingBuilder: frostedSearching,
      errorBuilder: frostedSearchFailed,
      optionBuilder: (context, option, states) => _Line(option, states),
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
      ..add(ObjectFlagProperty.has('hueOf', hueOf))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

const double _width = 290;

// A line of the list: what leads it, its name and what is said under it, and a
// chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line(this.option, this.states);

  final RawMentionOption option;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final held = states.contains(WidgetState.focused);
    final pressed = states.contains(WidgetState.pressed);
    final corner = BorderRadius.circular(
      t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
    );
    final nested = FrostedNested.of(context);
    return FrostedCleared(
      level: held ? 1 : 0,
      lit: held && FrostedLastInput.keyed ? 1 : 0,
      outline: nested ?? RoundedRectangleBorder(borderRadius: corner),
      inside: true,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: corner,
        shape: nested,
        color: pressed ? t.glass.tint : null,
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedChromeMetrics.menuItemInset,
          vertical: 5,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                math.max(
                  t.controlHeights.atDensity(t.density).medium,
                  FrostedBreakpoints.touchTargetOf(context),
                ) -
                10,
          ),
          child: Row(
            spacing: FrostedChromeMetrics.menuItemGap,
            children: [
              ?option.leading,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.link.c(t.colorScheme.textPrimary),
                    ),
                    if (option.subtitle case final subtitle?)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (option.isList)
                FrostedGlyph(
                  RawGlyph.chevronEnd,
                  size: FrostedChromeMetrics.menuItemGlyph,
                  color: t.colorScheme.textTertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
