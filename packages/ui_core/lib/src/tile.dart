/// Repeats a small drawing as a pattern.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// A shader that repeats what [draw] draws in an area of [size], such as dots or a grain.
///
/// It is drawn only once and kept under [key], so use another key whenever [draw] draws something else. What goes over
/// an edge comes in at the opposite one. For squares that stay sharp, use [FilterQuality.none]. Null for [pixelRatio]
/// uses that of the app's first view.
///
/// Call it at each paint, and don't dispose the shader:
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
