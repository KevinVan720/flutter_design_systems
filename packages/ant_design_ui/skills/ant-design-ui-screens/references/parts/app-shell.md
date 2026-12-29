# App shell: `AntLayout`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`AntTabBar`](navigation-bar.md) for the bar alone.
- [`AntSider`](navigation-rail.md) for the rail alone.
- [`AntTabs`](tabs.md) for the sections of one page.

## How it is made

`AntLayout(…)`

- `Widget? header`: What stands over the page on a computer, 64 high or as high as it needs.
- `Widget? sider`: What stands beside it on a computer: an `AntSider`.
- `Widget? footer`: What stands under it on a computer.
- `Widget? navBar`: What stands over the page on a phone: an `AntNavBar`.
- `Widget? tabBar`: What stands under it on a phone: an `AntTabBar`.
- `required Widget child`: The page.

`AntLayout.branches(…)`: A frame whose places each keep pages of their own open, one on another. Also takes `required List<AntTabBarItem> items`, `required int selectedIndex`, `required ValueChanged<int>? onChanged`, `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `AntBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`, `bool showBack = true`. Without `navBar`, `tabBar`, `child`.

## Its pieces

`AntIcon(icon, …)`

- `AntIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: What a screen reader hears.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Ant Design's own theme, it does).

`AntMenuItem<T>(…)`

- `required T? value`: What it stands for.
- `required String label`: Its words.
- `Widget? icon`: An icon before them.
- `Widget? extra`: What stands at the row's end, usually how many things are there.
- `bool danger = false`: Whether it destroys something.
- `bool enabled = true`: Whether it can be chosen.
- `List<AntMenuItem<T>>? children`: The places under it.

`AntMenuItem<T>.group(…)`: A quiet name over the `children`. Without `value`, `icon`, `extra`, `danger`, `enabled`.

`AntTabBarItem(…)`

- `required String label`: Its name.
- `Widget? icon`: Its icon over the name.
- `Widget? activeIcon`: The icon while it shows; `icon` when null.
- `Widget? badge`: What stands on the icon's corner, usually an `AntBadge`.
- `String? semanticLabel`: What a screen reader calls it, with what the `badge` says: "Today, 3 questions".
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`AntMenu`](page.md), [`AntNavBar`](app-bar.md), [`AntSider`](navigation-drawer.md), [`AntTabBar`](navigation-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  static const pages = [
    ('Home', AntIcon(AntIcons.homeOutlined)),
    ('Search', AntIcon(AntIcons.searchOutlined)),
  ];
  int selected = 0;

  void open(int page) => setState(() => selected = page);

  // A narrow window has the bars, a wider one the list at its side.
  @override
  Widget build(BuildContext context) => AntLayout(
    navBar: const AntNavBar(title: Text('Workspace')),
    sider: AntSider(
      child: AntMenu<int>(
        dark: true,
        value: selected,
        onChanged: open,
        items: [
          for (final (i, (name, icon)) in pages.indexed)
            AntMenuItem(value: i, label: name, icon: icon),
        ],
      ),
    ),
    tabBar: AntTabBar(
      selectedIndex: selected,
      onChanged: open,
      items: [
        for (final (name, icon) in pages)
          AntTabBarItem(label: name, icon: icon),
      ],
    ),
    child: Center(child: Text('${pages[selected].$1} page')),
  );
}
```
