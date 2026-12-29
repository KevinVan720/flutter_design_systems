/// One choice of a set, for the pressables a choice control lays out.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Marks the pressables under it that carry a choice (a
/// `FrostedPressable.selected` that is not null) as one choice of a mutually
/// exclusive set, as ui_core's `RawSegmentedButton` announces a segment of a
/// one-choice set: a radio, checked or not, in a mutually exclusive group,
/// not a button that is selected. They are one stop of Tab, at the chosen one,
/// and the arrows go from one to the next and choose it. The segmented pill,
/// the filter chips, a run of choice chips and the icon picker stand their
/// choices under it. Plumbing of the components.
class FrostedOneChoice extends StatelessWidget {
  /// Marks the choices in [child] as one of a set.
  const FrostedOneChoice({super.key, required this.child});

  /// What holds the choices.
  final Widget child;

  /// Whether [context] stands under a [FrostedOneChoice].
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OneChoiceScope>() != null;

  @override
  Widget build(BuildContext context) =>
      RawRovingFocusGroup(child: _OneChoiceScope(child: child));
}

class _OneChoiceScope extends InheritedWidget {
  const _OneChoiceScope({required super.child});

  @override
  bool updateShouldNotify(_OneChoiceScope oldWidget) => false;
}
