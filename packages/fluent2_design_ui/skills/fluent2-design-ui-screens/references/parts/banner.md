# Banner: `Fluent2MessageBar`

A banner is a message in the page that stays while it matters.

**Use it** for something that changes what people do next, such as being offline.

**Use instead:**

- [`showFluent2Toast`](toast.md) to say that something is done.
- [`Fluent2StatusView`](status-view.md) for a part of the page that could not be shown.
- [`Fluent2Tag`](tag.md) for the state of one item.

## How it is made

`Fluent2MessageBar(…)`

- `required Widget body`: Explanation of what the connection change means.
- `Widget? title`: Heading that names the condition.
- `Fluent2MessageIntent intent = Fluent2MessageIntent.info`: Chooses the informational, warning, error or success treatment.
- `List<Widget> actions = const []`: The acts (buttons) after the text, the primary last.
- `VoidCallback? onDismiss`: Handles the notice’s dismiss action.
- `Fluent2MessageLayout layout = Fluent2MessageLayout.auto`: Fluent's `layout`: one line, several, or picked by the space.
- `bool square = false`: Square corners (Fluent's `shape: square`), for a bar spanning a pane's top edge.
- `Widget? icon`: The glyph; null wears the intent's.
- `String? dismissLabel`: What a screen reader says for the dismiss; null is "Dismiss" in the app's language.

## Its pieces

`Fluent2MessageIntent`: `info`, `success`, `warning`, `error`

`Fluent2MessageLayout`: `auto`, `singleline`, `multiline`

Used with it: [`Fluent2Button`](button.md).

## Show a connection change

Choose Go offline. Read what will happen to your changes, then reconnect to clear the message.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ShowConnectionStatus extends StatefulWidget {
  const ShowConnectionStatus({super.key});
  @override
  State<ShowConnectionStatus> createState() => _ShowConnectionStatusState();
}

class _ShowConnectionStatusState extends State<ShowConnectionStatus> {
  bool offline = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (offline) ...[
          const Fluent2MessageBar(
            title: Text('Sync paused'),
            body: Text('Edits will sync when you reconnect.'),
          ),
          const SizedBox(height: 12),
        ],
        Fluent2Button(
          onPressed: () => setState(() => offline = !offline),
          child: Text(offline ? 'Reconnect' : 'Go offline'),
        ),
      ],
    ),
  );
}
```
