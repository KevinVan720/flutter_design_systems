// The image viewer prints its words on the case, not on the picture: a picture that is made larger goes under them.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import 'support/painted.dart';

const _frame = ValueKey('frame');
const _red = Color(0xFFFF0000);

class _Picture extends ImageProvider<_Picture> {
  const _Picture(this.image);

  final ui.Image image;

  @override
  Future<_Picture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Picture key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image.clone())),
      );
}

void main() {
  setUpAll(keycapLoadFonts);

  testWidgets('a large picture lies under the strips with the words', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(_red, BlendMode.src);
    final picture = recorder.endRecording();
    final image = (await tester.runAsync(() => picture.toImage(600, 1200)))!;
    picture.dispose();
    addTearDown(image.dispose);
    final theme = KeycapThemeData.light();
    await tester.pumpWidget(
      RepaintBoundary(
        key: _frame,
        child: KeycapApp(
          theme: theme,
          darkTheme: theme,
          home: Builder(
            builder: (context) => Center(
              child: KeycapButton(
                onPressed: () => showKeycapImageViewer(
                  context,
                  images: [
                    RawViewerImage(
                      _Picture(image),
                      title: 'A path through birch trees',
                      caption: 'In April',
                    ),
                  ],
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    // With a mouse it is made larger by its key, past the window's edges.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(450, 350));
    await mouse.moveTo(const Offset(452, 350));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.bySemanticsLabel('Zoom in'));
      await tester.pumpAndSettle();
    }

    final pixels = await paintedPixels(tester, find.byKey(_frame));
    bool red(double x, double y) {
      final i = (y.round() * 900 + x.round()) * 4;
      return pixels[i] > 240 && pixels[i + 1] < 20 && pixels[i + 2] < 20;
    }

    expect(red(450, 350), isTrue);
    expect(red(80, 350), isTrue, reason: 'as wide as the window');
    for (final words in ['A path through birch trees', 'In April']) {
      final line = tester.getRect(find.text(words));
      expect(red(line.left - 4, line.center.dy), isFalse, reason: words);
      expect(red(line.right + 4, line.center.dy), isFalse, reason: words);
    }
    final close = tester.getRect(find.bySemanticsLabel('Close').first);
    expect(red(close.left - 6, close.center.dy), isFalse, reason: 'Close');

    // The picture leaves the cache with the test.
    await tester.pumpWidget(const SizedBox());
    imageCache
      ..clear()
      ..clearLiveImages();
  });
}
