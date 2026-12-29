import 'package:stint_core/stint_core.dart'
    show LookSettings, LookSlider, shortNumber;
import 'package:streamline_ui/streamline_ui.dart';

/// What the documentation lets a reader change in Streamline.
final siteSettings = LookSettings<StreamlineThemeData>([
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 8,
    to: 34,
    step: 1,
    unit: ' px',
    note: 'Buttons stay round',
    read: (theme) => theme.shapes.card,
    set: (theme, value) => theme.copyWith(shapes: _shapes(theme, value)),
    code: (theme, value) {
      final shapes = _shapes(theme, value);
      return {
        'shapes.card': shortNumber(shapes.card),
        'shapes.field': shortNumber(shapes.field),
        'shapes.menu': shortNumber(shapes.menu),
        'shapes.row': shortNumber(shapes.row),
        'shapes.dialog': shortNumber(shapes.dialog),
      };
    },
  ),
]);

/// The corners with a card's at [card]: all others go along.
StreamlineShapes _shapes(StreamlineThemeData theme, double card) {
  final own = theme.shapes;
  double at(double radius) => (radius * card / own.card).roundToDouble();
  return own.copyWith(
    card: card,
    field: at(own.field),
    menu: at(own.menu),
    row: at(own.row),
    dialog: at(own.dialog),
  );
}
