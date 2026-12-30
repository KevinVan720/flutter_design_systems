/// When a control shows that it has the focus.
library;

import 'package:flutter/widgets.dart';

import 'internal/focus_visible.dart';

/// Whether a control should show its focus: yes after a key, no after a click
/// or a tap. You need it only for a control of your own on a
/// [FocusableActionDetector].
///
/// Give the detector's [FocusableActionDetector.onFocusChange] to
/// [onFocusChange], and draw the focus from [onChanged]. Don't use
/// [FocusableActionDetector.onShowFocusHighlight], which also shows the focus
/// after a click.
///
/// Create it in `initState`, not later, or it misses the first key. You dispose
/// it.
///
/// ```dart
/// class LookPressable extends StatefulWidget {
///   const LookPressable({super.key, required this.child});
///
///   final Widget child;
///
///   @override
///   State<LookPressable> createState() => _LookPressableState();
/// }
///
/// class _LookPressableState extends State<LookPressable> {
///   bool _ring = false;
///
///   late final RawFocusShown _focus;
///
///   @override
///   void initState() {
///     super.initState();
///     _focus = RawFocusShown((shown) => setState(() => _ring = shown));
///   }
///
///   @override
///   void dispose() {
///     _focus.dispose();
///     super.dispose();
///   }
///
///   @override
///   Widget build(BuildContext context) => FocusableActionDetector(
///     onFocusChange: _focus.onFocusChange,
///     child: DecoratedBox(
///       decoration: BoxDecoration(
///         border: _ring ? Border.all(width: 2) : null,
///       ),
///       child: widget.child,
///     ),
///   );
/// }
/// ```
///
/// {@category Accessibility}
class RawFocusShown {
  /// Calls [onChanged] until [dispose].
  RawFocusShown(this.onChanged) : _hearing = RawFocusVisible.hold();

  /// Called with whether the focus should show.
  final ValueChanged<bool> onChanged;

  RawFocusHearing? _hearing;

  bool _focused = false;
  bool _value = false;

  /// Whether the focus should show.
  bool get value => _value;

  /// Takes whether the control has the focus, from
  /// [FocusableActionDetector.onFocusChange] or [Focus.onFocusChange]. Calls
  /// [onChanged] each time.
  void onFocusChange(bool on) {
    if (on != _focused) {
      _focused = on;
      on
          ? RawFocusVisible.addListener(_update)
          : RawFocusVisible.removeListener(_update);
    }
    _value = on && RawFocusVisible.shown;
    onChanged(_value);
  }

  void _update() {
    final value = _focused && RawFocusVisible.shown;
    if (value == _value) return;
    _value = value;
    onChanged(value);
  }

  /// Stops listening.
  void dispose() {
    RawFocusVisible.removeListener(_update);
    _hearing?.release();
    _hearing = null;
  }
}
