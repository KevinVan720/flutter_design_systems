/// The style of a component.
library;

import 'package:ui_core/ui_core.dart';

/// The style of a component, with a value for each of its states: Terminal's
/// name for ui_core's [RawStyle].
///
/// Give it to one component as its `style`, or to all of a kind in
/// [TermComponentThemes].
///
/// A component uses `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `alignment`, `textStyle` and `mouseCursor`. Where it uses
/// others, its `style` says so.
///
/// ```dart
/// final style = TermStyle(
///   foregroundColor: WidgetStateProperty.resolveWith(
///     (states) => states.contains(WidgetState.disabled)
///         ? const Color(0xFF626A76)
///         : const Color(0xFFE3C46F),
///   ),
/// );
/// ```
typedef TermStyle = RawStyle;
