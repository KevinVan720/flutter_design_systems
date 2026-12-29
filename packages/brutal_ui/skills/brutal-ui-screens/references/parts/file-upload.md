# File upload: `BrutalFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`BrutalFileDrop(…)`

- `required VoidCallback? onChoose`: Opens the browser’s file chooser.
- `String? buttonLabel`: The call to action in the box: its text under the arrow, and the first words a screen reader says for the box after `labelText`; null says `BrutalLocalizations.chooseFileLabel` ("Choose a file").
- `List<BrutalFile> files = const []`: Files already selected.
- `ValueChanged<BrutalFile>? onRemove`: Removes the chosen file from this example.
- `String? labelText`: Identifies the attachment field.
- `String? hintText`: What it takes, under the call to action.
- `String? errorText`: What is wrong, under the box, as a text field shows it: its rule goes red and it says it is invalid.
- `bool dragging = false`: Whether a dragged file is over the box: its rule goes heavy, as under a pointer, until the file leaves or is let go.

## Its pieces

`BrutalFile(…)`

- `required String name`: Its name.
- `required int bytes`: Its size.
- `double? progress`: How much of it has gone up, 0 to 1; null once it is up.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:brutal_ui/brutal_ui.dart';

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
      child: BrutalFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            BrutalFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
