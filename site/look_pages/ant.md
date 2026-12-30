The blue is for what is chosen and for the next thing to do. It suits a tool that people work with all day, such as an admin panel or a back office.

## A computer and a phone

Ant Design has one library for the web and another for phones. This package has both. A window under 600 wide gets the phone's components: larger rows, a bar at the bottom, wheels to choose from and sheets. From 600 on you get the computer's. The code is the same:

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

## Build an app

`AntLayout` arranges the header, the list of pages and the page, and on a phone the two bars. Give it both, and each window takes its own:

```dart
AntLayout(
  sider: AntSider(child: menu),
  header: header,
  navBar: const AntNavBar(title: Text('Tasks')),
  tabBar: tabs,
  child: page,
)
```

`AntLayout.branches` makes the side and the bar from one list of the app's main pages. Each keeps what was opened in it while another shows:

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

A page reads best at most 1200 wide, and a form at most 760. Say what happened with `showAntMessage`, keep `AntAlert` for what must stay on the page, and ask with `showAntConfirm` before something that can't be undone.

## Change the rest

A `style` changes one component or, from the theme, all of its kind:

```dart
// Every card.
AntThemeData.light(
  cardStyle: AntStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
AntCard(
  style: AntStyle.from(
    backgroundColor: const Color(0xFFFAFAFA),
  ),
  title: const Text('Harbour film'),
)
```

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A line round the control shows the focus. Tab and the arrow keys reach every control.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(antLoadFonts)`.
