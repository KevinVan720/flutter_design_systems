// Alt, Control or Cmd with an arrow or a letter is a shortcut of the app or the
// browser (Alt and the left arrow go back, Cmd+K opens a palette): no control
// with the focus takes it. And a text field inside a control keeps its keys.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _box([double size = 48]) => SizedBox.square(dimension: size);

/// [T] kept and disposed with the test.
T _held<T extends ChangeNotifier>(T notifier) {
  addTearDown(notifier.dispose);
  return notifier;
}

/// Each control with a use for the arrows; it tells of any change.
final _controls = <String, Widget Function(ValueChanged<Object?> tell)>{
  'RawSlider': (tell) => RawSlider(
    value: 0.5,
    onChanged: tell,
    trackBuilder: (_, _) => const SizedBox(width: 200, height: 20),
  ),
  'RawRangeSlider': (tell) => SizedBox(
    width: 200,
    child: RawRangeSlider(
      values: const RawRangeValues(.2, .8),
      onChanged: tell,
      thumbBuilder: (_, _, _) => _box(20),
      trackBuilder: (_, _) => const SizedBox(height: 4),
    ),
  ),
  'RawRating': (tell) =>
      RawRating(value: 3, onChanged: tell, itemBuilder: (_, _) => _box()),
  'RawDialPicker': (tell) =>
      RawDialPicker(value: 50, onChanged: tell, builder: (_, _) => _box(200)),
  'RawRulerPicker': (tell) => SizedBox(
    width: 200,
    child: RawRulerPicker(
      value: 72,
      min: 30,
      max: 200,
      onChanged: tell,
      tickBuilder: (_, _) => const SizedBox(width: 1, height: 12),
    ),
  ),
  'RawSplitView': (tell) => SizedBox(
    width: 400,
    height: 200,
    child: RawSplitView(
      onChanged: tell,
      first: const SizedBox.expand(),
      second: const SizedBox.expand(),
      dividerBuilder: (_, _, _) => _box(8),
    ),
  ),
  'RawPicker': (tell) => SizedBox(
    width: 200,
    child: RawPicker(
      columns: (_) => [
        RawPickerColumn(
          itemCount: 3,
          itemLabel: (row) => ['Apple', 'Fig', 'Kiwi'][row],
        ),
        RawPickerColumn(itemCount: 3, itemLabel: (row) => 'Line $row'),
      ],
      selection: const [1, 1],
      onChanged: tell,
      itemExtent: 40,
      itemBuilder: (_, item) => Text(item.label),
    ),
  ),
  'RawNumberField': (tell) => RawNumberField(
    value: 5,
    onChanged: tell,
    fieldBuilder: (_, field) =>
        plainField(controller: field.controller, focusNode: field.focusNode),
    buttonBuilder: (_, _) => _box(),
  ),
  'RawCalendarDatePicker': (tell) {
    final controller = _held(
      RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        currentDate: DateTime(2026, 6, 15),
      ),
    );
    final day = controller.focusedDay;
    controller.addListener(() {
      if (controller.focusedDay != day) tell(controller.focusedDay);
    });
    return RawCalendarDatePicker(
      controller: controller,
      dayBuilder: (_, day, _) => _box(20),
    );
  },
  'RawColorArea': (tell) => SizedBox.square(
    dimension: 200,
    child: RawColorArea(
      controller: _held(RawColorController(const Color(0xFF805050)))
        ..addListener(() => tell(null)),
      builder: (_, _) => const SizedBox.expand(),
      thumbBuilder: (_, _) => _box(20),
    ),
  ),
  'RawColorSlider': (tell) => SizedBox(
    width: 200,
    child: RawColorSlider(
      channel: RawColorChannel.hue,
      controller: _held(RawColorController(const Color(0xFF50A050)))
        ..addListener(() => tell(null)),
      thumbBuilder: (_, _) => _box(20),
      trackBuilder: (_, _, _) => const SizedBox(height: 4),
    ),
  ),
  'RawCarousel': (tell) => SizedBox(
    width: 300,
    height: 100,
    child: RawCarousel(
      itemCount: 3,
      initialPage: 1,
      onPageChanged: tell,
      itemBuilder: (_, index) => Text('Slide $index'),
    ),
  ),
  'RawTree': (tell) => SizedBox(
    width: 300,
    child: RawTree<String>(
      controller: _held(
        RawTreeController<String>(
          roots: const ['a', 'c'],
          childrenOf: (node) => node == 'a' ? const ['b'] : const [],
          expanded: const ['a'],
        ),
      )..addListener(() => tell(null)),
      labelOf: (node) => node,
      rowBuilder: (_, item) => Text(item.row.node),
    ),
  ),
  'RawSlideToConfirm': (tell) => RawSlideToConfirm(
    label: 'Slide to pay',
    onConfirm: () => tell(null),
    thumbExtent: 48,
    builder: (_, details) {
      if (details.progress != 0) tell(details.progress);
      return const SizedBox(width: 200, height: 48);
    },
  ),
  'RawHoldToConfirm': (tell) => RawHoldToConfirm(
    label: 'Hold to delete',
    onConfirm: () => tell(null),
    builder: (_, details) {
      if (details.progress != 0) tell(details.progress);
      return const SizedBox(width: 200, height: 48);
    },
  ),
  'RawChart': (tell) => SizedBox(
    width: 300,
    height: 200,
    child: RawChart(
      semanticLabel: 'Hours',
      series: const [
        RawChartSeries(
          label: 'Ann',
          points: [RawChartPoint(0, 1), RawChartPoint(1, 2)],
        ),
      ],
      builder: (_, chart) {
        if (chart.active != null) tell(chart.active);
        return const SizedBox.expand();
      },
    ),
  ),
  'RawHeatmap': (tell) => SizedBox(
    width: 300,
    child: RawHeatmap(
      semanticLabel: 'Commits',
      values: const [
        [1, 0, 4],
        [2, 6, null],
      ],
      rowLabels: const ['Mon', 'Tue'],
      columnLabels: const ['9 AM', '10 AM', '11 AM'],
      builder: (_, heatmap) {
        if (heatmap.active != null) tell(heatmap.active);
        return const SizedBox.expand();
      },
    ),
  ),
  'RawPartsMeter': (tell) => RawPartsMeter(
    parts: const [RawMeterPart('Photos', 84), RawMeterPart('Apps', 12)],
    semanticLabel: 'Storage',
    builder: (_, details) {
      if (details.active != null) tell(details.active);
      return const SizedBox(width: 200, height: 12);
    },
  ),
  'RawScrollArea': (tell) {
    final controller = _held(ScrollController());
    controller.addListener(() => tell(controller.offset));
    return SizedBox(
      width: 200,
      height: 200,
      child: RawScrollArea(
        controller: controller,
        thumbBuilder: (_, _) => _box(8),
        child: SingleChildScrollView(
          controller: controller,
          child: const SizedBox(height: 2000),
        ),
      ),
    );
  },
  'RawMenuBar': (tell) => RawMenuBar(
    menus: const [
      RawMenuEntry(
        label: 'File',
        children: [RawMenuEntry(label: 'New')],
      ),
      RawMenuEntry(
        label: 'Edit',
        children: [RawMenuEntry(label: 'Undo')],
      ),
    ],
    itemBuilder: (_, entry, _, states) {
      if (entry.label == 'Edit' && states.contains(WidgetState.focused)) {
        tell('Edit');
      }
      return SizedBox(width: 60, height: 48, child: Text(entry.label));
    },
    surfaceBuilder: (_, _, items) {
      tell('open');
      return Column(children: items);
    },
  ),
  'RawAdaptiveShell': (tell) => RawAdaptiveShell(
    mode: RawNavigationMode.bar,
    destinations: const [
      RawNavigationDestination(label: 'Home', icon: Text('H')),
      RawNavigationDestination(label: 'Search', icon: Text('S')),
    ],
    selectedIndex: 0,
    onDestinationSelected: tell,
    destinationBuilder: (_, destination, details) {
      if (destination.label == 'Search' &&
          details.states.contains(WidgetState.focused)) {
        tell('Search');
      }
      return SizedBox(width: 60, height: 48, child: destination.icon);
    },
    navigationBuilder: (_, details) => Row(children: details.destinations),
    body: const SizedBox.expand(),
  ),
  'RawTagInput': (tell) => SizedBox(
    width: 300,
    child: RawTagInput<String>(
      values: const ['Ann', 'Ben'],
      onChanged: tell,
      fieldBuilder: (_, field) =>
          plainField(controller: field.controller, focusNode: field.focusNode),
      optionBuilder: (_, option, _) => Text(option),
      tagBuilder: (_, tag, _) => Text(tag),
    ),
  ),
};

void main() {
  /// Presses [key] with [held] down on the control that Tab reaches; whether
  /// what is above the control hears it. [told] is what the press changed.
  Future<bool> heardAbove(
    WidgetTester tester,
    Widget control,
    List<Object?> told,
    LogicalKeyboardKey held,
    LogicalKeyboardKey key,
  ) async {
    var heard = false;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      harness(
        Focus(
          canRequestFocus: false,
          onKeyEvent: (_, event) {
            heard |= event is KeyDownEvent && event.logicalKey == key;
            return KeyEventResult.ignored;
          },
          child: Center(child: control),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focus = FocusManager.instance.primaryFocus;
    expect(focus, isNot(isA<FocusScopeNode>()), reason: 'nothing to press on');
    told.clear();
    await tester.sendKeyDownEvent(held);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(held);
    await tester.pumpAndSettle();
    return heard;
  }

  for (final MapEntry(key: name, value: build) in _controls.entries) {
    testWidgets('$name leaves a shortcut to the app', (tester) async {
      for (final (held, key) in [
        (LogicalKeyboardKey.altLeft, LogicalKeyboardKey.arrowLeft),
        (LogicalKeyboardKey.altLeft, LogicalKeyboardKey.arrowRight),
        (LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.arrowDown),
        (LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.arrowUp),
        (LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyK),
        (LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.enter),
      ]) {
        final told = <Object?>[];
        expect(
          await heardAbove(tester, build(told.add), told, held, key),
          isTrue,
          reason: '${held.debugName} + ${key.debugName}',
        );
        expect(told, isEmpty, reason: '${held.debugName} + ${key.debugName}');
      }
    });
  }

  testWidgets('AltGr types into a wheel: it is no shortcut', (tester) async {
    final told = <List<int>>[];
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 100,
          child: RawPicker(
            columns: (_) => [
              RawPickerColumn(
                itemCount: 2,
                itemLabel: (row) => ['Zloty', '\u{20AC}uro'][row],
              ),
            ],
            selection: const [0],
            onChanged: told.add,
            itemExtent: 40,
            itemBuilder: (_, item) => Text(item.label),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    // As Windows reports AltGr.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE, character: '\u{20AC}');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(told.firstOrNull, [1]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('a text field in a row of a tree keeps its keys', (tester) async {
    final controller = _held(
      RawTreeController<String>(
        roots: const ['a'],
        childrenOf: (node) => node == 'a' ? const ['b'] : const [],
        expanded: const ['a'],
      ),
    );
    final text = _held(TextEditingController(text: 'name'));
    final node = _held(FocusNode());
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          child: RawTree<String>(
            controller: controller,
            labelOf: (node) => node,
            rowBuilder: (_, item) => item.row.node == 'a'
                ? plainField(controller: text, focusNode: node)
                : Text(item.row.node),
          ),
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    for (final (key, offset) in [
      (LogicalKeyboardKey.arrowLeft, 3),
      (LogicalKeyboardKey.home, 0),
      (LogicalKeyboardKey.arrowRight, 1),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(text.selection.baseOffset, offset, reason: key.debugName);
      expect(controller.isExpanded('a'), isTrue);
      expect(node.hasPrimaryFocus, isTrue);
    }
    // A space is typed, and selects no row.
    expect(
      await tester.sendKeyEvent(LogicalKeyboardKey.space, character: ' '),
      isFalse,
    );
    expect(controller.isSelected('a'), isFalse);
  });
}
