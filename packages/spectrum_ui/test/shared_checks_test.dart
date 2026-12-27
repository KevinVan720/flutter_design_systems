// What ui_core_test's checks ask of a group of choices, the places beside an
// open page, a field as it is typed in, and the colours that say how it went.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support.dart';

typedef _Choice = Widget Function(int? value, ValueChanged<int> choose);

final _choices = <String, _Choice>{
  'radio group': (value, choose) => SpectrumRadioGroup<int>(
    options: const [1, 2, 3],
    groupValue: value,
    labelOf: (i) => 'Choice $i',
    onChanged: choose,
  ),
  'segmented button': (value, choose) => SpectrumSegmentedControl<int>(
    segments: [
      for (final i in [1, 2, 3]) SpectrumSegment(value: i, label: 'Choice $i'),
    ],
    value: value,
    onChanged: choose,
  ),
};

final _fields = <String, Widget Function()>{
  'text field': () => const SpectrumTextField(labelText: 'Name'),
  'search field': () => const SpectrumSearchField(hintText: 'Search tasks'),
  'password field': () => const SpectrumPasswordField(labelText: 'Password'),
  'combobox': () => SpectrumComboBox<String>(
    labelText: 'City',
    options: const ['Lisbon', 'Porto'],
    onSelected: (_) {},
  ),
  'tag input': () => SpectrumTagInput<String>(
    labelText: 'Labels',
    values: const [],
    options: const ['Design', 'Print'],
    onChanged: (_) {},
  ),
};

void main() {
  setUpAll(spectrumLoadFonts);
  for (final MapEntry(key: name, value: choice) in _choices.entries) {
    for (final direction in TextDirection.values) {
      for (final start in [2, null]) {
        testWidgets(
          'the $name answers the keyboard, ${start ?? 'none'} chosen, '
          '${direction.name}',
          (tester) async {
            final semantics = tester.ensureSemantics();
            final before = FocusNode();
            addTearDown(before.dispose);
            int? value = start;
            await show(
              tester,
              Column(
                children: [
                  SpectrumButton(
                    focusNode: before,
                    onPressed: () {},
                    child: const Text('Before'),
                  ),
                  StatefulBuilder(
                    builder: (context, set) => KeyedSubtree(
                      key: const ValueKey('choices'),
                      child: choice(value, (next) => set(() => value = next)),
                    ),
                  ),
                  SpectrumButton(onPressed: () {}, child: const Text('After')),
                ],
              ),
              direction: direction,
            );
            final report = await DesignRadioGroupCheck(label: name).check(
              tester.element(find.byKey(const ValueKey('choices'))),
              before: before,
              sendKeyEvent: tester.sendKeyEvent,
              pump: tester.pump,
            );
            expect(report, hasNoDesignProblems);
            semantics.dispose();
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          },
        );
      }
    }
  }

  for (final width in [402.0, 800.0, 1280.0]) {
    testWidgets('the places are heard beside an open page, $width wide', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 800);
      addTearDown(tester.view.reset);
      final keys = [GlobalKey<NavigatorState>(), GlobalKey<NavigatorState>()];
      await tester.pumpWidget(
        SpectrumApp(
          home: SpectrumScaffold.branches(
            destinations: const [
              SpectrumDestination(
                icon: SpectrumIcon(SpectrumIcons.home),
                label: 'Today',
              ),
              SpectrumDestination(
                icon: SpectrumIcon(SpectrumIcons.checkmark),
                label: 'Tasks',
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            hideBarOnPush: false,
            navigatorKeys: keys,
            branches: [
              (_) => const Text('This week'),
              (_) => const Text('All of them'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      keys.first.currentState!.push(
        SpectrumPageRoute<void>(builder: (_) => const Text('The task')),
      );
      await tester.pumpAndSettle();
      expect(find.text('The task'), findsOneWidget);
      const DesignNavigationCheck(label: 'the scaffold')
          .check(
            tester.element(find.byType(SpectrumScaffold)),
            destinations: ['Today', 'Tasks'],
          )
          .verify();
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: name, value: field) in _fields.entries) {
    testWidgets('the $name keeps its node as it is typed in', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, field());
      final check = DesignFieldNodesCheck(label: name);
      final page = find.byType(SpectrumApp);
      final empty = check.read(tester.element(page));
      await tester.enterText(find.byType(EditableText), 'p');
      await tester.pumpAndSettle();
      expect(check.check(empty, tester.element(page)), hasNoDesignProblems);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  test('what went well, needs a look or went wrong is told by its colour', () {
    DesignToneSet tones(SpectrumColors colors) => DesignToneSet(
      palette: 'Spectrum',
      brightness: colors.brightness,
      tones: {
        for (final tone in SpectrumTone.values)
          if (tone != SpectrumTone.neutral) tone.name: tone.fill(colors),
      },
    );
    const DesignToneCheck(label: 'Spectrum')
        .check([tones(SpectrumColors.dark), tones(SpectrumColors.light)])
        .verify();
  });

  testWidgets('each dot of the page dots can be seen', (tester) async {
    for (final theme in [SpectrumThemeData.dark(), SpectrumThemeData.light()]) {
      await show(
        tester,
        SpectrumPageDots(pageCount: 5, page: 1, onPageChanged: (_) {}),
        theme: theme,
      );
      expect(
        await tester.runDesignCheck(
          DesignPageDotsCheck(
            label: theme.colors.brightness.name,
            dots: SpectrumPageDots,
          ),
        ),
        hasNoDesignProblems,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });
}
