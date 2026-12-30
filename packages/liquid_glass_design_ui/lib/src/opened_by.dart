import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Hears where the mouse is, while something holds it.
///
/// On the web a click on a control comes as a tap of the screen reader's where the page has a tree for one: only the place of the mouse tells
/// the two apart.
abstract final class MouseHeard {
  static final _at = <int, Offset>{};
  static int _holds = 0;

  /// Starts to hear it; [release] for each.
  static void hold() {
    if (_holds++ == 0) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_hear);
    }
  }

  /// Hears it no longer.
  static void release() {
    if (--_holds > 0) return;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_hear);
    _at.clear();
  }

  static void _hear(PointerEvent e) {
    if (e.kind != PointerDeviceKind.mouse) return;
    e is PointerRemovedEvent
        ? _at.remove(e.device)
        : _at[e.device] = e.position;
  }

  static bool _isOver(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox &&
        box.attached &&
        box.hasSize &&
        _at.values.any((at) => box.size.contains(box.globalToLocal(at)));
  }
}

/// Whether a key or a screen reader opens what [asker] asks for now, rather than a press on it: the keyboard then starts on the first row.
bool openedByKeys(BuildContext asker) =>
    HardwareKeyboard.instance.logicalKeysPressed.isNotEmpty ||
    MediaQuery.accessibleNavigationOf(asker) && !MouseHeard._isOver(asker);

/// Whether a mouse clicked on what [asker] is, though it came as a screen reader's tap: it lies there, and no key is down.
bool clicked(BuildContext asker) =>
    HardwareKeyboard.instance.logicalKeysPressed.isEmpty &&
    MouseHeard._isOver(asker);
