import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Where the text caret of a focused field stands, in the view's coordinates,
/// for the light under it; null while the field has no focus.
///
/// ```dart
/// late final caret = AuroraCaret(controller: text, focusNode: focus);
/// // ...
/// AuroraSurface(caret: caret, face: face, child: field)
/// ```
///
/// {@category Light}
class AuroraCaret extends ChangeNotifier implements ValueListenable<Offset?> {
  /// Follows the caret of the field that [controller] and [focusNode] belong
  /// to. Dispose of it before them.
  AuroraCaret({required this.controller, required this.focusNode}) {
    controller.addListener(update);
    focusNode.addListener(update);
    update();
  }

  /// The field's text and selection.
  final TextEditingController controller;

  /// The field's focus.
  final FocusNode focusNode;

  bool _asked = false;
  bool _gone = false;

  @override
  Offset? get value => _value;
  Offset? _value;

  /// Looks again after this frame: call it when the field has moved or
  /// scrolled without its text changing.
  void update() {
    if (_asked || _gone) return;
    _asked = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _look())
      ..ensureVisualUpdate();
  }

  void _look() {
    _asked = false;
    if (_gone) return;
    Offset? next;
    if (focusNode.hasFocus) {
      final field = focusNode.context
          ?.findAncestorStateOfType<EditableTextState>();
      final selection = controller.selection;
      if (field != null && field.mounted && selection.isValid) {
        final box = field.renderEditable;
        if (box.attached && box.hasSize) {
          next = box.localToGlobal(
            box.getLocalRectForCaret(selection.extent).center,
          );
        }
      }
    }
    if (next == _value) return;
    _value = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    controller.removeListener(update);
    focusNode.removeListener(update);
    super.dispose();
  }
}
