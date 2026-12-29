# File upload: `MinimalFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`MinimalFileUpload(…)`

- `required String title`: Identifies the attachment field.
- `String? link`: The text in `title` that open the picker (`browse`), marked as a link's while `onBrowse` is set; null, or words `title` does not hold, mark nothing.
- `String? hint`: A line under the title: the types and the size allowed.
- `VoidCallback? onBrowse`: Opens the browser’s file chooser.
- `bool dragOver = false`: A drag carrying files hovers over the zone.
- `List<MinimalUploadFile> files = const []`: Files already selected.
- `ValueChanged<MinimalUploadFile>? onRemove`: Removes the chosen file from this example.
- `String? errorText`: What is wrong, under the zone in the destructive colour, as a `MinimalFormField` prints it; the zone's dash and focus ring turn destructive and it is heard as invalid.
- `bool invalid = false`: Whether the value is wrong with no message of its own (shadcn/ui's `aria-invalid`): the zone's dash and focus ring in the destructive colour, heard as invalid.

## Its pieces

`MinimalUploadFile(…)`

- `required String name`: Its name.
- `int? bytes`: Its size, printed beside the name.
- `double? progress`: 0..1 while it uploads; null once it is up (or before it starts).
- `Widget? error`: Why it failed, printed in the destructive colour.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalFileUpload(
        title: 'Choose an attachment',
        onBrowse: chooseFile,
        link: 'Browse files',
        files: [
          if (attachment case final file?)
            MinimalUploadFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
