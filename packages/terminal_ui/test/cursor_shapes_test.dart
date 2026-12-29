// Under each shape of the keyboard's cursor (a block, a bar, an underline, an
// outline) the words of a part read against what is under them, 4.5 to 1: chosen
// or not, with the cursor on it and beside it, light and dark.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'faces.dart';

const _tab = LogicalKeyboardKey.tab;
const _enter = LogicalKeyboardKey.enter;
const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _right = LogicalKeyboardKey.arrowRight;
const _left = LogicalKeyboardKey.arrowLeft;

const _places = [
  TermNavigationDestination(label: Text('runs')),
  TermNavigationDestination(label: Text('hosts')),
  TermNavigationDestination(label: Text('keys')),
];

void _none() {}

class _Table extends StatefulWidget {
  const _Table();

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final _runs = RawDataTableController<(String, String)>(
    rows: const [('#1482', 'main'), ('#1481', 'release')],
    rowKey: (run) => run.$1,
    columns: [
      RawDataColumn(id: 'run', label: 'run', sortKey: (run) => run.$1),
      RawDataColumn(id: 'branch', label: 'branch', sortKey: (run) => run.$2),
    ],
  );

  @override
  void dispose() {
    _runs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TermDataTable<(String, String)>(
    controller: _runs,
    cellBuilder: (context, run, column) =>
        Text(column.id == 'run' ? run.$1 : run.$2),
  );
}

class _Tree extends StatefulWidget {
  const _Tree();

  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  final _files = RawTreeController<String>(
    roots: const ['lib', 'test'],
    childrenOf: (n) => n == 'lib' ? const ['main.dart', 'app.dart'] : const [],
    expanded: const ['lib'],
  );

  @override
  void dispose() {
    _files.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TermTree<String>(
    controller: _files,
    labelOf: (n) => n,
    semanticLabel: 'files',
  );
}

/// Each part, and the keys that go over it: it is read after each.
final Map<String, (Widget Function(), List<LogicalKeyboardKey>)> _parts = {
  'list': (
    () => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermListTile(
          title: const Text('main'),
          subtitle: const Text('two commits ahead'),
          trailing: const Text('9m'),
          selected: true,
          onTap: () {},
        ),
        TermListTile(
          title: const Text('release'),
          trailing: const Text('2h'),
          onTap: () {},
        ),
      ],
    ),
    [_tab, _tab],
  ),
  'select': (
    () => TermSelect<int>(
      items: const [
        TermSelectItem(value: 0, label: 'staging'),
        TermSelectItem(value: 1, label: 'canary'),
        TermSelectItem(value: 2, label: 'production'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
    [_tab, _enter, _down, _up],
  ),
  'combobox': (
    () => TermCombobox<String>(
      options: const ['staging', 'canary', 'production'],
      value: 'canary',
      onSelected: (_) {},
    ),
    [_tab, _down, _down, _up],
  ),
  'menu': (
    () => TermMenu(
      items: [
        TermMenuItem(
          label: const Text('wrap lines'),
          checked: true,
          onPressed: () {},
        ),
        TermMenuItem(
          label: const Text('show times'),
          checked: false,
          onPressed: () {},
        ),
      ],
      anchorBuilder: (context, anchor) =>
          TermButton(label: const Text('view'), onPressed: anchor.toggle),
    ),
    [_tab, _enter, _down, _up],
  ),
  'menu bar': (
    () => const TermMenuBar(
      menus: [
        RawMenuEntry(
          label: 'run',
          children: [
            RawMenuEntry(label: 'rerun', shortcut: 'R', onPressed: _none),
            RawMenuEntry(label: 'cancel', onPressed: _none),
          ],
        ),
        RawMenuEntry(
          label: 'view',
          children: [RawMenuEntry(label: 'wrap', onPressed: _none)],
        ),
      ],
    ),
    [_tab, _right, _left, _enter, _down],
  ),
  'tabs': (
    () => TermTabBar(
      tabs: const [Text('steps'), Text('log'), Text('env')],
      selectedIndex: 0,
      onTap: (_) {},
    ),
    [_tab, _right, _left],
  ),
  'toggle group': (
    () => TermToggleGroup<String>(
      options: const ['day', 'week', 'month'],
      selected: const {'week'},
      onSelectionChanged: (_) {},
      labelOf: (v) => v,
    ),
    [_tab, _right, _left],
  ),
  'side bar': (
    () => SizedBox(
      width: 260,
      height: 200,
      child: TermSideBar(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
    ),
    [_tab, _tab, _down, _up],
  ),
  'navigation rail': (
    () => SizedBox(
      height: 200,
      child: TermNavigationRail(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
    ),
    [_tab, _tab, _down, _up],
  ),
  'navigation bar': (
    () => TermNavigationBar(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
    [_tab, _tab, _right, _left],
  ),
  'chips': (
    () => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermChip(
          label: const Text('failed'),
          selected: true,
          onSelected: (_) {},
        ),
        TermChip(
          label: const Text('passed'),
          selected: false,
          onSelected: (_) {},
        ),
      ],
    ),
    [_tab, _tab],
  ),
  'buttons': (
    () => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermButton.filled(label: const Text('deploy'), onPressed: () {}),
        TermButton(label: const Text('cancel'), onPressed: () {}),
        TermIconButton(
          glyph: const Text('★'),
          semanticLabel: 'star',
          selected: true,
          onPressed: () {},
        ),
      ],
    ),
    [_tab, _tab, _tab],
  ),
  'pages': (
    () => TermPagination(page: 2, pageCount: 5, onChanged: (_) {}),
    [_tab, _tab, _tab, _tab],
  ),
  'command palette': (
    () => const TermCommandPalette(
      autofocus: true,
      commands: [
        RawCommand(label: 'deploy', shortcut: 'D', onPressed: _none),
        RawCommand(label: 'roll back', onPressed: _none),
      ],
    ),
    [_down, _up],
  ),
  'list row with a button': (
    () => TermListTile(
      title: const Text('main'),
      trailing: const Text('9m'),
      selected: true,
      onTap: () {},
      action: TermButton(label: const Text('open'), onPressed: () {}),
    ),
    [_tab, _tab],
  ),
  'breadcrumb': (
    () => const TermBreadcrumb(
      crumbs: [
        (label: '~', onPressed: _none),
        (label: 'runs', onPressed: _none),
        (label: '#1482', onPressed: null),
      ],
    ),
    [_tab, _tab],
  ),
  'data table': (_Table.new, [_tab, _tab, _tab, _tab, _down]),
  'rows to reorder': (
    () => TermReorderableList<String>(
      items: const ['build', 'test', 'deploy'],
      labelOf: (item) => item,
      onReorder: (_, _) {},
      shrinkWrap: true,
    ),
    [_tab, _tab],
  ),
  'meter of parts': (
    () => TermMeter.parts(
      const [RawMeterPart('photos', 40), RawMeterPart('music', 25)],
      label: const Text('storage'),
      total: 100,
    ),
    [_tab, _down, _right],
  ),
  'tree': (_Tree.new, [_tab, _down, _up]),
  'date': (
    () => TermDatePicker(
      value: DateTime(2026, 11, 20),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: (_) {},
    ),
    [_tab, _enter, _down, _up],
  ),
};

void main() {
  setUpAll(loadFaces);

  for (final (shape, cursor) in const [
    ('a block', TermCursor.block),
    ('a bar', TermCursor.bar),
    ('an underline', TermCursor.underline),
    ('an outline', TermCursor.outline),
  ]) {
    for (final MapEntry(key: name, value: (part, keys)) in _parts.entries) {
      testWidgets('$name under $shape', (tester) async {
        for (final brightness in Brightness.values) {
          final theme = switch (brightness) {
            Brightness.light => TermThemeData.light(),
            Brightness.dark => TermThemeData.dark(),
          }.copyWith(cursor: cursor);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            TermApp(
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(width: 420, child: part()),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          final sofar = <String>[];
          for (final key in keys) {
            await tester.sendKeyEvent(key);
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
            sofar.add(key.keyLabel);
            expect(
              await tester.runDesignCheck(
                const DesignContrastCheck(
                  failUnder: DesignContrastLevels(words: 4.5, icons: 3),
                ),
              ),
              hasNoDesignProblems,
              reason: '${brightness.name}, after ${sofar.join(', ')}',
            );
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
