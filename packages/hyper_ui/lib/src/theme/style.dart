import 'package:ui_core/ui_core.dart';

import 'feel.dart';
import 'theme.dart';

/// How one part of Hyper looks: ui_core's [RawStyle], as every part's `style`
/// and the theme's slot for it (such as [HyperThemeData.buttonStyle]) take it.
/// A part reads its own `style` first, then its theme slot, then the look's own
/// values.
///
/// * [RawStyle.slots] with [HyperFeel.slot] is the part's levers, value by
///   value over the app's: `HyperFeel(accent: green).asStyle()` makes one part
///   green, or one kind of part on the theme.
/// * [RawStyle.backgroundColor] is the face, [RawStyle.foregroundColor] the
///   words and [RawStyle.iconColor] the icons on it.
/// * [RawStyle.borderRadius] is one radius for all four corners: its first.
/// * [RawStyle.padding], [RawStyle.minimumSize], [RawStyle.textStyle] (merged
///   over the part's own), [RawStyle.iconSize] and [RawStyle.mouseCursor].
///
/// Each part's `style` says which of these it reads.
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
