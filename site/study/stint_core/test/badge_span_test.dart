// A number in a line of words grows with the reader's letters, once.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  testWidgets('a number is as high as the words beside it', (tester) async {
    for (final letters in [1.0, 2.0]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(letters)),
            child: Center(
              child: Text.rich(
                TextSpan(
                  text: 'Comments',
                  children: [
                    BadgeSpan(
                      semanticsLabel: ', 2 unread',
                      child: const Text('2'),
                    ),
                  ],
                ),
                style: const TextStyle(fontSize: 14, height: 1),
              ),
            ),
          ),
        ),
      );
      expect(tester.getRect(find.text('2')).height, 14 * letters);
    }
  });
}
