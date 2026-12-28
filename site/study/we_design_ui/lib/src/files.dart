part of '../stint_we_design.dart';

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
      WeTreeController<String>(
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
    return WeTree<String>(
      semanticLabel: w.files,
      controller: tree,
      labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
      iconOf: (node, {required expanded}) =>
          context.kit.sign(switch (byPath[node]) {
            final file? => fileSign(file.kind),
            null => StudioSign.folder,
          }),
    );
  }
}

/// A file's picture, or its kind; on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final icon = WeIcon(
      file.kind == AttachmentKind.document ? WeIcons.note : WeIcons.album,
      size: 28,
      color: context.colors.inkMuted,
    );
    return SizedBox.square(
      dimension: 48,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (file.picture == null)
            Center(child: icon)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: AttachmentPicture(file, fallback: Center(child: icon)),
            ),
          if (file.uploading) Center(child: WeSpinner(size: 24)),
        ],
      ),
    );
  }
}

/// What rises over the page: a sheet from a phone's foot, a window in the middle
/// of a wider page.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  double width = 480,
}) => showWeBottomSheet<T>(
  context: context,
  title: title,
  maxWidth: width,
  builder: (context) => StintEdgeSigns(
    child: _OnWhite(side: 24, isSheet: true, child: Builder(builder: builder)),
  ),
);

/// A task's files, one at a time: a swipe, the arrow keys or the arrows over
/// them turn to the next, and the marks under them say where it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.pager,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;

  /// The file in view; the sheet's title follows it. The viewer disposes it.
  final WeCarouselController pager;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  @override
  void dispose() {
    widget.pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files;
    final kit = context.kit, colors = context.colors;
    return ViewerKeys(
      pager: widget.pager,
      count: files.length,
      child: ListenableBuilder(
        listenable: widget.pager,
        builder: (context, _) {
          final file = files[widget.pager.page.clamp(0, files.length - 1)];
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              LayoutBuilder(
                builder: (context, box) => WeCarousel(
                  controller: widget.pager,
                  semanticLabel: w.attachments,
                  showControls: files.length > 1,
                  // As large as the window leaves room for.
                  height: math.min(
                    box.maxWidth * 3 / 4,
                    math.max(160, MediaQuery.sizeOf(context).height - 380),
                  ),
                  itemCount: files.length,
                  itemBuilder: (context, i) => Semantics(
                    label: w.text(files[i].name),
                    image: files[i].picture != null,
                    child: ColoredBox(
                      color: colors.fill,
                      child: AttachmentPicture(
                        files[i],
                        fit: BoxFit.contain,
                        fallback: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              WeIcon(
                                files[i].kind == AttachmentKind.document
                                    ? WeIcons.note
                                    : WeIcons.album,
                                size: 40,
                                color: colors.inkMuted,
                              ),
                              Facts([fileType(files[i]), w.noPreview]),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Facts([
                w.fileSize(file.size),
                w.addedBy(
                  c.personName(file.person),
                  file.at,
                  c.repository.now(),
                ),
              ]),
              kit.ways(
                context,
                other: (
                  w.removeFile,
                  () {
                    Navigator.pop(context);
                    widget.onRemove(file);
                  },
                ),
                main: (w.close, () => Navigator.pop(context)),
              ),
            ],
          );
        },
      ),
    );
  }
}
