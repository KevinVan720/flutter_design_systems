// A theme's fullMaxRadius is the most a round end reaches: a chip's, a
// badge's, an icon button's and a slide to confirm's. A person's picture, a
// switch and a progress bar stay as they are.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/round_ends.dart';

void _tap() {}

Widget _app(double? most, Widget home) => HologramApp(
  key: UniqueKey(),
  theme: HologramThemeData.light().copyWith(
    controlRadius: 0,
    panelRadius: 0,
    fullMaxRadius: most,
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a chip': () => HologramChip(
        label: const Text('Saved'),
        selected: true,
        onSelected: (_) {},
      ),
      'a badge': () => const HologramBadge(label: '128'),
      'an icon button': () => const HologramIconButton(
        icon: Icon(LucideIcons.plus),
        semanticLabel: 'Add',
        outlined: true,
        onPressed: _tap,
      ),
      'a slide to confirm': () => const HologramSlideToConfirm(
        label: 'Slide to delete',
        onConfirm: _tap,
      ),
    },
    always: {
      'a switch': () => HologramSwitch(
        label: const Text('Reminders'),
        value: true,
        onChanged: (_) {},
      ),
      'a progress bar': () => const HologramProgress(
        value: .5,
        height: 12,
        semanticLabel: 'Upload',
      ),
      "a person's picture": () =>
          const HologramAvatar(initials: 'AR', semanticLabel: 'Ana Ruiz'),
    },
  );
}
