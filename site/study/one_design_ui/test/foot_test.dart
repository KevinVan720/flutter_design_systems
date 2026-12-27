// What floats at the foot of a page: one piece, which keeps its place while a
// page changes.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_one_design/stint_one_design.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  const w = StintWords();

  Future<void> rest(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> launch(WidgetTester tester, String address, double width) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 832);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintOneDesign(
        key: UniqueKey(),
        launch: StintLaunch.fromUri(Uri.parse('/?$address')),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await rest(tester);
  }

  final field = find.byType(OneSearchField);
  final tools = find.byWidgetPredicate((v) => v is OneToolbar && v.isFloating);

  // How high [foot] stands in each frame of the next [frames].
  Future<Set<double>> heights(
    WidgetTester tester,
    Finder foot, [
    int frames = 40,
  ]) async {
    final all = <double>{};
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      for (final one in foot.evaluate()) {
        final box = one.renderObject! as RenderBox;
        all.add(box.localToGlobal(Offset(0, box.size.height)).dy);
      }
    }
    return all;
  }

  // A part that keeps notes clear goes up and down with a bar that leaves.
  void standsAlone(Finder foot) => expect(
    find.ancestor(of: foot, matching: find.byType(RawToasterKeepClear)),
    findsNothing,
  );

  testWidgets('into Settings and back', (tester) async {
    await launch(tester, 'page=today', 384);
    await tester.tap(find.bySemanticsLabel(w.settings).first);
    expect(await heights(tester, field), {832 - 22});
    standsAlone(field);
    await tester.binding.handlePopRoute();
    expect(await heights(tester, field), everyElement(832 - 22));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('into a task and back', (tester) async {
    await launch(tester, 'page=tasks', 384);
    expect(field, findsNothing);
    await tester.tap(find.byType(OneListTile).first);
    await tester.pump();
    expect(await heights(tester, tools), {832 - 22});
    standsAlone(tools);
    await tester.binding.handlePopRoute();
    expect(await heights(tester, tools), {832 - 22});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('choosing tasks', (tester) async {
    await launch(tester, 'page=tasks', 384);
    await tester.longPress(find.byType(OneListTile).at(1));
    expect(await heights(tester, tools), {832 - 22});
    standsAlone(tools);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on a phone the search opens from the top, on its own page', (
    tester,
  ) async {
    await launch(tester, 'page=tasks', 384);
    final bar = find.text(w.placeShort(Place.time));
    expect(bar.hitTestable(), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(w.search).first);
    expect(await heights(tester, field), {832 - 22});
    expect(bar.hitTestable(), findsNothing);
    expect(
      tester.state<EditableTextState>(find.byType(EditableText)),
      isA<EditableTextState>().having(
        (field) => field.widget.focusNode.hasFocus,
        'has the caret',
        isTrue,
      ),
    );
    await tester.enterText(find.byType(EditableText), 'no such task');
    await rest(tester);
    expect(find.text(w.noMatches), findsOneWidget);
    await tester.binding.handlePopRoute();
    await rest(tester);
    expect(field, findsNothing);
    expect(find.text(w.noMatches), findsNothing);
    expect(bar.hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('beside a list of places it stands at the foot', (tester) async {
    await launch(tester, 'page=tasks', 1440);
    expect(field, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no page has two', (tester) async {
    for (final page in [
      'today',
      'tasks',
      'detail',
      'comments',
      'projects',
      'project',
      'team',
      'time',
      'report',
      'assistant',
      'settings',
    ]) {
      await launch(tester, 'page=$page', 384);
      final bar = find.text(w.placeShort(Place.time)).hitTestable();
      final floats = find.byWidgetPredicate(
        (v) =>
            v is OneSearchField && v.floats ||
            v is OneToolbar && v.isFloating ||
            v is OneTextField && v.floats && page != 'assistant',
      );
      expect(
        floats.evaluate().length + (bar.evaluate().isEmpty ? 0 : 1),
        lessThanOrEqualTo(1),
        reason: page,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });
}
