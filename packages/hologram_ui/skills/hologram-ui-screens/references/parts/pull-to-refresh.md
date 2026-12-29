# Pull to refresh: `HologramRefreshIndicator`

Pull to refresh loads a list again when people pull it down from the top.

**Use it** on a phone, for a list that changes while people are away.

**Use instead:**

- [`HologramButton`](button.md) on a desktop, where nobody pulls a page.

## How it is made

`HologramRefreshIndicator(…)`

- `required Future<void> Function() onRefresh`: Called on a full pull; the ring runs until it completes.
- `required Widget child`: The scroll view.
- `String? refreshLabel`: The name of a screen reader's refresh action; Refresh when null.

Used with it: [`HologramButton`](button.md), [`HologramListRow`](list-row.md).

## Update the board

Pull down from the top of the board, or press Refresh. A completed update advances the issue number.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class UpdateBoard extends StatefulWidget {
  const UpdateBoard({super.key});

  @override
  State<UpdateBoard> createState() => _UpdateBoardState();
}

class _UpdateBoardState extends State<UpdateBoard> {
  int issue = 1;
  bool loading = false;

  Future<void> refresh() async {
    if (loading) return;
    setState(() => loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() {
      issue++;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 90,
          child: HologramRefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [HologramListRow(title: Text('Issue $issue'))],
            ),
          ),
        ),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: loading ? null : refresh,
          child: Text(loading ? 'Updating' : 'Refresh'),
        ),
      ],
    ),
  );
}
```
