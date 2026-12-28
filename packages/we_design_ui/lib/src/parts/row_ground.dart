import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'common.dart';

/// How the ground of a group's rows looks. Not exported.
@immutable
class WeRowsLook {
  /// Rows on [fill].
  const WeRowsLook({
    required this.fill,
    required this.line,
    required this.corners,
    required this.edge,
    required this.nested,
  });

  /// The ground.
  final Color fill;

  /// The lines between the rows.
  final Color line;

  /// The corners of the whole.
  final BorderRadius corners;

  /// Whether it goes from edge to edge, with a line over the first row and
  /// under the last.
  final bool edge;

  /// Whether it stands in a row of another group, which has the ground.
  final bool nested;

  @override
  bool operator ==(Object other) =>
      other is WeRowsLook &&
      other.fill == fill &&
      other.line == line &&
      other.corners == corners &&
      other.edge == edge &&
      other.nested == nested;

  @override
  int get hashCode => Object.hash(fill, line, corners, edge, nested);
}

/// The ground under the [WeRowSpot]s in [child], with a line between them. It is
/// left out behind a [WeRowNote], so that the words stand on the page. Not
/// exported.
class WeRowsGround extends SingleChildRenderObjectWidget {
  /// The ground of [child].
  const WeRowsGround({
    super.key,
    required this.look,
    required this.indent,
    required super.child,
  });

  /// How it looks.
  final WeRowsLook look;

  /// How far in the lines between the rows begin.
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

/// The place of one row on a [WeRowsGround]. Not exported.
class WeRowSpot extends SingleChildRenderObjectWidget {
  /// The place of [child].
  const WeRowSpot({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSpot(note: false);
}

/// Words under a row's field, which stand on the page and not on the group's
/// ground. Not exported.
class WeRowNote extends SingleChildRenderObjectWidget {
  /// The place of [child].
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
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
