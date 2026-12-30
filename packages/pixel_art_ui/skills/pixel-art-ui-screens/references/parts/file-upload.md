# File upload: `PixelFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`PixelFileUpload(…)`

- `required VoidCallback? onPressed`: Opens the app's file chooser; null turns the box off.
- `required Widget buttonLabel`: The box's words: what the app's chooser does.
- `List<String> files = const []`: The files chosen, by name, each in a well under the box.
- `ValueChanged<int>? onRemoved`: Called with the index of a file to take away; null shows no keys.
- `String? labelText`: The words over it.
- `Widget? message`: What to attach, and how big, over the box.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool dragging = false`: Whether a dragged file is over the box: it dithers, as under a pointer, until the file leaves or is let go.

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';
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
    child: SingleChildScrollView(
      child: PixelFileUpload(
        labelText: 'Attachment',
        buttonLabel: const Text('Choose file'),
        onPressed: chooseFile,
        files: [if (attachment case final file?) file.name],
        onRemoved: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
