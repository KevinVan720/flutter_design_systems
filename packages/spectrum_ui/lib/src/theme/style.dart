import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// How one part of Spectrum looks: ui_core's [RawStyle], as every part's `style`
/// and the theme's slot for it (such as [SpectrumThemeData.buttonStyle]) take
/// it. A part reads its own `style` first, then its theme slot, then the
/// look's own values.
///
/// * [RawStyle.backgroundColor] is the face, [RawStyle.sideColor] the line on
///   its edge, [RawStyle.foregroundColor] the words and [RawStyle.iconColor]
///   the icons on it.
/// * [RawStyle.side] is that line with a width of its own, and
///   [RawStyle.shadows] the shadows in place of the part's. They go round the
///   box of a part; what has no box, such as a quiet button, takes none
///   from the theme, and the lines inside a part keep their width.
/// * [RawStyle.borderRadius] is each corner's radius.
/// * [RawStyle.padding], [RawStyle.minimumSize], [RawStyle.textStyle] (merged
///   over the part's own), [RawStyle.iconSize] and [RawStyle.mouseCursor].
/// * [RawStyle.motion] is how a part moves that has a movement of its own.
///
/// Each part's `style` says which of these it reads. The others change
/// nothing: [RawStyle.borderRadius] rounds a part, not `shape` or `corners`;
/// [RawStyle.minimumSize] sizes it, not `fixedSize`, and `maximumSize` only
/// limits a dialog's width; [RawStyle.backgroundColor] answers a pointer and a
/// press, not `overlayColor`; the app's [RawTapTargetScope] sets the target of
/// a finger, not `tapTargetSize`; and no part reads `alignment`, `depth`,
/// `backgroundBuilder` or `foregroundBuilder`.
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
