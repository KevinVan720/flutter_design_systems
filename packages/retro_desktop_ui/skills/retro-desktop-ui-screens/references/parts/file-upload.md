# File upload: `RetroDesktopFileUpload`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`RetroDesktopFileUpload(…)`

- `required String semanticLabel`: The name for a screen reader, such as what the files are for.
- `String? hint`: The text below the title, such as which files can be used.
- `VoidCallback? onChoose`: Called when the button is pressed; null shows no button.
- `bool active = false`: Whether a file is held over it.
- `List<String> files = const []`: The names of the chosen files.
- `ValueChanged<int>? onRemove`: Called with the place in `files` of the one to remove; null shows no buttons for it.
- `String? errorText`: The error text under it.

Used with it: [`RetroDesktopSurface`](page.md).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopFileUpload(
          semanticLabel: 'Attachment',
          onChoose: chooseFile,
          files: [if (attachment case final file?) file.name],
          onRemove: (_) => setState(() => attachment = null),
        ),
      ),
    ),
  );
}
```
