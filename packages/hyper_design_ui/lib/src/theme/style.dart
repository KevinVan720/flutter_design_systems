import 'package:ui_core/ui_core.dart';

import 'feel.dart';
import 'theme.dart';

/// The style of a component: HyperOS's name for ui_core's [RawStyle].
///
/// A component takes a property from its own `style`, then from the theme, such
/// as [HyperThemeData.buttonStyle]. Its `style` says which properties it uses;
/// all of them take a [HyperFeel] too. `shape`, `corners`, `overlayColor`,
/// `tapTargetSize`, `fixedSize`, `alignment`, `depth` and the two builders are
/// never used, and `maximumSize` only by a dialog. A component without a box,
/// such as a row or a link, doesn't use `side` and `shadows`.
///
/// ```dart
/// HyperThemeData.light(
///   // Green switches, everywhere in the app.
///   switchStyle: const HyperFeel(accent: Color(0xFF1E9E54)).asStyle(),
/// )
/// ```
///
/// {@category Theme}
typedef HyperStyle = RawStyle;
