// What a picture shows can be read over the picture, zoomed in too.
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

// A picture of one colour.
class _Plain extends ImageProvider<_Plain> {
  const _Plain(this.color);

  final Color color;

  @override
  Future<_Plain> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Plain key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_draw());

  Future<ImageInfo> _draw() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(color, BlendMode.src);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(400, 600);
    picture.dispose();
    return ImageInfo(image: image);
  }

  @override
  bool operator ==(Object other) => other is _Plain && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

void main() {
  setUpAll(applianceLoadFonts);

  for (final (name, color) in const [
    ('a dark picture', Color(0xFF10333F)),
    ('a light picture', Color(0xFFF4F8FA)),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('its words over $name, ${brightness.name}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ApplianceApp(
            brightness: brightness,
            home: Center(
              child: SizedBox(
                width: 120,
                child: ApplianceThumbnail(
                  index: 0,
                  images: [
                    RawViewerImage(
                      _Plain(color),
                      title: 'Morning by the lake',
                      caption: 'Taken in May',
                    ),
                    RawViewerImage(_Plain(color), title: 'Evening'),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: const Offset(200, 300));
        addTearDown(mouse.removePointer);
        await tester.tap(find.byType(ApplianceThumbnail));
        await tester.pumpAndSettle();
        await mouse.moveTo(const Offset(200, 310));
        await tester.pumpAndSettle();
        for (var i = 0; i < 3; i++) {
          await tester.tap(find.bySemanticsLabel('Zoom in'));
          await tester.pumpAndSettle();
        }
        final report = await const DesignContrastCheck(
          label: 'Appliance',
          failUnder: DesignContrastLevels(words: 4.5),
        ).checkOn(tester);
        report.verify();
        expect(
          report.advisories.join(),
          allOf(contains('Morning by the lake'), contains('Taken in May')),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
        imageCache
          ..clear()
          ..clearLiveImages();
      });
    }
  }
}
