import 'package:ui_core/ui_core.dart';

import 'effects.dart';
import 'theme.dart';

/// How one part of Northern Lights looks: ui_core's [RawStyle], as every
/// part's `style` and the theme's slot for it (such as
/// [AuroraThemeData.buttonStyle]) take it. A part reads its own `style` first,
/// then its theme slot, then the look's own values.
///
/// * [RawStyle.slots] with [AuroraEffects.slot] is the part's light, value by
///   value over the app's: `AuroraEffects.plain.asStyle()` turns it off for
///   one part, or for one kind of part on the theme.
/// * [RawStyle.backgroundColor] is the face, [RawStyle.foregroundColor] the
///   words and [RawStyle.iconColor] the icons on it.
/// * [RawStyle.borderRadius] is one radius for all four corners: its first.
/// * [RawStyle.padding], [RawStyle.minimumSize], [RawStyle.textStyle] (merged
///   over the part's own), [RawStyle.iconSize] and [RawStyle.mouseCursor].
///
/// Each part's `style` says which of these it reads.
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
