import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/shape.dart';
import 'colors.dart';

/// The style of one component, or of all of a kind, as in
/// [PixelThemeData.buttonStyle]; a component's own style wins.
///
/// [RawStyle.backgroundColor] also changes the light and dark edges of the
/// surface. [RawStyle.corners] chooses one of Pixel's [PixelCorners], the same
/// for all four corners. [RawStyle.padding] and [RawStyle.minimumSize] are
/// rounded to whole art pixels, and [RawStyle.depth] makes a raised button
/// higher or, with 0, flat.
///
/// The `style` of each component says what it uses.
///
/// ```dart
/// PixelButton.primary(
///   style: const PixelStyle(
///     backgroundColor: WidgetStatePropertyAll(Color(0xFF2E9A4A)),
///   ),
///   onPressed: start,
///   child: const Text('Start'),
/// )
/// ```
///
/// {@category Theme}
typedef PixelStyle = RawStyle;

/// The values of a [PixelStyle] that only Pixel has.
///
/// {@category Theme}
abstract final class PixelStyleSlots {
  /// All colours of a surface, used in place of [RawStyle.backgroundColor],
  /// [RawStyle.sideColor] and [RawStyle.foregroundColor].
  ///
  /// ```dart
  /// PixelStyle(slots: {PixelStyleSlots.ramp: WidgetStatePropertyAll(ramp)})
  /// ```
  static const RawStyleSlot<PixelRamp> ramp = RawStyleSlot<PixelRamp>(
    'pixel.ramp',
    lerp: PixelRamp.lerp,
  );

  /// How far the component stands out, in place of [PixelThemeData.relief].
  /// [PixelRelief.asStyle] makes a style with it.
  static const RawStyleSlot<PixelRelief> relief = RawStyleSlot<PixelRelief>(
    'pixel.relief',
    lerp: PixelRelief.lerp,
  );
}

/// A padding in whole art pixels.
///
/// {@category Theme}
typedef PixelInsets = ({int left, int top, int right, int bottom});

/// Reads the [PixelStyle]s of a component for its states, for components of
/// your own. Sizes are in whole art pixels.
///
/// ```dart
/// final look = PixelStyleOf([style, theme.chipStyle], states);
/// final ramp = look.ramp(theme.colors.key);
/// ```
///
/// {@category Theme}
class PixelStyleOf extends RawStyleOf {
  /// Reads [layers] at [states]. The first layer that sets a value wins.
  const PixelStyleOf(super.layers, super.states);

  /// The colours of the surface: those of [PixelStyleSlots.ramp], or [fallback]
  /// with [backgroundColor], [sideColor] and [foregroundColor] in it.
  PixelRamp ramp(PixelRamp fallback) {
    final whole = slot(PixelStyleSlots.ramp);
    if (whole != null) return whole;
    final face = backgroundColor;
    final base = face == null || face == fallback.face
        ? fallback
        : PixelRamp.shaded(face, onFace: fallback.onFace, edge: fallback.edge);
    final side = sideColor;
    final words = foregroundColor;
    if (side == null && words == null) return base;
    return base.copyWith(edge: side, onFace: words);
  }

  /// The colour of the text: [foregroundColor], or [fallback].
  Color words(Color fallback) => foregroundColor ?? fallback;

  /// The colour of an icon: [iconColor], [foregroundColor] or [fallback], the
  /// first that is set.
  Color glyph(Color fallback) => iconColor ?? foregroundColor ?? fallback;

  /// The colour of the outline: [sideColor], or [fallback].
  Color outline(Color fallback) => sideColor ?? fallback;

  /// [padding] in whole art pixels of [grid]; null when no style sets one.
  PixelInsets? artPadding(PixelGrid grid, TextDirection direction) {
    final room = padding(direction);
    if (room == null) return null;
    int whole(double v) => math.max(0, grid.round(v));
    return (
      left: whole(room.left),
      top: whole(room.top),
      right: whole(room.right),
      bottom: whole(room.bottom),
    );
  }

  /// [minimumSize] in art pixels of [grid], rounded up; null when no style sets
  /// one.
  (int, int)? artMinimumSize(PixelGrid grid) {
    final least = minimumSize;
    if (least == null) return null;
    return (grid.ceil(least.width), grid.ceil(least.height));
  }

  /// The corners that [corners] asks for, or [fallback].
  ///
  /// Pixel's four corners are equal, so the first one that is set counts for
  /// all. [height] is the height in art pixels, which round corners need.
  List<int> cornerSteps(List<int> fallback, {required int height}) {
    final given = corners;
    final step =
        given?.topStart ??
        given?.topEnd ??
        given?.bottomStart ??
        given?.bottomEnd;
    return switch (step) {
      null => fallback,
      RawCorner.none => PixelCorners.none,
      RawCorner.extraSmall || RawCorner.small => PixelCorners.small,
      RawCorner.medium => PixelCorners.medium,
      RawCorner.large || RawCorner.extraLarge => PixelCorners.large,
      RawCorner.full => PixelCorners.circle(height),
    };
  }

  /// How far it stands out: [PixelStyleSlots.relief], or [fallback].
  PixelRelief relief(PixelRelief fallback) =>
      slot(PixelStyleSlots.relief) ?? fallback;

  /// The height of a raised button in art pixels: [fallback] times [depth].
  int band(int fallback) {
    final scale = depth;
    if (scale == null) return fallback;
    return math.max(0, (fallback * scale).round());
  }

  /// The mouse cursor: [mouseCursor], or [fallback].
  MouseCursor cursor(MouseCursor fallback) => mouseCursor ?? fallback;

  /// [base] with [textStyle] over it.
  TextStyle text(TextStyle base) => base.merge(textStyle);
}
