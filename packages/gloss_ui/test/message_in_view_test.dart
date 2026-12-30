// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => GlossApp(home: child),
    messageFields: {
      'message field': (words) => GlossTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: const GlossIconButton(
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
