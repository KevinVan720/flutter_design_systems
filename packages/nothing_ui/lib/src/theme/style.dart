import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// How one part of Nothing looks: ui_core's [RawStyle], as every part's `style`
/// and the theme's slot for it (such as [NothingThemeData.buttonStyle]) take
/// it. A part reads its own `style` first, then its theme slot, then the
/// look's own values.
///
/// * [RawStyle.backgroundColor] is the face, [RawStyle.sideColor] the line on
///   its edge, [RawStyle.foregroundColor] the words and [RawStyle.iconColor]
///   the icons on it.
/// * [RawStyle.borderRadius] is each corner's radius.
/// * [RawStyle.side] is a line round the part's box, of any width, and
///   [RawStyle.shadows] its shadows, in place of the part's own. What has no
///   box, such as a calendar, a table, a row or a link, takes neither; a button
///   of words alone takes them from its own `style` only.
/// * [RawStyle.padding], [RawStyle.minimumSize], [RawStyle.textStyle] (merged
///   over the part's own), [RawStyle.iconSize] and [RawStyle.mouseCursor].
///
/// Each part's `style` says which of these it reads. No part reads
/// [RawStyle.shape] or [RawStyle.corners] ([RawStyle.borderRadius] rounds it),
/// [RawStyle.tapTargetSize] (the theme's density sets it),
/// [RawStyle.fixedSize], [RawStyle.alignment], [RawStyle.overlayColor],
/// [RawStyle.depth] or the two builders, and [RawStyle.maximumSize] is a
/// dialog's alone.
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
