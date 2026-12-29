# File upload: `ClayFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`ClayFileDrop(…)`

- `required VoidCallback? onChoose`: Opens the platform's picker; null turns the tray off.
- `List<ClayFile> files = const []`: The files chosen.
- `ValueChanged<ClayFile>? onRemove`: Takes a file out; null: files stay.
- `String? labelText`: The text above the tray.
- `String? hintText`: What the tray says: what it takes.
- `String? chooseLabel`: The key's words.
- `String? errorText`: What is wrong, under the tray, as a text field shows it: the tray takes the danger tint and its key says it is invalid.
- `bool dragging = false`: Whether a dragged file is over the tray: the well takes the face a focused field's well has, until the file leaves or is let go.

## Its pieces

`ClayFile(…)`

- `required String name`: Its name.
- `required int bytes`: Its size in bytes.
- `double? progress`: How far its upload has gone, 0 to 1; null once it is up.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:clay_ui/clay_ui.dart';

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
      child: ClayFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            ClayFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
