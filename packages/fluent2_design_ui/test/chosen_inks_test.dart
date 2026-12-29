// The words of a chosen row, and of the one under the pointer, take the colour
// Fluent names for that state. They kept the colour they have at rest, so a
// theme whose chosen fill is strong couldn't set dark words on it.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _chosen = Color(0xFF110000), _hover = Color(0xFF001100);
const _quietChosen = Color(0xFF220000), _quietHover = Color(0xFF002200);

final _base = Fluent2ThemeData.lapis();
final _theme = _base.copyWith(
  colors: Fluent2Colors.fromMap({
    ..._base.colors.toMap(),
    'neutralForeground1Selected': _chosen,
    'neutralForeground1Hover': _hover,
    'neutralForeground2Selected': _quietChosen,
    'neutralForeground2Hover': _quietHover,
  }),
);

void main() {
  Future<void> show(WidgetTester tester, Widget part, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Fluent2App(light: _theme, home: part));
    await tester.pumpAndSettle();
  }

  Color? ink(WidgetTester tester, String words) => tester
      .renderObject<RenderParagraph>(
        find.descendant(of: find.text(words), matching: find.byType(RichText)),
      )
      .text
      .style
      ?.color;

  Future<void> point(WidgetTester tester, String words) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text(words)));
    await tester.pumpAndSettle();
  }

  const wide = Size(1200, 800);

  testWidgets('a list', (tester) async {
    await show(
      tester,
      Fluent2ListGroup(
        children: [
          for (final name in const ['Today', 'Tasks'])
            Fluent2ListItem(
              title: Text(name),
              subtitle: Text('$name below'),
              selected: name == 'Today',
              onTap: () {},
            ),
        ],
      ),
      wide,
    );
    expect(ink(tester, 'Today'), _chosen);
    expect(ink(tester, 'Today below'), _quietChosen);
    expect(ink(tester, 'Tasks'), _base.colors.neutralForeground1);
    await point(tester, 'Tasks');
    expect(ink(tester, 'Tasks'), _hover);
    expect(ink(tester, 'Tasks below'), _quietHover);
  });

  testWidgets('a side pane', (tester) async {
    await show(
      tester,
      Fluent2NavigationDrawer(
        items: const [
          Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Today'),
          Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Tasks'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
      wide,
    );
    expect(ink(tester, 'Today'), _chosen);
    await point(tester, 'Today');
    expect(ink(tester, 'Today'), _hover);
  });

  testWidgets('a table', (tester) async {
    await show(
      tester,
      Fluent2Table(
        columns: const [Fluent2TableColumn('Name')],
        rows: [
          for (final name in const ['Today', 'Tasks'])
            Fluent2TableRow(
              cells: [Fluent2TableCell(name, description: '$name below')],
              onPressed: () {},
            ),
        ],
        selected: const {0},
        onSelectionChanged: (_) {},
      ),
      wide,
    );
    expect(ink(tester, 'Today'), _chosen);
    expect(ink(tester, 'Today below'), _quietChosen);
    await point(tester, 'Tasks');
    expect(ink(tester, 'Tasks'), _hover);
  });

  testWidgets('a data grid', (tester) async {
    final rows = RawDataTableController<String>(
      rows: const ['Today', 'Tasks'],
      rowKey: (row) => row,
      columns: const [RawDataColumn(id: 'name', label: 'Name')],
    )..toggle('Today');
    addTearDown(rows.dispose);
    await show(
      tester,
      Fluent2DataGrid<String>(controller: rows, cell: (row, _) => row),
      wide,
    );
    expect(ink(tester, 'Today'), _chosen);
    expect(ink(tester, 'Tasks'), _base.colors.neutralForeground1);
  });

  testWidgets('the numbers of a pagination', (tester) async {
    await show(
      tester,
      Fluent2Pagination(page: 1, pages: 3, onChanged: (_) {}),
      wide,
    );
    expect(ink(tester, '1'), _chosen);
    await point(tester, '2');
    expect(ink(tester, '2'), _quietHover);
  });
}
