# File upload: `Fluent2FileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`Fluent2FileUpload(…)`

- `FocusNode? focusNode`
- `bool autofocus = false`
- `required VoidCallback? onPressed`: Opens the browser’s file chooser.
- `Widget? label`: Identifies the attachment field.
- `Widget? hint`: What it takes.
- `Widget? browseLabel`: The link's words; null is `Fluent2Localizations.browseFiles`.
- `bool invalid = false`: The last file was refused: the danger stroke.
- `bool dragging = false`: Whether a dragged file is over it: the plane takes its hover shade and the hairline Fluent's brand stroke, until the file leaves or is let go.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2FileUpload(label: Text('Attachment'), onPressed: chooseFile),
          const SizedBox(height: 12),
          Text(attachment?.name ?? 'No file selected'),
        ],
      ),
    ),
  );
}
```
