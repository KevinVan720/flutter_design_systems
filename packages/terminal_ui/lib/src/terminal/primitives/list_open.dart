/// Whether the list of a field is open.
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// What a press on a field that opens a list does: it moves the focus to the
/// field and opens or closes the list. Null for a field that is disabled.
VoidCallback? termOpener(FocusNode field, RawOverlayAnchor? anchor) {
  if (anchor == null) return null;
  return () {
    final menu = anchor.controller;
    if (field.hasPrimaryFocus || menu.isOpen || !field.canRequestFocus) {
      anchor.toggle();
      return;
    }
    field.requestFocus();
    scheduleMicrotask(() {
      if (!menu.isOpen) anchor.open();
    });
  };
}

/// Tells the frame of a field whether its list is open.
class TermListOpen extends InheritedWidget {
  /// Tells all in [child] whether the list is open.
  const TermListOpen({super.key, required this.open, required super.child});

  /// Whether the list is open.
  final bool open;

  /// Whether the list of the field at [context] is open.
  static bool of(BuildContext context) => maybeOf(context) ?? false;

  /// Whether the list of the field at [context] is open; null for a field
  /// without a list.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TermListOpen>()?.open;

  @override
  bool updateShouldNotify(TermListOpen oldWidget) => open != oldWidget.open;
}

/// Puts the list of a field right at its frame.
class TermOnFieldEdge extends StatelessWidget {
  /// Puts [list] on the [side] of its field.
  const TermOnFieldEdge({
    super.key,
    required this.side,
    required this.hasWords,
    required this.list,
  });

  /// The side of the field.
  final RawPopoverSide? side;

  /// Whether the field has a help text or an error text.
  final bool hasWords;

  /// The list.
  final Widget list;

  @override
  Widget build(BuildContext context) {
    final line = context.termGrid.lineHeight;
    final joined = side == RawPopoverSide.below && !hasWords;
    return Transform.translate(
      offset: joined ? Offset(0, -line) : Offset.zero,
      child: CustomPaint(
        painter: _EndRows(
          color: TermTheme.of(context).background,
          line: line,
          first: !joined,
        ),
        child: list,
      ),
    );
  }
}

// The page's background in the outer half of a frame's last row, and of its [first]:
// the frame's line runs through the row's middle.
class _EndRows extends CustomPainter {
  const _EndRows({
    required this.color,
    required this.line,
    required this.first,
  });

  final Color color;
  final double line;
  final bool first;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height < 2 * line) return;
    final paint = Paint()..color = color;
    final half = line / 2;
    if (first) canvas.drawRect(Offset.zero & Size(size.width, half), paint);
    canvas.drawRect(
      Offset(0, size.height - half) & Size(size.width, half),
      paint,
    );
  }

  @override
  bool shouldRepaint(_EndRows old) =>
      old.color != color || old.line != line || old.first != first;
}

/// Tells whether [child] is shown, for a list that doesn't tell it itself.
class TermListOpenMark extends StatefulWidget {
  /// Tells [onChanged] whether [child] is shown.
  const TermListOpenMark({
    super.key,
    required this.onChanged,
    required this.child,
  });

  /// Called with true when the list opens, and with false when it has closed.
  final ValueChanged<bool> onChanged;

  /// The list.
  final Widget child;

  @override
  State<TermListOpenMark> createState() => _TermListOpenMarkState();
}

class _TermListOpenMarkState extends State<TermListOpenMark> {
  @override
  void initState() {
    super.initState();
    _tell(true);
  }

  @override
  void dispose() {
    _tell(false);
    super.dispose();
  }

  void _tell(bool value) {
    final onChanged = widget.onChanged;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => onChanged(value))
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Builds a field that has to know whether its list is open.
class TermListUp extends StatefulWidget {
  /// A field that [builder] builds.
  const TermListUp({super.key, required this.builder});

  /// Builds the field with `up`, which is whether the list is open; put `mark`
  /// around the list.
  final Widget Function(
    BuildContext context,
    bool up,
    Widget Function(Widget list) mark,
  )
  builder;

  @override
  State<TermListUp> createState() => _TermListUpState();
}

class _TermListUpState extends State<TermListUp> {
  // Lists showing: an old one can go in the frame a new one comes.
  var _lists = 0;

  void _changed(bool shown) {
    if (!mounted) return;
    setState(() => _lists = (_lists + (shown ? 1 : -1)).clamp(0, 1 << 20));
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _lists > 0,
    (list) => TermListOpenMark(onChanged: _changed, child: list),
  );
}

/// Decides whether the list of a field opens above it or below it.
class TermListSide extends StatefulWidget {
  /// A field that [builder] builds.
  const TermListSide({super.key, required this.wanted, required this.builder});

  /// The space below the field that the list needs; with less, it opens above.
  final double wanted;

  /// Builds the field with `above`, which is whether the list opens above it;
  /// put `watch` around the text field.
  final Widget Function(
    BuildContext context,
    bool above,
    Widget Function(
      TextEditingController controller,
      FocusNode focusNode,
      Widget field,
    )
    watch,
  )
  builder;

  @override
  State<TermListSide> createState() => _TermListSideState();
}

class _TermListSideState extends State<TermListSide> {
  var _above = false;
  var _safe = EdgeInsets.zero;

  // Reads the room on each side of the field as it last stood.
  void _place() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _place());
      return;
    }
    final box = context.findRenderObject();
    final overlay = Overlay.maybeOf(context)?.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    if (overlay is! RenderBox || !overlay.hasSize) return;
    final top = box.localToGlobal(Offset.zero, ancestor: overlay).dy;
    final over = top - _safe.top;
    final under = overlay.size.height - _safe.bottom - (top + box.size.height);
    final above = under < widget.wanted && over > under;
    if (above != _above) setState(() => _above = above);
  }

  @override
  Widget build(BuildContext context) {
    // The keyboard and the screen's own edges take room from both sides,
    // as they do from the list.
    final padding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    final insets = MediaQuery.maybeViewInsetsOf(context) ?? EdgeInsets.zero;
    _safe = EdgeInsets.only(
      top: padding.top,
      bottom: padding.bottom + insets.bottom,
    );
    return widget.builder(
      context,
      _above,
      (controller, focusNode, field) => _ListSideWatch(
        controller: controller,
        focusNode: focusNode,
        onChanged: _place,
        child: field,
      ),
    );
  }
}

// Calls [onChanged] when the words or the focus change.
class _ListSideWatch extends StatefulWidget {
  const _ListSideWatch({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.child,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;
  final Widget child;

  @override
  State<_ListSideWatch> createState() => _ListSideWatchState();
}

class _ListSideWatchState extends State<_ListSideWatch> {
  void _changed() => widget.onChanged();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    widget.focusNode.addListener(_changed);
  }

  @override
  void didUpdateWidget(_ListSideWatch old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_changed);
      widget.focusNode.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    widget.focusNode.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
