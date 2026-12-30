// A theme's StreamlineShapes.fullMaxRadius is the most a round end reaches: a
// button's, an icon button's, a chip's and a floating action button's. A person's
// picture, a switch and a progress bar stay as they are. A StreamlineShapes.key is
// the corner of all that is pressed as a key.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/round_ends.dart';

void _tap() {}

Widget _app(double? most, Widget home) => _with(most: most, home: home);

Widget _keyed(double? key, Widget home) => _with(key: key, home: home);

Widget _with({double? most, double? key, required Widget home}) =>
    StreamlineApp(
      key: UniqueKey(),
      theme: StreamlineThemeData(
        colors: const StreamlineColors.light(),
        shapes: StreamlineShapes(
          field: 0,
          card: 0,
          menu: 0,
          row: 0,
          dialog: 0,
          key: key,
          fullMaxRadius: most,
        ),
      ),
      home: Align(alignment: Alignment.topLeft, child: home),
    );

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a button': () =>
          const StreamlineButton(onPressed: _tap, child: Text('Send')),
      'an icon button': () => const StreamlineIconButton(
        icon: StreamlineIcon(StreamlineIcons.plus),
        semanticLabel: 'Add',
        onPressed: _tap,
      ),
      'a chip': () => StreamlineChip(label: 'Saved', onSelected: (_) {}),
      'a floating action button': () => const StreamlineFloatingActionButton(
        icon: StreamlineIcon(StreamlineIcons.plus),
        semanticLabel: 'Add',
        onPressed: _tap,
      ),
    },
    always: {
      'a switch': () => StreamlineSwitch(
        label: const Text('Reminders'),
        value: true,
        onChanged: (_) {},
      ),
      'a progress bar': () =>
          const StreamlineProgressBar(value: .5, semanticLabel: 'Upload'),
      "a person's picture": () =>
          const StreamlineAvatar(initials: 'AR', semanticLabel: 'Ana Ruiz'),
    },
  );

  group('StreamlineShapes.key', () {
    testRoundEnds(
      app: _keyed,
      ends: {
        'a button': () =>
            const StreamlineButton(onPressed: _tap, child: Text('Send')),
        'a chip': () => StreamlineChip(label: 'Saved', onSelected: (_) {}),
        'a floating action button': () => const StreamlineFloatingActionButton(
          icon: StreamlineIcon(StreamlineIcons.plus),
          semanticLabel: 'Add',
          onPressed: _tap,
        ),
        'a hold to confirm': () =>
            const StreamlineHoldToConfirm(label: 'Delete', onConfirm: _tap),
        'a button group': () => const StreamlineButtonGroup(
          items: [
            StreamlineButtonGroupItem(label: 'Back', onPressed: _tap),
            StreamlineButtonGroupItem(label: 'Next', onPressed: _tap),
          ],
        ),
      },
      always: {
        "a person's picture": () =>
            const StreamlineAvatar(initials: 'AR', semanticLabel: 'Ana Ruiz'),
      },
    );
  });
}
