import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderCustomPaint;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/layout.dart';
import 'behavior.dart';
import 'pixels.dart';
import 'theme.dart';
import 'shapes.dart';

/// Makes a widget of your own a button, with Retro Desktop's focus ring and room for a finger.
///
/// It has no colours: draw it with [child], or with [builder] for its states.
///
/// ```dart
/// RetroDesktopPressable(label: 'Open', onPressed: open, child: tile)
/// ```
class RetroDesktopPressable extends StatelessWidget {
  /// A button that shows [child] or what [builder] builds.
  const RetroDesktopPressable({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.onLongPress,
    this.label,
    this.value,
    this.hint,
    this.selected,
    this.checked,
    this.toggled,
    this.expanded,
    this.button = true,
    this.link = false,
    this.inGroup = false,
    this.isError = false,
    this.mixed = false,
    this.busy = false,
    this.focusNode,
    this.statesController,
    this.autofocus = false,
    this.alignment = Alignment.center,
    this.focusShape,
    this.ringInside = false,
    this.cursor,
    this.inside = false,
    this.tapTargetSize,
  }) : assert(child != null || builder != null);

  /// What it shows.
  final Widget? child;

  /// Builds what it shows in its states, in place of [child].
  final Widget Function(BuildContext, Set<WidgetState>)? builder;

  /// Called when pressed. It is disabled if this and [onLongPress] are null.
  final VoidCallback? onPressed;

  /// Called when held.
  final VoidCallback? onLongPress;

  /// The name for a screen reader; null reads what is in it.
  final String? label;

  /// What a screen reader reads as its value.
  final String? value;

  /// What a screen reader says after the name.
  final String? hint;

  /// Whether it is selected; null for something that can't be.
  final bool? selected;

  /// Whether it is checked, as a checkbox is; null for something that can't be.
  final bool? checked;

  /// Whether it is on, as a switch is; null for something that can't be.
  final bool? toggled;

  /// Whether what it opens is open; null for something that opens nothing.
  final bool? expanded;

  /// Whether a screen reader says that it is a button.
  final bool button;

  /// Whether a screen reader says that it is a link.
  final bool link;

  /// Whether it is one of a group where one can be chosen, as a radio button is.
  final bool inGroup;

  /// Whether it is shown as wrong.
  final bool isError;

  /// Whether it is a checkbox that is partly checked.
  final bool mixed;

  /// Whether it is working: it can't be pressed then, but keeps the focus.
  final bool busy;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Holds its states, if you want to read or set them.
  final WidgetStatesController? statesController;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Where [child] is in the room for a finger.
  final AlignmentGeometry alignment;

  /// The outline of the focus ring; null takes a small rounded one.
  final OutlinedBorder? focusShape;

  /// Whether the focus ring is inside, for something that touches its neighbours, such as a row.
  final bool ringInside;

  /// The mouse pointer over it; null shows a hand.
  final MouseCursor? cursor;

  /// Whether it is in another control, such as a button in a field; it then doesn't make that higher.
  final bool inside;

  /// The least size that can be pressed; it can't be made less than what the theme and a finger need.
  final Size? tapTargetSize;

  // What a screen reader hears it as: a link, a switch, one of a group, a
  // checkbox, else a button ([button] false: nothing of its own).
  RawButtonRole get _buttonRole {
    if (link) return RawButtonRole.link;
    if (toggled != null) return RawButtonRole.toggleSwitch;
    if (inGroup) return RawButtonRole.radio;
    if (checked != null || mixed) return RawButtonRole.checkbox;
    return button ? RawButtonRole.button : RawButtonRole.none;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null || onLongPress != null;
    return RawButton(
      // The pointer says "this presses"; the face doesn't change under it.
      mouseCursor: enabled && !busy
          ? cursor ?? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onPressed: busy ? null : onPressed,
      onLongPress: busy ? null : onLongPress,
      enabled: enabled,
      selected: selected ?? checked ?? toggled ?? false,
      isError: isError,
      focusNode: focusNode,
      statesController: statesController,
      autofocus: autofocus,
      role: _buttonRole,
      excludeSemantics: label != null,
      semanticLabel: label,
      semanticValue: value,
      semanticHint: hint,
      semanticSelected: selected,
      checked: toggled ?? checked,
      mixed: _buttonRole == RawButtonRole.checkbox && mixed,
      expanded: expanded,
      builder: (context, states, _) => retroDesktopPressChrome(
        context,
        states,
        alignment: alignment,
        inside: inside,
        ringInside: ringInside,
        focusShape: focusShape,
        tapTargetSize: tapTargetSize,
        child: builder?.call(context, states) ?? child!,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext, Set<WidgetState>)>.has(
          'builder',
          builder,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onLongPress', onLongPress))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(FlagProperty('button', value: button, ifFalse: 'button: false'))
      ..add(FlagProperty('link', value: link, ifTrue: 'link'))
      ..add(FlagProperty('inGroup', value: inGroup, ifTrue: 'inGroup'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.center,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>(
          'focusShape',
          focusShape,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('ringInside', value: ringInside, ifTrue: 'ringInside'))
      ..add(
        DiagnosticsProperty<MouseCursor>('cursor', cursor, defaultValue: null),
      )
      ..add(FlagProperty('inside', value: inside, ifTrue: 'inside'))
      ..add(
        DiagnosticsProperty<Size>(
          'tapTargetSize',
          tapTargetSize,
          defaultValue: null,
        ),
      );
  }
}

/// What a [RetroDesktopPressable] adds around its content: room for a finger, and the focus ring.
Widget retroDesktopPressChrome(
  BuildContext context,
  Set<WidgetState> states, {
  required Widget child,
  AlignmentGeometry alignment = Alignment.center,
  bool inside = false,
  bool ringInside = false,
  OutlinedBorder? focusShape,
  Size? tapTargetSize,
}) {
  final claim = RetroDesktopHighlightClaim._(states);
  return RetroDesktopReach(
    alignment: alignment,
    inside: inside,
    tapTargetSize: tapTargetSize,
    child: _ClaimedHighlight(
      claim: claim,
      inside: ringInside,
      shape: focusShape ?? RetroDesktopTheme.of(context).shapes.small,
      child: _HighlightScope(
        claim: claim,
        child: AnimatedOpacity(
          duration: RetroDesktopMotion.of(context).state,
          curve: RetroDesktopMotion.of(context).stateCurve,
          opacity: states.contains(WidgetState.disabled) ? .5 : 1,
          child: child,
        ),
      ),
    ),
  );
}

/// Finds which widget in a [RetroDesktopPressable] shows its focus.
class RetroDesktopHighlightClaim {
  RetroDesktopHighlightClaim._(this.states);

  /// The states of the press.
  final Set<WidgetState> states;
  Object? _owner;

  /// Whether a widget shows the focus already.
  bool get claimed => _owner != null;

  /// The nearest one above [context], or null.
  static RetroDesktopHighlightClaim? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_HighlightScope>()?.claim;

  /// Lets [owner] show the focus, if [surfaceStates] has all of the button's states; returns whether it does.
  bool claim(Object owner, Set<WidgetState> surfaceStates) {
    if (_owner == owner) return true;
    if (_owner != null || !surfaceStates.containsAll(states)) return false;
    _owner = owner;
    return true;
  }
}

class _HighlightScope extends InheritedWidget {
  const _HighlightScope({required this.claim, required super.child});
  final RetroDesktopHighlightClaim claim;
  @override
  bool updateShouldNotify(_HighlightScope old) => old.claim != claim;
}

class _ClaimedHighlight extends StatelessWidget {
  const _ClaimedHighlight({
    required this.claim,
    required this.shape,
    required this.child,
    this.inside = false,
  });
  final bool inside;
  final RetroDesktopHighlightClaim claim;
  final OutlinedBorder shape;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return _HighlightPaint(
      foregroundPainter: _HighlightPainter(
        shape: shape.copyWith(side: BorderSide.none),
        hover: null,
        ring: claim.states.contains(WidgetState.focused) ? t.focus : null,
        halo: _haloOf(t),
        direction: Directionality.of(context),
        skip: claim,
        inside: inside,
        // No face here to stand inside: a link's or a label's words.
        bare: true,
      ),
      child: child,
    );
  }
}

/// Shows Retro Desktop's focus ring around something that isn't a [RetroDesktopPressable].
///
/// It follows [shape]. Without a [hoverColor] it shows nothing for the mouse.
///
/// ```dart
/// RetroDesktopHighlight(shape: RetroDesktopTheme.of(context).shapes.small, focused: true, child: face)
/// ```
class RetroDesktopHighlight extends StatelessWidget {
  /// A focus ring around [child].
  const RetroDesktopHighlight({
    super.key,
    required this.shape,
    this.hovered = false,
    this.focused = false,
    this.hoverColor,
    this.inside = false,
    this.beyond = 0,
    this.insideColor,
    this.child,
  });

  /// The colour of a ring that is inside; null takes the theme's.
  final Color? insideColor;

  /// How far outside [shape] there is another ring already, as that of the main button.
  final double beyond;

  /// Whether the ring is inside [shape].
  final bool inside;

  /// The outline that the ring follows.
  final OutlinedBorder shape;

  /// Whether the mouse is over it.
  final bool hovered;

  /// Whether it has the focus.
  final bool focused;

  /// A colour over [shape] while the mouse is over it; null for none.
  final Color? hoverColor;

  /// What the ring is around.
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return _HighlightPaint(
      foregroundPainter: _HighlightPainter(
        shape: shape.copyWith(side: BorderSide.none),
        hover: hovered ? hoverColor : null,
        ring: focused ? t.focus : null,
        halo: _haloOf(t),
        direction: Directionality.of(context),
        inside: inside,
        beyond: beyond,
        insideColor: insideColor,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('insideColor', insideColor, defaultValue: null))
      ..add(DoubleProperty('beyond', beyond, defaultValue: 0))
      ..add(FlagProperty('inside', value: inside, ifTrue: 'inside'))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(FlagProperty('hovered', value: hovered, ifTrue: 'hovered'))
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'))
      ..add(ColorProperty('hoverColor', hoverColor, defaultValue: null));
  }
}

// A custom paint, as checkers reading faces expect, whose render object hands
// its painter the device's grid: a face a fractional width wide (a button sized
// by its words) left the ring's far side on a half pixel, a 3 px smear.
class _HighlightPaint extends CustomPaint {
  const _HighlightPaint({
    required _HighlightPainter super.foregroundPainter,
    super.child,
  });
  @override
  RenderCustomPaint createRenderObject(BuildContext context) =>
      _RenderHighlightPaint(foregroundPainter);
}

class _RenderHighlightPaint extends RenderCustomPaint {
  _RenderHighlightPaint(CustomPainter? painter)
    : super(foregroundPainter: painter);
  @override
  void paint(PaintingContext context, Offset offset) {
    if (foregroundPainter case final _HighlightPainter p) p._box = this;
    super.paint(context, offset);
  }
}

// The light line round the look's own ring where its highlight is lost on the desktop (a light theme's is): a part that
// stands straight on the desk shows its focus there too. An app's own ring is drawn as given.
Color? _haloOf(RetroDesktopThemeData t) =>
    t.focus.color == t.colors.highlight &&
        RawPalette.contrastRatio(t.colors.highlight, t.colors.desktop) < 3
    ? t.colors.bevelLight
    : null;

class _HighlightPainter extends CustomPainter {
  _HighlightPainter({
    required this.shape,
    required this.hover,
    required this.ring,
    this.halo,
    required this.direction,
    this.skip,
    this.inside = false,
    this.beyond = 0,
    this.insideColor,
    this.bare = false,
  });
  final bool inside, bare;
  final double beyond;
  final Color? insideColor;
  final OutlinedBorder shape;
  final Color? hover;
  final RetroDesktopFocusRing? ring;
  final Color? halo;
  final TextDirection direction;
  final RetroDesktopHighlightClaim? skip;
  // The box painting this, set as it paints: its device grid (none when the
  // painter is replayed on a bare canvas).
  RenderBox? _box;
  @override
  void paint(Canvas canvas, Size size) {
    if (skip?.claimed ?? false) return;
    final box = _box;
    final px = box == null || !box.attached
        ? RetroDesktopPixelGrid.plain(canvas, direction: direction)
        : retroDesktopGridUnder(box, canvas, direction);
    final rect = px.snap(Offset.zero & size);
    if (hover != null) {
      canvas.drawPath(
        shape.getOuterPath(rect, textDirection: direction),
        Paint()..color = hover!,
      );
    }
    var ring = this.ring;
    if (ring != null && ring.width > 0) {
      // Chisel's dotted rectangle stands inside the face; a face too small to
      // hold it (a checkbox, a grip) and a part with no face at all (a link's
      // words) take it just outside instead.
      var within = inside || ring.inside;
      var gap = ring.gap;
      if (ring.inside &&
          !inside &&
          (bare || size.shortestSide - 2 * (gap + ring.width) < 10)) {
        within = false;
        gap = 1;
      }
      if (within && insideColor != null) {
        ring = ring.copyWith(color: insideColor);
      }
      final d = within ? -gap : gap + beyond;
      final outline = RetroDesktopShapes.outset(
        shape,
        d,
        textDirection: direction,
      );
      final at = rect.inflate(d);
      if (ring.dotted) {
        _dotted(canvas, outline, at, ring, within);
      } else {
        if (halo case final halo? when !within) {
          final d = gap + beyond + ring.width;
          RetroDesktopShapes.outset(shape, d, textDirection: direction)
              .copyWith(
                side: BorderSide(
                  color: halo,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              )
              .paint(canvas, rect.inflate(d), textDirection: direction);
        }
        outline
            .copyWith(
              side: BorderSide(
                color: ring.color ?? const Color(0xFF000000),
                width: ring.width,
                strokeAlign: within
                    ? BorderSide.strokeAlignInside
                    : BorderSide.strokeAlignOutside,
              ),
            )
            .paint(canvas, at, textDirection: direction);
      }
    }
  }

  // One pixel on, one off, along the ring's centre line.
  void _dotted(
    Canvas canvas,
    OutlinedBorder outline,
    Rect at,
    RetroDesktopFocusRing ring,
    bool within,
  ) {
    final w = ring.width;
    final centre = within ? at.deflate(w / 2) : at.inflate(w / 2);
    if (centre.isEmpty) return;
    final path = outline.getOuterPath(centre, textDirection: direction);
    final paint = Paint()
      ..color = ring.color ?? const Color(0xFF000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..isAntiAlias = false;
    for (final contour in path.computeMetrics()) {
      for (var from = 0.0; from < contour.length; from += 2 * w) {
        canvas.drawPath(
          contour.extractPath(from, math.min(from + w, contour.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_HighlightPainter old) =>
      shape != old.shape ||
      hover != old.hover ||
      ring != old.ring ||
      halo != old.halo ||
      direction != old.direction ||
      inside != old.inside ||
      beyond != old.beyond ||
      insideColor != old.insideColor ||
      bare != old.bare ||
      skip != old.skip;
}
