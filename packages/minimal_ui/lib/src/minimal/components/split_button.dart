/// A button with a menu beside it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/button_paint.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';
import 'code.dart';
import 'menu.dart';

/// A button with a menu of similar actions beside it, such as "Save" with "Save
/// as" in the menu.
///
/// ```dart
/// MinimalSplitButton('Save', onPressed: save, actions: [MinimalMenuItem('Save as…', onPressed: saveAs), MinimalMenuItem('Save a copy', onPressed: copy)])
/// ```
class MinimalSplitButton extends StatelessWidget {
  /// A button labelled [label], with [actions] in its menu.
  const MinimalSplitButton(
    this.label, {
    super.key,
    required this.onPressed,
    required this.actions,
    this.variant = MinimalButtonVariant.primary,
    this.size = MinimalButtonSize.medium,
    this.icon,
    this.menuLabel,
    this.style,
  });

  /// The label of the button.
  final String label;

  /// Called when the button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The items of the menu. No two can have the same label.
  final List<MinimalMenuItem> actions;

  /// The variant, as [MinimalButton.variant].
  final MinimalButtonVariant variant;

  /// The size, as [MinimalButton.size].
  final MinimalButtonSize size;

  /// An icon before the label.
  final Widget? icon;

  /// The name of the menu's button for a screen reader;
  /// [MinimalLocalizations.moreActions] when null.
  final String? menuLabel;

  /// Its style, over the theme's style for its [variant], such as
  /// [MinimalComponentThemes.primaryButton]. The menu uses
  /// [MinimalComponentThemes.menu].
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final themed = switch (variant) {
      MinimalButtonVariant.primary => t.components.primaryButton,
      MinimalButtonVariant.secondary => t.components.secondaryButton,
      MinimalButtonVariant.ghost => t.components.ghostButton,
      MinimalButtonVariant.destructive => t.components.destructiveButton,
    };
    final layers = <MinimalStyle?>[style, themed];
    final (bg, fg, edge) = switch (variant) {
      MinimalButtonVariant.primary => (t.primary, t.primaryForeground, null),
      MinimalButtonVariant.secondary => (t.card, t.foreground, t.border),
      MinimalButtonVariant.ghost => (null, t.foreground, null),
      MinimalButtonVariant.destructive => (
        minimalDangerFill(t).$1,
        minimalDangerFill(t).$2,
        null,
      ),
    };
    final (height, pad, iconSize, type) = switch (size) {
      MinimalButtonSize.small => (
        MinimalChromeMetrics.controlSm,
        MinimalChromeMetrics.buttonPadSm,
        MinimalIconSize.i14,
        t.control,
      ),
      MinimalButtonSize.medium => (
        MinimalChromeMetrics.control,
        MinimalSpacing.s12,
        MinimalIconSize.i16,
        t.control,
      ),
      MinimalButtonSize.large => (
        MinimalChromeMetrics.controlLg,
        MinimalSpacing.s16,
        MinimalIconSize.i16,
        t.body.medium,
      ),
    };
    final own = t.density.height(height);
    final h = minimalGrownHeight(context, own);
    final byLabel = {for (final a in actions) a.label: a};
    final ground = minimalBackgroundColor(context);
    final action = onPressed;
    final menu = actions;

    Widget half(RawSplitPart part, Set<WidgetState> states, bool open) {
      final so = RawStyleOf(layers, states);
      final ink = so.foregroundColor ?? fg;
      final whole = so.outline(t, RawCorner.small);
      final held = so.heldCorners(t, RawCorner.small);
      final main = part == RawSplitPart.main;
      final cell = held == null
          ? minimalCell(whole, index: main ? 0 : 1, count: 2)
          : minimalHeldCell(t, held, index: main ? 0 : 1, count: 2);
      final glyph = icon;
      final tall = _height(so, h);
      return Container(
        height: tall,
        // The menu half is square, and a finger wide at a finger.
        width: main
            ? null
            : math.max(_height(so, own), minimalTapTargetHeight(context)),
        padding: main
            ? (so.paddingIn(context) ?? EdgeInsets.symmetric(horizontal: pad))
            : null,
        alignment: Alignment.center,
        decoration: minimalFrame(cell, fill: so.backgroundColor ?? bg),
        // The button's ring, outside the half's own share of the outline;
        // the focused half paints over its neighbour (_Halves).
        foregroundDecoration: minimalStateLayer(
          t,
          cell,
          states,
          backgroundColor: so.backgroundColor ?? bg,
          foregroundColor: ink,
          gapColor: ground,
        ),
        child: main
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (glyph != null) ...[
                    minimalGlyph(
                      glyph,
                      size: so.iconSize ?? iconSize,
                      color: ink,
                    ),
                    const SizedBox.square(
                      dimension: MinimalChromeMetrics.iconGap,
                    ),
                  ],
                  Flexible(
                    child: minimalCapLabel(
                      Text(
                        label,
                        style: so.text(type, ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              )
            : MinimalGlyph(
                open ? RawGlyph.collapse : RawGlyph.expand,
                size: so.iconSize ?? iconSize,
                color: ink,
              ),
      );
    }

    final split = RawSplitButton(
      // The arrow, as over every Minimal control but a link.
      mouseCursor: SystemMouseCursors.basic,
      label: label,
      onPressed: action,
      menuLabel: menuLabel ?? MinimalLocalizations.of(context).moreActions,
      minimumSize: Size.zero,
      actions: [
        for (final a in menu)
          RawSplitAction(
            label: a.label,
            onPressed: a.onPressed,
            checked: a.selected ? true : null,
          ),
      ],
      layoutBuilder: (context, mainHalf, toggle) {
        final so = RawStyleOf(layers, const {});
        final face = so.backgroundColor ?? bg;
        // The seam: the rim on the outlined register, a hairline of the
        // face's own ink on a filled one, laid on the face so no ground
        // shows through it; a bare (ghost) pair has none, space divides it.
        final seamInk =
            so.sideColor ??
            edge ??
            (face == null ? null : fg.withValues(alpha: 0.28));
        final seamColour = seamInk == null
            ? null
            : face == null
            ? seamInk
            : Color.alphaBlend(seamInk, face);
        final lift = so.lift(t, null);
        return Container(
          // Flat unless a style's `depth` or `shadows` lift the pair.
          decoration: lift == null
              ? null
              : minimalFrame(so.outline(t, RawCorner.small), shadows: lift),
          // One rim round both halves, over their fills.
          foregroundDecoration: minimalFrame(
            so.outline(t, RawCorner.small),
            side: so.borderSide(edge, t.borderWidth),
          ),
          child: _Halves(
            main: Opacity(
              opacity: action == null ? t.disabledOpacity : 1,
              child: mainHalf,
            ),
            seam: Container(
              width: t.hairline,
              height: _height(so, h),
              color: seamColour,
            ),
            toggle: Opacity(
              opacity: menu.isEmpty ? t.disabledOpacity : 1,
              child: toggle,
            ),
          ),
        );
      },
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(part: part, states: states, isOpen: open) =
            details;
        return half(part, states, open);
      },
      itemBuilder: (context, action, states) {
        final item = byLabel[action.label]!;
        final keys = item.shortcut;
        return MinimalKitRow(
          states: states,
          label: Text(item.label),
          icon: item.icon,
          checked: item.selected,
          choosing: menu.any((item) => item.selected),
          destructive: item.isDestructiveAction,
          trailing: keys == null ? null : MinimalKbd.shortcut(keys),
          ring: true,
        );
      },
      surfaceBuilder: (context, info, items) => minimalKitPresence(
        context,
        info,
        MinimalKitPanel(
          padding: const EdgeInsets.all(MinimalSpacing.s4),
          width: 200,
          maxHeight: info.maxSize.height,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in items.indexed) ...[
                  if (i > 0 && menu[i].startsGroup)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: MinimalSpacing.s4,
                      ),
                      child: Container(height: t.hairline, color: t.border),
                    ),
                  row,
                ],
              ],
            ),
          ),
        ),
      ),
    );
    // At a finger the pair stands in a band as tall as the floor, each half
    // a finger wide.
    return minimalTapStrip(
      context,
      RawStyleOf(layers, const {}).sizedAcross(split),
    );
  }

  // A half's height: a style's `minimumSize`, held by its `fixedSize` and
  // `maximumSize`; else the button's own [own].
  static double _height(RawStyleOf so, double own) =>
      so.boxSize(Size(0, so.minimumSize?.height ?? own)).height;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<MinimalMenuItem>('actions', actions))
      ..add(
        EnumProperty<MinimalButtonVariant>(
          'variant',
          variant,
          defaultValue: MinimalButtonVariant.primary,
        ),
      )
      ..add(
        EnumProperty<MinimalButtonSize>(
          'size',
          size,
          defaultValue: MinimalButtonSize.medium,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The two halves and the line between them. The half with the focus is drawn
/// last, so that its ring isn't covered.
class _Halves extends StatefulWidget {
  const _Halves({required this.main, required this.seam, required this.toggle});

  final Widget main;
  final Widget seam;
  final Widget toggle;

  @override
  State<_Halves> createState() => _HalvesState();
}

class _HalvesState extends State<_Halves> {
  /// Whether the focus is in the main half.
  bool _lift = false;

  @override
  Widget build(BuildContext context) {
    // Keyed, so reversing the row moves each half rather than rebuilding
    // one in the other's place.
    final main = KeyedSubtree(
      key: const ValueKey(RawSplitPart.main),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: (focused) {
          if (mounted) setState(() => _lift = focused);
        },
        child: widget.main,
      ),
    );
    final seam = KeyedSubtree(key: const ValueKey(#seam), child: widget.seam);
    final toggle = KeyedSubtree(
      key: const ValueKey(RawSplitPart.toggle),
      child: widget.toggle,
    );
    final direction = Directionality.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: _lift
          ? switch (direction) {
              TextDirection.ltr => TextDirection.rtl,
              TextDirection.rtl => TextDirection.ltr,
            }
          : direction,
      children: _lift ? [toggle, seam, main] : [main, seam, toggle],
    );
  }
}
