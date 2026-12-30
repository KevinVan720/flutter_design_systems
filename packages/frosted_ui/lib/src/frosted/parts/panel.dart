import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../components/pressable/pressable.dart';
import '../glyphs.dart';
import '../theme.dart';
import 'chosen_plate.dart';
import 'dim.dart';
import 'face.dart';
import 'menu_wake.dart';
import 'styled.dart';
import 'words.dart';
import 'soft_routes.dart' show frostedForming;

/// The panel of thick glass on which menus, popovers and lists open.
///
/// It is glass of its own, also over a field or a card. With [inPlace] it is
/// part of the page, as a command palette in it. For Frosted's own components.
class FrostedPanel extends StatelessWidget {
  /// A panel with a [child].
  const FrostedPanel({
    required this.child,
    this.width,
    this.padding = const EdgeInsets.all(FrostedChromeMetrics.menuInset),
    this.presence,
    this.inPlace = false,
    super.key,
  });

  /// Whether it is part of the page instead of above it.
  final bool inPlace;

  /// The content.
  final Widget child;

  /// The width; null is as wide as the content.
  final double? width;

  /// The padding.
  final EdgeInsets padding;

  /// How far it is open, from 0 to 1, for its animation; null shows it open.
  final Animation<double>? presence;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(
      null,
      t.components.menu,
      const <WidgetState>{},
      t,
    );
    final (cut, corner) = s.surface(
      FrostedCorners.medium,
      FrostedStyleLayers.stockMedium,
      t.corner(RawCorner.large, FrostedChromeMetrics.menuRadius),
    );
    final room = s.padding?.resolve(Directionality.of(context)) ?? padding;
    // An app's outline for the panel (its own style, or that of the part it
    // is the face of): its rows run concentric inside it, its inset less.
    final offered = FrostedPartSurface.offeredTo(context);
    final given = offered?.outlineIn(t);
    final by =
        math.min(
          (offered?.padding ?? room).left,
          (offered?.padding ?? room).top,
        ) +
        frostedSideWidth(offered?.side);
    final rows = given != null
        ? FrostedStyleLayers.around(given, -by)?.copyWith(side: BorderSide.none)
        : s.within(
            FrostedCorners.medium,
            own: t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
            by: by,
          );
    // A menu floats: the thick glass.
    final face = FrostedGlass(
      material: FrostedMaterial.slab,
      radius: BorderRadius.circular(corner),
      shape: cut,
      color: s.fill,
      shadows: [
        ...t.shadows.menu,
        BoxShadow(
          color: s.edge ?? t.glass.menuEdge,
          spreadRadius: FrostedStrokes.regular,
        ),
      ],
      clipChild: true,
      padding: room,
      child: rows == null ? child : FrostedNested(outline: rows, child: child),
    );
    // Raised, it reads the page behind it whatever glass its part stands on
    // (an overlay inherits from the field that opened it), and no focus of
    // that part clears it.
    final raised = inPlace
        ? face
        : FrostedOnGlass(
            on: false,
            child: FrostedClearing(level: 0, child: face),
          );
    final sized = width == null
        ? raised
        : SizedBox(width: width, child: raised);
    final grow = presence;
    if (grow == null) return sized;
    return AnimatedBuilder(
      animation: grow,
      // Its frost forms as it opens and melts as it closes
      // (FrostedPresence: the blur, tint and rows together).
      child: frostedForming(grow, sized),
      // Glass is never faded from above: under an Opacity its blur reads an
      // empty layer and draws a grey plate until the fade ends. It grows in
      // as its frost forms instead; closed (0) it is not drawn,
      // but its rows stay in the tree, so a menu or a popover opened by a
      // key can give its first row the focus on the frame it opens.
      builder: (context, child) {
        final v = grow.value;
        return _Drawn(
          drawn: v > 0,
          child: Transform.scale(
            scale: .96 + .04 * v.clamp(0.0, 1.2),
            child: child,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('inPlace', inPlace))
      ..add(DoubleProperty('width', width))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding))
      ..add(DiagnosticsProperty<Animation<double>>('presence', presence));
  }
}

/// Keeps [child] and its focus, but draws it, lets it be pressed and has it
/// read only when [drawn].
class _Drawn extends SingleChildRenderObjectWidget {
  const _Drawn({required this.drawn, required super.child});

  final bool drawn;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderDrawn(drawn);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderDrawn).drawn = drawn;
}

class _RenderDrawn extends RenderProxyBox {
  _RenderDrawn(this._drawn);

  bool _drawn;
  set drawn(bool value) {
    if (value == _drawn) return;
    _drawn = value;
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_drawn) super.paint(context, offset);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      _drawn && super.hitTest(result, position: position);

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_drawn) super.visitChildrenForSemantics(visitor);
  }
}

/// A row of a [FrostedPanel] in its [states], with a check mark when it is
/// selected.
///
/// With [followsPointer] it gets the focus when the pointer moves over it. With
/// [isDestructiveAction] its text is red. For Frosted's own components.
class FrostedPanelRow extends StatelessWidget {
  /// A row with a [label].
  const FrostedPanelRow({
    required this.label,
    required this.states,
    this.leading,
    this.trailing,
    this.checkable = true,
    this.height = FrostedChromeMetrics.menuItem,
    this.followsPointer = false,
    this.isDestructiveAction = false,
    super.key,
  });

  /// Whether it loses something, as "Delete", which makes it red.
  final bool isDestructiveAction;

  /// Whether it gets the focus when the pointer moves over it.
  final bool followsPointer;

  /// The label.
  final Widget label;

  /// Its states.
  final Set<WidgetState> states;

  /// What is in place of the check mark while it isn't selected, such as an
  /// icon.
  final Widget? leading;

  /// What is at the end, such as a shortcut.
  final Widget? trailing;

  /// Whether there is space for a check mark.
  final bool checkable;

  /// The smallest height. It is never smaller than a medium control of the
  /// theme or a tap target.
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final chosen = states.contains(WidgetState.selected);
    // In a menu ui_core raises, the row with the focus, once a key or the
    // pointer moved (FrostedMenuWake: not the row it gives the focus as a
    // pointer opens it), whatever the focus highlight mode (the web's is
    // touch's until a key is pressed, so `focused` would wait for a key);
    // in a list, the row ui_core holds (`focused`).
    final awake = FrostedMenuWake.of(context);
    final held = awake == null
        ? states.contains(WidgetState.focused)
        : awake && (Focus.maybeOf(context)?.hasPrimaryFocus ?? false);
    // Held, the frost under the row clears; pressed, the row's plate lights.
    final pressed = states.contains(WidgetState.pressed);
    final lit = pressed || held;
    final off = states.contains(WidgetState.disabled);
    final corner = BorderRadius.circular(
      t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
    );
    // The outline an app's style gives the panel's rows (FrostedNested),
    // concentric with the panel's; else the look's own.
    final nested = FrostedNested.of(context);
    final outline = nested ?? RoundedRectangleBorder(borderRadius: corner);
    const inset = EdgeInsets.symmetric(
      horizontal: FrostedChromeMetrics.menuItemInset,
    );
    final content = Row(
      spacing: FrostedChromeMetrics.menuItemGap,
      children: [
        if (checkable || leading != null)
          SizedBox(
            width: FrostedChromeMetrics.menuItemGlyph,
            child: chosen && checkable
                ? FrostedGlyph(
                    RawGlyph.check,
                    size: FrostedChromeMetrics.menuItemGlyph,
                    color: t.colorScheme.textPrimary,
                  )
                : leading == null
                ? null
                : IconTheme.merge(
                    data: IconThemeData(
                      size: FrostedChromeMetrics.menuItemGlyph,
                      color: isDestructiveAction
                          ? t.colorScheme.over
                          : lit
                          ? t.colorScheme.textPrimary
                          : t.colorScheme.textSecondary,
                    ),
                    child: leading!,
                  ),
          ),
        Expanded(
          child: frostedText(
            context,
            label,
            chosen
                ? t.textTheme.link.semibold.c(
                    isDestructiveAction
                        ? t.colorScheme.over
                        : t.colorScheme.textPrimary,
                  )
                : t.textTheme.link.c(
                    isDestructiveAction
                        ? t.colorScheme.over
                        : lit
                        ? t.colorScheme.textPrimary
                        : t.colorScheme.textSecondary,
                  ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            cap: true,
          ),
        ),
        if (trailing case final trailing?)
          DefaultTextStyle.merge(
            style: t.textTheme.labelMedium.c(t.colorScheme.textTertiary),
            child: trailing,
          ),
      ],
    );
    final row = SizedBox(
      height: math.max(
        math.max(height, t.controlHeights.atDensity(t.density).medium),
        FrostedBreakpoints.hitTargetOf(context),
      ),
      // The keyboard's row catches the light along its rim; one the pointer
      // holds only clears.
      child: FrostedCleared(
        level: held ? 1 : 0,
        lit: held && FrostedLastInput.keyed ? 1 : 0,
        outline: outline,
        inside: true,
        child: chosen
            ? FrostedChosenPlate(
                radius: corner,
                shape: nested,
                padding: inset,
                child: content,
              )
            : FrostedGlass(
                material: FrostedMaterial.paint,
                radius: corner,
                shape: nested,
                color: pressed ? t.glass.tint : null,
                padding: inset,
                child: content,
              ),
      ),
    );
    final dimmed = FrostedDim(off: off, child: row);
    if (!followsPointer || off) return dimmed;
    return MouseRegion(
      onHover: (e) {
        // Not a finger's hover: the web sends one as a finger lifts, and no
        // exit follows it.
        if (e.kind == PointerDeviceKind.touch) return;
        final node = Focus.maybeOf(context);
        if (node != null && node.canRequestFocus && !node.hasPrimaryFocus) {
          node.requestFocus();
        }
      },
      child: dimmed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<bool>('isDestructiveAction', isDestructiveAction),
      )
      ..add(DiagnosticsProperty<bool>('followsPointer', followsPointer))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DiagnosticsProperty<bool>('checkable', checkable))
      ..add(DoubleProperty('height', height));
  }
}

/// A [child] with the focus ring for [states] ([FrostedFocusRing]).
Widget frostedRingFor(
  Set<WidgetState> states,
  Widget child, {
  double radius = 0,
  OutlinedBorder? shape,
}) => FrostedFocusRing(
  shown: states.contains(WidgetState.focused),
  hovered: states.contains(WidgetState.hovered),
  radius: radius,
  shape: shape,
  child: child,
);
