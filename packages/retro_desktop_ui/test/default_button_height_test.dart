// A default button's ring stands in its box: beside a plain one of its size it is
// as high, whatever the size of the words.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  for (final size in RetroDesktopButtonSize.values) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('${size.name}, words at $scale', (tester) async {
        await tester.pumpWidget(
          RetroDesktopApp(
            debugShowCheckedModeBanner: false,
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(1200, 800),
                textScaler: TextScaler.linear(scale),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RetroDesktopButton(
                      const Text('Send now'),
                      size: size,
                      isDefaultAction: true,
                      style: const RetroDesktopStyle(tapTargetSize: Size.zero),
                      onPressed: () {},
                    ),
                    RetroDesktopButton(
                      const Text('Ask first'),
                      size: size,
                      style: const RetroDesktopStyle(tapTargetSize: Size.zero),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        final buttons = find.byType(RetroDesktopButton);
        expect(
          tester.getSize(buttons.first).height,
          tester.getSize(buttons.last).height,
        );
      });
    }
  }
}
