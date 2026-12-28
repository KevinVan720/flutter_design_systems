## The idea

WeUI is the look of the small programs people open inside a chat app. It wants to be left again quickly: white rows run from edge to edge on pale grey, words are large, and one green button in the middle says what the page is for.

Little else has a colour. What is asked rises from the foot of the window, and a dark block says that something is done.

## When to use it

**Use it** for a short task on a phone, such as a booking, a payment, a form or a list to choose from, and for an app that should feel familiar to people who use such programs every day.

**Use instead:**

- [One UI](../one_ui/) for a phone app with large titles and round cards.
- [Ant Design](../ant/) for a tool with many tables and forms on a computer.
- [Minimal](../minimal/) for a quiet page with smaller words.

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

The main button, the open place and what is on are green. A colour of your own takes its place everywhere:

```dart
WeThemeData.light(accent: const Color(0xFF1485EE))
```

## What WeUI doesn't have

WeUI itself has about a third of these parts. The others, such as the table, the charts and the calendar for a range of days, are drawn with its colours, lines, corners and sizes. A mouse and a keyboard are new to it too: a row turns a little darker under the pointer, and a line in the colour of the words shows where the keyboard is.
