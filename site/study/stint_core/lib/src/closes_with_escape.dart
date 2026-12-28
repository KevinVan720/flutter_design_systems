import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Escape closes what was opened, wherever the focus stands: after a click with
/// the mouse it stands nowhere. A menu, a dialog or a field that has a use for the
/// key takes it first.
class ClosesWithEscape extends StatefulWidget {
  /// Calls [close] for [child].
  const ClosesWithEscape({super.key, required this.close, required this.child});

  /// Closes it, or asks first.
  final VoidCallback close;

  /// What was opened.
  final Widget child;

  @override
  State<ClosesWithEscape> createState() => _ClosesWithEscapeState();
}

class _ClosesWithEscapeState extends State<ClosesWithEscape> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addLateKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeLateKeyEventHandler(_onKey);
    super.dispose();
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_isOnTop ||
        _composes) {
      return KeyEventResult.ignored;
    }
    widget.close();
    return KeyEventResult.handled;
  }

  // Whether nothing lies over it: no dialog, no other page.
  bool get _isOnTop {
    for (
      ModalRoute<Object?>? route = ModalRoute.of(context);
      route != null;
      route = ModalRoute.of(route.navigator!.context)
    ) {
      if (!route.isCurrent) return false;
    }
    return true;
  }

  // Whether the key ends a word an input method is still putting together.
  bool get _composes {
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    return field?.textEditingValue.composing.isCollapsed == false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
