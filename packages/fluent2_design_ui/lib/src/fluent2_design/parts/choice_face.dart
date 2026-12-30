import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../components/pressable/pressable.dart' show Fluent2FocusRing;

/// A focus ring around a check box, a radio button or a switch together with
/// its label.
class Fluent2ChoiceFocusRing extends StatelessWidget {
  /// [child], with a focus ring while [focused].
  const Fluent2ChoiceFocusRing({
    required this.child,
    required this.focused,
    super.key,
  });

  /// The control and its label.
  final Widget child;

  /// Whether it shows the keyboard focus.
  final bool focused;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        if (focused)
          const Positioned.fill(
            child: IgnorePointer(child: Fluent2FocusRing()),
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('focused', value: focused, ifTrue: 'focused'));
  }
}
