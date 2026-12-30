// Content that scrolls under a chrome rim. Internal.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../material/metal.dart';
import '../material/paint.dart';

/// Content that scrolls below a chrome edge of the width [inset], as the rows
/// of a menu. A shadow falls from the edge where there is more to scroll to.
///
/// With [rowExtent], a list that doesn't fit is made a little shorter, so that
/// it ends in the middle of a row and shows that there is more.
///
/// It follows the nearest scroll view in it. When two of them stand round the
/// same one, the inner one draws the shadow.
class RimScroll extends StatefulWidget {
  /// Cuts [child] inside the edge and draws the shadows.
  const RimScroll({
    super.key,
    required this.child,
    this.inset = 0,
    this.radius = 0,
    this.clip = true,
    this.rowExtent,
    this.rowLead = 0,
  });

  /// The content with its scroll view.
  final Widget child;

  /// The width of the edge.
  final double inset;

  /// The corner radius of the box.
  final double radius;

  /// Whether the content is cut inside the edge. False when the scroll view
  /// does that itself and has no edge over it.
  final bool clip;

  /// The height of a row when all have the same; null when the content isn't
  /// rows, so the box isn't made shorter.
  final double? rowExtent;

  /// The space before the first row in the content.
  final double rowLead;

  @override
  State<RimScroll> createState() => _RimScrollState();
}

/// How much content there is past each side, from 0 to 1.
@immutable
class _Past {
  const _Past(this.top, this.bottom, this.left, this.right);

  static const none = _Past(0, 0, 0, 0);

  final double top, bottom, left, right;

  @override
  bool operator ==(Object other) =>
      other is _Past &&
      other.top == top &&
      other.bottom == bottom &&
      other.left == left &&
      other.right == right;

  @override
  int get hashCode => Object.hash(top, bottom, left, right);
}

// The notifications a RimScroll has shaded already, so an outer one leaves
// them alone.
final Expando<bool> _shaded = Expando('shaded by a RimScroll');

class _RimScrollState extends State<RimScroll> {
  final _past = ValueNotifier(_Past.none);

  // The rows' whole length and what the box holds besides its scroll view,
  // read from the last vertical metrics: whether the rows fit the room.
  double? _content;
  double _chrome = 0;

  // A row's worth: the shade is at its darkest once this much is past.
  static const double _row = 24;

  bool _read(ScrollNotification? scroll, ScrollMetricsNotification? sized) {
    final Notification n = scroll ?? sized!;
    if ((scroll?.depth ?? sized!.depth) != 0 || _shaded[n] == true) {
      return false;
    }
    _shaded[n] = true;
    final m = scroll?.metrics ?? sized!.metrics;
    if (!m.hasContentDimensions || !m.hasPixels) return false;
    if (widget.rowExtent != null && m.axis == Axis.vertical) _measure(m);
    final before = (m.extentBefore / _row).clamp(0.0, 1.0);
    final after = (m.extentAfter / _row).clamp(0.0, 1.0);
    _past.value = switch (m.axisDirection) {
      AxisDirection.down => _Past(before, after, 0, 0),
      AxisDirection.up => _Past(after, before, 0, 0),
      AxisDirection.right => _Past(0, 0, before, after),
      AxisDirection.left => _Past(0, 0, after, before),
    };
    return false;
  }

  void _measure(ScrollMetrics m) {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      // A view given less room starts a scroll of its own as it is laid out.
      scheduler.addPostFrameCallback((_) {
        if (mounted) _measure(m);
      }, debugLabel: 'RimScroll.measure');
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final content = m.maxScrollExtent - m.minScrollExtent + m.viewportDimension;
    final chrome = box.size.height - m.viewportDimension;
    final was = _content;
    if (was != null &&
        (was - content).abs() < 0.5 &&
        (_chrome - chrome).abs() < 0.5) {
      return;
    }
    setState(() {
      _content = content;
      _chrome = chrome;
    });
  }

  @override
  void dispose() {
    _past.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final face = _Face(widget.inset, widget.radius);
    Widget child = widget.child;
    if (widget.clip) {
      child = ClipRRect(clipper: _FaceClipper(face), child: child);
    }
    child = StreamlinePaint(
      foregroundPainter: _ShadePainter(_past, face, m.night),
      child: child,
    );
    final extent = widget.rowExtent;
    if (extent != null) {
      child = _RowCut(
        extent: extent,
        lead: widget.rowLead,
        content: _content,
        chrome: _chrome,
        child: child,
      );
    }
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _read(null, n),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _read(n, null),
        child: child,
      ),
    );
  }
}

@immutable
class _Face {
  const _Face(this.inset, this.radius);

  final double inset, radius;

  RRect of(Size s) => RRect.fromRectAndRadius(
    Offset.zero & s,
    Radius.circular(radius),
  ).deflate(inset);

  @override
  bool operator ==(Object other) =>
      other is _Face && other.inset == inset && other.radius == radius;

  @override
  int get hashCode => Object.hash(inset, radius);
}

class _FaceClipper extends CustomClipper<RRect> {
  _FaceClipper(this.face);

  final _Face face;

  @override
  RRect getClip(Size size) => face.of(size);

  @override
  bool shouldReclip(_FaceClipper old) => old.face != face;
}

class _ShadePainter extends CustomPainter {
  _ShadePainter(this.past, this.face, this.night) : super(repaint: past);

  final ValueNotifier<_Past> past;
  final _Face face;
  final bool night;

  // How far the rim's shadow reaches across the rows, and how dark it is at
  // the rim when a full row lies past it.
  static const double _reach = 20;

  @override
  void paint(Canvas c, Size s) {
    final p = past.value;
    if (p == _Past.none) return;
    final f = face.of(s);
    final r = f.outerRect;
    final dark = night ? 0.62 : 0.34;
    void band(double amount, Rect at, Alignment from, Alignment to) {
      if (amount <= 0) return;
      // Eased toward the end, as a shadow softens.
      final a = dark * math.sin(amount * math.pi / 2);
      c.rect(
        at,
        Ink.along(
          from.withinRect(at),
          to.withinRect(at),
          [
            Color.fromRGBO(0, 0, 0, a),
            Color.fromRGBO(0, 0, 0, a * 0.4),
            const Color(0x00000000),
          ],
          const [0, 0.4, 1],
        ),
        within: f,
      );
    }

    final reachY = math.min(_reach, r.height / 3);
    final reachX = math.min(_reach, r.width / 3);
    band(
      p.top,
      Rect.fromLTWH(r.left, r.top, r.width, reachY),
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    band(
      p.bottom,
      Rect.fromLTWH(r.left, r.bottom - reachY, r.width, reachY),
      Alignment.bottomCenter,
      Alignment.topCenter,
    );
    band(
      p.left,
      Rect.fromLTWH(r.left, r.top, reachX, r.height),
      Alignment.centerLeft,
      Alignment.centerRight,
    );
    band(
      p.right,
      Rect.fromLTWH(r.right - reachX, r.top, reachX, r.height),
      Alignment.centerRight,
      Alignment.centerLeft,
    );
  }

  @override
  bool shouldRepaint(_ShadePainter old) =>
      old.past != past || old.face != face || old.night != night;
}

// Lays its child out no taller than ends through a row's words, where the rows
// run past the room.
class _RowCut extends SingleChildRenderObjectWidget {
  const _RowCut({
    required this.extent,
    required this.lead,
    required this.content,
    required this.chrome,
    super.child,
  });

  final double extent, lead, chrome;
  final double? content;

  @override
  _RenderRowCut createRenderObject(BuildContext context) =>
      _RenderRowCut(extent, lead, content, chrome);

  @override
  void updateRenderObject(BuildContext context, _RenderRowCut r) => r
    ..extent = extent
    ..lead = lead
    ..content = content
    ..chrome = chrome;
}

class _RenderRowCut extends RenderProxyBox {
  _RenderRowCut(this._extent, this._lead, this._content, this._chrome);

  // How far down its last row a cut list ends: through the row's words.
  static const double _cutAt = 0.6;

  double _extent, _lead, _chrome;
  double? _content;

  set extent(double v) => _set(_extent != v, () => _extent = v);
  set lead(double v) => _set(_lead != v, () => _lead = v);
  set content(double? v) => _set(_content != v, () => _content = v);
  set chrome(double v) => _set(_chrome != v, () => _chrome = v);

  void _set(bool changed, VoidCallback apply) {
    if (!changed) return;
    apply();
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    var inner = constraints;
    final content = _content;
    if (content != null && constraints.hasBoundedHeight) {
      final max = constraints.maxHeight;
      if (_chrome + content > max + 0.5) {
        // How many rows the room shows, and how far into the last it ends.
        final rows = (max - _chrome - _lead) / _extent;
        final whole = rows.floor();
        final part = rows - whole;
        // A row's words stand in its middle third, and the rim covers a
        // little of what scrolls: a cut short of half way shows no words,
        // one past three quarters all of them. End such a list three fifths
        // of the way down this row, or the last whole one.
        if (part < 0.5 || part > 0.72) {
          final k = part > 0.72 ? whole : whole - 1;
          final height = _chrome + _lead + (k + _cutAt) * _extent;
          if (k >= 1) {
            inner = constraints.copyWith(
              maxHeight: math.max(height, constraints.minHeight),
            );
          }
        }
      }
    }
    child.layout(inner, parentUsesSize: true);
    size = constraints.constrain(child.size);
  }
}
