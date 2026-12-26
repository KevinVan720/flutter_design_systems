/// Mentions and commands in a text field: people after `@`, something to insert
/// after `/`, chosen from a list at the caret's line.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'display.dart' show CarbonSpinner;
import 'icons.dart';
import 'layer.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'theme.dart';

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
/// CarbonMentions(triggers: const [RawMentionTrigger('@', label: 'People', options: [RawMentionOption('@Ada Lovelace')])], child: CarbonTextField(labelText: 'Comment', maxLines: 3, controller: comment))
/// ```
///
/// {@category Forms}
class CarbonMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const CarbonMentions({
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

  /// The panel's style, over [CarbonThemeData.mentionsStyle] and [CarbonThemeData.menuStyle].
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `textStyle`, `iconSize` and `shadows`.
  final CarbonStyle? style;

  // The list's width at the reader's normal text size.
  static const double _width = 288;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.mentionsStyle, theme.menuStyle];
    final layered = RawStyleOf(layers, const {});
    // A piece's plane and words: the blue tag's, or the app's own colour made
    // light on the layer it lies on.
    Color plane(RawMention mention) => switch (colorOf?.call(mention)) {
      null => c.tagBackgroundBlue,
      final given => CarbonColors.mix(
        given,
        c.brightness == Brightness.dark ? .32 : .16,
        CarbonLayer.nextOf(context),
      ),
    };
    Widget line(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CarbonSpacing.spacing05,
        vertical: CarbonSpacing.spacing03,
      ),
      child: child,
    );
    final quiet = theme.textTheme.bodyCompact01.copyWith(
      color: c.textSecondary,
    );
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: false,
      pieceStyle: (mention) => TextStyle(
        color: switch (colorOf?.call(mention)) {
          null => c.tagColorBlue,
          final given => RawPalette.readableTone(
            given,
            on: [plane(mention)],
            ratio: 4.5,
          ),
        },
      ),
      // Carbon's inline snippet: a plane behind the words, its corners 4.
      pieceDecoration: (mention) => BoxDecoration(
        color: plane(mention),
        borderRadius: BorderRadius.circular(4),
      ),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          carbonRem(context, _width),
          MediaQuery.sizeOf(context).width - 2 * CarbonSpacing.spacing05,
        ),
        child: CarbonPanel(style: layered, child: list),
      ),
      headerBuilder: (context, label) => Padding(
        padding: const EdgeInsets.fromLTRB(
          CarbonSpacing.spacing05,
          CarbonSpacing.spacing03,
          CarbonSpacing.spacing05,
          CarbonSpacing.spacing02,
        ),
        child: Text(
          label,
          style: theme.textTheme.headingCompact01.copyWith(
            color: c.textSecondary,
          ),
        ),
      ),
      loadingBuilder: (context) => line(
        Row(
          spacing: CarbonSpacing.spacing04,
          children: [
            const CarbonSpinner(size: 16),
            Flexible(child: Text(words.loadingLabel, style: quiet)),
          ],
        ),
      ),
      errorBuilder: (context, failure) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list says it as it appears; the row would say it twice.
          ExcludeSemantics(
            child: line(Text(words.searchFailedMessage, style: quiet)),
          ),
          ExcludeFocus(
            child: RawButton(
              onPressed: failure.retry,
              semanticLabel: words.retryButtonLabel,
              builder: (context, states, _) => CarbonMenuRow(
                styles: layers,
                label: words.retryButtonLabel,
                highlighted: failure.focused,
                hovered: states.contains(WidgetState.hovered),
              ),
            ),
          ),
        ],
      ),
      optionBuilder: (context, option, states) => CarbonMenuRow(
        styles: layers,
        label: option.title,
        // The row the arrow keys are on; the pointer's is fainter.
        highlighted:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.selected),
        hovered: states.contains(WidgetState.hovered),
        leading: option.leading,
        trailing: option.isList
            ? carbonGlyph(
                context,
                RawGlyph.chevronEnd,
                size: 16,
                color: c.iconSecondary,
              )
            : null,
        content: option.subtitle == null
            ? Text(option.title)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title),
                  Text(
                    option.subtitle!,
                    style: theme.textTheme.helperText01.copyWith(
                      color: c.textSecondary,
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
