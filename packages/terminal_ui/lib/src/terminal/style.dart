/// A part's style: ui_core's [RawStyle] and its reading, under Terminal's
/// names.
library;

import 'package:ui_core/ui_core.dart';

/// How one Terminal part looks in each of its states, as Material's
/// `ButtonStyle` is: ui_core's [RawStyle] under Terminal's name.
///
/// Every part takes one as `style:`, over its slot in [TermThemeData] (as
/// Material's buttons sit over their `ButtonTheme`): the part's own wins,
/// state by state, then the theme's, then the look's.
///
/// A part draws each slot it reads as given: a colour, a line, a size, a
/// padding or a text style an app sets is what the part draws, even off the
/// cell grid. A component uses `fill`, `foreground`, `edge`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `alignment`, `textStyle` and `mouseCursor`. Where it uses
/// others, its `style` says so.
///
/// ```dart
/// final style = TermStyle(
///   foreground: WidgetStateProperty.resolveWith(
///     (states) => states.contains(WidgetState.disabled)
///         ? const Color(0xFF626A76)
///         : const Color(0xFFE3C46F),
///   ),
/// );
/// ```
typedef TermStyle = RawStyle;
