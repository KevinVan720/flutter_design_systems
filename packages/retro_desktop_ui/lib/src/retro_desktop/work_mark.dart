import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/layout.dart';
import 'parts/marks.dart';
import 'parts/steps.dart';
import 'pixels.dart';
import 'shapes.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step of
/// a plan. The desktop's own small pictures: a box with three dots waits, the
/// busy watch or hourglass is at work, a box with two bars is a pause, a
/// balloon with a question mark needs its reader, a balloon with a tick is
/// done, and the stop sign has failed.
///
/// When [state] changes, one picture dissolves into the other pixel by pixel.
/// Under Reduce Motion nothing ticks and the pictures change for a moment into
/// each other. A screen reader hears the state in words, or [semanticLabel];
/// beside words that say it already, give an empty one and the mark is silent.
///
/// ```dart
/// const RetroDesktopWorkMark(state: RawWorkState.working)
/// ```
class RetroDesktopWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const RetroDesktopWorkMark({
    super.key,
    required this.state,
    this.size = 16,
    this.semanticLabel,
    this.style,
  });

  /// Where the work stands.
  final RawWorkState state;

  /// Its side, at the reader's normal text size; it grows with the text. The
  /// picture is 16 pixels across: 16, 24 and 32 are the sizes it is sharpest
  /// at.
  final double size;

  /// What a screen reader hears; null: the state in the reader's language;
  /// empty: nothing.
  final String? semanticLabel;

  /// This part's style, over [RetroDesktopThemeData.workMarkTheme]: `fill` the
  /// paper of the pictures, `foreground` their lines.
  ///
  /// Reads only `fill`, `foreground` and `motion`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, t.workMarkTheme], get, const {});
    final pictures = t.colors.illustration;
    final line = slot((s) => s.foregroundColor) ?? const Color(0xff000000);
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ??
          t.workMarkTheme.motion ??
          retroDesktopPace(t.motion.state),
      // The watch's hand ticks round in twelve steps.
      turnTime: const Duration(milliseconds: 1800),
      builder: (context, details) => retroDesktopOwnSize(
        width: MediaQuery.textScalerOf(context).scale(size),
        height: MediaQuery.textScalerOf(context).scale(size),
        alignment: Alignment.center,
        child: AnimatedBuilder(
          animation: details.repaint,
          builder: (context, _) => RetroDesktopPixelPaint(
            painter: _PicturePainter(
              details,
              pixelRatio: MediaQuery.devicePixelRatioOf(context),
              isHourglass: t.busy == RetroDesktopBusyMark.hourglass,
              chisel: t.chisel,
              rtl: Directionality.of(context) == TextDirection.rtl,
              still: rawReduceMotionOf(context),
              colors: {
                'k': line,
                'w': slot((s) => s.backgroundColor) ?? const Color(0xffffffff),
                'g': const Color(0xff8a8a8a),
                'm': line,
                'b': pictures.note,
                'r': pictures.stop,
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(DoubleProperty('size', size, defaultValue: 16.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _PicturePainter extends RetroDesktopPixelPainter {
  const _PicturePainter(
    this.details, {
    required this.pixelRatio,
    required this.isHourglass,
    required this.chisel,
    required this.rtl,
    required this.still,
    required this.colors,
  });

  final RawWorkMarkDetails details;
  final double pixelRatio;
  final bool isHourglass;
  final bool chisel;
  final bool rtl;
  final bool still;
  final Map<String, Color> colors;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    final edges = _edges(size.shortestSide * pixelRatio);
    final wide = edges.last / pixelRatio;
    final left = px.x((size.width - wide) / 2);
    final top = px.y((size.height - wide) / 2);
    final there = [
      for (final state in RawWorkState.values)
        if (details.shareOf(state) > 0) state,
    ];
    if (still || there.length < 2) {
      for (final state in there) {
        final share = details.shareOf(state).clamp(0.0, 1.0);
        _draw(px, _rows(state), left, top, edges, (x, y) => true, share);
      }
      return;
    }
    // Pixel by pixel, the new one's share of them in whole steps.
    final share = retroDesktopStepped(details.shareOf(details.state), 4);
    for (final state in there) {
      final isNew = state == details.state;
      if (!isNew && state != there.firstWhere((s) => s != details.state)) {
        continue;
      }
      _draw(px, _rows(state), left, top, edges, (x, y) {
        return (retroDesktopDissolveAt(x, y) < share) == isNew;
      }, 1);
    }
  }

  // Where the picture's sixteen pixels begin and end, in pixels of the device: each as wide as the next where that
  // nearly fills [side]; else a pixel wider here and there, the same from both sides, so the picture is as large as an
  // icon beside it.
  static List<int> _edges(double side) {
    final even = (side / 16 + .01).floor();
    if (even > 0 && even * 16 >= side * .9) {
      return [for (var i = 0; i <= 16; i++) i * even];
    }
    final whole = math.max(16, side.round());
    final half = [for (var i = 0; i <= 8; i++) (i * whole / 16).round()];
    return [...half, for (var i = 7; i >= 0; i--) whole - half[i]];
  }

  List<String> _rows(RawWorkState state) => state == RawWorkState.working
      ? retroDesktopBusyRows(
          chisel: isHourglass,
          progress: retroDesktopStepped(details.turn, 12),
        )
      : retroDesktopWorkRows(
          state,
          chisel: chisel,
          rtl: rtl,
          turnedQuestion: details.questionMark != '?',
        );

  void _draw(
    RetroDesktopPixelGrid px,
    List<String> rows,
    double left,
    double top,
    List<int> edges,
    bool Function(int x, int y) shown,
    double opacity,
  ) {
    for (final (y, row) in rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        final color = colors[row[x]];
        if (color == null || !shown(x, y)) continue;
        px.fillExact(
          left + edges[x] / pixelRatio,
          top + edges[y] / pixelRatio,
          left + edges[x + 1] / pixelRatio,
          top + edges[y + 1] / pixelRatio,
          color.withValues(alpha: color.a * opacity),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PicturePainter old) => true;
}
