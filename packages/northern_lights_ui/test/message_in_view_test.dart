// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => AuroraApp(home: child),
    messageFields: {
      'message field': (words) => AuroraTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const AuroraFieldButton(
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
