import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/motion.dart';
import '../theme/materials.dart';
import '../theme/theme.dart';

/// Shows four corner marks around [child] while it has the focus, for
/// components of your own.
///
/// ```dart
/// PixelFocusMark(shown: states.contains(WidgetState.focused), child: key)
/// ```
///
/// {@category Focus}
class PixelFocusMark extends StatefulWidget {
  /// Marks around [child] while [shown] is true.
  const PixelFocusMark({
    super.key,
    required this.shown,
    required this.child,
    this.gap = 1,
    this.insets = EdgeInsets.zero,
    this.color,
  });

  /// Whether the marks show.
  final bool shown;

  /// The art pixels between the child and the marks.
  final int gap;

  /// What the marks leave out at the edges of the child, such as a shadow, in
  /// art pixels.
  final EdgeInsets insets;

  /// The colour of the marks; [PixelColors.focus] when null. Set it for a child
  /// with a strong colour, such as a selected row.
  final Color? color;

  /// The component that can have the focus.
  final Widget child;

  @override
  State<PixelFocusMark> createState() => _PixelFocusMarkState();
}

class _PixelFocusMarkState extends State<PixelFocusMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    if (widget.shown) _breathe();
  }

  @override
  void didUpdateWidget(PixelFocusMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shown && !oldWidget.shown) _breathe();
  }

  void _breathe() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (PixelMotion.reducedIn(context)) return;
      _breath.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  // Out and in twice at four steps a second, then still.
  int get _frame {
    final t = _breath.value;
    if (t <= 0 || t >= 1) return 0;
    return (t * 4).floor().isOdd ? 0 : 1;
  }

  @override
  Widget build(BuildContext context) {
    final colors = PixelTheme.of(context).colors;
    final i = widget.insets;
    return PixelPaint(
      repaint: _breath,
      foregroundPainter: widget.shown
          ? (canvas) => canvas.brackets(
              i.left.round(),
              i.top.round(),
              canvas.width - i.left.round() - i.right.round(),
              canvas.height - i.top.round() - i.bottom.round(),
              color: widget.color ?? colors.focus,
              shadow: widget.color == null
                  ? colors.shadow
                  : const Color(0x00000000),
              gap: widget.gap,
              arm: widget.color == null ? 3 : 6,
              frame: _frame,
            )
          : null,
      child: widget.child,
    );
  }
}
