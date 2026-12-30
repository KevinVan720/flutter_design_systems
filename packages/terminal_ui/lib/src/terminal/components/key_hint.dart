/// Keyboard shortcuts as text.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';

/// A shortcut as text, such as `^K` for Control and K.
///
/// ```dart
/// termKeyLabel(const SingleActivator(LogicalKeyboardKey.keyK, control: true)); // ^K
/// ```
String termKeyLabel(SingleActivator activator) {
  final buffer = StringBuffer();
  if (activator.meta) buffer.write('⌘');
  if (activator.control) buffer.write('^');
  if (activator.alt) buffer.write('M-');
  if (activator.shift) buffer.write('⇧');
  buffer.write(_keyName(activator.trigger));
  return buffer.toString();
}

String _keyName(LogicalKeyboardKey key) {
  if (key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter) {
    return '⏎';
  }
  if (key == LogicalKeyboardKey.escape) return 'esc';
  if (key == LogicalKeyboardKey.tab) return 'tab';
  if (key == LogicalKeyboardKey.space) return '␣';
  if (key == LogicalKeyboardKey.backspace) return '⌫';
  if (key == LogicalKeyboardKey.delete) return 'del';
  if (key == LogicalKeyboardKey.arrowUp) return '↑';
  if (key == LogicalKeyboardKey.arrowDown) return '↓';
  if (key == LogicalKeyboardKey.arrowLeft) return '←';
  if (key == LogicalKeyboardKey.arrowRight) return '→';
  final label = key.keyLabel;
  return label.length == 1 ? label.toUpperCase() : label.toLowerCase();
}

/// Whether shortcuts are shown: with a mouse they are, on a touch screen not.
///
/// Terminal's components leave them out by themselves. Ask for it where you
/// write one into a text of your own.
bool termKeysShown(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.pointer;

/// A keyboard shortcut beside the action it is for. On a touch screen it shows
/// nothing.
///
/// ```dart
/// const TermKey('^K');
/// ```
class TermKey extends StatelessWidget {
  /// The shortcut written as [keys].
  const TermKey(this.keys, {super.key, this.style}) : _activator = null;

  /// The shortcut [activator], which a screen reader reads in words.
  TermKey.of(SingleActivator activator, {super.key, this.style})
    : keys = termKeyLabel(activator),
      _activator = activator;

  final SingleActivator? _activator;

  /// Its style, over [TermComponentThemes.key].
  ///
  /// Doesn't use `sideColor` and `mouseCursor`.
  final TermStyle? style;

  /// The text of the shortcut, such as `^K`.
  final String keys;

  @override
  Widget build(BuildContext context) {
    if (!termKeysShown(context)) return const SizedBox.shrink();
    final theme = TermTheme.of(context);
    final own = RawStyleOf([style, theme.components.key], const {});
    final activator = _activator;
    return Semantics(
      // `^K` drawn, "Ctrl+K" heard: a screen reader would spell the caret.
      label: activator == null
          ? keys
          : rawShortcutLabel(context, activator, appleSymbols: false),
      excludeSemantics: true,
      // A chord reads left to right in every language: `^S`, never `S^`.
      child: _keycap(
        context,
        own,
        Text(
          keys,
          maxLines: 1,
          softWrap: false,
          textDirection: TextDirection.ltr,
          style: theme.dimStyle
              .merge(own.textStyle)
              .copyWith(color: own.foregroundColor),
        ),
      ),
    );
  }

  // The keys as written; an app's fill, outline, side, padding or size
  // stand them in a keycap.
  static Widget _keycap(BuildContext context, RawStyleOf own, Widget keys) {
    final padding = own.padding(Directionality.of(context));
    var cap = padding == null ? keys : Padding(padding: padding, child: keys);
    cap = termSized(own, cap, alignment: AlignmentDirectional.center);
    final fill = own.backgroundColor;
    if (fill != null || termOutlined(own)) {
      cap = termBackground(own, fill ?? const Color(0x00000000), cap);
    }
    return cap;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('keys', keys));
  }
}
