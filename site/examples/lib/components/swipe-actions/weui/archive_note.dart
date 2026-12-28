import 'package:we_design_ui/we_design_ui.dart';

class ArchiveNote extends StatefulWidget {
  const ArchiveNote({super.key});

  @override
  State<ArchiveNote> createState() => _ArchiveNoteState();
}

class _ArchiveNoteState extends State<ArchiveNote> {
  bool archived = false;
  bool read = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: archived
        ? WeButton(
            onPressed: () => setState(() {
              archived = false;
              read = false;
            }),
            child: const Text('Restore note'),
          )
        : WeListGroup(
            children: [
              WeSwipeActions(
                endActions: [
                  WeSwipeAction(
                    label: 'Archive',
                    onPressed: () => setState(() => archived = true),
                  ),
                ],
                child: WeListTile(
                  title: const Text('Route note'),
                  subtitle: Text(read ? 'Read' : 'Unread'),
                  onTap: () => setState(() => read = !read),
                ),
              ),
            ],
          ),
  );
}
