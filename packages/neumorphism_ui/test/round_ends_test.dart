// The corner scale's fullMaxRadius is the most a round end of a control reaches: a button's round key, a chip, a search
// field. A switch, a slider, a progress bar and a person's picture stay round.
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/round_ends.dart';

NeumorphicThemeData _theme(double? most) {
  final own = NeumorphicThemeData.porcelain();
  return own.copyWith(
    shapeScheme: own.shapeScheme.copyWith(
      corners: own.shapeScheme.corners.copyWith(fullMaxRadius: most),
    ),
  );
}

void _tap() {}

void _ignore(Object? _) {}

void main() {
  testRoundEnds(
    app: (most, home) => NeumorphicApp(
      theme: _theme(most),
      brightness: Brightness.light,
      home: home,
    ),
    ends: {
      'a small button': () => const NeumorphicButton(
        onPressed: _tap,
        size: NeumorphicButtonSize.small,
        child: Text('Save'),
      ),
      'a round key': () => const NeumorphicRoundButton(
        Icon(LucideIcons.heart),
        semanticLabel: 'Save',
        onPressed: _tap,
      ),
      'a filled round key': () => const NeumorphicRoundButton.filled(
        Icon(LucideIcons.plus),
        semanticLabel: 'Add',
        onPressed: _tap,
      ),
      'a round check': () => const NeumorphicCheckbox.round(
        value: true,
        onChanged: _ignore,
        semanticLabel: 'Done',
      ),
      'a chip': () => const NeumorphicChip(
        label: Text('Quick'),
        selected: true,
        onPressed: _tap,
      ),
      'a tag': () => const NeumorphicTag(label: Text('Quick')),
      'a count': () => const NeumorphicBadge(12),
      'a slide to confirm': () => const NeumorphicSlideToConfirm(
        label: 'Slide to pay',
        onConfirm: _tap,
      ),
    },
    always: {
      'a switch': () => const NeumorphicSwitch(
        value: true,
        onChanged: _ignore,
        semanticLabel: 'Alerts',
      ),
      'a slider': () => const NeumorphicSlider(
        value: .5,
        onChanged: _ignore,
        semanticLabel: 'Volume',
      ),
      'a progress bar': () => const NeumorphicLinearProgressIndicator(
        value: .5,
        label: Text('Upload'),
      ),
      "a person's picture": () => const NeumorphicAvatar('NF'),
    },
  );
}
