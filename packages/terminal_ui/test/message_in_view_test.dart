// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => TermApp(home: child),
    messageFields: {
      'message field': (words) => TermTextField(
        controller: words,
        maxLines: 6,
        suffix: const TermIconButton(
          glyph: _sign,
          semanticLabel: 'Send',
          onPressed: _send,
        ),
      ),
    },
  );
}

const _sign = SizedBox.square(dimension: 20);

void _send() {}
