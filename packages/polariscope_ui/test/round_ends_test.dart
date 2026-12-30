// A theme's PolariscopeShapes.fullMaxRadius is the most a round end reaches: a
// chip's, a badge's, an icon button's, a floating action button's and a slide to
// confirm's. A person's picture, a switch and a progress bar stay as they are.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/round_ends.dart';

void _tap() {}

Widget _app(double? most, Widget home) => PolariscopeApp(
  key: UniqueKey(),
  theme: PolariscopeThemeData.light().copyWith(
    shapes: PolariscopeShapes(
      control: 0,
      small: 0,
      field: 0,
      plate: 0,
      dialog: 0,
      fullMaxRadius: most,
    ),
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a chip': () =>
          PolariscopeChip(label: 'Saved', selected: true, onSelected: (_) {}),
      'a badge': () =>
          const UnconstrainedBox(child: PolariscopeBadge(label: '128')),
      'an icon button': () => const PolariscopeIconButton(
        icon: PolariscopeIcon(PolariscopeIcons.plus),
        semanticLabel: 'Add',
        onPressed: _tap,
      ),
      'a floating action button': () => const PolariscopeFloatingActionButton(
        icon: PolariscopeIcon(PolariscopeIcons.plus),
        semanticLabel: 'Add',
        onPressed: _tap,
      ),
      'a slide to confirm': () => const PolariscopeSlideToConfirm(
        label: 'Slide to delete',
        onConfirm: _tap,
      ),
    },
    always: {
      'a switch': () => PolariscopeSwitch(
        label: const Text('Reminders'),
        value: true,
        onChanged: (_) {},
      ),
      'a progress bar': () =>
          const PolariscopeProgressBar(value: .5, semanticLabel: 'Upload'),
      "a person's picture": () =>
          const PolariscopeAvatar(initials: 'AR', semanticLabel: 'Ana Ruiz'),
    },
  );
}
