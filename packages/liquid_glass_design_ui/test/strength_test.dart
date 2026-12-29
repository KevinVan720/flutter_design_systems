import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;

import 'scene.dart';

// What a part fades with: a layer only while it is faded, so that the rows of a list stay one picture.
void main() {
  Widget words(double strength) => stage(
    ClipRect(
      child: SizedBox(
        width: 100,
        height: 20,
        child: Strength(strength: strength, child: const Text('Oslo')),
      ),
    ),
  );
  List<int?> layers(WidgetTester t) => [
    for (final layer in t.layers.whereType<OpacityLayer>()) layer.alpha,
  ];

  testWidgets('it has a layer only between none and all', (t) async {
    await ready(t);
    for (final (strength, seen) in [
      (1.0, <int?>[]),
      (.5, [128]),
      (0.0, <int?>[]),
      (1.0, <int?>[]),
    ]) {
      await t.pumpWidget(words(strength));
      expect(layers(t), seen, reason: '$strength');
    }
  });

  testWidgets('a clip round it holds while it is faded', (t) async {
    await ready(t);
    await t.pumpWidget(words(1));
    expect(t.layers.whereType<ClipRectLayer>(), isEmpty);
    await t.pumpWidget(words(.5));
    expect(t.layers.whereType<ClipRectLayer>(), isNotEmpty);
  });

  testWidgets('a screen reader hears nothing of what isn\'t there', (t) async {
    await ready(t);
    final handle = t.ensureSemantics();
    for (final strength in const [1.0, .3, 0.0, 1.0]) {
      await t.pumpWidget(words(strength));
      expect(
        find.semantics.byLabel('Oslo'),
        strength > 0 ? findsOne : findsNothing,
        reason: '$strength',
      );
    }
    handle.dispose();
  });
}
