# Segmented control: `CivicSegmentedControl`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`CivicTabBar`](tabs.md) for sections with content of their own.
- [`CivicRadioGroup`](radio-group.md) for an answer in a form.
- [`CivicToggleGroup`](toggle-group.md) for options that can be on together.

## How it is made

`CivicSegmentedControl<T>(…)`

- `required List<CivicSegment<T>> segments`: The answers, each with its value and label.
- `required T? value`: The answer chosen.
- `required ValueChanged<T>? onChanged`: Receives the answer chosen.
- `String? labelText`: Asks the question.
- `String? helperText`: Says more under the question.
- `String? errorText`: What to fix; null while the answer is fine.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (Which days suit you?): it stands at a fieldset's legend size, as a question's does; else in the body's weight, as every field's label.

## Its pieces

`CivicSegment<T>(…)`

- `required T value`: What choosing it gives the group.
- `required String label`: Its text.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: What a screen reader says for it where its text says less ("Small" for "S"); null says `label`.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  String period = 'Week';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicSegmentedControl<String>(
        labelText: 'Report period',
        segments: const [
          CivicSegment(value: 'Week', label: 'Week'),
          CivicSegment(value: 'Month', label: 'Month'),
        ],
        value: period,
        onChanged: (next) => setState(() => period = next),
      ),
      Text('Report period: $period'),
    ],
  );
}
```
