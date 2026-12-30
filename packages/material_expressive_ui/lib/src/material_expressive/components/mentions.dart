/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a list at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../glyphs.dart';
import '../parts/state_container.dart';
import '../parts/style_layers.dart';
import '../spacing.dart';
import '../theme.dart';
import 'loading.dart';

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
/// ExpressiveMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: ExpressiveTextArea(semanticLabel: 'Comment', controller: comment))
/// ```
class ExpressiveMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const ExpressiveMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// A piece's colour, made to read on its own tint; null: the primary.
  final Color Function(RawMention mention)? colorOf;

  /// Holds the field.
  final Widget child;

  /// The list's style, over [ExpressiveThemeData.mentionsTheme] and
  /// [ExpressiveThemeData.menuTheme].
  ///
  /// Doesn't use `overlayColor`, `minimumSize`, `iconSize`, `iconColor`, `maximumSize`, `fixedSize`, `alignment`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  // The list's width at the reader's normal text size.
  static const double _width = 300;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final look = t.menuTheme.layeredUnder(t.mentionsTheme.layeredUnder(style));
    Color ink(RawMention mention) => colorOf?.call(mention) ?? c.primary;
    Color tint(RawMention mention) => colorOf == null
        ? c.primaryContainer
        : Color.lerp(
            c.surfaceContainerHighest,
            ink(mention),
            t.brightness == Brightness.dark ? .24 : .16,
          )!;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: RawPalette.readableTone(
          colorOf == null ? c.onPrimaryContainer : ink(mention),
          on: [tint(mention)],
          ratio: 4.5,
        ),
      ),
      pieceDecoration: (mention) =>
          ShapeDecoration(color: tint(mention), shape: t.shapes.small),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_width),
          MediaQuery.sizeOf(context).width - 2 * ExpressiveSpacing.s16,
        ),
        // A menu's surface.
        child: ExpressiveSurface(
          componentStyle: look,
          shape: t.shapes.large,
          color: c.surfaceContainerLow,
          contentColor: c.onSurface,
          padding: const EdgeInsets.all(ExpressiveSpacing.s4),
          shadowElevation: ExpressiveElevationLevel.level2,
          child: list,
        ),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          ExpressiveSpacing.s12,
          ExpressiveSpacing.s8,
          ExpressiveSpacing.s12,
          ExpressiveSpacing.s4,
        ),
        child: Text(
          label,
          style: t.type.labelLarge.copyWith(color: c.onSurfaceVariant),
        ),
      ),
      loadingBuilder: (context) => const Padding(
        padding: EdgeInsets.all(ExpressiveSpacing.s8),
        child: Center(heightFactor: 1, child: ExpressiveLoadingIndicator()),
      ),
      errorBuilder: (context, failure) {
        final words = RawWidgetsLocalizations.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The list's own node says it as it appears.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(ExpressiveSpacing.s12),
                child: Text(
                  words.searchFailedMessage,
                  style: t.type.bodyMedium.copyWith(color: c.error),
                ),
              ),
            ),
            ExcludeFocus(
              child: RawButton(
                onPressed: failure.retry,
                semanticLabel: words.retryButtonLabel,
                builder: (context, states, _) => _Row(
                  states: {...states, if (failure.focused) WidgetState.focused},
                  look: look,
                  child: Text(words.retryButtonLabel),
                ),
              ),
            ),
          ],
        );
      },
      optionBuilder: (context, option, states) =>
          _Line(option: option, states: states, look: look),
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A row of the list, as a menu's: what leads it, its name and what is said
// under it, and a chevron where it opens a list of its own.
class _Line extends StatelessWidget {
  const _Line({required this.option, required this.states, required this.look});

  final RawMentionOption option;
  final Set<WidgetState> states;
  final ExpressiveComponentThemeData look;

  @override
  Widget build(BuildContext context) {
    final subtitle = option.subtitle;
    return _Row(
      states: states,
      look: look,
      leading: option.leading,
      trailing: option.isList
          ? const ExpressiveGlyph(RawGlyph.chevronEnd)
          : null,
      child: subtitle == null
          ? Text(option.title)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.title),
                Text(subtitle, style: context.expressiveTheme.type.bodySmall),
              ],
            ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.states,
    required this.look,
    this.leading,
    this.trailing,
    required this.child,
  });

  final Set<WidgetState> states;
  final ExpressiveComponentThemeData look;
  final Widget? leading, trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    // The row the arrow keys are on is a menu's chosen one: its container and
    // tighter corners.
    final reached =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.selected);
    final ink = reached
        ? c.onTertiaryContainer
        : look.foregroundColor?.resolve(states) ?? c.onSurface;
    return ExpressiveStateContainer(
      states: states.intersection(const {
        WidgetState.hovered,
        WidgetState.pressed,
      }),
      shape: reached ? t.shapes.medium : t.shapes.small,
      color: reached ? c.tertiaryContainer : c.tertiaryContainer.withAlpha(0),
      contentColor: ink,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: RawTapTargets.of(context).sizeOn().height,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ExpressiveSpacing.s12,
            vertical: ExpressiveSpacing.s6,
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              size: 20,
              color: reached ? ink : c.onSurfaceVariant,
            ),
            child: DefaultTextStyle.merge(
              style: t.type.labelLarge
                  .merge(look.textStyle?.resolve(states))
                  .copyWith(color: ink),
              child: Row(
                spacing: ExpressiveSpacing.s12,
                children: [
                  ?leading,
                  Expanded(child: child),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
