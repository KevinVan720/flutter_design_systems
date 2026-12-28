// From one tab to the next only what stands under them changes.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  setUpAll(frostedLoadFonts);

  testWidgets('a tab is as wide chosen as it is not', (tester) async {
    var open = 0;
    await tester.pumpWidget(
      FrostedApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, setState) => FrostedTabBar(
              selectedIndex: open,
              onChanged: (i) => setState(() => open = i),
              tabs: const [Text('Timesheet'), Text('Report'), Text('Team')],
            ),
          ),
        ),
      ),
    );
    List<double> middles() => [
      for (final name in ['Timesheet', 'Report', 'Team'])
        tester.getCenter(find.text(name)).dx,
    ];
    final before = middles();
    await tester.tap(find.text('Report'));
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final now = middles();
      for (var i = 0; i < 3; i++) {
        expect(now[i], moreOrLessEquals(before[i], epsilon: .6));
      }
    }
  });

  for (final width in [402.0, 1440.0]) {
    testWidgets('a bar stays the one it was as its page begins to scroll, at '
        '${width.round()}', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      final counts = <int>[];
      Widget page({required bool scroll}) => FrostedApp(
        home: FrostedScaffold(
          scroll: scroll,
          topBar: FrostedAppBar(
            title: const Text('Hours'),
            actions: [_Kept(counts)],
          ),
          body: const SizedBox(height: 100),
        ),
      );
      await tester.pumpWidget(page(scroll: false));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(page(scroll: true));
      await tester.pump(const Duration(seconds: 1));
      expect(counts, [1]);
    });
  }

  testWidgets('a page stands where it stays from its first frame, with a key '
      'in its bar', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      FrostedApp(
        home: FrostedScaffold(
          topBar: FrostedAppBar(
            title: const Text('Hours'),
            actions: [
              FrostedButton.glass(onPressed: () {}, child: const Text('Add')),
            ],
          ),
          body: const Text('Monday'),
        ),
      ),
    );
    final first = tester.getTopLeft(find.text('Monday'));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getTopLeft(find.text('Monday')), first);
  });
}

class _Kept extends StatefulWidget {
  const _Kept(this.counts);

  final List<int> counts;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  void initState() {
    super.initState();
    widget.counts.add(1);
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 40);
}
