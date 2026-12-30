import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The style of a component: Nothing OS's name for ui_core's [RawStyle].
///
/// A component takes a property from its own `style`, then from the theme, such
/// as [NothingThemeData.buttonStyle]. Its `style` says which properties it
/// uses. `shape`, `corners`, `overlayColor`, `tapTargetSize`, `fixedSize`,
/// `alignment`, `depth` and the two builders are never used, and `maximumSize`
/// only by a dialog. A component without a box, such as a row or a link,
/// doesn't use `side` and `shadows`.
///
/// ```dart
/// NothingThemeData.light(
///   // The switches that are on, in the app's own green.
///   switchStyle: NothingStyle(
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
typedef NothingStyle = RawStyle;
