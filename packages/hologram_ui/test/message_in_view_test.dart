// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => HologramApp(home: child),
    messageFields: {
      'message field': (words) => HologramTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const HologramIconButton(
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
