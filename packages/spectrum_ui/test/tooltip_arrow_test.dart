// A tooltip's arrow points at its control, also where the screen's edge moved the
// box aside.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final (name, align) in const [
      ('in the middle', AlignmentDirectional.center),
      ('at the start of the screen', AlignmentDirectional.centerStart),
      ('at the end of the screen', AlignmentDirectional.centerEnd),
    ]) {
      testWidgets('for a control $name, ${direction.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(360, 480)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          SpectrumApp(
            debugShowCheckedModeBanner: false,
            builder: (context, page) =>
                Directionality(textDirection: direction, child: page!),
            home: Align(
              alignment: align,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SpectrumTooltip(
                  message: 'Change the words',
                  child: SpectrumActionButton.icon(
                    onPressed: () {},
                    icon: const SpectrumIcon(SpectrumIcons.edit),
                    semanticLabel: 'Edit',
                  ),
                ),
              ),
            ),
          ),
        );
        final control = tester.getRect(find.byType(SpectrumActionButton));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(control.center);
        await tester.pumpAndSettle(const Duration(seconds: 2));

        final box = tester.renderObject<RenderCustomPaint>(
          find
              .ancestor(
                of: find.text('Change the words'),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is CustomPaint &&
                      '${widget.painter}${widget.foregroundPainter}'.contains(
                        'Arrow',
                      ),
                ),
              )
              .first,
        );
        final place = box.localToGlobal(Offset.zero) & box.size;
        final aside = (place.center.dx - control.center.dx).abs();
        expect(
          aside,
          align == AlignmentDirectional.center
              ? moreOrLessEquals(0, epsilon: 1)
              : greaterThan(8),
        );
        final arrow = control.center.dx - place.left;
        expect(
          box,
          paints..something(
            (method, arguments) =>
                method == #translate &&
                ((arguments[0] as double) - arrow).abs() < 1,
          ),
          reason: 'the control is at $arrow of $place',
        );
      });
    }
  }
}
