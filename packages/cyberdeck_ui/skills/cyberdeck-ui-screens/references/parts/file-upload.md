# File upload: `CyberdeckFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`CyberdeckFileUpload(…)`

- `required Widget title`: Primary prompt inside the zone.
- `required Widget buttonLabel`: Action button label.
- `Widget? subtitle`: Accepted formats or size limit hint.
- `String? errorText`: What is wrong, under the drop zone; it draws the zone in error and its choose button says it is invalid.
- `List<Widget> files = const []`: Currently selected file names.
- `VoidCallback? onPick`: Callback to open a file picker; null disables the zone.
- `bool dragging = false`: Whether a dragged file is over the zone: its dashes take the rail colour, as its glyph has, until the file leaves or is let go.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckFileUpload(
            title: Text('Attachment'),
            buttonLabel: Text('Choose file'),
            files: [if (attachment case final file?) Text(file.name)],
            onPick: chooseFile,
          ),
          const SizedBox(height: 12),
          Text(attachment?.name ?? 'No file selected'),
        ],
      ),
    ),
  );
}
```
