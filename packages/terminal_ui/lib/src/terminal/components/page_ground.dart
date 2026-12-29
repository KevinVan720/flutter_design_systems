/// The page's ground, with the bars printed on it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../page_pattern.dart';
import '../theme.dart';

/// What a page stands on: the theme's background, and its bars where it has some ([TermThemeData.pagePattern]). The
/// bars are printed on the page: each list or page in [child] that scrolls up and down moves those under it, and what
/// has a ground of its own covers them. [TermHost], [TermApp], [TermPageRoute] and [TermScaffold] draw it; a page of
/// your own takes it in place of a `ColoredBox` of the theme's background.
///
/// ```dart
/// TermPageGround(child: ListView(children: rows))
/// ```
class TermPageGround extends StatefulWidget {
  /// [child] on the page's ground.
  const TermPageGround({required this.child, super.key});

  /// What stands on the page.
  final Widget child;

  @override
  State<TermPageGround> createState() => _TermPageGroundState();
}

class _TermPageGroundState extends State<TermPageGround> {
  final _Scrolled _scrolled = _Scrolled();

  @override
  void dispose() {
    _scrolled.dispose();
    super.dispose();
  }

  // A list or page on this ground scrolled, or its content changed size.
  bool _seen(ScrollMetrics metrics, BuildContext? context) {
    if (metrics.axis != Axis.vertical || context == null || !context.mounted) {
      return false;
    }
    if (context.findAncestorStateOfType<_TermPageGroundState>() == this) {
      final area = context.findAncestorStateOfType<ScrollableState>();
      // The words of a field scroll in its frame, over the page.
      if (area != null &&
          context.findAncestorWidgetOfExactType<EditableText>() == null) {
        _scrolled.moved(area);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    // The same tree with bars and without, so a change of style keeps what
    // stands on the page.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _seen(n.metrics, n.context),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _seen(n.metrics, n.context),
        child: CustomPaint(
          painter: _GroundPainter(
            background: theme.background,
            pattern: theme.pagePattern,
            line: context.termGrid.lineHeight,
            // The page's first line starts under the status bar.
            top: MediaQuery.maybePaddingOf(context)?.top ?? 0,
            scrolled: _scrolled,
            page: context,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// The lists and pages that scroll on a ground.
class _Scrolled extends ChangeNotifier {
  final Map<ScrollableState, ({RenderBox box, List<ScrollableState> around})>
  _areas = {};

  void moved(ScrollableState area) {
    // Found now: while a frame is painted, one just taken off the page can't
    // be asked where it stood.
    final box = area.context.findRenderObject();
    if (box is! RenderBox) return;
    _areas[area] = (box: box, around: _around(area));
    notifyListeners();
  }

  static List<ScrollableState> _around(ScrollableState area) {
    final around = <ScrollableState>[];
    var at = area.context.findAncestorStateOfType<ScrollableState>();
    while (at != null) {
      around.add(at);
      at = at.context.findAncestorStateOfType<ScrollableState>();
    }
    return around;
  }

  static double _down(ScrollableState area) {
    if (!area.mounted ||
        !area.position.hasPixels ||
        area.position.axis != Axis.vertical) {
      return 0;
    }
    final pixels = area.position.pixels;
    return axisDirectionIsReversed(area.axisDirection) ? pixels : -pixels;
  }

  // What the ground painted last, and whether the next frame is looked at.
  List<(Rect, double)> _painted = const [];
  bool _watching = false;
  bool _gone = false;

  /// Where each shows on [ground] now that it has moved its content, and how
  /// far down; the ground paints them next. One taken away, or moved by what
  /// stands beside it, says nothing: as long as there are some, each frame is
  /// looked at for that.
  List<(Rect, double)> paintOn(RenderObject ground) {
    _painted = _shownOn(ground);
    _watch(ground);
    return _painted;
  }

  void _watch(RenderObject ground) {
    if (_painted.isEmpty || _watching) return;
    _watching = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (_gone || !ground.attached) return;
      if (listEquals(_shownOn(ground), _painted)) {
        _watch(ground);
      } else {
        notifyListeners();
      }
    }, debugLabel: 'TermPageGround');
  }

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }

  // One that stands in another after it.
  List<(Rect, double)> _shownOn(RenderObject ground) {
    _areas.removeWhere((area, _) => !area.mounted);
    final moved = [
      for (final MapEntry(key: area, value: at) in _areas.entries)
        if (at.box.attached && _down(area) != 0) (area, at.box, at.around),
    ]..sort((a, b) => a.$3.length.compareTo(b.$3.length));
    return [
      for (final (area, box, around) in moved)
        if (_shownIn(ground, box) case final shown?)
          (
            shown,
            around
                .where(_areas.containsKey)
                .fold(_down(area), (down, at) => down + _down(at)),
          ),
    ];
  }

  // Where [area] shows on [ground]; null where it is not painted (a page
  // under another, a tab that is not open).
  static Rect? _shownIn(RenderObject ground, RenderBox area) {
    if (!area.hasSize) return null;
    var box = Offset.zero & area.size;
    RenderObject child = area;
    while (child != ground) {
      final parent = child.parent;
      if (parent == null || !_paints(parent, child)) return null;
      final to = Matrix4.identity();
      parent.applyPaintTransform(child, to);
      box = MatrixUtils.transformRect(to, box);
      if (parent.describeApproximatePaintClip(child) case final clip?) {
        box = box.intersect(clip);
      }
      if (box.isEmpty) return null;
      child = parent;
    }
    return box;
  }

  // A stack of pages (an overlay, an indexed stack) says which it paints only
  // by which it lets a screen reader visit.
  static bool _paints(RenderObject parent, RenderObject child) {
    if (!parent.paintsChild(child)) return false;
    if (child.parentData is! StackParentData) return true;
    var visited = false;
    parent.visitChildrenForSemantics((c) => visited = visited || c == child);
    return visited;
  }
}

class _GroundPainter extends CustomPainter {
  _GroundPainter({
    required this.background,
    required this.pattern,
    required this.line,
    required this.top,
    required this.scrolled,
    required this.page,
  }) : super(repaint: pattern.isNone ? null : scrolled);

  final Color background;
  final TermPagePattern pattern;
  final double line;
  final double top;
  final _Scrolled scrolled;

  /// The ground's own place in the tree.
  final BuildContext page;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    canvas.drawRect(whole, Paint()..color = background);
    if (pattern.isNone) return;
    _bars(canvas, whole, 0);
    final ground = page.findRenderObject();
    if (ground == null) return;
    for (final (box, down) in scrolled.paintOn(ground)) {
      canvas
        ..save()
        ..clipRect(box)
        ..drawRect(box, Paint()..color = background);
      _bars(canvas, box, down);
      canvas.restore();
    }
  }

  // The bars that cross [box], moved [down] from their place on the page.
  void _bars(Canvas canvas, Rect box, double down) {
    final high = pattern.lines * line;
    final each = high + pattern.gap * line;
    if (each <= 0) return;
    final paint = Paint()..color = pattern.color;
    final first = top + pattern.gap * line + down;
    var y = first + ((box.top - first) / each).floorToDouble() * each;
    for (; y < box.bottom; y += each) {
      canvas.drawRect(Rect.fromLTWH(box.left, y, box.width, high), paint);
    }
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.background != background ||
      old.pattern != pattern ||
      old.line != line ||
      old.top != top ||
      old.scrolled != scrolled;
}
