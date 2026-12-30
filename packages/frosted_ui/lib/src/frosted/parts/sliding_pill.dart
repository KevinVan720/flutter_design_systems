import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../theme.dart';

/// The background of the selected item, which slides to another one when
/// [selected] changes, or is there at once under Reduce Motion. It is for the
/// navigation bar and the segmented control. For Frosted's own components.
class FrostedSlidingPill extends StatefulWidget {
  /// Items from [builder], with [pill] behind the selected one.
  const FrostedSlidingPill({
    required this.count,
    required this.selected,
    required this.pill,
    required this.builder,
    this.inset = EdgeInsets.zero,
    super.key,
  });

  /// How many items there are.
  final int count;

  /// The index of the selected item; null for none.
  final int? selected;

  /// The background that slides.
  final Widget pill;

  /// Builds the items. Give each the key with its index.
  final Widget Function(BuildContext context, List<Key> keys) builder;

  /// The space between the edges of the item and the background.
  final EdgeInsets inset;

  @override
  State<FrostedSlidingPill> createState() => _FrostedSlidingPillState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<int>('count', count))
      ..add(DiagnosticsProperty<int>('selected', selected))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Key> keys)
        >.has('builder', builder),
      )
      ..add(DiagnosticsProperty<EdgeInsets>('inset', inset));
  }
}

class _FrostedSlidingPillState extends State<FrostedSlidingPill> {
  final _cells = <GlobalKey>[];

  /// Where the background is, measured after the layout.
  Rect? _at;

  /// Whether the background has been anywhere. It doesn't slide to its first
  /// place.
  bool _placed = false;

  /// Whether an item is selected. Without one the background fades out where it
  /// was.
  bool _on = false;

  /// Whether the background has been shown. The first time it doesn't fade in.
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    while (_cells.length < widget.count) {
      _cells.add(GlobalKey());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final at = _at;
    final motion = FrostedMotion.of(context);
    final moves = motion.moves && _placed;
    return Stack(
      children: [
        if (at != null)
          AnimatedPositioned.fromRect(
            rect: at,
            duration: moves
                ? FrostedChromeMetrics.selectionSlide
                : Duration.zero,
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _on ? 1 : 0,
              duration: _shown ? motion.base : Duration.zero,
              curve: motion.curve,
              child: IgnorePointer(child: widget.pill),
            ),
          ),
        widget.builder(context, _cells.sublist(0, widget.count)),
      ],
    );
  }

  void _measure() {
    if (!mounted) return;
    final i = widget.selected;
    Rect? next;
    final me = context.findRenderObject() as RenderBox?;
    final cell = i == null || i >= _cells.length
        ? null
        : _cells[i].currentContext?.findRenderObject() as RenderBox?;
    if (me != null && cell != null && me.hasSize && cell.hasSize) {
      final o = cell.localToGlobal(Offset.zero, ancestor: me);
      next = widget.inset.deflateRect(o & cell.size);
    }
    if (next == null) {
      // None chosen: the pill fades where it stood.
      if (_on) {
        setState(() {
          _on = false;
          _shown = true;
        });
      }
      return;
    }
    if (next != _at || !_on) {
      setState(() {
        // Slid from where it stood while shown; placed at once where it
        // fades back in.
        _placed = _at != null && _on;
        _shown = _shown || _at != null;
        _at = next;
        _on = true;
      });
    }
  }
}
