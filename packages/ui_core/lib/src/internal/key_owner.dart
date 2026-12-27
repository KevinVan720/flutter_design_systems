// Whose a key press is: a control leaves a shortcut to the app and the browser.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Whether Control, Cmd or Alt is held, so that the key pressed with it is a
/// shortcut (Alt and the left arrow go back in a browser, Cmd+K opens a
/// palette) and goes on to what is above the control.
///
/// AltGr, which types characters on many layouts, is not one: AltGraph
/// itself, or the right Alt with Control as Windows reports it.
bool get isShortcutHeld {
  final keys = HardwareKeyboard.instance;
  final altGr =
      keys.isLogicalKeyPressed(LogicalKeyboardKey.altGraph) ||
      (defaultTargetPlatform == TargetPlatform.windows &&
          keys.isLogicalKeyPressed(LogicalKeyboardKey.altRight) &&
          keys.isControlPressed);
  if (altGr) return false;
  return keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed;
}
