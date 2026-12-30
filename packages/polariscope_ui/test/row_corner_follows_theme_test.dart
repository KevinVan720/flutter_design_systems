// ignore_for_file: implementation_imports
// A list row's corner follows the theme's shapes, as a key's does. It was 12 whatever PolariscopeShapes said.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/item.dart' show MouldedItem;

void main() {
  Future<double> corner(
    WidgetTester tester,
    PolariscopeShapes shapes, {
    PolariscopeStyle? style,
  }) async {
    final theme = PolariscopeThemeData.light().copyWith(shapes: shapes);
    await tester.pumpWidget(
      PolariscopeApp(
        theme: theme,
        home: Center(
          child: PolariscopeListTile(
            title: const Text('Row'),
            onTap: () {},
            style: style,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return tester.widget<MouldedItem>(find.byType(MouldedItem)).radius!;
  }

  testWidgets("a row's corner grows and shrinks with a key's", (tester) async {
    expect(await corner(tester, const PolariscopeShapes()), 12);
    expect(
      await corner(tester, const PolariscopeShapes(control: 28)),
      greaterThan(12),
    );
    expect(
      await corner(tester, const PolariscopeShapes(control: 6)),
      lessThan(12),
    );
    // What the plastic keeps inside the row's box: with no corner it has none.
    expect(await corner(tester, const PolariscopeShapes(control: 0)), 3);
  });

  testWidgets("a row's own style still says otherwise", (tester) async {
    expect(
      await corner(
        tester,
        const PolariscopeShapes(control: 28),
        style: PolariscopeStyle.from(borderRadius: BorderRadius.circular(5)),
      ),
      5,
    );
  });
}
