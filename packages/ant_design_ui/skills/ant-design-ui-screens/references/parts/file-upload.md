# File upload: `AntUploadZone`

A file upload takes a file from someone’s device.

**Use it** for a document or a picture that goes with a form.

## How it is made

`AntUploadZone(…)`

- `required String title`: What to do.
- `String? hint`: More about it, in grey.
- `Widget icon = const AntIcon(AntIcons.inboxOutlined)`: A sign over the words.
- `required VoidCallback? onPressed`: Opens the files; null turns it off.
- `bool isDropTarget = false`: Whether files are held over it.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`AntUploadFile(…)`

- `required String name`: Its name.
- `AntUploadStatus status = AntUploadStatus.done`: How far it has come.
- `double? progress`: How much of it is there, from 0 to 1, while it is on its way.
- `Widget? picture`: The picture itself, small.
- `VoidCallback? onPressed`: Opens it.
- `VoidCallback? onRemove`: Takes it away: a button at its end when given.

Used with it: [`AntUploadList`](forms.md).

## Attach a file

Choose a local file. Its name appears in the preview. The example reads only the file’s name and size and keeps the selection in this browser tab.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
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
      child: switch (attachment) {
        null => AntUploadZone(
          title: 'Choose a file',
          hint: 'One file, up to 10 MB',
          onPressed: chooseFile,
        ),
        final file => AntUploadList(
          files: [
            AntUploadFile(
              name: file.name,
              onRemove: () => setState(() => attachment = null),
            ),
          ],
        ),
      },
    ),
  );
}
```
