// A widget of the app's own keeps its state at a row's end and in a panel that is switched.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

void main() {
  var begun = 0;
  setUp(() => begun = 0);
  Widget counted() => _Begins(onBegin: () => begun++);

  testWidgets("a row's trailing widget begins once", (tester) async {
    Widget row(double width) => ComicApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: ComicListTile(
            title: const Text('A long title in a row'),
            trailing: counted(),
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpWidget(row(400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A long title in a row'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(row(200));
    await tester.pumpAndSettle();
    expect(begun, 1);
  });

  testWidgets('a switched panel keeps what it holds as it stands', (
    tester,
  ) async {
    Widget pane(Widget child) =>
        ComicApp(home: ComicPanelSwitcher(child: child));
    await tester.pumpWidget(pane(const SizedBox(key: ValueKey(1))));
    await tester.pumpWidget(
      pane(KeyedSubtree(key: const ValueKey(2), child: counted())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(_Begins), findsOneWidget);
    expect(begun, 1);
  });
}

// Says each time its state begins: once, unless something above it was built anew.
class _Begins extends StatefulWidget {
  const _Begins({required this.onBegin});

  final VoidCallback onBegin;

  @override
  State<_Begins> createState() => _BeginsState();
}

class _BeginsState extends State<_Begins> {
  @override
  void initState() {
    super.initState();
    widget.onBegin();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 80, height: 20);
}
