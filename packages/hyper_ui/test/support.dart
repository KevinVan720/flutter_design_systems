import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_ui/hyper_ui.dart';

/// Shows [child] alone at the top of a page in a window [size] big.
Future<void> show(
  WidgetTester tester,
  Widget child, {
  HyperThemeData? theme,
  HyperFeel? feel,
  double scale = 1,
  Size size = const Size(402, 874),
  TextDirection direction = TextDirection.ltr,
  bool still = false,
  bool strong = false,
  bool settle = true,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  final data = theme ?? HyperThemeData.light();
  await tester.pumpWidget(
    HyperApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: data,
      darkTheme: data,
      feel: feel,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: still,
          highContrast: strong,
        ),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [child],
        ),
      ),
    ),
  );
  if (settle) await wait(tester);
}

/// Lets what moves come to rest; what always runs runs on.
Future<void> wait(WidgetTester tester, [int tenths = 9]) async {
  for (var i = 0; i < tenths; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Takes the page away, so that nothing runs when the test ends.
Future<void> clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

/// What the window shows, as bytes of red, green, blue and opacity.
Future<ByteData> seen(WidgetTester tester) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = tester.view.physicalSize;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
}

/// The colour at [place] in [picture].
Color colorAt(WidgetTester tester, ByteData picture, Offset place) {
  final wide = tester.view.physicalSize.width.toInt();
  final i = (place.dy.floor() * wide + place.dx.floor()) * 4;
  return Color.fromARGB(
    picture.getUint8(i + 3),
    picture.getUint8(i),
    picture.getUint8(i + 1),
    picture.getUint8(i + 2),
  );
}

/// How many points in [place] differ between [a] and [b] by more than [least].
int changed(
  WidgetTester tester,
  ByteData a,
  ByteData b,
  Rect place, {
  int least = 24,
}) {
  final size = tester.view.physicalSize;
  final box = place.intersect(Offset.zero & size);
  var count = 0;
  for (var y = box.top.floor(); y < box.bottom.floor(); y++) {
    for (var x = box.left.floor(); x < box.right.floor(); x++) {
      final i = (y * size.width.toInt() + x) * 4;
      final way =
          (a.getUint8(i) - b.getUint8(i)).abs() +
          (a.getUint8(i + 1) - b.getUint8(i + 1)).abs() +
          (a.getUint8(i + 2) - b.getUint8(i + 2)).abs();
      if (way > least) count++;
    }
  }
  return count;
}

/// Whether [a] and [b] are the same colour but for a step or two.
bool near(Color a, Color b, [double by = 0.02]) =>
    (a.r - b.r).abs() < by && (a.g - b.g).abs() < by && (a.b - b.b).abs() < by;
