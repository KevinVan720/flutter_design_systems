# File upload: `SketchFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`SketchFileUpload(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed, to open a file picker; null disables it.
- `required Widget buttonLabel`: The label of the button.
- `List<String> files = const []`: The names of the chosen files.
- `ValueChanged<int>? onRemoved`: Called with the index of the file to remove; null shows no buttons to remove files.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? message`: A text above the button, such as which files it takes.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `bool dragging = false`: Whether a dragged file is over it, which makes its outline stronger.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchFileUpload(
            buttonLabel: const Text('Choose file'),
            labelText: 'Attachment',
            onPressed: chooseFile,
            files: [if (attachment case final file?) file.name],
            onRemoved: (_) => setState(() => attachment = null),
          ),
        ],
      ),
    ),
  );
}
```
