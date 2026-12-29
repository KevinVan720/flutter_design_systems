# Mentions: `BacklitMentions`

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [`BacklitCombobox`](combobox.md) to choose one value from a list.
- [`BacklitTagInput`](multi-select.md) to choose several.
- [`showBacklitCommandPalette`](command-palette.md) for commands anywhere in the app.

## How it is made

`BacklitMentions(…)`

- `required List<RawMentionTrigger> triggers`: The signs people type, and what each one finds: a list, or a search that may take a while.
- `BacklitLamps Function(RawMention)? lampsOf`: The light round a mention in the text.
- `required Widget child`: The text field, with a RawMentionsController.

## Its pieces

`BacklitLamps(…)`

- `required Color upper`: The lamp above and at the start.
- `required Color lower`: The lamp below and at the end.

`BacklitLamps.single(…)`: One colour for both. Also takes `Color color`. Without `upper`, `lower`.

Used with it: [`BacklitTextField`](form-field.md).

## Mention a teammate

Type @ and the first letters of a name, then choose one. The line below names the people the comment mentions. Type / to add a due date or to clear the comment.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class MentionTeammate extends StatefulWidget {
  const MentionTeammate({super.key});
  @override
  State<MentionTeammate> createState() => _MentionTeammateState();
}

class _MentionTeammateState extends State<MentionTeammate> {
  static const team = ['Ada Moss', 'Ben Okafor', 'Chloe Park'];

  final comment = RawMentionsController();

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BacklitMentions(
          triggers: [
            RawMentionTrigger(
              '@',
              label: 'People',
              options: [
                for (final name in team)
                  RawMentionOption('@$name', title: name, value: name),
              ],
            ),
            RawMentionTrigger(
              '/',
              label: 'Add',
              options: [
                const RawMentionOption('Friday', title: 'Due on Friday'),
                RawMentionOption.action(
                  'Clear the comment',
                  onSelected: comment.clear,
                ),
              ],
            ),
          ],
          child: BacklitTextField(
            minLines: 2,
            maxLines: 4,
            labelText: 'Comment',
            hintText: 'Type @ or /',
            controller: comment,
          ),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: comment,
          builder: (context, _) {
            final names = [
              for (final mention in comment.mentions)
                if (mention.value case final String name) name,
            ];
            return Text(
              names.isEmpty
                  ? 'Nobody is mentioned'
                  : 'Mentioned: ${names.join(', ')}',
            );
          },
        ),
      ],
    ),
  );
}
```
