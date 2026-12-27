import 'package:one_design_ui/one_design_ui.dart';

class SyncFolder extends StatefulWidget {
  const SyncFolder({super.key});
  @override
  State<SyncFolder> createState() => _SyncFolderState();
}

class _SyncFolderState extends State<SyncFolder> {
  // Null while the files are counted, then how many are in; 4 is all.
  int? synced = 4;

  @override
  Widget build(BuildContext context) {
    final done = synced;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (done == null)
          const OneSpinner(semanticLabel: 'Counting files')
        else if (done < 4)
          OneProgressRing(value: done / 4, semanticLabel: 'Syncing folder'),
        Text(switch (done) {
          null => 'Counting files',
          4 => 'Folder ready',
          _ => '$done of 4 files synced',
        }),
        OneButton(
          onPressed: () => setState(
            () => synced = switch (done) {
              null => 1,
              4 => null,
              _ => done + 1,
            },
          ),
          child: Text(done == 4 ? 'Start sync' : 'Next step'),
        ),
      ],
    );
  }
}
