# File upload: `ComicFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`ComicFileUpload(…)`

- `required String labelText`: Identifies the attachment field.
- `String? hintText`: What's accepted: 'PNG or JPG, up to 10 MB'.
- `List<ComicDroppedFile> files = const []`: Files already selected.
- `VoidCallback? onChoose`: Opens the browser’s file chooser.
- `ValueChanged<Object>? onDrop`: Takes what an in-app drag drops on the well.
- `ValueChanged<int>? onRemove`: Removes the chosen file from this example.
- `String? errorText`: What's wrong with the whole drop.
- `bool dragging = false`: Whether the platform's dragged files are over the well: it takes the fill an in-app drag over it gives, until they leave or are let go.

## Its pieces

`ComicDroppedFile(name, …)`

- `String name`: The file's name.
- `String? size`: Its size, already in words: '2.4 MB'.
- `double? progress`: Upload progress from 0 to 1; null when done or not started.
- `String? error`: Why it failed; null when it didn't.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicFileUpload(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [if (attachment case final file?) ComicDroppedFile(file.name)],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
