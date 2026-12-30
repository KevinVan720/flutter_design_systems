/// [tileShader]: a pattern drawn once and repeated.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// A shader that repeats what [draw] draws on an area of [size], from the canvas's
/// origin on to all sides: a grain, a screen of dots, a weave.
///
/// It is drawn once, on a screen with [pixelRatio] pixels to a logical one (that of
/// the app's first view when null), and kept under [key], so that the thousands of
/// dots of a grain cost no more than a plain colour, also while a page scrolls.
/// [key] names everything [draw] depends on but its size. What reaches past an edge
/// of the area comes in at the opposite one, so the pattern has no seams: [draw] is
/// called nine times, once for the area and once for each around it. With thousands
/// of marks leave out those beyond [Canvas.getLocalClipBounds].
///
/// Where the area lies between two pixels of the screen the pattern is smoothed. For
/// square specks that stay sharp give a [filterQuality] of [FilterQuality.none].
///
/// Ask for it in each paint; don't dispose it.
///
/// Draw it in white and tint it with a [ColorFilter], or in its own colours and
/// make it fainter with the paint's:
///
/// ```dart
/// canvas.drawRect(
///   Offset.zero & size,
///   Paint()
///     ..colorFilter = const ColorFilter.mode(
///       Color(0xFF8A6A3B),
///       BlendMode.srcIn,
///     )
///     ..shader = tileShader(
///       'dots',
///       size: const Size.square(6),
///       draw: (canvas) => canvas.drawCircle(
///         const Offset(3, 3),
///         1.2,
///         Paint()..color = const Color(0xFFFFFFFF),
///       ),
///     ),
/// );
/// ```
///
/// {@category Shapes & painting}
Shader tileShader(
  Object key, {
  required Size size,
  required void Function(Canvas canvas) draw,
  double? pixelRatio,
  FilterQuality filterQuality = FilterQuality.low,
}) {
  final ratio =
      pixelRatio ??
      PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ??
      3;
  final across = math.max(1, (size.width * ratio).round());
  final down = math.max(1, (size.height * ratio).round());
  final id = (key, size, across, down, filterQuality);
  final shader = _kept[id] =
      _kept.remove(id) ?? _drawn(size, across, down, draw, filterQuality);
  if (_kept.length > _most) _kept.remove(_kept.keys.first);
  return shader;
}

// The shaders, the one that was not asked for the longest time first.
final Map<Object, Shader> _kept = {};
const int _most = 64;

Shader _drawn(
  Size size,
  int across,
  int down,
  void Function(Canvas canvas) draw,
  FilterQuality filterQuality,
) {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(across / size.width, down / size.height)
    ..clipRect(Offset.zero & size);
  // Drawn each time, not recorded once: of a recorded picture with a single mark a
  // browser showed nothing here.
  for (var y = -1; y <= 1; y++) {
    for (var x = -1; x <= 1; x++) {
      canvas
        ..save()
        ..translate(x * size.width, y * size.height);
      draw(canvas);
      canvas.restore();
    }
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(across, down);
  picture.dispose();
  final shader = ImageShader(
    image,
    TileMode.repeated,
    TileMode.repeated,
    Float64List.fromList([
      ...[size.width / across, 0, 0, 0],
      ...[0, size.height / down, 0, 0],
      ...[0, 0, 1, 0],
      ...[0, 0, 0, 1],
    ]),
    filterQuality: filterQuality,
  );
  // The shader holds on to it.
  image.dispose();
  return shader;
}
