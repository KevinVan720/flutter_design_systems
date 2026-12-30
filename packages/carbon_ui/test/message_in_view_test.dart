// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => CarbonApp(home: child),
    messageFields: {
      'message field': (words) => CarbonTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const CarbonIconButton(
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
