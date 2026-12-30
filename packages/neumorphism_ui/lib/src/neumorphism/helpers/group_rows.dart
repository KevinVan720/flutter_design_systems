// The rows of a grouped list are cells of its card: a row's face is the band of the card it stands
// on, a breath inside the card's rim, from its rule down to the next row's. Its focus lift and its press are that band,
// so they go round the whole row and not its words. The corners a row shares with the card's corners are the card's
// corners moved in, around the same centres; the corners it shares with a neighbour are a control's.
import 'package:flutter/widgets.dart';

import '../frames.dart';
import '../shapes.dart';
import '../theme.dart' show NeumorphicTheme;

/// The place of a row in its card: whether it is the first or the last thing there, and the space to the next row.
class NeumorphicGroupRowScope extends InheritedWidget {
  /// Tells the row [child] its place.
  const NeumorphicGroupRowScope({
    super.key,
    required this.top,
    required this.bottom,
    this.gap = 0,
    required super.child,
  });

  /// Whether nothing is between the row and the top of the card.
  final bool top;

  /// Whether nothing is between the row and the bottom of the card.
  final bool bottom;

  /// The space between this row and the next one.
  final double gap;

  /// Whether the row at [context] is the first thing in its card, so that it needs no line above it.
  static bool firstOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<NeumorphicGroupRowScope>()
          ?.top ??
      false;

  /// How much further the card goes than a row, on the side of another row, so that the corners there are square.
  static const double far = 4096;

  /// The space between the edge of the card and the surface of a row.
  static const double breath = 6;

  /// The outline of the row at [context] as a cell of its card, and how far its surface goes beyond the row; null
  /// outside a card.
  static ({NeumorphicCellBorder border, EdgeInsets outset})? cellOf(
    BuildContext context,
  ) {
    final place = context
        .dependOnInheritedWidgetOfExactType<NeumorphicGroupRowScope>();
    if (place == null) return null;
    final holder = neumorphicHolder(context);
    if (holder == null) return null;
    final p = holder.padding, rim = holder.rim;
    // The band stands a breath inside the card's rim, round the card's own centres, so the card keeps its whole rim:
    // out to the rim, a chosen or pressed row ran through the card's side walls, a bite out of the card. Where the
    // card's padding is less than that, the band is narrower than the row's box.
    final inset = rim + breath;
    double out(double padding) => padding - inset;
    return (
      // Inside the card's rim, as a bank's cell sits inside the bank's: the card's outline moved in.
      border: NeumorphicCellBorder(
        bank: holder.border,
        reach: EdgeInsets.fromLTRB(
          inset,
          place.top ? inset : far,
          inset,
          place.bottom ? inset : far,
        ),
        // The card's outline moved in by the whole inset, round its own centres: near-concentric corners.
        frame: inset,
        // Where a row meets its neighbour it rounds as a control does: at the least round a chosen band across a card
        // read as a square bar laid over it.
        joins: NeumorphicTheme.of(context).shapes.control,
      ),
      outset: EdgeInsets.fromLTRB(
        out(p.left),
        place.top ? out(p.top) : 0,
        out(p.right),
        place.bottom ? out(p.bottom) : place.gap,
      ),
    );
  }

  @override
  bool updateShouldNotify(NeumorphicGroupRowScope old) =>
      old.top != top || old.bottom != bottom || old.gap != gap;
}
