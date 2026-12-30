/// A link in text.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'pressable.dart';

/// An underlined link in the accent colour, in the size of the text around it.
/// With a null [onPressed] it is plain grey text.
///
/// ```dart
/// MinimalLink(Text('Forgot password?'), onPressed: reset)
/// ```
class MinimalLink extends StatelessWidget {
  /// A link with the text [label].
  const MinimalLink(
    this.label, {
    super.key,
    this.onPressed,
    this.external = false,
    this.textStyle,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The text.
  final Widget label;

  /// Called when pressed; null disables the link.
  final VoidCallback? onPressed;

  /// Whether the link leaves the app, which adds a small arrow.
  final bool external;

  /// The text style to start from; [MinimalThemeData.body] when null.
  final TextStyle? textStyle;

  /// Its style, over [MinimalComponentThemes.link]. `shape` and `padding` are
  /// for the highlight while it is pressed.
  ///
  /// Uses `foregroundColor`, `iconColor`, `overlayColor`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final live = onPressed != null;
    final so = RawStyleOf(
      [style, t.components.link],
      {if (!live) WidgetState.disabled},
    );
    final ink =
        so.foregroundColor ?? (live ? t.primaryText : t.mutedForeground);
    final layered = so.textStyle;
    final own = textStyle ?? t.body;
    // The underline stands at half the ink at rest and firms to the whole
    // of it under the pointer (shadcn/ui's link answers with its underline).
    Widget words(Set<WidgetState> states) {
      final over = live && states.contains(WidgetState.hovered);
      final base = (layered == null ? own : own.merge(layered)).copyWith(
        color: ink,
        decoration: live ? TextDecoration.underline : TextDecoration.none,
        decorationColor: ink.withValues(alpha: over ? 1 : 0.5),
        decorationThickness: 1,
      );
      return so.sized(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: minimalText(label, style: base)),
            if (external) ...[
              const SizedBox.square(dimension: MinimalSpacing.s2),
              // Out and onward: it points up and to the line's end, so right
              // to left it mirrors.
              MinimalIcon(
                LucideIcons.arrowUpRightDir,
                size: so.iconSize ?? (base.fontSize ?? 14) * 0.95,
                color: so.iconColor ?? ink,
              ),
            ],
          ],
        ),
      );
    }

    // The link role rides the pressable's own node, the one that holds the
    // words, so a screen reader says "Terms, link". With no action the words
    // keep the room the target took, so switching it off moves nothing.
    final link = MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      // No action: plain words, not a dimmed control.
      onPressed: onPressed,
      link: true,
      shape: so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
      style: so.press,
      // A hair of air so the ring and the wash clear the words, reaching
      // past the words' box: the words themselves start where the line
      // does, flush with the text above and beside them.
      outset:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(horizontal: MinimalSpacing.s2),
      builder: (context, states) => words(states),
    );
    return live ? link : RawTapTargetPadding(child: link);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('external', value: external, ifTrue: 'external'))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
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
