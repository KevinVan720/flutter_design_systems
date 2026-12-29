# File upload: `LacquerFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`LacquerFileDrop(…)`

- `required VoidCallback? onChoose`: Called when the plate is pressed: open the picker.
- `required Widget chooseLabel`: The button's label.
- `List<String> files = const []`: The names of the files chosen.
- `ValueChanged<int>? onRemove`: Called with a file's place in `files` when its key is pressed; null: the files show no key.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: What it takes (kinds, sizes), inside the field.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `Widget? icon`: The icon in the field.
- `bool dragging = false`: Whether a dragged file is over the well: its dashed brass rule comes up to full strength and half again as heavy, until the file leaves or is let go.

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
