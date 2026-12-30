// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => StudioApp(home: child),
    messageFields: {
      'message field': (words) => StudioTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: const StudioIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: _send,
        ),
      ),
    },
  );
}

const _sign = SizedBox.square(dimension: 20);

void _send() {}
