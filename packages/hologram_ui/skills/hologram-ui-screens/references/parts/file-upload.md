# File upload: `HologramFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`HologramFileUpload(…)`

- `required VoidCallback? onPressed`: Called to choose files; null disables it.
- `required Widget buttonLabel`: The label of the frame, such as "Choose files".
- `List<String> files = const []`: The names of the files.
- `ValueChanged<int>? onRemoved`: Called with the index of a file to remove; without it there are no buttons for that.
- `String? labelText`: The label above it.
- `Widget? message`: A text above the frame, as about the files that it takes.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool dragging = false`: Whether a file is dragged over the frame, which lights up then, unless it is disabled.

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
