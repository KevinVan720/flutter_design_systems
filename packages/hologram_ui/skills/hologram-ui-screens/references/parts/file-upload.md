# File upload: `HologramFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`HologramFileUpload(…)`

- `required VoidCallback? onPressed`: Opens the picker; null turns it off.
- `required Widget buttonLabel`: The frame's words.
- `List<String> files = const []`: The files added, by name.
- `ValueChanged<int>? onRemoved`: Called with the index of a file taken away; null shows no remove keys.
- `String? labelText`: Its label, over it.
- `Widget? message`: What it takes, over the frame.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it in the danger light.
- `bool dragging = false`: Whether a dragged file is over the frame: its plane and dashes light as under a pointer, until the file leaves or is let go.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:web/web.dart' as web;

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramFileUpload(
          labelText: 'Attachment',
          buttonLabel: const Text('Choose file'),
          files: [?attachment?.name],
          onRemoved: (_) => setState(() => attachment = null),
          onPressed: chooseFile,
        ),
        const SizedBox(height: 12),
        Text(attachment?.name ?? 'No file selected'),
      ],
    ),
  );
}
```
