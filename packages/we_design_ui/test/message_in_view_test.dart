// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:ui_core_test/message_in_view.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  testMessageInView(
    app: (child) => WeApp(home: child),
    messageFields: {
      'message field': (words) => WeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const WeIconButton(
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
