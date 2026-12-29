# File upload: `RetroDesktopFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`RetroDesktopFileUpload(…)`

- `required String semanticLabel`: Identifies the attachment field.
- `String? hint`: A line under the invitation (kinds and sizes taken).
- `VoidCallback? onChoose`: Opens the browser’s file chooser.
- `bool active = false`: Whether something is held over the well.
- `List<String> files = const []`: Files already selected.
- `ValueChanged<int>? onRemove`: Removes the chosen file from this example.
- `String? errorText`: What is wrong, said under the drop area as a field says it, the warning sign leading the words; the drop area's box takes the heavier edge, and a screen reader hears it as invalid, the words as its hint.

Used with it: [`RetroDesktopSurface`](page.md).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class AttachFile extends StatefulWidget {
  const AttachFile({super.key});
  @override
  State<AttachFile> createState() => _AttachFileState();
}

class _AttachFileState extends State<AttachFile> {
  web.File? attachment;
  void chooseFile() {
    final input = web.HTMLInputElement()..type = 'file';
    input.onChange.first.then((_) {
      final file = input.files?.item(0);
      if (mounted && file != null) setState(() => attachment = file);
    });
    input.click();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopFileUpload(
          semanticLabel: 'Attachment',
          onChoose: chooseFile,
          files: [if (attachment case final file?) file.name],
          onRemove: (_) => setState(() => attachment = null),
        ),
      ),
    ),
  );
}
```
