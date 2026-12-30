import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Marks a component that shows the pointer in its own way, as a link, so that
/// the surface round it doesn't change too. The keyboard focus shows as usual.
class FrostedOwnPointer extends InheritedWidget {
  /// Marks [child] when [own].
  const FrostedOwnPointer({required super.child, this.own = true, super.key});

  /// Whether it does so. That is so for a selected control, which would look as
  /// if it weren't selected when it became darker under the pointer.
  final bool own;

  /// Whether the component at [context] shows the pointer by itself.
  static bool of(BuildContext context) => maybeOf(context) ?? false;

  /// As [of], but null when nothing above says so.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedOwnPointer>()?.own;

  @override
  bool updateShouldNotify(FrostedOwnPointer oldWidget) => own != oldWidget.own;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('own', value: own, ifTrue: 'own'));
  }
}

/// Whether a control in [states] is enabled and is pressed or has the pointer
/// over it.
bool frostedPointed(Set<WidgetState> states) =>
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed));
