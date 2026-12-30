Text is large, and the green button says what a page is for. It suits a short task on a phone, such as a booking, a payment or a form.

## Rows from edge to edge

Put rows and fields in a `WeListGroup`. On a phone it reaches both edges of the window by itself, so the page needs no margin of its own. In a wide window the same group is a block with round corners.

```dart
WeListGroup(
  header: const Text('Delivery'),
  children: [
    WeTextField(labelText: 'Name', controller: name),
    WeListTile(
      title: const Text('Address'),
      trailing: const Text('Mill Street 4'),
      onTap: chooseAddress,
    ),
  ],
)
```

## Ask at the bottom of the window

On a phone, choices come up where the thumb is: `showWeBottomSheet` for a form or a list, `showWeActionSheet` for one of a few actions. In a wide window the same calls show a dialog in the middle, and a menu where somebody pressed.

```dart
showWeActionSheet(
  context: context,
  actions: [
    WeSheetAction('Forward', onPressed: forward),
    WeSheetAction('Delete', isDestructiveAction: true, onPressed: delete),
  ],
)
```

## Care mode

WeUI has a second set of colours for people who read with difficulty. Text is darker, the green is deeper and buttons stand out more. Give people a switch for it:

```dart
WeThemeData.light(care: true)
```

Somebody whose device asks for more contrast gets it without a switch.

## Another colour

The main button, the open tab and what is switched on are green. A colour of your own takes its place everywhere:

```dart
WeThemeData.light(accent: const Color(0xFF1485EE))
```

## What WeUI doesn't have

WeUI itself has about a third of these components. The others, such as the table, the charts and the calendar for a range of days, are drawn with its colours, lines, corners and sizes. A mouse and a keyboard are new to it too: a row turns a little darker under the pointer, and a line in the colour of the text shows the focus.

## Change the rest

A `style` changes one component or, from the theme, all of its kind:

```dart
// Every card.
WeThemeData.light(
  cardStyle: WeStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
WeCard(
  style: WeStyle.from(
    backgroundColor: const Color(0xFFFAFAFA),
  ),
  child: const Text('Harbour film'),
)
```

`corners` on the theme sets those of buttons and fields.

## Build an app

`WeScaffold` shows an app's main pages in a bar at the bottom of a phone and at the side from 640 wide. With `WeScaffold.branches` each keeps its own pages.

A page that scrolls is a `CustomScrollView` with a `WeSliverAppBar` and a `WeSliverPage`. Its content is at most 1200 wide; give both `maxWidth: 760` for a form. Text and controls that are not in a group need 16 at the sides.

Give a page one `WeButton.primary`, in the middle and not from side to side. `showWeToast` is for what went well; say what went wrong beside the field or in a `WeDialog`. `WeTextField` takes part in Flutter's `Form`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A line in the colour of the text shows the focus. Tab and the arrow keys reach every control.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(weLoadFonts)`.
