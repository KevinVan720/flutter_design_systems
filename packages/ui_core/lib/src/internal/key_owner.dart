// Whose a key press is: a control leaves a shortcut to the app and the browser,
// and a text field inside it its own keys.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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

/// Whether a text field has the focus: the arrows, Home, End and the letters
/// are its own, also inside a control that has a use for them.
bool get isTextFocused =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>() !=
    null;
