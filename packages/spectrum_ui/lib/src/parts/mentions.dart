import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'menu.dart';
import 'option_views.dart';

export 'package:ui_core/ui_core.dart'
    show RawMention, RawMentionOption, RawMentionTrigger, RawMentionsController;

/// Mentions and commands in the text field in [child]: people after `@`,
/// something to insert after `/`.
///
/// Typing one of the [triggers]' signs opens a list at that line. Typing on
/// narrows it; the arrow keys and Enter, Tab or a press choose, Escape closes it
/// for this word. What is chosen is one piece of the text, a small one on a
/// ground of its own: one Backspace takes it, and it is copied as its words.
///
/// Give the field a [RawMentionsController]: its `mentions` are the pieces, with
/// their places in the text.
///
/// ```dart
/// SpectrumMentions(
///   triggers: const [
///     RawMentionTrigger(
///       '@',
///       label: 'People',
///       options: [RawMentionOption('@Ada Lovelace')],
///     ),
///   ],
///   child: SpectrumTextField(labelText: 'Comment', controller: comment),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumMentions extends StatelessWidget {
  /// Mentions for the field in [child].
  const SpectrumMentions({
    super.key,
    required this.triggers,
    this.hueOf,
    this.style,
    required this.child,
  });

  /// The signs, and what each offers.
  final List<RawMentionTrigger> triggers;

  /// The hue of a piece, to tell people from commands; grey when null.
  final SpectrumHue? Function(RawMention mention)? hueOf;

  /// The look of the list over [SpectrumThemeData.menuStyle]: the face, the
  /// words and the icons.
  final SpectrumStyle? style;

  /// Holds the field.
  final Widget child;

  // The list's width at the reader's normal text size.
  static const double _wide = 300;

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final c = theme.colors;
    return RawMentions(
      triggers: triggers,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      gap: 8,
      pieceStyle: (mention) => TextStyle(color: c.body),
      piecePadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      pieceDecoration: (mention) => _pieceOf(c, hueOf?.call(mention)),
      surfaceBuilder: (context, list) => SizedBox(
        width: math.min(
          MediaQuery.textScalerOf(context).scale(_wide),
          MediaQuery.sizeOf(context).width - 32,
        ),
        child: SpectrumOptionsPiece(style: style, child: list),
      ),
      headerBuilder: (context, label) =>
          SpectrumMenuHeader(label, size: SpectrumSize.m),
      loadingBuilder: spectrumOptionsLoading,
      errorBuilder: (context, error) =>
          spectrumOptionsFailed(context, error, style: style),
      optionBuilder: (context, option, states) => SpectrumMenuRow(
        label: Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        description: option.subtitle,
        states: states,
        style: style,
        size: SpectrumSize.m,
        leading: option.leading,
        columns: SpectrumMenuColumns(icons: option.leading != null),
        isRingInside: true,
        trailing: option.isList ? const SpectrumMenuBeside() : null,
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
      ..add(ObjectFlagProperty.has('hueOf', hueOf))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The ground of a piece.
Decoration _pieceOf(SpectrumColors c, SpectrumHue? hue) => ShapeDecoration(
  shape: StadiumBorder(side: BorderSide(color: c.body.withValues(alpha: 0.1))),
  color: hue == null ? c.body.withValues(alpha: 0.1) : c.subtle(c.palette[hue]),
);
