White rows run from edge to edge, words are large, and one green button says what the page is for. It suits a short task on a phone, such as a booking, a payment or a form.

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

## Ask at the foot of the window

On a phone, choices come up where the thumb is: `showWeBottomSheet` for a form or a list, `showWeActionSheet` for one of a few actions. In a wide window the same calls show a dialog in the middle, and a menu where the reader pressed.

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

WeUI has a second set of colours for people who read with difficulty. Words are darker, the green is deeper and buttons stand out more. Give your readers a switch for it:

```dart
WeThemeData.light(care: true)
```

A reader whose device asks for more contrast gets it without a switch.

## Another colour

The main button, the open tab and what is switched on are green. A colour of your own takes its place everywhere:

```dart
WeThemeData.light(accent: const Color(0xFF1485EE))
```

## What WeUI doesn't have

WeUI itself has about a third of these parts. The others, such as the table, the charts and the calendar for a range of days, are drawn with its colours, lines, corners and sizes. A mouse and a keyboard are new to it too: a row turns a little darker under the pointer, and a line in the colour of the words shows where the keyboard is.
