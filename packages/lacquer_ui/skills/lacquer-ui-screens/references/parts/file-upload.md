# File upload: `LacquerFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`LacquerFileDrop(…)`

- `required VoidCallback? onChoose`: Called when the button is pressed, to open your app's file picker; null disables it.
- `required Widget chooseLabel`: The label of the button.
- `List<String> files = const []`: The names of the chosen files.
- `ValueChanged<int>? onRemove`: Called with the index of a file to remove; null leaves out the button.
- `String? labelText`: The label above it.
- `String? hintText`: What it says inside, such as the kinds of files it takes.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? icon`: The icon; one for uploading when null.
- `bool dragging = false`: Whether a dragged file is over it.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:lacquer_ui/lacquer_ui.dart';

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
      child: LacquerFileDrop(
        chooseLabel: const Text('Choose file'),
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
