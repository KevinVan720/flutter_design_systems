# Step progress: `CarbonStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`CarbonProgressBar`](linear-progress.md) for work the app does by itself.
- [`CarbonPageDots`](page-dots.md) for pages without names.
- [`CarbonTimeline`](timeline.md) for what has already happened.

## How it is made

`CarbonStepProgress(…)`

- `required List<Widget> steps`: The steps' names, in order (a `Text` takes `body-compact-01`).
- `required int currentStep`: The step the reader is on, from 0; `steps`.length when all are done.
- `Set<int> invalidSteps = const {}`: The steps (from 0) that need fixing: Carbon's `warning` in `support-error` in place of their icon.
- `Set<int> disabledSteps = const {}`: The steps (from 0) that are off: their icon in `icon-disabled`, their name in `text-disabled` (Carbon's `disabled` step).
- `Map<int, Widget> secondaryLabels = const {}`: Text under a step's name, by step (from 0): Carbon's `secondaryLabel` (`.cds--progress-optional`), `label-01` in `text-secondary`, 28 down and 24 in, wrapping within the step.
- `bool spaceEqually = false`: Whether the steps share the row's width (Carbon's `spaceEqually`) rather than standing 128 across each.
- `bool vertical = false`: Whether the steps stand in a column (Carbon's `vertical`): each step at least 58 tall, a 1 px line down its start edge, its icon 8 in and its name after it, wrapping at 160 rather than stopping at an ellipsis.

Used with it: [`CarbonButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  int step = 0;
  static const steps = ['Cart', 'Address', 'Review'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CarbonStepProgress(
            steps: [for (final step in steps) Text(step)],
            currentStep: step,
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
