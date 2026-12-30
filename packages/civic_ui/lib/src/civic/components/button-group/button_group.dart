import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// The buttons at the end of a page or a form, the most important first. In a window below 600 wide they are one below
/// the other.
///
/// ```dart
/// CivicButtonGroup(
///   children: [
///     CivicButton(onPressed: save, child: const Text('Save and continue')),
///     CivicLink(onPressed: later, child: const Text('Save and come back later')),
///   ],
/// )
/// ```
class CivicButtonGroup extends StatelessWidget {
  /// A group of [children].
  const CivicButtonGroup({super.key, required this.children});

  /// The buttons and links, the most important first.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final narrow =
        (MediaQuery.maybeSizeOf(context)?.width ?? CivicLayout.medium) <
        CivicLayout.medium;
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s16,
        children: children,
      );
    }
    // The faces stand 24 apart, 16 run under run, a link's target reaching
    // into the room between (ui_core's RawChipGroup).
    return RawChipGroup(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: CivicSpacing.s24,
      runSpacing: CivicSpacing.s16,
      children: children,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('children', children.length));
  }
}
