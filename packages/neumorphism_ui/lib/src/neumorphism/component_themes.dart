// A part's style: ui_core's RawStyle under the look's name.
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf, RawStyleSlot;
export 'package:ui_core/ui_core.dart' show RawGlyph, RawGlyphs;
export 'package:ui_core/ui_core.dart'
    show RawThemeExtension, RawThemeExtensions;
// The shape vocabulary a theme's shapeScheme and a style's corners take, so a page needs only the look's import.
export 'package:ui_core/ui_core.dart'
    show
        RawBand,
        RawCorner,
        RawCornerScale,
        RawCornerStyle,
        RawCorners,
        RawShapeRanges,
        RawShapeScheme;

/// The style of a component, as `ButtonStyle` is in Material. For each property, a component's own `style` comes first,
/// then its style in `NeumorphicThemeData`, then Neumorphism's default.
///
/// A component uses `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`, unless its
/// `style` says otherwise.
///
/// Surfaces have no outline of their own; `side` and `sideColor` give them one.
///
/// ```dart
/// NeumorphicChip(
///   label: Text('Jazz'),
///   onPressed: () {},
///   style: NeumorphicStyle(
///     shape: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.pressed)
///           ? const NeumorphicStadiumBorder()
///           : const NeumorphicRoundedBorder(radius: 12),
///     ),
///     padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
///   ),
/// )
/// ```
typedef NeumorphicStyle = RawStyle;
