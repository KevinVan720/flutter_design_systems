import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart' show cornerOf;
import '../material/relief.dart';
import '../theme/bands.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'field.dart';
import 'searching.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a plate at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, dyed in its colour:
/// one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// PolariscopeMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: PolariscopeTextField(label: 'Comment', controller: comment))
/// ```
///
/// {@category Inputs}
class PolariscopeMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const PolariscopeMentions({
    super.key,
    required this.triggers,
    this.colorOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The ink a piece is written in; null: the theme's info ink.
  final Color Function(RawMention mention)? colorOf;

  /// The list's style over [PolariscopeThemeData.mentionsStyle]:
  /// `backgroundColor` (its plate), `foregroundColor` and `textStyle` (its
  /// words), `borderRadius`, and its own light ([PolariscopeBands.asStyle],
  /// [PolariscopeEffects.asStyle]).
  final PolariscopeStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 296;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    Color colour(RawMention mention) =>
        colorOf?.call(mention) ?? theme.colors.info;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      pieceStyle: (mention) => TextStyle(
        color: colour(mention),
        fontVariations: const [FontVariation.weight(560)],
      ),
      pieceDecoration: (mention) => BoxDecoration(
        color: colour(mention).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(
          cornerOf(PolariscopeTheme.of(context), 5),
        ),
      ),
      // The typeface's spaces are narrow: some of each stays clear.
      piecePadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: PolariscopeMenuSurface(
          style: style?.merge(theme.mentionsStyle) ?? theme.mentionsStyle,
          child: Padding(padding: const EdgeInsets.all(5), child: list),
        ),
      ),
      headerBuilder: (context, label) {
        final own = PolariscopeTheme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: ReliefText(
            label,
            style: own.textTheme.caption.copyWith(color: own.colors.inkSoft),
          ),
        );
      },
      loadingBuilder: polariscopeSearching,
      errorBuilder: polariscopeSearchFailed,
      optionBuilder: (context, option, states) => PolariscopeMenuItem(
        label: option.title,
        labelWidget: switch (option.subtitle) {
          null => null,
          final second => _TwoLines(option.title, second),
        },
        states: states,
        icon: option.leading,
        submenu: option.isList,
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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// An option's words over its second line.
class _TwoLines extends StatelessWidget {
  const _TwoLines(this.title, this.subtitle);

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReliefText(title),
        ReliefText(
          subtitle,
          style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
        ),
      ],
    );
  }
}
