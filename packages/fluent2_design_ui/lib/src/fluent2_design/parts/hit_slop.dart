import 'package:flutter/widgets.dart';

import '../components/pressable/pressable.dart' show Fluent2FocusRing;
import '../theme.dart';

/// Moves a control 8 towards the start, so that its mark, not its padding,
/// lines up with the text above and below. Use it around a check box, a radio
/// button or a switch in a form of your own.
class Fluent2HangingIndent extends StatelessWidget {
  /// Moves [child] towards the start. With `focused` it also draws the focus
  /// ring.
  const Fluent2HangingIndent({
    required this.child,
    this._focused,
    this._labelFirst = false,
    super.key,
  });

  /// The control.
  final Widget child;

  final bool? _focused;
  final bool _labelFirst;

  @override
  Widget build(BuildContext context) {
    final start = Directionality.maybeOf(context) == TextDirection.rtl
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final offset = Offset(_labelFirst ? 0 : start.x * Fluent2Spacing.s, 0);
    if (_focused == null) {
      return Transform.translate(offset: offset, child: child);
    }
    return Align(
      alignment: start,
      widthFactor: 1,
      heightFactor: 1,
      child: Transform.translate(
        offset: offset,
        child: Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            child,
            if (_focused)
              PositionedDirectional(
                start: _labelFirst ? -Fluent2Spacing.s : 0,
                end: 0,
                top: 0,
                bottom: 0,
                child: const IgnorePointer(child: Fluent2FocusRing()),
              ),
          ],
        ),
      ),
    );
  }
}
