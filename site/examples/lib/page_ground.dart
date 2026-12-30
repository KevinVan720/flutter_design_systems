import 'dart:async';

import 'package:flutter/widgets.dart';

/// The colour that an app's page stands on: of what is drawn as wide as
/// [context]'s window and over most of its height, with the veil over it while
/// something is open. Where that can't be told, as of a pattern, it is white
/// under dark words and black under light ones. Null while there is nothing.
Color? groundOf(BuildContext context) {
  final view = View.of(context);
  final window = view.physicalSize / view.devicePixelRatio;
  Color? ground, ink;
  void lay(Color? color) {
    if (color == null || color.a == 0) return;
    if (color.a == 1) {
      ground = color;
    } else if (ground case final under?) {
      ground = Color.alphaBlend(color, under);
    }
  }

  void look(Element element) {
    // What is kept but not shown.
    switch (element.widget) {
      case Offstage(offstage: true) || Visibility(visible: false):
        return;
      case _:
    }
    if (element case RenderObjectElement(:final renderObject)) {
      if (renderObject is! RenderBox || !renderObject.hasSize) return;
      final size = renderObject.size;
      // A page may end at the bar at its foot.
      if (size.width < window.width - 1 || size.height < window.height * .7) {
        return;
      }
    }
    switch (element.widget) {
      case ColoredBox(:final color):
        lay(color);
      case PhysicalModel(:final color):
        lay(color);
      case PhysicalShape(:final color):
        lay(color);
      case DecoratedBox(
        decoration: BoxDecoration(:final color, :final gradient),
        position: DecorationPosition.background,
      ):
        // The window's foot is what a browser's bar lies over.
        lay(gradient?.colors.last ?? color);
      case DefaultTextStyle(:final style):
        ink = style.color;
      case CustomPaint(:final painter?) when ground == null:
        final notes = _Notes();
        try {
          painter.paint(notes, window);
        } catch (_) {
          // It asked the canvas something: what it drew until then counts.
        }
        lay(notes.ground);
      case _:
    }
    element.visitChildren(look);
  }

  context.visitChildElements(look);
  return ground ??
      switch (ink?.computeLuminance()) {
        null => null,
        > .4 => const Color(0xff000000),
        _ => const Color(0xffffffff),
      };
}

/// A canvas on which nothing is drawn. It notes the colour of the first thing
/// that covers it.
class _Notes implements Canvas {
  Color? ground;

  void _cover(Paint paint) {
    if (paint.shader == null && paint.style == PaintingStyle.fill) {
      ground ??= paint.color;
    }
  }

  @override
  void drawPaint(Paint paint) => _cover(paint);
  @override
  void drawColor(Color color, BlendMode blendMode) => ground ??= color;
  @override
  void drawRect(Rect rect, Paint paint) => _cover(paint);
  @override
  void drawRRect(RRect rect, Paint paint) => _cover(paint);
  @override
  void drawRSuperellipse(RSuperellipse rect, Paint paint) => _cover(paint);
  @override
  void noSuchMethod(Invocation invocation) {}
}

/// Tells [onGround] of the colour that [child] stands on ([groundOf]), first
/// with its first frame, and then as it changes, once it has come to rest.
class PageGround extends StatefulWidget {
  const PageGround({super.key, required this.onGround, required this.child});

  final ValueChanged<Color> onGround;
  final Widget child;

  @override
  State<PageGround> createState() => _PageGroundState();
}

class _PageGroundState extends State<PageGround> {
  static const _rest = Duration(milliseconds: 250);

  Timer? _look;
  Color? _told;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPersistentFrameCallback((_) => _drawn());
  }

  @override
  void dispose() {
    _look?.cancel();
    super.dispose();
  }

  void _drawn() {
    if (!mounted) return;
    if (_told == null) {
      _tell();
    } else {
      _look ??= Timer(_rest, () {
        _look = null;
        _tell();
      });
    }
  }

  void _tell() {
    if (!mounted) return;
    final ground = groundOf(context);
    if (ground == null || ground == _told) return;
    _told = ground;
    widget.onGround(ground);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
