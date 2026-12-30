/// A row that scrolls sideways when it is too wide.
library;

import 'package:flutter/widgets.dart';

/// [child], a row of buttons or labels, which scrolls sideways when it is wider
/// than its space. Only then is it cut at the edges, so that shadows and light
/// show otherwise.
class StudioStrip extends StatefulWidget {
  /// A row that scrolls when it needs to.
  const StudioStrip({super.key, required this.child, this.fill = false});

  /// The row.
  final Widget child;

  /// Whether it is at least as wide as its space.
  final bool fill;

  @override
  State<StudioStrip> createState() => _StudioStripState();
}

class _StudioStripState extends State<StudioStrip> {
  bool _scrolls = false;

  bool _measured(ScrollMetricsNotification note) {
    final scrolls = note.metrics.maxScrollExtent > 0;
    if (scrolls != _scrolls && mounted) setState(() => _scrolls = scrolls);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    Widget strip(double? least) => ClipRect(
      clipper: const _Outset(_focusReach),
      clipBehavior: _scrolls ? Clip.hardEdge : Clip.none,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _measured,
        // No scrollbar over the keys, as over a strip of tabs.
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: least == null
                ? widget.child
                : ConstrainedBox(
                    constraints: BoxConstraints(minWidth: least),
                    child: widget.child,
                  ),
          ),
        ),
      ),
    );
    if (!widget.fill) return strip(null);
    return LayoutBuilder(
      builder: (context, constraints) =>
          strip(constraints.hasBoundedWidth ? constraints.maxWidth : null),
    );
  }
}

// The room, grown by [by] on every side.
/// How far the light of the keyboard focus reaches past a button. A row that
/// scrolls is cut that far outside.
const double _focusReach = 3.5;

class _Outset extends CustomClipper<Rect> {
  const _Outset(this.by);

  final double by;

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(by);

  @override
  bool shouldReclip(_Outset old) => old.by != by;
}
