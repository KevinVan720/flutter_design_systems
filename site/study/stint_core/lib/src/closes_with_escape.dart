import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Escape closes what was opened, wherever the focus stands: after a click with
/// the mouse it stands nowhere. A menu, a dialog or a field that has a use for the
/// key takes it first.
class ClosesWithEscape extends StatefulWidget {
  /// Calls [close] for [child].
  const ClosesWithEscape({
    super.key,
    required this.close,
    this.fromFields = false,
    required this.child,
  });

  /// Closes it, or asks first.
  final VoidCallback close;

  /// Whether the key closes it from a field in it too, as in a search, whose field
  /// has no use for it: a field takes the key and asks to dismiss what is round it.
  final bool fromFields;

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
  Widget build(BuildContext context) => widget.fromFields
      ? Actions(
          actions: {
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) {
                widget.close();
                return null;
              },
            ),
          },
          child: widget.child,
        )
      : widget.child;
}
