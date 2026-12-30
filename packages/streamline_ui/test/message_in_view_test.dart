// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => StreamlineApp(home: child),
    messageFields: {
      'message field': (words) => StreamlineTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const StreamlineIconButton(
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
