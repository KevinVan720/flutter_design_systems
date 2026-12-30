import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/bar_actions.dart';
import '../helpers/face.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';
import 'pressable.dart';

/// How a [MinimalIconButton] looks.
enum MinimalIconButtonVariant {
  /// With a border, as in a top bar.
  outline,

  /// Only the icon.
  ghost,

  /// With a grey background.
  secondary,

  /// In the accent colour, for the one main action.
  primary,
}

/// A square button with an icon. Give it a [semanticLabel].
///
/// With [selected] it switches something on and off, as `IconButton.isSelected`
/// does.
///
/// ```dart
/// MinimalAppBar(title: 'Today', actions: [MinimalIconButton(Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search)])
/// ```
class MinimalIconButton extends StatelessWidget {
  /// A button with [icon].
  const MinimalIconButton(
    this.icon, {
    super.key,
    this.onPressed,
    this.variant,
    this.semanticLabel,
    this.size = MinimalButtonSize.medium,
    this.selected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The icon.
  final Widget icon;

  /// What the button does, as its name for a screen reader.
  final String? semanticLabel;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// How it looks. When null it is `outline` among a top bar's actions and
  /// `ghost` elsewhere.
  final MinimalIconButtonVariant? variant;

  /// Its width and height.
  final MinimalButtonSize size;

  /// Whether a button that switches something is on; null when it isn't one.
  final bool? selected;

  /// Its style, over [MinimalComponentThemes.iconButton].
  ///
  /// Doesn't use `padding` and `textStyle`.
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final variant =
        this.variant ??
        (MinimalBarActions.contains(context)
            ? MinimalIconButtonVariant.outline
            : MinimalIconButtonVariant.ghost);
    final on = selected ?? false;
    // Off, a toggle's glyph is muted in any register (the rest stay muted);
    // a plain action's glyph is the ink.
    final glyphInk = selected == false ? t.mutedForeground : t.foreground;
    final (tone, toneInk, border) = switch (variant) {
      // On is said in ink: the glyph goes from the muted ink to the full
      // one, and a bordered square's hairline turns to the ink. No tint.
      MinimalIconButtonVariant.outline => (
        t.background,
        glyphInk,
        on ? t.foreground : t.border,
      ),
      MinimalIconButtonVariant.ghost => (
        null,
        on ? t.foreground : t.mutedForeground,
        null,
      ),
      MinimalIconButtonVariant.secondary => (
        t.muted,
        glyphInk,
        on ? t.foreground : null,
      ),
      // The act to take wears the accent, as a primary button does; on,
      // it keeps it (it is already the loudest register).
      MinimalIconButtonVariant.primary => (
        t.primary,
        t.primaryForeground,
        null,
      ),
    };
    // Out of use, a filled square takes the muted fill and the ink, as a
    // button out of use does, and fades as one.
    final out = onPressed == null;
    final bg = out && tone != null ? t.muted : tone;
    final fg = out ? t.foreground : toneInk;
    final square = t.density.height(switch (size) {
      MinimalButtonSize.small => MinimalChromeMetrics.controlSm,
      MinimalButtonSize.medium => MinimalChromeMetrics.barControl,
      MinimalButtonSize.large => MinimalChromeMetrics.controlLg,
    });
    final layers = <MinimalStyle?>[style, t.components.iconButton];
    final rest = RawStyleOf(layers, const {});
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      // A control with no action is disabled.
      enabled: onPressed != null,
      semanticLabel: semanticLabel,
      selected: selected,
      style: rest.press,
      shape: rest.outline(t, RawCorner.small),
      backgroundColor: rest.backgroundColor ?? bg,
      foregroundColor: rest.foregroundColor ?? fg,
      builder: (context, states) {
        final so = RawStyleOf(layers, states);
        // A style's `minimumSize`, `fixedSize` and `maximumSize` size the
        // square; the press round it keeps the tap floor.
        final face = so.boxSize(Size.square(square));
        // The face lerps to each state: on, off, a style's own states.
        return MinimalAnimatedBox(
          width: face.width,
          height: face.height,
          // A letter for a glyph (B for bold) sits in the middle, as an
          // icon does, rather than at the square's top start.
          alignment: Alignment.center,
          decoration: minimalFrame(
            so.outline(t, RawCorner.small),
            fill: so.backgroundColor ?? bg ?? const Color(0x00000000),
            side: so.borderSide(border, t.borderWidth),
            shadows: so.lift(t, null),
          ),
          foregroundColor: so.foregroundColor ?? fg,
          // A letter wears the ink as an icon does, so on and off show.
          builder: (context, ink) => DefaultTextStyle.merge(
            style: TextStyle(color: ink ?? fg),
            child: minimalGlyph(
              icon,
              size:
                  so.iconSize ??
                  switch (size) {
                    MinimalButtonSize.small => MinimalIconSize.i16,
                    MinimalButtonSize.medium => MinimalIconSize.i18,
                    MinimalButtonSize.large => MinimalIconSize.i20,
                  },
              color: ink ?? fg,
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        EnumProperty<MinimalIconButtonVariant>(
          'variant',
          variant,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<MinimalButtonSize>(
          'size',
          size,
          defaultValue: MinimalButtonSize.medium,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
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
