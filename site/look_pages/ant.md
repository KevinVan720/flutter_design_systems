## The idea

Ant Design is made for the tools people work with all day. A page is white cards on pale grey, parted by thin lines. Type is small and close, so that much fits in a window, and one blue marks what is chosen and the one thing to do next.

A press sends a wave out from the button. Everything else moves little and quickly.

## When to use it

**Use it** for an admin panel, a dashboard, a back office or any app with many lists, forms and tables.

**Use instead:**

- [IBM Carbon](../carbon/) for dense pages of data with square corners and layers of grey.
- [Fluent](../fluent2/) for an app that should feel at home on Windows.
- [Minimal](../minimal/) for a quieter page with fewer lines and no cards.

## A computer and a phone

Ant Design has one library for the web and another for phones. This package has both. A window under 600 wide gets the phone's parts: larger rows, a bar at the foot, wheels to choose from and sheets that rise from the edge. From 600 on you get the computer's. The code is the same:

```dart
AntSelect<String>(
  labelText: 'Paper size',
  options: const [
    AntSelectOption(value: 'A4', label: 'A4'),
    AntSelectOption(value: 'A5', label: 'A5'),
  ],
  value: paper,
  onChanged: choose,
)
```

To keep one of the two at every width, set it in the theme:

```dart
AntThemeData.light(formFactor: AntFormFactor.desktop)
```

## Choose the colour

The main colour is blue at first. Take one of Ant Design's hues or a colour of your own. Its lighter and darker steps are worked out from it as Ant Design does.

```dart
AntThemeData.light(primary: AntHue.purple.color)

AntThemeData.light(primary: const Color(0xFF00857A))
```

## Closer together

For pages with many rows, choose the compact sizes. Controls become 28 high in place of 32, and text and spacing shrink with them.

```dart
AntThemeData.light(density: AntDensity.compact)
```

## The frame of an app

`AntLayout` puts the header, the list of pages and the page in their places, and on a phone the two bars. Give it both, and each window takes its own:

```dart
AntLayout(
  sider: AntSider(child: menu),
  header: header,
  navBar: const AntNavBar(title: Text('Tasks')),
  tabBar: tabs,
  child: page,
)
```

`AntLayout.branches` makes the side and the bar from one list of places. Each place keeps the pages opened in it while another shows:

```dart
AntLayout.branches(
  items: const [
    AntTabBarItem(label: 'Tasks', icon: AntIcon(AntIcons.checkOutlined)),
    AntTabBarItem(label: 'Team', icon: AntIcon(AntIcons.teamOutlined)),
  ],
  selectedIndex: place,
  onChanged: (index) => setState(() => place = index),
  branches: [(context) => const TasksPage(), (context) => const TeamPage()],
)
```
