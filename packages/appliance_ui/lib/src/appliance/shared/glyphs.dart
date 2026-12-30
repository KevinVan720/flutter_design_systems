/// Appliance's icons, and the size of a text.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../lists.dart' show ApplianceChevronPainter;
import '../theme.dart';

/// Draws a magnifying glass.
class ApplianceLensPainter extends CustomPainter {
  /// A magnifying glass in [color].
  ApplianceLensPainter(this.color);

  /// The colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(Offset(s * 0.44, s * 0.44), s * 0.3, paint)
      ..drawLine(Offset(s * 0.66, s * 0.66), Offset(s * 0.88, s * 0.88), paint);
  }

  @override
  bool shouldRepaint(ApplianceLensPainter old) => old.color != color;
}

/// Draws a cross.
class ApplianceCrossPainter extends CustomPainter {
  /// A cross in [color].
  ApplianceCrossPainter(this.color);

  /// The colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(s * 0.25, s * 0.25), Offset(s * 0.75, s * 0.75), paint)
      ..drawLine(Offset(s * 0.75, s * 0.25), Offset(s * 0.25, s * 0.75), paint);
  }

  @override
  bool shouldRepaint(ApplianceCrossPainter old) => old.color != color;
}

/// Draws the two arrows at the end of a field that opens a list.
class ApplianceUpDownPainter extends CustomPainter {
  /// The arrows in [color].
  ApplianceUpDownPainter(this.color);

  /// The size.
  static const Size size = Size(10, 16);

  /// The colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        Path()
          ..moveTo(1, h * 0.38)
          ..lineTo(w / 2, h * 0.12)
          ..lineTo(w - 1, h * 0.38),
        paint,
      )
      ..drawPath(
        Path()
          ..moveTo(1, h * 0.62)
          ..lineTo(w / 2, h * 0.88)
          ..lineTo(w - 1, h * 0.62),
        paint,
      );
  }

  @override
  bool shouldRepaint(ApplianceUpDownPainter old) => old.color != color;
}

/// An eye, or one with a line through it.
class _EyePainter extends CustomPainter {
  _EyePainter(this.color, {required this.struck});

  final Color color;
  final bool struck;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final eye = Path()
      ..moveTo(s * 0.08, s * 0.5)
      ..quadraticBezierTo(s * 0.5, s * 0.08, s * 0.92, s * 0.5)
      ..quadraticBezierTo(s * 0.5, s * 0.92, s * 0.08, s * 0.5)
      ..close();
    canvas
      ..drawPath(eye, paint)
      ..drawCircle(Offset(s * 0.5, s * 0.5), s * 0.14, paint);
    if (struck) {
      canvas.drawLine(
        Offset(s * 0.18, s * 0.82),
        Offset(s * 0.82, s * 0.18),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EyePainter old) =>
      old.color != color || old.struck != struck;
}

/// The icon for [glyph] in the theme, in [size] and [color]; a null colour
/// keeps that of the icons there.
Widget applianceGlyph(
  BuildContext context,
  RawGlyph glyph, {
  required double size,
  Color? color,
}) => IconTheme.merge(
  data: IconThemeData(size: size, color: color),
  child: ApplianceTheme.of(context).glyphs.build(context, glyph),
);

/// The size of a text on one line, at the user's text size.
Size applianceLabelSize(BuildContext context, String value, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: value, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final size = painter.size;
  painter.dispose();
  return size;
}

// Appliance's own glyphs, each a WidgetBuilder for its RawGlyphs: a painted
// one fills a square of the IconTheme's size in its colour; the rest are
// Lucide's, as an Icon draws them.
Widget _painted(BuildContext context, CustomPainter Function(Color) painter) {
  final icons = IconTheme.of(context);
  return SizedBox.square(
    dimension: icons.size ?? 24,
    child: CustomPaint(
      painter: painter(icons.color ?? const Color(0xFF000000)),
    ),
  );
}

/// A cross, as to clear a field.
Widget applianceCrossGlyph(BuildContext context) =>
    _painted(context, ApplianceCrossPainter.new);

/// A magnifying glass, to search.
Widget applianceLensGlyph(BuildContext context) =>
    _painted(context, ApplianceLensPainter.new);

/// Two arrows, for a field that opens a list.
Widget applianceUpDownGlyph(BuildContext context) {
  final icons = IconTheme.of(context);
  final size = icons.size ?? 24;
  return SizedBox(
    width: size * 10 / 16,
    height: size,
    child: CustomPaint(
      painter: ApplianceUpDownPainter(icons.color ?? const Color(0xFF000000)),
    ),
  );
}

/// An arrow to the end.
Widget applianceChevronGlyph(BuildContext context) =>
    _painted(context, ApplianceChevronPainter.new);

/// An arrow to the start.
Widget applianceChevronStartGlyph(BuildContext context) =>
    Transform.flip(flipX: true, child: applianceChevronGlyph(context));

/// An eye, to show a password.
Widget applianceEyeGlyph(BuildContext context) =>
    _painted(context, (color) => _EyePainter(color, struck: false));

/// An eye with a line through it, to hide a password.
Widget applianceStruckEyeGlyph(BuildContext context) =>
    _painted(context, (color) => _EyePainter(color, struck: true));

/// An arrow, to go back.
Widget applianceBackGlyph(BuildContext context) =>
    const Icon(LucideIcons.arrowLeft);

/// A menu.
Widget applianceMenuGlyph(BuildContext context) => const Icon(LucideIcons.menu);

/// Three dots, for more.
Widget applianceMoreGlyph(BuildContext context) =>
    const Icon(LucideIcons.ellipsis);

/// An arrow down, to open.
Widget applianceExpandGlyph(BuildContext context) =>
    RotatedBox(quarterTurns: 1, child: applianceChevronGlyph(context));

/// An arrow up, to close.
Widget applianceCollapseGlyph(BuildContext context) =>
    RotatedBox(quarterTurns: 3, child: applianceChevronGlyph(context));

/// A cross, to close.
Widget applianceCloseGlyph(BuildContext context) => const Icon(LucideIcons.x);

/// A check mark.
Widget applianceCheckGlyph(BuildContext context) =>
    const Icon(LucideIcons.check);

/// A dash.
Widget applianceMinusGlyph(BuildContext context) =>
    const Icon(LucideIcons.minus);

/// A calendar.
Widget applianceCalendarGlyph(BuildContext context) =>
    const Icon(LucideIcons.calendar);

/// A clock.
Widget applianceClockGlyph(BuildContext context) =>
    const Icon(LucideIcons.clock);

/// Sorted upwards.
Widget applianceSortUpGlyph(BuildContext context) =>
    const Icon(LucideIcons.arrowUp);

/// Sorted downwards.
Widget applianceSortDownGlyph(BuildContext context) =>
    const Icon(LucideIcons.arrowDown);

/// A handle, to move a row.
Widget applianceGripGlyph(BuildContext context) =>
    const Icon(LucideIcons.gripVertical);

/// A plus, to add.
Widget appliancePlusGlyph(BuildContext context) => const Icon(LucideIcons.plus);

/// An arrow, to upload.
Widget applianceUploadGlyph(BuildContext context) =>
    const Icon(LucideIcons.upload);

/// A ring, for something that is loading.
Widget applianceBusyGlyph(BuildContext context) =>
    const Icon(LucideIcons.loader);

/// Information.
Widget applianceInfoGlyph(BuildContext context) => const Icon(LucideIcons.info);

/// Something that is done.
Widget applianceSuccessGlyph(BuildContext context) =>
    const Icon(LucideIcons.circleCheck);

/// A warning.
Widget applianceWarningGlyph(BuildContext context) =>
    const Icon(LucideIcons.triangleAlert);

/// An error.
Widget applianceErrorGlyph(BuildContext context) =>
    const Icon(LucideIcons.circleAlert);
