import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A small picture of a palette, for a list to choose from.
///
/// A screen reader skips it without a [semanticLabel], so the text beside it
/// must say the palette's name.
///
/// ```dart
/// RadioGroup<String>(
///   groupValue: paletteId,
///   onChanged: (id) => savePalette(id!),
///   child: Column(
///     children: [
///       for (final palette in palettes)
///         LedgerRadio<String>(
///           value: palette.id,
///           label: Text(palette.label),
///           leading: LedgerPaletteSwatch(palette),
///         ),
///     ],
///   ),
/// )
/// ```
class LedgerPaletteSwatch extends StatelessWidget {
  /// A picture of [palette].
  const LedgerPaletteSwatch(
    this.palette, {
    this.size = 20,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette: its first colour is the accent colour, its second one the
  /// background.
  final RawNamedPalette palette;

  /// Its height.
  final double size;

  /// Whether it shows the light or the dark colours; null follows the theme.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final swatches = palette.swatchesFor(brightness ?? t.brightness);
    final face = CustomPaint(
      size: Size(size * _ratio, size),
      painter: _SlipPainter(
        seal: swatches.first,
        paper: swatches.length > 1 ? swatches[1] : t.background,
        rule: t.textSecondary,
        corner: t.shapeScheme.corners.small,
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: face)
        : Semantics(label: label, image: true, child: face);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(DoubleProperty('size', size, defaultValue: 20))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }

  static const double _ratio = 1.4;
}

/// Paints the picture.
class _SlipPainter extends CustomPainter {
  const _SlipPainter({
    required this.seal,
    required this.paper,
    required this.rule,
    required this.corner,
  });

  final Color seal;
  final Color paper;
  final Color rule;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final slip = RRect.fromRectAndRadius(
      box.deflate(_rule / 2),
      Radius.circular(corner),
    );
    canvas.drawRRect(slip, Paint()..color = paper);
    canvas.drawRRect(
      slip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _rule
        ..color = rule,
    );
    // The seal: a disc 0.5 of the slip's height across, in a ring of its ink
    // 0.72 across, as the seal's own fine ring stands round its wash.
    final centre = box.center;
    final h = size.height;
    canvas.drawCircle(centre, h * .25, Paint()..color = seal);
    canvas.drawCircle(
      centre,
      h * .36,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _rule
        ..color = seal,
    );
  }

  @override
  bool shouldRepaint(_SlipPainter old) =>
      old.seal != seal ||
      old.paper != paper ||
      old.rule != rule ||
      old.corner != corner;

  static const double _rule = 1;
}
