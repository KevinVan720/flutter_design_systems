part of '../stint_carbon.dart';

/// A sheet: on a phone from its foot, on a wider window a dialog.
Future<T?> _raise<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => context.isPhone
    ? showCarbonBottomSheet<T>(
        context: context,
        title: Text(title),
        builder: (context) => _On(_Ground.card, child: builder(context)),
      )
    : showCarbonDialog<T>(
        context: context,
        barrierDismissible: true,
        builder: (context) => CarbonDialog(
          style: const CarbonStyle(
            maximumSize: WidgetStatePropertyAll(Size(480, double.infinity)),
          ),
          title: Row(
            spacing: 8,
            children: [
              Expanded(child: Text(title)),
              _Tool(
                CarbonIcons.close,
                label: context.words.close,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          content: _On(_Ground.card, child: builder(context)),
        ),
      );

/// A project's files in their folders; a press shows one beside them.
class _FileTree extends StatefulWidget {
  const _FileTree(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  @override
  State<_FileTree> createState() => _FileTreeState();
}

class _FileTreeState extends State<_FileTree> {
  static String _pathOf(ProjectFile file) =>
      '${file.folder.$1}/${file.name.$1}';

  late final byPath = {for (final file in widget.files) _pathOf(file): file};
  late final folders = {
    for (final file in widget.files) file.folder.$1: file.folder,
  };
  late final tree =
      CarbonTreeController<String>(
          roots: [...folders.keys],
          expanded: folders.keys,
          childrenOf: (node) => [
            for (final MapEntry(key: path, value: file) in byPath.entries)
              if (file.folder.$1 == node) path,
          ],
        )
        ..select(_pathOf(widget.chosen))
        ..addListener(_choose);

  void _choose() {
    final file = byPath[tree.selected.firstOrNull];
    if (file != null && file != widget.chosen) widget.onChosen(file);
  }

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return ColoredBox(
      color: context.colors.layer01,
      child: CarbonTree<String>(
        semanticLabel: w.files,
        controller: tree,
        labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
        iconOf: (node) => context.kit.sign(switch (byPath[node]) {
          final file? => fileSign(file.kind),
          null => StudioSign.folder,
        }, size: 16),
      ),
    );
  }
}

/// A file's thumbnail; while it is on its way, how far it has got.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  static const _side = 40.0;

  @override
  Widget build(BuildContext context) {
    if (file.uploading) {
      return SizedBox(
        width: _side,
        child: CarbonProgressBar(value: file.sent),
      );
    }
    final sign = _Square(
      file.kind == AttachmentKind.document
          ? CarbonIcons.document
          : CarbonIcons.image,
      ground: context.colors.layerAccent01,
      ink: context.colors.iconSecondary,
      size: _side,
    );
    return file.picture == null
        ? sign
        : SizedBox.square(
            dimension: _side,
            child: AttachmentPicture(file, fallback: sign),
          );
  }
}

/// A task's files, one at a time: a swipe, the arrow keys or the buttons beside
/// them turn to the next.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.start,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment file) {
    final w = widget.c.words;
    return Semantics(
      label: w.text(file.name),
      image: file.picture != null,
      child: AttachmentPicture(
        file,
        fit: BoxFit.contain,
        fallback: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Icon(
                file.kind == AttachmentKind.document
                    ? CarbonIcons.document
                    : CarbonIcons.image,
                size: 28,
                color: context.colors.textSecondary,
              ),
              Facts([fileType(file), w.noPreview]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.c.words, files = widget.files;
    final width = viewerWidth(context, chrome: 330, inset: 80, widest: 720);
    return ViewerKeys(
      pager: pager,
      count: files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (context, _) {
          final file = files[pager.page.clamp(0, files.length - 1)];
          return CarbonDialog(
            style: CarbonStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(width + 48, double.infinity),
              ),
            ),
            title: Text(w.text(file.name)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Facts([
                  w.addedBy(
                    widget.c.personName(file.person),
                    file.at,
                    widget.c.repository.now(),
                  ),
                ]),
                CarbonCarousel(
                  controller: pager,
                  itemCount: files.length,
                  aspectRatio: 4 / 3,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                ),
              ],
            ),
            actions: [
              CarbonButton(
                isDestructiveAction: true,
                onPressed: () {
                  Navigator.pop(context);
                  widget.onRemove(file);
                },
                child: Text(w.removeFile),
              ),
              CarbonButton(
                onPressed: () => Navigator.pop(context),
                child: Text(w.close),
              ),
            ],
          );
        },
      ),
    );
  }
}
