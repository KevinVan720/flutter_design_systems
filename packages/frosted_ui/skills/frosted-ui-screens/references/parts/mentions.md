# Mentions: `FrostedMentions`

Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field.

**Use them** in comments, messages and notes that should link to people, dates or files.

**Use instead:**

- [`FrostedCombobox`](combobox.md) to choose one value from a list.
- [`FrostedMultiSelect`](multi-select.md) to choose several.
- [`FrostedCommand`](command-palette.md) for commands anywhere in the app.

## How it is made

`FrostedMentions(…)`

- `required List<RawMentionTrigger> triggers`: The signs people type, and what each one finds: a list, or a search that may take a while.
- `FrostedHue Function(RawMention)? hueOf`: The colour of a mention in the text.
- `required Widget child`: The text field, with a RawMentionsController.

## Its pieces

`FrostedHue(…)`

- `required Color a`: The first stop of the hue's marks.
- `required Color b`: The second stop of the hue's marks.
- `required Color foreground`: The hue's text colour for words and figures on its tint.
- `required Color foregroundDeep`: The deeper text colour for labels set on the marks themselves.
- `required Color tint`: The hue's fill.
- `required Color tintSolid`: The hue's small solid: a monogram, a token, a legend dot.
- `required Color edge`: The hue's hairline.
- `Color? foregroundQuiet`: A share's figures on the hue's pane, quieter than `foreground`.
- `Color? foregroundNote`: A note or a due day on the hue's pane.

`FrostedHue.turned(…)`: A hue of the spectrum turned to `degrees` on the wheel, at Frosted's pastel lightness, for a record that names no spectrum: its marks at 74% and 72% lightness fifteen degrees apart, its text colour at 36% (80% when `dark`), its deep text colour (on the marks themselves, a share's plate) at 24%. Also takes `double degrees`, `double saturation`, `required bool dark`. Without `a`, `b`, `foreground`, `foregroundDeep`, `tint`, `tintSolid`, `edge`, `foregroundQuiet`, `foregroundNote`.

Used with it: [`FrostedTextArea`](text-area.md).

## Mention a teammate

Type @ and the first letters of a name, then choose one. The line below names the people the comment mentions. Type / to add a due date or to clear the comment.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedMentions(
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
          child: FrostedTextArea(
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
