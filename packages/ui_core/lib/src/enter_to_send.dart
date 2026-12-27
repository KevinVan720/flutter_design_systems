import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Sends what is written in the text field in [child] when Enter is pressed.
///
/// On a computer's keyboard Enter calls [onSend] and Shift+Enter starts a line,
/// as in a messenger. With [sendOnEnter] false Enter starts a line, for long
/// texts. Cmd or Ctrl+Enter sends either way. A phone's own keyboard always
/// starts a line with Enter.
///
/// A list of names open at the text field (`RawMentions`) takes Enter first, and
/// so does an input method while it composes a word.
///
/// ```dart
/// RawEnterToSend(
///   controller: draft,
///   onSend: send,
///   child: RawTextField(controller: draft, maxLines: null),
/// )
/// ```
class RawEnterToSend extends StatelessWidget {
  /// Sends with [onSend] from the keyboard.
  const RawEnterToSend({
    super.key,
    required this.controller,
    required this.onSend,
    this.sendOnEnter = true,
    required this.child,
  });

  /// The text field's controller.
  final TextEditingController controller;

  /// Sends the text. It is called for an empty text too: it decides whether
  /// there is something to send.
  final VoidCallback onSend;

  /// Whether Enter alone sends; false: it starts a line.
  final bool sendOnEnter;

  /// Holds the text field.
  final Widget child;

  KeyEventResult _onKeyEvent(BuildContext context, KeyEvent event) {
    if (event is KeyUpEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    final composing = controller.value.composing;
    final keys = HardwareKeyboard.instance;
    if ((composing.isValid && !composing.isCollapsed) ||
        keys.isShiftPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final asked = keys.isControlPressed || keys.isMetaPressed;
    if (!asked && !(sendOnEnter && _hasKeys(context))) {
      return KeyEventResult.ignored;
    }
    // Held down it sends once.
    if (event is KeyDownEvent) onSend();
    return KeyEventResult.handled;
  }

  // Whether the key was pressed on a real keyboard. An iPhone's own keyboard
  // sends no keys to an app; an Android phone's may, while it is up. In a
  // phone's browser the two can't be told apart.
  static bool _hasKeys(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => !kIsWeb,
    TargetPlatform.android =>
      !kIsWeb && View.of(context).viewInsets.bottom == 0,
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.fuchsia => true,
  };

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: (_, event) => _onKeyEvent(context, event),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>('controller', controller),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onSend', onSend))
      ..add(
        FlagProperty(
          'sendOnEnter',
          value: sendOnEnter,
          ifFalse: 'sendOnEnter: false',
        ),
      );
  }
}
