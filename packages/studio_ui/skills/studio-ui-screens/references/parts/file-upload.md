# File upload: `StudioFileDrop`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`StudioFileDrop(…)`

- `required VoidCallback? onChoose`: Opens the browser’s file chooser.
- `List<StudioFile> files = const []`: Files already selected.
- `ValueChanged<StudioFile>? onRemove`: Removes the chosen file from this example.
- `String? labelText`: Identifies the attachment field.
- `String? hintText`: What it takes, printed in the tray.
- `String? errorText`: What is wrong (it would not go up), under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `String? chooseLabel`: The chooser key's legend; when null, the localized `StudioLocalizations.fileDropChooseLabel` ("Choose a file").
- `String? removeLabel`: A remove key's name, before the file's name ("Remove take-3.wav"); when null, the localized `RawWidgetsLocalizations.tagInputDeleteLabel` ("Remove").
- `bool multiple = true`: Whether it takes more than one file.
- `bool dragging = false`: Whether a dragged file is over the tray: its engraved dashed edge lights in the indicator, as a lit legend does, until the file leaves or is let go.

## Its pieces

`StudioFile(…)`

- `required String name`: Its name.
- `required int bytes`: Its size.
- `double? progress`: How much of it has gone up, 0 to 1; null once it is up (or before it starts).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:web/web.dart' as web;
import 'package:studio_ui/studio_ui.dart';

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
      child: StudioFileDrop(
        labelText: 'Attachment',
        onChoose: chooseFile,
        files: [
          if (attachment case final file?)
            StudioFile(name: file.name, bytes: file.size),
        ],
        onRemove: (_) => setState(() => attachment = null),
      ),
    ),
  );
}
```
