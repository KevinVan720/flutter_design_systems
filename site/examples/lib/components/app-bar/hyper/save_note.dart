import 'package:hyper_design_ui/hyper_design_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      HyperSliverAppBar(
        title: const Text('Notes'),
        subtitle: Text(saved ? 'Saved' : 'Unsaved'),
        isLarge: true,
        searchField: const HyperSearchField(hintText: 'Search notes'),
        actions: [
          HyperButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      HyperSliverPage(
        sliver: HyperSliverListGroup(
          itemCount: 8,
          itemBuilder: (context, i) =>
              HyperListTile(title: Text('Note ${i + 1}')),
        ),
      ),
    ],
  );
}
