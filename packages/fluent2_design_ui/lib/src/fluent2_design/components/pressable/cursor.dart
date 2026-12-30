import 'package:flutter/widgets.dart';

/// The mouse cursor over a button: a hand, or a forbidden sign when it is
/// disabled.
const WidgetStateMouseCursor fluent2PressCursor = _PressCursor();

class _PressCursor extends WidgetStateMouseCursor {
  const _PressCursor();

  @override
  MouseCursor resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? SystemMouseCursors.forbidden
      : SystemMouseCursors.click;

  @override
  String get debugDescription => 'fluent2PressCursor';
}
