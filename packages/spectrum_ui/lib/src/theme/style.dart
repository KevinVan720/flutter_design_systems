import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The style of a component, for its `style` or, for all of its kind, for the
/// theme, such as [SpectrumThemeData.buttonStyle]. The component's own `style`
/// wins.
///
/// A component uses `backgroundColor`, `sideColor` and `side` for the border,
/// `borderRadius`, `shadows`, `foregroundColor` and `textStyle` for the text,
/// `iconColor`, `iconSize`, `padding` and `minimumSize`, and `mouseCursor` if
/// it can be pressed. Its `style` says when it uses less or more.
///
/// ```dart
/// SpectrumThemeData.light(
///   // The switches that are on, in the app's own green.
///   switchStyle: SpectrumStyle(
///     backgroundColor: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.selected)
///           ? const Color(0xFF1F9D57)
///           : null,
///     ),
///   ),
/// )
/// ```
///
/// {@category Theme}
typedef SpectrumStyle = RawStyle;
