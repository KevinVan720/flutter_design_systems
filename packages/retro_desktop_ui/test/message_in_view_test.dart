// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => RetroDesktopApp(home: child),
    messageFields: {
      'message field': (words) => RetroDesktopTextField(
        controller: words,
        maxLines: 6,
        trailing: const RetroDesktopIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: _send,
        ),
      ),
    },
  );
}

const _sign = SizedBox.square(dimension: 20);

void _send() {}
