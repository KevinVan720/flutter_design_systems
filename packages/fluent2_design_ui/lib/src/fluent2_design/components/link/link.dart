import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';

/// The colour of a [Fluent2Link].
enum Fluent2LinkAppearance {
  /// The brand colour.
  brand,

  /// The second text colour.
  subtle,
}

/// A text link. It is underlined while hovered or pressed; set [inline] for a link in a sentence, which is always
/// underlined. A null [onPressed] disables it.
///
/// ```dart
/// Fluent2Link(Text('Open the brief'), onPressed: openBrief)
/// ```
class Fluent2Link extends StatelessWidget {
  /// A link with [text].
  const Fluent2Link(
    this.text, {
    required this.onPressed,
    this.appearance = Fluent2LinkAppearance.brand,
    this.inline = false,
    this.style,
    this.maxLines,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The text.
  final Widget text;

  /// Called when pressed; null disables the link.
  final VoidCallback? onPressed;

  /// The colour: brand or subtle.
  final Fluent2LinkAppearance appearance;

  /// Whether it is in a sentence. It is then always underlined and has no larger tap area.
  final bool inline;

  /// The text style; [Fluent2ThemeData.body1] when null. For a link in a sentence, pass the sentence's style.
  final TextStyle? style;

  /// The most lines; no limit when null.
  final int? maxLines;

  /// The name for a screen reader; [text] when null.
  final String? semanticLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final subtle = appearance == Fluent2LinkAppearance.subtle;
    final live = onPressed != null;
    final tap = onPressed;
    // Inside a sentence (a WidgetSpan of a paragraph) the link is a run of
    // its words: the sentence scales it with the reader's text size, so it
    // takes no scale of its own, and it stands no taller than the line (a
    // touch target there would open a gap in the paragraph, as Flutter's
    // own inline links stand no taller either).
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = Fluent2Pressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: tap,
      padded: !inSentence,
      role: Fluent2PressRole.link,
      radius: t.radiusSmall,
      semanticLabel: semanticLabel ?? fluent2PlainText(text),
      builder: (context, states) {
        final press = states.press;
        final ink = !live
            ? c.neutralForegroundDisabled
            : subtle
            ? press.pick(
                c.neutralForeground2Link,
                c.neutralForeground2LinkHover,
                c.neutralForeground2LinkPressed,
              )
            : press.pick(
                c.brandForegroundLink,
                c.brandForegroundLinkHover,
                c.brandForegroundLinkPressed,
              );
        final under =
            live &&
            (inline ||
                press == Fluent2Press.hover ||
                press == Fluent2Press.pressed);
        final words = fluent2Text(
          text,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: (style ?? t.body1).copyWith(
            color: ink,
            decoration: under ? TextDecoration.underline : null,
            decorationColor: ink,
            decorationThickness: 1,
          ),
        );
        return inSentence ? MediaQuery.withNoTextScaling(child: words) : words;
      },
    );
    // A disabled link takes no taps, so it lends no slop over a neighbour.
    return inline || !live
        ? link
        : RawTapTargetPadding(
            minSize: Fluent2Layout.minTapTargetOf(context),
            child: link,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(fluent2WidgetProperty('text', text))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        EnumProperty<Fluent2LinkAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2LinkAppearance.brand,
        ),
      )
      ..add(FlagProperty('inline', value: inline, ifTrue: 'inline'))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}
