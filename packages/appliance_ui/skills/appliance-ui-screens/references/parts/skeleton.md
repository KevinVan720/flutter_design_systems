# Skeleton: `ApplianceSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`ApplianceProgressRing`](circular-progress.md) for a task people started.
- [`ApplianceEmptyState`](empty-state.md) when there is nothing to load yet.
- [`ApplianceStatusView`](status-view.md) when loading failed.

## How it is made

`ApplianceSkeleton(…)`

- `double? width`: Width of one placeholder line.
- `required double height`: Thickness of that line.
- `bool circle = false`: Whether it is round (an avatar's place).

Used with it: [`ApplianceButton`](button.md).

## Load file details

Read the loading state, then choose Show details. The placeholder gives way to a file name and its owner. Choose Reload to try again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class LoadFileDetails extends StatefulWidget {
  const LoadFileDetails({super.key});
  @override
  State<LoadFileDetails> createState() => _LoadFileDetailsState();
}

class _LoadFileDetailsState extends State<LoadFileDetails> {
  bool loading = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        if (loading) ...[
          const Text('Loading file details'),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const ApplianceSkeleton(width: 176, height: 16),
              const ApplianceSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        ApplianceButton(
          child: Text(loading ? 'Show details' : 'Reload'),
          onPressed: () => setState(() => loading = !loading),
        ),
      ],
    ),
  );
}
```
