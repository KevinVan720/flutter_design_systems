// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => OneApp(home: child),
    messageFields: {
      'message field': (words) => OneTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const OneIconButton(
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
