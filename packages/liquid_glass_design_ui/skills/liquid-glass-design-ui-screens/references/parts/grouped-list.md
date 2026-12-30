# Grouped list: `GlassListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`GlassListRow`](list-row.md) for one long list without groups.
- [`GlassCard`](card.md) for content that isn’t a list.

## How it is made

`GlassListSection(…)`

- `Widget? header`: A short title above the card, in semibold grey; a screen reader hears it as a heading.
- `Widget? footer`: Words under the card, in small grey.
- `required List<Widget> children`: The rows.
- `EdgeInsetsGeometry? margin`: The room beside the card: 20 points on each side, as on a phone.
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassListSection.column(…)`: Creates a section whose `children` lie on the page itself with no card, as iPadOS draws a list in the middle column of a `GlassSplitView`: hairlines between them, and a row that is `GlassListRow.selected` on a rounded card of its own.

Used with it: [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md), [`GlassRowAccessory`](rows-and-forms.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});

  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassListSection(
                header: const Text('Delivery'),
                children: [
                  for (final option in ['Email', 'Post'])
                    GlassListRow(
                      title: Text(option),
                      accessory: channel == option
                          ? GlassRowAccessory.checkmark
                          : GlassRowAccessory.none,
                      onTap: () => setState(() => channel = option),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: Text('Deliver by $channel'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
