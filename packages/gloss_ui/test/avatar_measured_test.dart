import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

/// Cards of one height measure what is on them first: an avatar must bear that.
void main() {
  Widget host(Widget child) =>
      GlossApp(debugShowCheckedModeBanner: false, home: Center(child: child));

  testWidgets('avatars stand in cards that are as high as each other', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                children: [
                  GlossAvatar(name: 'Maya Reed', size: 28),
                  GlossAvatar(name: 'Sam Ortiz', size: 28),
                ],
              ),
              SizedBox(width: 20, height: 60),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(GlossAvatar).first), const Size(28, 28));
  });

  testWidgets('initials are as large as the disc is laid out', (tester) async {
    double letters() {
      final box = tester.renderObject<RenderBox>(find.text('MR'));
      return box.localToGlobal(Offset(0, box.size.height)).dy -
          box.localToGlobal(Offset.zero).dy;
    }

    await tester.pumpWidget(host(const GlossAvatar(name: 'Maya Reed')));
    final whole = letters();
    await tester.pumpWidget(
      host(
        const SizedBox.square(
          dimension: 20,
          child: GlossAvatar(name: 'Maya Reed'),
        ),
      ),
    );
    expect(letters(), moreOrLessEquals(whole / 2, epsilon: .1));
  });
}
