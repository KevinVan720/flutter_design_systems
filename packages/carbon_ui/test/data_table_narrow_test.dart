// A table scrolls sideways only when its words need the room: two and three
// short columns fit a phone.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Order = ({String name, String day, String total});

void main() {
  setUpAll(carbonLoadFonts);

  const orders = <_Order>[
    (name: 'A-104', day: 'Mon', total: r'$48'),
    (name: 'A-105', day: 'Tue', total: r'$12'),
  ];
  const long = <_Order>[
    (
      name: 'Two field guides and a tote bag, sent to the side door',
      day: 'Monday, the first of June, in the morning',
      total: r'$48',
    ),
  ];

  Future<void> show(
    WidgetTester tester,
    List<_Order> rows, {
    required List<String> columns,
    double width = 358,
    TextDirection direction = TextDirection.ltr,
  }) async {
    final controller = CarbonTableController<_Order>(
      rows: rows,
      columns: [
        for (final id in columns)
          CarbonDataColumn(id: id, label: id, numeric: id == 'Total'),
      ],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      CarbonApp(
        home: Directionality(
          textDirection: direction,
          child: Center(
            child: SizedBox(
              width: width,
              child: CarbonDataTable<_Order>(
                controller: controller,
                cell: (order, id) => switch (id) {
                  'Order' => order.name,
                  'Day' => order.day,
                  _ => order.total,
                },
                detailBuilder: (context, order) => const Text('Two guides'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final sideways = find.byWidgetPredicate(
    (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
  );

  for (final direction in TextDirection.values) {
    for (final columns in const [
      ['Order', 'Total'],
      ['Order', 'Day', 'Total'],
    ]) {
      testWidgets('${columns.length} short columns fit, ${direction.name}', (
        tester,
      ) async {
        await show(tester, orders, columns: columns, direction: direction);
        expect(sideways, findsNothing);
        final table = tester.getRect(find.byType(CarbonDataTable<_Order>));
        for (final words in ['Total', r'$48', r'$12']) {
          final at = tester.getRect(find.text(words));
          expect(at.left, greaterThanOrEqualTo(table.left), reason: words);
          expect(at.right, lessThanOrEqualTo(table.right), reason: words);
        }
      });
    }
  }

  testWidgets('columns of many words scroll', (tester) async {
    await show(tester, long, columns: const ['Order', 'Day', 'Total']);
    expect(sideways, findsOneWidget);
  });
}
