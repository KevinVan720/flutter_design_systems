// The corner scale's fullMaxRadius is the most a round end of a control reaches:
// a button, a chip, a field for a search, a chosen day. A switch, a slider, a
// radio button and a person's picture stay round.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/round_ends.dart';

FrostedThemeData _theme(double? most) {
  final own = FrostedThemeData.opal();
  return own.copyWith(
    shapeScheme: own.shapeScheme.copyWith(
      corners: own.shapeScheme.corners.copyWith(fullMaxRadius: most),
    ),
  );
}

void _tap() {}

const _segments = [
  FrostedButtonSegment(0, Text('Day')),
  FrostedButtonSegment(1, Text('Week')),
  FrostedButtonSegment(2, Text('Month')),
];

void main() {
  testRoundEnds(
    app: (most, home) => FrostedApp(
      theme: _theme(most),
      brightness: Brightness.light,
      home: home,
    ),
    ends: {
      'the disc in a toast': () => const FrostedSnackBar(Text('Saved')),
      'a button': () =>
          const FrostedButton(onPressed: _tap, child: Text('Save')),
      'an icon button': () => const FrostedIconButton(
        FrostedGlyph(RawGlyph.check),
        semanticLabel: 'Done',
        onPressed: _tap,
      ),
      'a chip': () => const FrostedChip(Text('Overdue'), onPressed: _tap),
      'a tag': () => const FrostedTag(Text('Draft')),
      'a count': () => const FrostedBadge(48),
      'a segmented button': () => FrostedSegmentedButton<int>(
        label: 'Range',
        segments: _segments,
        value: 0,
        onChanged: (_) {},
      ),
      'a toggle group': () => FrostedToggleGroup<int>(
        semanticLabel: 'Days',
        multiSelectionEnabled: true,
        segments: _segments,
        selected: const {0, 2},
        onSelectionChanged: (_) {},
      ),
      'a button group': () => const FrostedButtonGroup(
        items: [
          FrostedButtonGroupItem(
            label: Text('List'),
            selected: true,
            onPressed: _tap,
          ),
          FrostedButtonGroupItem(label: Text('Grid'), onPressed: _tap),
        ],
      ),
      'a split button': () => const FrostedSplitButton(
        label: Text('Save'),
        onPressed: _tap,
        actions: [FrostedSplitAction(label: Text('Save as'), onPressed: _tap)],
      ),
      'a search field': () =>
          FrostedSearchField(hintText: 'Search', onChanged: (_) {}),
      'tabs': () => FrostedTabBar(
        tabs: const [Text('All'), Text('Open')],
        onChanged: (_) {},
      ),
      'a checkbox': () => FrostedCheckbox(
        value: true,
        semanticLabel: 'Paid',
        onChanged: (_) {},
      ),
      'a composer': () => FrostedComposer(onSend: (_) {}, onVoice: _tap),
      'a slide to confirm': () =>
          const FrostedSlideToConfirm(label: 'Slide to pay', onConfirm: _tap),
      'a hold to confirm': () =>
          const FrostedHoldToConfirm(label: 'Hold to delete', onConfirm: _tap),
    },
    always: {
      'a switch': () => FrostedSwitch(
        value: true,
        semanticLabel: 'Alerts',
        onChanged: (_) {},
      ),
      'a slider': () =>
          FrostedSlider(value: .5, semanticLabel: 'Volume', onChanged: (_) {}),
      'a progress bar': () => const FrostedLinearProgressIndicator(
        value: .5,
        minHeight: 12,
        label: 'Upload',
      ),
      'a radio button': () => FrostedRadioGroup<int>(
        labelText: 'Plan',
        value: 0,
        onChanged: (_) {},
        options: const [FrostedRadio(0, Text('Pro'))],
      ),
      "a person's picture": () => const FrostedAvatar('AR'),
    },
  );
}
