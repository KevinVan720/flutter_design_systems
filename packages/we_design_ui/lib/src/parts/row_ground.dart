import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../surface/surface.dart' show wePaintShadows;
import 'common.dart';

/// How the background of a group of rows looks.
@immutable
class WeRowsLook {
  /// Rows on [fill].
  const WeRowsLook({
    required this.fill,
    required this.line,
    required this.corners,
    required this.edge,
    required this.nested,
    this.rim,
    this.shadows,
  });

  /// The background.
  final Color fill;

  /// The colour of the lines between the rows.
  final Color line;

  /// The corners of the group.
  final BorderRadius corners;

  /// Whether it is as wide as the page, with a line above the first row and
  /// below the last.
  final bool edge;

  /// Whether it is in a row of another group, which has the background.
  final bool nested;

  /// The border that the style sets.
  final BorderSide? rim;

  /// The shadows that the style sets.
  final List<BoxShadow>? shadows;

  @override
  bool operator ==(Object other) =>
      other is WeRowsLook &&
      other.fill == fill &&
      other.line == line &&
      other.corners == corners &&
      other.edge == edge &&
      other.nested == nested &&
      other.rim == rim &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(fill, line, corners, edge, nested, rim);
}

/// The background and the lines behind the [WeRowSpot]s in [child]. A
/// [WeRowNote] has none.
class WeRowsGround extends SingleChildRenderObjectWidget {
  /// A background for [child].
  const WeRowsGround({
    super.key,
    required this.look,
    required this.indent,
    required super.child,
  });

  /// How it looks.
  final WeRowsLook look;

  /// The space before the lines between the rows.
  final double indent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGround(look, indent, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGround).set(
        look,
        indent,
        Directionality.of(context),
      );
}

/// A row on a [WeRowsGround].
class WeRowSpot extends SingleChildRenderObjectWidget {
  /// Marks [child].
  const WeRowSpot({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSpot(note: false);
}

/// A note below a row, without the background of the group.
class WeRowNote extends SingleChildRenderObjectWidget {
  /// Marks [child].
  const WeRowNote({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSpot(note: true);
}

class _RenderSpot extends RenderProxyBox {
  _RenderSpot({required this.note});

  final bool note;
  _RenderGround? _ground;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var up = parent;
    while (up != null && !(up is _RenderGround && !(note && up.look.nested))) {
      up = up.parent;
    }
    _ground = up as _RenderGround?;
    _ground
      ?.._spots.add(this)
      ..markNeedsPaint();
  }

  @override
  void detach() {
    _ground
      ?.._spots.remove(this)
      ..markNeedsPaint();
    _ground = null;
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    _ground?.markNeedsPaint();
  }
}

class _RenderGround extends RenderProxyBox {
  _RenderGround(this.look, this.indent, this.direction);

  WeRowsLook look;
  double indent;
  TextDirection direction;

  final Set<_RenderSpot> _spots = {};
  final LayerHandle<ClipPathLayer> _clip = LayerHandle();

  void set(WeRowsLook look, double indent, TextDirection direction) {
    if (look == this.look &&
        indent == this.indent &&
        direction == this.direction) {
      return;
    }
    this
      ..look = look
      ..indent = indent
      ..direction = direction;
    markNeedsPaint();
  }

  // Where the rows or the notes are, from the top.
  List<Rect> _places({required bool notes}) => [
    for (final spot in _spots)
      if (spot.note == notes && spot.hasSize)
        MatrixUtils.transformRect(
          spot.getTransformTo(this),
          Offset.zero & spot.size,
        ),
  ]..sort((a, b) => a.top.compareTo(b.top));

  @override
  void paint(PaintingContext context, Offset offset) {
    final notes = _places(notes: true);
    final grounds = <Rect>[];
    var top = 0.0;
    void ground(double bottom) {
      if (bottom > top + 0.01) {
        grounds.add(Rect.fromLTRB(0, top, size.width, bottom));
      }
    }

    for (final note in notes) {
      ground(note.top);
      if (note.bottom > top) top = note.bottom;
    }
    ground(size.height);
    final fill = Paint()..color = look.fill;
    for (final rect in grounds) {
      if (look.shadows case final own?) {
        wePaintShadows(
          context.canvas,
          look.corners.toRRect(rect.shift(offset)).scaleRadii(),
          own,
          1,
          isClear: look.fill.a < 1,
        );
      }
      context.canvas.drawRRect(
        look.corners.toRRect(rect.shift(offset)).scaleRadii(),
        fill,
      );
    }
    if (notes.isEmpty || look.corners == BorderRadius.zero) {
      _clip.layer = null;
      super.paint(context, offset);
    } else {
      // What a row draws keeps to the round corners over and under the words.
      final clip = Path();
      for (final rect in grounds) {
        clip.addRRect(look.corners.toRRect(rect).scaleRadii());
      }
      for (final note in notes) {
        clip.addRect(Rect.fromLTRB(0, note.top, size.width, note.bottom));
      }
      _clip.layer = context.pushClipPath(
        needsCompositing,
        offset,
        Offset.zero & size,
        clip,
        super.paint,
        oldLayer: _clip.layer,
      );
    }
    final ink = Paint()..color = look.line;
    void line(double left, double right, double y) => context.canvas.drawRect(
      Rect.fromLTRB(left, y, right, y + weLine).shift(offset),
      ink,
    );
    for (final (i, row) in _places(notes: false).indexed) {
      if (i == 0 || grounds.any((g) => (g.top - row.top).abs() < 0.01)) {
        continue;
      }
      direction == TextDirection.ltr
          ? line(row.left + indent, row.right, row.top)
          : line(row.left, row.right - indent, row.top);
    }
    if (look.edge) {
      for (final rect in grounds) {
        line(0, size.width, rect.top);
        line(0, size.width, rect.bottom - weLine);
      }
    }
    if (look.rim case final rim? when rim.style != BorderStyle.none) {
      for (final rect in grounds) {
        context.canvas.drawRRect(
          look.corners
              .toRRect(rect.shift(offset))
              .scaleRadii()
              .deflate(rim.width / 2),
          rim.toPaint(),
        );
      }
    }
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
