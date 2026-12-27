import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);
  testWidgets(
    'portrait image failures retain initials and a single spoken name',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          neumorphicApp(
            NeumorphicAvatar(
              'NW',
              name: 'Nia Walker',
              image: MemoryImage(Uint8List.fromList([0, 1, 2])),
            ),
          ),
        );
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pumpAndSettle();
        expect(find.text('NW'), findsOneWidget);
        expect(find.bySemanticsLabel('Nia Walker'), findsOneWidget);
        expect(find.bySemanticsLabel('NW'), findsNothing);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
        // The failed picture stays live in the image cache until it is cleared.
        await tester.pumpWidget(const SizedBox());
        imageCache
          ..clear()
          ..clearLiveImages();
      }
    },
  );
  testWidgets('face pile keeps hidden names, count and logical order', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      const faces = [
        NeumorphicFace('NW', name: 'Nia'),
        NeumorphicFace('AK', name: 'Amir'),
        NeumorphicFace('JR', name: 'June'),
      ];
      await tester.pumpWidget(
        neumorphicApp(
          const NeumorphicAvatarGroup(faces, most: 2),
          direction: TextDirection.rtl,
        ),
      );
      expect(find.text('+1'), findsOneWidget);
      expect(find.bySemanticsLabel('Nia, Amir, June'), findsOneWidget);
      expect(
        tester.getCenter(find.text('NW')).dx,
        greaterThan(tester.getCenter(find.text('AK')).dx),
      );
      await tester.pumpWidget(
        neumorphicApp(const NeumorphicAvatarGroup(faces, most: 0)),
      );
      expect(find.text('+3'), findsOneWidget);
      await tester.pumpWidget(neumorphicApp(const NeumorphicAvatarGroup([])));
      expect(find.byType(NeumorphicAvatar), findsNothing);
    } finally {
      semantics.dispose();
    }
  });
  testWidgets('faces of one size are one size, whatever their letters', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const letters = ['MR', 'IL', 'WM', 'SO', 'NH', 'WMW', 'I'];
    for (final scale in [1.0, 1.3, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      for (final size in [24.0, 32.0, 36.0, 40.0, 64.0]) {
        await tester.pumpWidget(
          neumorphicApp(
            Wrap(
              children: [
                for (final l in letters) NeumorphicAvatar(l, size: size),
              ],
            ),
          ),
        );
        final sizes = {
          for (final l in letters)
            tester.getSize(find.widgetWithText(NeumorphicAvatar, l)),
        };
        expect(sizes, hasLength(1), reason: '$size at $scale: $sizes');
        if (scale == 1) expect(sizes.single, Size.square(size));
        for (final l in letters) {
          final face = tester.getRect(find.widgetWithText(NeumorphicAvatar, l));
          final word = tester.getRect(find.text(l));
          expect(word.width, lessThanOrEqualTo(face.width - 6 + .01));
        }
        // A group is as high alone as with others in it.
        final heights = <double>{};
        for (final l in letters) {
          await tester.pumpWidget(
            neumorphicApp(
              NeumorphicAvatarGroup([NeumorphicFace(l)], size: size, total: 3),
            ),
          );
          heights.add(
            tester.getSize(find.byType(NeumorphicAvatarGroup)).height,
          );
        }
        expect(heights, hasLength(1), reason: '$size at $scale: $heights');
      }
    }
  });
  testWidgets('photo accepts direct content and absent media', (tester) async {
    await tester.pumpWidget(
      neumorphicApp(
        const NeumorphicMedia(
          semanticLabel: 'A place',
          child: Text('Custom picture'),
        ),
      ),
    );
    expect(find.text('Custom picture'), findsOneWidget);
    await tester.pumpWidget(
      neumorphicApp(const NeumorphicMedia(semanticLabel: 'Missing picture')),
    );
    expect(tester.takeException(), isNull);
  });
  check(
    'portraits at large type',
    () => const Wrap(
      spacing: 12,
      children: [
        NeumorphicAvatar('NW', name: longLine),
        NeumorphicAvatar('大山', selected: true),
      ],
    ),
  );
  check(
    'face pile in a narrow slot',
    () => const NeumorphicAvatarGroup([
      NeumorphicFace('NW'),
      NeumorphicFace('AK'),
      NeumorphicFace('JR'),
      NeumorphicFace('SK'),
      NeumorphicFace('AT'),
    ]),
  );
}
