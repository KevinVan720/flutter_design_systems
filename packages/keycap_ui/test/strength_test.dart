// How much of a key shows (KeycapStrength) is a setting: full by default, and an app chooses for all keys, for one kind and
// for one key. So are the socket a key on a card sits in, the tray round tabs, the well of a select, and which keys are lit.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/painted.dart';

const _frame = ValueKey('frame');

KeycapStyle _strong(KeycapStrength strength) =>
    KeycapStyle(slots: {keycapStrength: WidgetStatePropertyAll(strength)});

Future<void> _open(
  WidgetTester tester,
  KeycapThemeData theme,
  Widget child,
) async {
  tester.view.physicalSize = const Size(900, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeycapApp(
      theme: theme,
      darkTheme: theme,
      home: KeycapScreen(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: RepaintBoundary(key: _frame, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The caps in the part that is shown.
List<AnimatedKeycapCap> _caps(WidgetTester tester) => tester
    .widgetList<AnimatedKeycapCap>(
      find.descendant(
        of: find.byKey(_frame),
        matching: find.byType(AnimatedKeycapCap),
      ),
    )
    .toList();

double _front(WidgetTester tester) => _caps(tester).first.walls.front;

const _segments = [
  KeycapSegment(value: 0, label: Text('Open')),
  KeycapSegment(value: 1, label: Text('Done')),
];

/// Every part with a key of its own, and how a theme styles that part.
final _parts =
    <
      String,
      (
        Widget Function(KeycapStyle? style),
        KeycapThemeData Function(KeycapThemeData theme, KeycapStyle style),
      )
    >{
      'button': (
        (style) => KeycapButton(
          style: style,
          onPressed: () {},
          child: const Text('Save'),
        ),
        (theme, style) => theme.copyWith(buttonStyle: style),
      ),
      'modifier button': (
        (style) => KeycapButton.modifier(
          style: style,
          onPressed: () {},
          child: const Text('Save'),
        ),
        (theme, style) => theme.copyWith(modifierButtonStyle: style),
      ),
      'accent button': (
        (style) => KeycapButton.accent(
          style: style,
          onPressed: () {},
          child: const Text('Save'),
        ),
        (theme, style) => theme.copyWith(accentButtonStyle: style),
      ),
      'sign button': (
        (style) => KeycapIconButton(
          style: style,
          icon: const Icon(LucideIcons.search),
          semanticLabel: 'Search',
          onPressed: () {},
        ),
        (theme, style) => theme.copyWith(iconButtonStyle: style),
      ),
      'segments': (
        (style) => KeycapSegmentedButton<int>(
          style: style,
          segments: _segments,
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
        (theme, style) => theme.copyWith(keyRowStyle: style),
      ),
      'tabs': (
        (style) => KeycapTabBar<int>(
          style: style,
          tabs: _segments,
          value: 0,
          onChanged: (_) {},
        ),
        (theme, style) => theme.copyWith(keyRowStyle: style),
      ),
      'toggles': (
        (style) => KeycapToggleGroup<int>(
          style: style,
          options: const [
            KeycapToggleOption(value: 0, label: Text('Bold')),
            KeycapToggleOption(value: 1, label: Text('Italic')),
          ],
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
        (theme, style) => theme.copyWith(toggleStyle: style),
      ),
      'select': (
        (style) => SizedBox(
          width: 240,
          child: KeycapSelect<int>(
            style: style,
            items: const [KeycapSelectItem(value: 0, label: Text('Inbox'))],
            value: 0,
            onChanged: (_) {},
          ),
        ),
        (theme, style) => theme.copyWith(selectStyle: style),
      ),
      'day': (
        (style) => SizedBox(
          width: 240,
          child: KeycapDatePicker(
            style: style,
            value: DateTime(2026, 11, 20),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            onChanged: (_) {},
          ),
        ),
        (theme, style) => theme.copyWith(selectStyle: style),
      ),
      'checkbox': (
        (style) => KeycapCheckbox(
          style: style,
          value: true,
          onChanged: (_) {},
          semanticLabel: 'Kept',
        ),
        (theme, style) => theme.copyWith(checkboxStyle: style),
      ),
      'chip': (
        (style) => KeycapChip(
          style: style,
          const Text('Work'),
          selected: false,
          onSelected: (_) {},
        ),
        (theme, style) => theme.copyWith(tagStyle: style),
      ),
      'hold': (
        (style) => KeycapHoldToConfirm(
          style: style,
          label: 'Hold to delete',
          onConfirm: () {},
        ),
        (theme, style) => theme.copyWith(confirmStyle: style),
      ),
      'places': (
        (style) => SizedBox(
          width: 402,
          child: KeycapNavigationBar(
            style: style,
            destinations: const [
              KeycapDestination(
                icon: Icon(LucideIcons.sun),
                label: Text('Today'),
              ),
              KeycapDestination(
                icon: Icon(LucideIcons.clock3),
                label: Text('Time'),
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
        (theme, style) => theme.copyWith(navigationStyle: style),
      ),
    };

void main() {
  setUpAll(keycapLoadFonts);
  final light = KeycapThemeData.light();

  test(
    'a theme says nothing: full keys in sockets, no tray, every key lit',
    () {
      for (final theme in [light, KeycapThemeData.dark()]) {
        expect(theme.strength, KeycapStrength.full);
        expect(theme.sockets, isTrue);
        expect(theme.tabTray, isFalse);
        expect(theme.backlight.mainOnly, isFalse);
      }
    },
  );

  test('the settings are a part of the theme', () {
    final quiet = light.copyWith(
      strength: KeycapStrength.half,
      halfDepth: .3,
      sockets: false,
      tabTray: true,
      backlight: light.backlight.copyWith(mainOnly: true),
    );
    expect(quiet, isNot(light));
    expect(quiet.copyWith(), quiet);
    expect(quiet.copyWith().hashCode, quiet.hashCode);
    expect(KeycapThemeData.lerp(light, quiet, 1), quiet);
    expect(KeycapThemeData.lerp(light, quiet, 0), light);
    expect(
      KeycapThemeData.lerp(light, quiet, .5).halfDepth,
      closeTo((light.halfDepth + .3) / 2, 1e-9),
    );
  });

  for (final MapEntry(key: name, value: (build, inTheme)) in _parts.entries) {
    testWidgets('$name: the widget\'s strength over its theme\'s over the '
        'app\'s', (tester) async {
      await _open(tester, light, build(null));
      final full = _front(tester);
      final low = light.copyWith(strength: KeycapStrength.low);
      await _open(tester, low, build(null));
      final flat = _front(tester);
      expect(flat, lessThan(full), reason: 'the app\'s');

      final half = inTheme(low, _strong(KeycapStrength.half));
      await _open(tester, half, build(null));
      final middle = _front(tester);
      expect(
        middle,
        closeTo(full * light.halfDepth, .6),
        reason: 'the part\'s',
      );

      await _open(tester, half, build(_strong(KeycapStrength.full)));
      expect(_front(tester), full, reason: 'the widget\'s');
    });
  }

  testWidgets('styleFrom takes a strength', (tester) async {
    await _open(
      tester,
      light,
      KeycapButton(
        style: KeycapButton.styleFrom(strength: KeycapStrength.low),
        onPressed: () {},
        child: const Text('Save'),
      ),
    );
    expect(
      _caps(tester).single.walls,
      keycapWalls(light, light.controlHeight, KeycapStrength.low),
    );
  });

  testWidgets('a half key is of the plastic it stands on', (tester) async {
    final half = light.copyWith(strength: KeycapStrength.half);
    Widget key(KeycapGround ground) => KeycapGroundScope(
      ground: ground,
      child: KeycapButton(onPressed: () {}, child: const Text('Save')),
    );
    for (final ground in [KeycapGround.plate, KeycapGround.sheet]) {
      await _open(tester, half, key(ground));
      expect(
        _caps(tester).single.decoration.top,
        keycapGroundCap(half.colors, ground).top,
      );
      await _open(tester, light, key(ground));
      expect(_caps(tester).single.decoration.top, light.colors.alpha.top);
    }
  });

  testWidgets('tabs lie in a tray where the theme or the row says so', (
    tester,
  ) async {
    Widget row({bool? tray}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KeycapSegmentedButton<int>(
          tray: tray,
          segments: _segments,
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
        KeycapButton(onPressed: () {}, child: const Text('Add')),
      ],
    );
    final trays = find.byType(KeycapTray);
    await _open(tester, light, row());
    expect(trays, findsNothing);
    await _open(tester, light, row(tray: true));
    expect(trays, findsOneWidget);
    for (final strength in KeycapStrength.values) {
      final theme = light.copyWith(tabTray: true, strength: strength);
      await _open(tester, theme, row(tray: false));
      expect(trays, findsNothing);
      await _open(tester, theme, row());
      // As high as a key of the same strength beside it.
      expect(
        tester.getSize(trays).height,
        tester.getSize(find.byType(KeycapButton)).height,
        reason: '$strength',
      );
      // One key in it, the others are words.
      expect(
        [for (final cap in _caps(tester).take(2)) cap.decoration.top.a],
        [1, 0],
      );
    }
  });

  testWidgets('a tab bar lies in a tray as well', (tester) async {
    await _open(
      tester,
      light,
      KeycapTabBar<int>(
        tray: true,
        tabs: _segments,
        value: 1,
        onChanged: (_) {},
      ),
    );
    expect(find.byType(KeycapTray), findsOneWidget);
    expect([for (final cap in _caps(tester)) cap.decoration.top.a], [0, 1]);
  });

  testWidgets('a select and the pickers lie in a well where the form says so', (
    tester,
  ) async {
    Widget form({required bool well}) => SizedBox(
      width: 300,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const KeycapTextField(labelText: 'Name'),
          KeycapSelect<int>(
            well: well,
            labelText: 'List',
            items: const [KeycapSelectItem(value: 0, label: Text('Inbox'))],
            value: 0,
            onChanged: (_) {},
          ),
          KeycapDatePicker(
            well: well,
            labelText: 'Due',
            value: DateTime(2026, 11, 20),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            onChanged: (_) {},
          ),
          KeycapTimePicker(
            well: well,
            labelText: 'At',
            value: const RawTimeOfDay(hour: 9, minute: 30),
            onChanged: (_) {},
          ),
        ],
      ),
    );
    await _open(tester, light, form(well: false));
    expect(_caps(tester), hasLength(3));
    await _open(tester, light, form(well: true));
    expect(_caps(tester), isEmpty);
    // Each opens as before, and they are as high as the field over them.
    expect(find.byType(KeycapChoiceWell), findsNWidgets(3));
    final field = tester.getSize(find.byType(KeycapTextField)).height;
    for (final part in [
      find.byType(KeycapSelect<int>),
      find.byType(KeycapDatePicker),
      find.byType(KeycapTimePicker),
    ]) {
      expect(tester.getSize(part).height, closeTo(field, .5));
    }
    await tester.tap(find.byType(KeycapDatePicker));
    await tester.pumpAndSettle();
    expect(find.byType(KeycapCalendar), findsOneWidget);
  });

  testWidgets('a key on a card sits in a socket or lies on it', (tester) async {
    Future<Uint8List> paint(KeycapThemeData theme, KeycapGround ground) async {
      await _open(
        tester,
        theme,
        ColoredBox(
          color: theme.colors.panel,
          child: KeycapGroundScope(
            ground: ground,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: KeycapButton(onPressed: () {}, child: const Text('Save')),
            ),
          ),
        ),
      );
      return paintedPixels(tester, find.byKey(_frame));
    }

    final flat = light.copyWith(sockets: false);
    expect(
      await paint(light, KeycapGround.card),
      isNot(await paint(flat, KeycapGround.card)),
    );
    expect(
      await paint(flat, KeycapGround.card),
      await paint(light, KeycapGround.plate),
    );
  });

  testWidgets('only what counts is lit where the backlight says so', (
    tester,
  ) async {
    KeycapThemeData lit({required bool mainOnly}) =>
        KeycapThemeData.dark().copyWith(
          backlight: KeycapBacklight.under.copyWith(mainOnly: mainOnly),
        );
    final keys = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KeycapButton(onPressed: () {}, child: const Text('Later')),
        KeycapButton.accent(onPressed: () {}, child: const Text('Save')),
        KeycapSegmentedButton<int>(
          segments: _segments,
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
      ],
    );
    Future<List<bool>> lights({required bool mainOnly}) async {
      await _open(tester, lit(mainOnly: mainOnly), keys);
      return [for (final cap in _caps(tester)) cap.decoration.backlight.a > 0];
    }

    expect(await lights(mainOnly: false), [true, true, true, true]);
    expect(await lights(mainOnly: true), [false, true, true, false]);
  });
}
