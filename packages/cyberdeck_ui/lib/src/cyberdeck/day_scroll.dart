/// The scroll view around a calendar that a field opens. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Scrolls a calendar, and starts with the week of the [CyberdeckOpeningDay].
class CyberdeckDayScroll extends StatefulWidget {
  /// Scrolls [child], with [padding] around it.
  const CyberdeckDayScroll({
    required this.padding,
    required this.child,
    super.key,
  });

  /// The space around the calendar.
  final EdgeInsets padding;

  /// The calendar, with what is below it.
  final Widget child;

  @override
  State<CyberdeckDayScroll> createState() => _CyberdeckDayScrollState();
}

class _CyberdeckDayScrollState extends State<CyberdeckDayScroll> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  void _open() {
    if (!mounted) return;
    RenderBox? day;
    void find(Element element) {
      if (day != null) return;
      if (element.widget is CyberdeckOpeningDay) {
        day = element.renderObject as RenderBox?;
      } else {
        element.visitChildElements(find);
      }
    }

    context.visitChildElements(find);
    final week = day;
    if (week == null || !_controller.hasClients) return;
    final position = _controller.position;
    final viewport = RenderAbstractViewport.of(week);
    final least = viewport.getOffsetToReveal(week, 1).offset;
    if (least <= position.pixels) return;
    // Half of the week after it shows too, that there is more.
    _controller.jumpTo(
      math.min(
        math.min(
          least + week.size.height / 2,
          viewport.getOffsetToReveal(week, 0).offset,
        ),
        position.maxScrollExtent,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _controller,
    primary: false,
    padding: widget.padding,
    child: widget.child,
  );
}

/// The day a calendar opens at: the chosen one, the start of a range, or today.
class CyberdeckOpeningDay extends StatelessWidget {
  /// Marks [child] as the day to open at.
  const CyberdeckOpeningDay({required this.child, super.key});

  /// The day.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
