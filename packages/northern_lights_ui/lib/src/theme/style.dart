import 'package:ui_core/ui_core.dart';

import 'effects.dart';
import 'theme.dart';

/// The style of a component: Northern Lights' name for ui_core's [RawStyle]. A
/// component takes a property from its own `style`, then from the theme, such
/// as [AuroraThemeData.buttonStyle].
///
/// Its `style` says which properties it uses. The light is in [RawStyle.slots],
/// as [AuroraEffects]: `AuroraEffects.plain.asStyle()` turns it off. `shape`,
/// `corners`, `overlayColor`, `tapTargetSize`, `fixedSize`, `alignment` and
/// `depth` are never used, and `maximumSize` only by a dialog.
///
/// ```dart
/// AuroraThemeData.dark(
///   // Switches without light, everywhere in the app.
///   switchStyle: AuroraEffects.plain.asStyle(),
/// )
/// ```
///
/// {@category Theme}
typedef AuroraStyle = RawStyle;
