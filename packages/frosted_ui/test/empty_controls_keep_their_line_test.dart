// A theme can turn the panes' edge light down to nothing (FrostedRim). An empty
// checkbox, radio, switch and field keep their line then: in dark mode nothing
// else says where they are. It went with the panes'.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  /// The end of [what] in dark mode, its last [share]: a line there is its own,
  /// away from a switch's knob and a field's words.
  Future<Uint8List> endOf(
    WidgetTester tester,
    Widget control,
    Finder what,
    FrostedRim rim, {
    double share = .5,
  }) async {
    tester.view.physicalSize = const Size(320, 160);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: FrostedThemeData.opal(Brightness.dark)
              .copyWith(rim: rim, backdrop: const FrostedBackdrop.plain()),
          home: Center(child: control),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = (await tester.runAsync(() async {
      final image = await box.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
    final rect = tester.getRect(what.first);
    final from = (rect.right - rect.width * share).ceil();
    final out = BytesBuilder();
    for (var y = rect.top.floor(); y < rect.bottom.ceil(); y++) {
      out.add(
        bytes.sublist((y * 320 + from) * 4, (y * 320 + rect.right.ceil()) * 4),
      );
    }
    return out.toBytes();
  }

  for (final (name, control, what, share) in [
    (
      'checkbox',
      FrostedCheckbox(value: false, onChanged: (_) {}, semanticLabel: 'Ink'),
      find.byType(FrostedCheckbox),
      .5,
    ),
    (
      'switch',
      FrostedSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Ink'),
      find.byType(FrostedSwitch),
      .3,
    ),
    (
      'field',
      const SizedBox(width: 280, child: FrostedTextField(labelText: 'Ink')),
      find.byType(FrostedTextField),
      .5,
    ),
  ]) {
    testWidgets('an empty $name', (tester) async {
      Future<Uint8List> at(FrostedRim rim) =>
          endOf(tester, control, what, rim, share: share);
      final own = await at(FrostedRim.look);
      final none = await at(FrostedRim.none);
      expect(own.toSet().length, greaterThan(4), reason: 'it draws a line');
      // The knob's shadow may leave a trace.
      for (var i = 0; i < own.length; i++) {
        expect(none[i], closeTo(own[i], 2));
      }
    });
  }

  testWidgets('a pane has none, as the theme says', (tester) async {
    const pane = FrostedSurface(
      material: FrostedMaterial.pane,
      child: SizedBox(width: 280, height: 40),
    );
    final what = find.byType(FrostedSurface);
    expect(
      await endOf(tester, pane, what, FrostedRim.none),
      isNot(await endOf(tester, pane, what, FrostedRim.look)),
    );
  });
}
