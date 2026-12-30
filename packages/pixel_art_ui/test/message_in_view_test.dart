// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => PixelApp(home: child),
    messageFields: {
      'message field': (words) => PixelTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const PixelFieldButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: _send,
        ),
      ),
    },
  );
}

const _sign = SizedBox.square(dimension: 20);

void _send() {}
