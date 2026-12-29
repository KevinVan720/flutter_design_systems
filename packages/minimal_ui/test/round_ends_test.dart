// A scale's fullMaxRadius is the most a round end reaches: in a chip and a
// count, round by the theme, and in every control a style gives the full step.
// A track, a radio button and a person's picture stay round.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerBorder, RawCorners, RawShapeScheme;
import 'package:ui_core_test/round_ends.dart';

import 'support/plain_page.dart';

const _full = MinimalStyle(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

MinimalThemeData _theme(double? most) {
  final own = MinimalThemeData.standard();
  return own.copyWith(
    shapeScheme: RawShapeScheme(
      corners: own.shapeScheme.corners.copyWith(fullMaxRadius: most),
    ),
  );
}

Widget _app(MinimalThemeData theme, Widget home) => MinimalApp(
  light: theme,
  brightness: Brightness.light,
  home: plainPage(home),
);

void main() {
  testRoundEnds(
    app: (most, home) => _app(_theme(most), home),
    ends: {
      'a chip': () => const MinimalChip(Text('Open'), onPressed: _tap),
      'a count': () => const MinimalBadge(count: 312),
      'a button with full corners': () => const MinimalButton(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'an icon button with full corners': () => const MinimalIconButton(
        Text('+'),
        semanticLabel: 'Add',
        style: _full,
        variant: MinimalIconButtonVariant.outline,
        onPressed: _tap,
      ),
      'a tag with full corners': () =>
          const MinimalTag(Text('Draft'), style: _full),
      'a segmented button with full corners': () => MinimalSegmentedButton<int>(
        segments: [
          const MinimalButtonSegment(0, Text('Day')),
          const MinimalButtonSegment(1, Text('Week')),
        ],
        value: 0,
        semanticLabel: 'Range',
        style: _full,
        onChanged: (_) {},
      ),
      'a button group with full corners': () => const MinimalButtonGroup(
        style: _full,
        items: [
          MinimalButtonGroupItem(label: Text('Day'), onPressed: _tap),
          MinimalButtonGroupItem(label: Text('Week'), onPressed: _tap),
        ],
      ),
      'a split button with full corners': () => const MinimalSplitButton(
        'Save',
        style: _full,
        onPressed: _tap,
        actions: [MinimalMenuItem('Save as…', onPressed: _tap)],
      ),
      'a text field with full corners': () =>
          const MinimalTextField(labelText: 'Name', style: _full),
      'a search field with full corners': () =>
          const MinimalSearchField(hintText: 'Search', style: _full),
    },
    always: {
      'a switch': () => MinimalSwitch(
        value: true,
        label: const Text('Alerts'),
        onChanged: (_) {},
      ),
      'a slider': () => MinimalSlider(
        value: .5,
        label: const Text('Volume'),
        onChanged: (_) {},
      ),
      'a progress bar': () => const MinimalLinearProgressIndicator(
        value: .5,
        height: 12,
        semanticLabel: 'Upload',
      ),
      'a radio button': () => const MinimalRadio(
        selected: true,
        semanticLabel: 'Pro',
        onPressed: _tap,
      ),
      "a person's picture": () => const MinimalAvatar('Ana Ruiz'),
    },
  );

  testWidgets("a ring stands round a button by the button's own corner, round "
      'a square one square', (tester) async {
    for (final (radius, ring) in [(8.0, 12.0), (0.0, 0.0)]) {
      await tester.pumpWidget(
        _app(
          MinimalThemeData.standard().copyWith(
            shapeScheme: MinimalShapes(radius: radius).scheme,
          ),
          const Center(
            child: MinimalButton(onPressed: _tap, child: Text('Save')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (radius == 8) await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final button = tester.getSize(find.byType(MinimalButton));
      expect(
        find.byType(MinimalButton),
        paints..something((method, arguments) {
          if (method != #drawDRRect) return false;
          final outer = arguments.first as RRect;
          // The gap of 2 and the ring's 2, on both sides.
          return outer.width == button.width + 8 && outer.tlRadiusX == ring;
        }),
        reason: 'round a corner of $radius',
      );
    }
  });

  testWidgets("a search field's focus has the field's own corners", (
    tester,
  ) async {
    const corners = BorderRadius.all(Radius.circular(3));
    await tester.pumpWidget(
      _app(
        _theme(null),
        const Center(
          child: MinimalSearchField(
            hintText: 'Search',
            autofocus: true,
            style: MinimalStyle(borderRadius: WidgetStatePropertyAll(corners)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final frames = [
      for (final box in tester.renderObjectList<RenderDecoratedBox>(
        find.descendant(
          of: find.byType(MinimalSearchField),
          matching: find.byType(DecoratedBox),
        ),
      ))
        if (box.decoration
            case BoxDecoration(:final border?, :final borderRadius)
            when border.top.width > 0)
          (box.position, borderRadius),
    ];
    expect(frames, contains((DecorationPosition.foreground, corners)));
    expect({for (final (_, radius) in frames) radius}, {corners});
  });

  testWidgets("a pill's segments are pills, the one in the middle too", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _theme(null),
        Center(
          child: MinimalSegmentedButton<int>(
            segments: [
              const MinimalButtonSegment(0, Text('Day')),
              const MinimalButtonSegment(1, Text('Week')),
              const MinimalButtonSegment(2, Text('Month')),
            ],
            value: 1,
            semanticLabel: 'Range',
            style: _full,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final shapes = [
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(MinimalSegmentedButton<int>),
          matching: find.byType(DecoratedBox),
        ),
      ))
        if (box.decoration case ShapeDecoration(:final RawCornerBorder shape))
          shape,
    ];
    expect(shapes, isNotEmpty);
    for (final shape in shapes) {
      expect(shape.full, isTrue, reason: '$shape');
    }
  });

  testWidgets("a code's boxes are as wide in a field that names its height", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _theme(null),
        Center(
          child: MinimalInputOtp(
            length: 4,
            labelText: 'Code',
            style: const MinimalStyle(
              minimumSize: WidgetStatePropertyAll(Size(0, 32)),
            ),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boxes = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(MinimalInputOtp),
            matching: find.byType(Container),
          ),
        )
        .map((box) => box.constraints)
        .nonNulls;
    expect(boxes, hasLength(4));
    expect(boxes, everyElement(BoxConstraints.tight(const Size(36, 32))));
  });

  testWidgets('no corner of a message is rounder than its bubble', (
    tester,
  ) async {
    for (final (radius, tight) in [(8.0, 4.0), (1.0, 3.0), (0.0, 0.0)]) {
      await tester.pumpWidget(
        _app(
          MinimalThemeData.standard().copyWith(
            shapeScheme: MinimalShapes(radius: radius).scheme,
          ),
          const MinimalMessageBubble(
            text: 'On my way',
            position: RawChatRunPosition.middle,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bubble = tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text('On my way'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .first;
      final corners = bubble.borderRadius!.resolve(TextDirection.ltr);
      expect(corners.topLeft.x, tight, reason: '$radius');
      expect(corners.topRight.x, radius == 0 ? 0 : radius + 2);
    }
  });
}
