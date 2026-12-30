/// Where the keys stand in the list under a field that is typed in. Not
/// exported.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawComboboxField;

/// The keys' place in a combobox's or a tag input's list, as Carbon's has it:
/// on the value as the list opens, on the first match once something is typed,
/// and with neither nowhere, until an arrow key goes to a row. Enter then takes
/// nothing nobody saw.
class CarbonListKeys {
  bool _moved = false, _typed = false;

  /// Whether the keys' row shows in a list with a value ([hasValue]) or none.
  bool isShown({required bool hasValue}) => hasValue || _typed || _moved;

  /// [builder]'s editable line for [field], with what its Enter does.
  /// [onMoved] builds the list again: a first Down shows the first row.
  Widget line(
    RawComboboxField field, {
    required bool hasValue,
    required VoidCallback onMoved,
    required Widget Function(VoidCallback submit) builder,
  }) {
    _typed = field.controller.text.isNotEmpty;
    if (!field.isOpen) _moved = false;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        final down = event.logicalKey == LogicalKeyboardKey.arrowDown;
        if (event is KeyUpEvent ||
            !down && event.logicalKey != LogicalKeyboardKey.arrowUp ||
            !field.isOpen ||
            isShown(hasValue: hasValue)) {
          return KeyEventResult.ignored;
        }
        _moved = true;
        onMoved();
        // The list's own place is on the first row from the start.
        return down ? KeyEventResult.handled : KeyEventResult.ignored;
      },
      child: builder(() {
        if (!field.isOpen || isShown(hasValue: hasValue)) field.submit();
      }),
    );
  }
}
