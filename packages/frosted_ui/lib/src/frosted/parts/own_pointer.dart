import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Marks a part that answers a pointer in its own drawing (a link's words, a
/// page's dot): the surface round it takes no step and lights no rim under a
/// pointer. The keyboard's focus shows on it as on any part.
class FrostedOwnPointer extends InheritedWidget {
  /// Marks [child] while [own].
  const FrostedOwnPointer({required super.child, this.own = true, super.key});

  /// Whether it does now. A choice's chosen part does: it keeps its light face
  /// under a pointer, for shaded it would read as switched off right after the
  /// press. The others answer. False round a chosen [FrostedPressable] without
  /// a face of its own (a row in a list) lets it answer too.
  final bool own;

  /// Whether the part here answers a pointer itself.
  static bool of(BuildContext context) => maybeOf(context) ?? false;

  /// As [of]; null where nothing above says.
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

/// Whether a pointer rests on or presses a live part in [states].
bool frostedPointed(Set<WidgetState> states) =>
    !states.contains(WidgetState.disabled) &&
    (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed));
