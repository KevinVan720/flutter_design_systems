// What is opened from a page comes in over that page, and uncovers it again.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/src/page_turn.dart';

class _Page extends StatelessWidget {
  const _Page(this.name) : super(key: null);

  final String name;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemBuilder: (_, i) => SizedBox(height: 100, child: Text('$name $i')),
  );
}

class _Tasks extends StatelessWidget {
  const _Tasks(this.app);

  final _App app;

  @override
  Widget build(BuildContext context) => WhatIsOpen(
    changes: app.open,
    opened: () => app.open.value,
    builder: (context, id) => OpensOver(
      place: this,
      opened: id,
      leadsBack: app.leadsBack ? () => true : null,
      close: app.close,
      route: (builder) => PageRouteBuilder<void>(
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      list: (_) => const Text('the board'),
      page: (_, id) => Text('task $id'),
    ),
  );
}

class _App {
  final place = ValueNotifier('today');
  final open = ValueNotifier<String?>(null);
  bool leadsBack = false;

  void close() {
    open.value = null;
    if (leadsBack) place.value = 'today';
  }
}

void main() {
  Widget appOf(Widget page) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: page,
  );

  Future<_App> start(WidgetTester tester, {bool leadsBack = false}) async {
    final app = _App()..leadsBack = leadsBack;
    await tester.pumpWidget(
      appOf(
        ValueListenableBuilder(
          valueListenable: app.place,
          builder: (context, place, _) => PageTurn(
            child: place == 'tasks' ? _Tasks(app) : const _Page('today'),
          ),
        ),
      ),
    );
    return app;
  }

  void open(_App app, [String id = 'one']) {
    app.open.value = id;
    app.place.value = 'tasks';
  }

  Future<void> frames(WidgetTester tester, void Function() check) async {
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      check();
    }
  }

  final today = find.text('today 1'), board = find.text('the board');

  testWidgets('it comes in over the page, and has the list under it then', (
    tester,
  ) async {
    final app = await start(tester);
    open(app);
    await tester.pump();
    expect(today, findsOneWidget);
    expect(board, findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    expect(today, findsOneWidget);
    expect(find.text('task one'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(today, findsNothing);
    app.close();
    await frames(tester, () => expect(today, findsNothing));
    expect(board, findsOneWidget);
    expect(find.text('task one'), findsNothing);
  });

  testWidgets('it uncovers the page it leads back to, as that was', (
    tester,
  ) async {
    final app = await start(tester, leadsBack: true);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('today 4'), findsOneWidget);
    expect(find.text('today 0'), findsNothing);
    open(app);
    await frames(tester, () => expect(board, findsNothing));
    expect(find.text('task one'), findsOneWidget);
    app.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('today 4'), findsOneWidget);
    expect(find.text('task one'), findsOneWidget);
    await frames(tester, () => expect(board, findsNothing));
    expect(find.text('task one'), findsNothing);
    expect(find.text('today 4'), findsOneWidget);
    expect(find.text('today 0'), findsNothing);
    open(app, 'two');
    await tester.pumpAndSettle();
    expect(find.text('task two'), findsOneWidget);
  });

  testWidgets('the step back of the phone leads there, too', (tester) async {
    final app = await start(tester, leadsBack: true);
    open(app);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await frames(tester, () => expect(board, findsNothing));
    expect(app.place.value, 'today');
    expect(today, findsOneWidget);
    expect(find.text('task one'), findsNothing);
  });

  testWidgets('what is open from the start stands there at once', (
    tester,
  ) async {
    final app = _App()
      ..open.value = 'one'
      ..place.value = 'tasks';
    await tester.pumpWidget(appOf(PageTurn(child: _Tasks(app))));
    expect(find.text('task one'), findsOneWidget);
    expect(board, findsNothing);
    app.close();
    await tester.pumpAndSettle();
    expect(board, findsOneWidget);
  });

  testWidgets('another opened while it stands takes its place', (tester) async {
    final app = await start(tester);
    open(app);
    await tester.pumpAndSettle();
    app.open.value = 'two';
    await tester.pump();
    expect(find.text('task two'), findsOneWidget);
    expect(find.text('task one'), findsNothing);
    expect(board, findsNothing);
  });
}
