import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'component_themes.dart' show RetroDesktopStyle;
import 'parts/face.dart' show retroDesktopPartStyled;

/// The background of the desktop: one colour, a pattern of pixels, or a picture that is repeated.
///
/// A colour that is null comes from the theme. It is a [Decoration], so a `DecoratedBox` can show it anywhere.
///
/// ```dart
/// RetroDesktopThemeData(colors: colors, desktop: RetroDesktopPattern.bricks)
/// ```
@immutable
class RetroDesktopPattern extends Decoration {
  /// One colour; null takes the theme's.
  const RetroDesktopPattern.solid({Color? color})
    : paper = color,
      color = null,
      rows = const [],
      cell = 1,
      image = null;

  /// A pattern: in [rows], "1" is a pixel of [color] and "0" one of [paper]. All rows need the same length.
  const RetroDesktopPattern.bitmap(
    this.rows, {
    this.color,
    this.paper,
    this.cell = 1,
  }) : assert(cell > 0),
       image = null;

  /// A picture that is repeated in its own size.
  const RetroDesktopPattern.image(ImageProvider this.image, {this.paper})
    : color = null,
      rows = const [],
      cell = 1;

  /// Every other pixel, as grey was drawn on a screen without greys.
  static const RetroDesktopPattern dither = RetroDesktopPattern.bitmap([
    '10',
    '01',
  ]);

  /// Squares of four pixels.
  static const RetroDesktopPattern checker = RetroDesktopPattern.bitmap([
    '11110000',
    '11110000',
    '11110000',
    '11110000',
    '00001111',
    '00001111',
    '00001111',
    '00001111',
  ]);

  /// A brick wall.
  static const RetroDesktopPattern bricks = RetroDesktopPattern.bitmap([
    '11111111',
    '10000000',
    '10000000',
    '10000000',
    '11111111',
    '00001000',
    '00001000',
    '00001000',
  ]);

  /// A woven basket.
  static const RetroDesktopPattern weave = RetroDesktopPattern.bitmap([
    '11100010',
    '01110000',
    '00111000',
    '00010001',
    '10001110',
    '00000111',
    '10000011',
    '11000001',
  ]);

  /// The pattern, "1" for [color] and "0" for [paper]; empty for one colour or a picture.
  final List<String> rows;

  /// The colour of the pattern; null takes `desktopThreadDark` of the theme's colours.
  final Color? color;

  /// The background colour; null takes `desktop` of the theme's colours.
  final Color? paper;

  /// The width and height of a pixel of the pattern.
  final double cell;

  /// The picture of a [RetroDesktopPattern.image].
  final ImageProvider? image;

  /// This pattern with the colours of [colors] where it has none.
  RetroDesktopPattern resolve(RetroDesktopColors colors) {
    if (image != null) {
      return RetroDesktopPattern.image(image!, paper: paper ?? colors.desktop);
    }
    if (rows.isEmpty) {
      return RetroDesktopPattern.solid(color: paper ?? colors.desktop);
    }
    return RetroDesktopPattern.bitmap(
      rows,
      color: color ?? colors.desktopThreadDark,
      paper: paper ?? colors.desktop,
      cell: cell,
    );
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    if (image != null) {
      return BoxDecoration(
        color: paper,
        image: DecorationImage(
          image: image!,
          repeat: ImageRepeat.repeat,
          alignment: Alignment.topLeft,
          filterQuality: FilterQuality.none,
        ),
      ).createBoxPainter(onChanged);
    }
    return _PatternPainter(this);
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopPattern &&
      listEquals(other.rows, rows) &&
      other.color == color &&
      other.paper == paper &&
      other.cell == cell &&
      other.image == image;
  @override
  int get hashCode =>
      Object.hash(Object.hashAll(rows), color, paper, cell, image);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('rows', rows, defaultValue: const <String>[]),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('paper', paper, defaultValue: null))
      ..add(DoubleProperty('cell', cell, defaultValue: 1))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      );
  }
}

class _PatternPainter extends BoxPainter {
  _PatternPainter(this.pattern);
  final RetroDesktopPattern pattern;
  ui.Image? _tile;
  double? _tileRatio;

  ui.Image _tileAt(double ratio) {
    final made = _tile;
    if (made != null && _tileRatio == ratio) return made;
    made?.dispose();
    final rows = pattern.rows;
    final side = (pattern.cell * ratio).round().clamp(1, 1 << 12).toDouble();
    final width = rows.fold<int>(0, (w, r) => r.length > w ? r.length : w);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final ink = Paint()
      ..color = pattern.color ?? const Color(0xFF000000)
      ..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      for (var x = 0; x < row.length; x++) {
        if (row.codeUnitAt(x) == 0x31) {
          canvas.drawRect(Rect.fromLTWH(x * side, y * side, side, side), ink);
        }
      }
    }
    final picture = recorder.endRecording();
    final tile = picture.toImageSync(
      (width * side).toInt(),
      (rows.length * side).toInt(),
    );
    picture.dispose();
    _tileRatio = ratio;
    return _tile = tile;
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = offset & size;
    final paper = pattern.paper;
    if (paper != null) canvas.drawRect(rect, Paint()..color = paper);
    if (pattern.rows.isEmpty || pattern.rows.every((r) => r.isEmpty)) return;
    final ratio = configuration.devicePixelRatio ?? 1;
    final tile = _tileAt(ratio);
    // One tile pixel on one device pixel, from the box's corner.
    final transform = Matrix4.identity()
      ..translateByDouble(offset.dx, offset.dy, 0, 1)
      ..scaleByDouble(1 / ratio, 1 / ratio, 1, 1);
    canvas.drawRect(
      rect,
      Paint()
        ..isAntiAlias = false
        ..shader = ImageShader(
          tile,
          TileMode.repeated,
          TileMode.repeated,
          transform.storage,
          filterQuality: FilterQuality.none,
        ),
    );
  }

  @override
  void dispose() {
    _tile?.dispose();
    _tile = null;
    super.dispose();
  }
}

/// The background of the desktop, behind [child].
///
/// `RetroDesktopApp` has one by itself.
///
/// ```dart
/// RetroDesktopDesk(child: Center(child: Text('Nothing open')))
/// ```
class RetroDesktopDesk extends StatelessWidget {
  /// A desktop behind [child].
  const RetroDesktopDesk({
    super.key,
    this.style,
    this.pattern,
    required this.child,
  });

  /// The pattern; null takes [RetroDesktopThemeData.desktop].
  final RetroDesktopPattern? pattern;

  /// What is on it.
  final Widget child;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).desktopTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    // Resolved one by one, so a copy of this file that owns its pattern class still takes the theme's.
    final Decoration drawn =
        pattern?.resolve(t.colors) ?? t.desktop.resolve(t.colors);
    return DecoratedBox(
      // One kind of box on plain paper and on a pattern: what stands on the desk keeps its place, a field its focus,
      // as the style changes.
      decoration: switch (drawn) {
        RetroDesktopPattern(rows: [], image: null, :final paper?) =>
          BoxDecoration(color: paper),
        _ => drawn,
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<RetroDesktopPattern>(
        'pattern',
        pattern,
        defaultValue: null,
      ),
    );
  }
}
