# File upload: `GlossFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`GlossFileDrop(…)`

- `String? errorText`: What is wrong with the files, said and drawn under it in the danger colour, its well holding the ruby gel as a wrong field's does; null when nothing is.
- `required VoidCallback? onChoose`: Opens the browser’s file chooser.
- `List<GlossFile> files = const []`: Files already selected.
- `ValueChanged<GlossFile>? onRemove`: Removes the chosen file from this example.
- `String? labelText`: Identifies the attachment field.
- `String? hintText`: What the tray says.
- `String? chooseLabel`: The key's words: what it chooses (Add photos, Choose a recipe card); null is `GlossLocalizations.chooseFilesLabel` (English: Choose files).
- `bool dragging = false`: Whether a dragged file is over the tray: its well takes the edge and glow a focused field's has, until the file leaves or is let go.

## Its pieces

`GlossFile(…)`

- `required String name`: Its name.
- `required int bytes`: Its size.
- `double? progress`: How far it has uploaded, 0 to 1; null: done (or not uploading).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:gloss_ui/gloss_ui.dart';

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
      child: GlossFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            GlossFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
