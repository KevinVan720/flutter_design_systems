import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Begins to note whether the keyboard or a mouse was used last, for
/// [LedgerMenuMarks].
void ledgerWatchInput() => _LastInput.watch();

/// Whether the keyboard was used last.
abstract final class _LastInput {
  static bool _routed = false;
  static bool keys = false;

  static void watch() {
    if (!_routed) {
      _routed = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    }
    // Again each time: a keyboard's handlers can be cleared (a test does
    // between its cases); removing one not there does nothing.
    HardwareKeyboard.instance
      ..removeHandler(_key)
      ..addHandler(_key);
  }

  static void _pointer(PointerEvent event) {
    if (event is PointerDownEvent ||
        event is PointerHoverEvent ||
        event is PointerMoveEvent) {
      keys = false;
    }
  }

  static bool _key(KeyEvent event) {
    if (event is KeyDownEvent) keys = true;
    return false;
  }
}

/// Which row of a menu is highlighted, and by what.
class _Marks extends ChangeNotifier {
  _Marks(this.region);

  final FocusNode region;
  final Set<FocusNode> rows = {};
  FocusNode? lit;
  bool byKeys = false;

  // The row a pointer asked to hold the focus: its focus is the pointer's.
  FocusNode? asked;

  FocusNode? get held {
    final primary = FocusManager.instance.primaryFocus;
    return rows.contains(primary) ? primary : null;
  }

  void keysOn(FocusNode? row) {
    if (row == null || (lit == row && byKeys)) return;
    lit = row;
    byKeys = true;
    notifyListeners();
  }

  void point(FocusNode row, {required bool enabled}) {
    final next = enabled ? row : null;
    if (lit == next && (next == null || !byKeys)) return;
    lit = next;
    byKeys = false;
    // The keys go on from the pointer's row once they are in the menu; a
    // menu standing in a page does not take the focus from a field.
    if (next != null && region.hasFocus && !next.hasPrimaryFocus) {
      asked = next;
      next.requestFocus();
    }
    notifyListeners();
  }

  void leave(FocusNode row) {
    if (lit != row || byKeys) return;
    lit = null;
    notifyListeners();
  }

  void clear() {
    if (lit == null) return;
    lit = null;
    byKeys = false;
    notifyListeners();
  }
}

class _MarksScope extends InheritedNotifier<_Marks> {
  const _MarksScope({required _Marks marks, required super.child})
    : super(notifier: marks);

  static _Marks? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MarksScope>()?.notifier;
}

/// Highlights one row of a menu: the one that the mouse or the keyboard moved
/// to last.
class LedgerMenuMarks extends StatefulWidget {
  /// Highlights one row in [child].
  const LedgerMenuMarks({required this.child, super.key});

  /// The menu, with a [LedgerMenuRow] for each row.
  final Widget child;

  @override
  State<LedgerMenuMarks> createState() => _LedgerMenuMarksState();
}

class _LedgerMenuMarksState extends State<LedgerMenuMarks> {
  final FocusNode _region = FocusNode(debugLabel: 'Ledger menu');
  late final _Marks _marks = _Marks(_region);

  static final Set<LogicalKeyboardKey> _lights = {
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  static final Set<LogicalKeyboardKey> _moves = {
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.home,
    LogicalKeyboardKey.end,
    LogicalKeyboardKey.pageDown,
    LogicalKeyboardKey.pageUp,
    LogicalKeyboardKey.tab,
  };

  @override
  void initState() {
    super.initState();
    _LastInput.watch();
  }

  @override
  void dispose() {
    _marks.dispose();
    _region.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final held = _marks.held;
    if (held == null) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (_marks.lit == null && _lights.contains(key)) {
      _marks.keysOn(held);
      return KeyEventResult.handled;
    }
    if (_moves.contains(key)) {
      // Once the keys have moved (or stood at an end), their row is lit.
      SchedulerBinding.instance
        ..addPostFrameCallback((_) {
          if (mounted && _region.hasFocus) _marks.keysOn(_marks.held);
        })
        ..ensureVisualUpdate();
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _region,
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _key,
    onFocusChange: (on) {
      if (!on && _marks.byKeys) _marks.clear();
    },
    child: _MarksScope(marks: _marks, child: widget.child),
  );
}

/// A row of a menu in [LedgerMenuMarks].
class LedgerMenuRow extends StatefulWidget {
  /// A row that [builder] draws.
  const LedgerMenuRow({
    required this.states,
    required this.enabled,
    required this.builder,
    super.key,
  });

  /// The states of the row's button.
  final Set<WidgetState> states;

  /// Whether the row can be highlighted.
  final bool enabled;

  /// Draws the row in its states.
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  @override
  State<LedgerMenuRow> createState() => _LedgerMenuRowState();
}

class _LedgerMenuRowState extends State<LedgerMenuRow> {
  FocusNode? _node;
  _Marks? _marks;

  void _wire(_Marks? marks, FocusNode? node) {
    if (node != _node || marks != _marks) {
      _node?.removeListener(_focused);
      _marks?.rows.remove(_node);
      _node = node;
      _marks = marks;
      if (marks != null && node != null) {
        node.addListener(_focused);
        marks.rows.add(node);
      }
    }
  }

  void _focused() {
    final node = _node;
    final marks = _marks;
    if (node == null || marks == null || !node.hasPrimaryFocus) return;
    if (marks.asked == node) {
      marks.asked = null;
      return;
    }
    if (_LastInput.keys && widget.enabled) marks.keysOn(node);
  }

  @override
  void dispose() {
    _wire(null, null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final marks = _MarksScope.maybeOf(context);
    final node = Focus.maybeOf(context, createDependency: false);
    _wire(marks, node);
    if (marks == null || node == null) {
      return widget.builder(context, widget.states);
    }
    final lit = widget.enabled && marks.lit == node;
    final states = <WidgetState>{
      for (final s in widget.states)
        if (s != WidgetState.hovered && s != WidgetState.focused) s,
      if (lit) marks.byKeys ? WidgetState.focused : WidgetState.hovered,
    };
    return MouseRegion(
      // A move, not an entry: a menu opening under a resting pointer lights
      // nothing.
      // Not a finger's hover: the web sends one as a finger lifts, and no
      // exit follows it.
      onHover: (e) {
        if (e.kind != PointerDeviceKind.touch) {
          marks.point(node, enabled: widget.enabled);
        }
      },
      onExit: (_) => marks.leave(node),
      child: widget.builder(context, states),
    );
  }
}
