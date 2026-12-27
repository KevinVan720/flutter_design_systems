part of '../stint_spectrum.dart';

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
      SpectrumTreeController<String>(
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
    return SpectrumTree<String>(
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

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SpectrumMedia(
          aspectRatio: 4 / 3,
          placeholderIcon: file.kind == AttachmentKind.document
              ? SpectrumIcons.fileText
              : SpectrumIcons.image,
          style: SpectrumStyle.from(borderRadius: BorderRadius.circular(4)),
          child: file.picture == null
              ? null
              : AttachmentPicture(file, fallback: const SizedBox.shrink()),
        ),
        if (file.uploading) SpectrumProgressCircle(value: file.sent),
      ],
    ),
  );
}

/// A sheet: on a phone from its foot, on a wider window a dialog.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  SpectrumDialogSize size = SpectrumDialogSize.m,
}) => context.isPhone
    ? showSpectrumBottomSheet<T>(
        context: context,
        title: title,
        builder: builder,
      )
    : showSpectrumDialog<T>(
        context: context,
        barrierDismissible: true,
        builder: (context) => SpectrumDialog(
          size: size,
          isDismissible: true,
          title: title,
          content: builder(context),
        ),
      );

/// A task's files, one at a time: a swipe, the arrow keys or the buttons beside
/// them turn to the next, and the dots under them say where it is.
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
  final SpectrumCarouselController pager;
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
    final phone = context.isPhone, colors = context.colors;
    return ViewerKeys(
      pager: widget.pager,
      count: files.length,
      child: ListenableBuilder(
        listenable: widget.pager,
        builder: (context, _) {
          final file = files[widget.pager.page.clamp(0, files.length - 1)];
          final remove = SpectrumButton(
            variant: SpectrumButtonVariant.secondary,
            onPressed: () {
              Navigator.pop(context);
              widget.onRemove(file);
            },
            child: Text(w.removeFile),
          );
          final close = SpectrumButton(
            onPressed: () => Navigator.pop(context),
            child: Text(w.close),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              LayoutBuilder(
                builder: (context, box) => SpectrumCarousel(
                  controller: widget.pager,
                  semanticLabel: w.attachments,
                  // As large as the window leaves room for.
                  height: math.min(
                    box.maxWidth * 3 / 4,
                    math.max(160, MediaQuery.sizeOf(context).height - 380),
                  ),
                  itemCount: files.length,
                  itemBuilder: (context, i) => Semantics(
                    label: w.text(files[i].name),
                    image: files[i].picture != null,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: ColoredBox(
                        color: colors.gray[100],
                        child: AttachmentPicture(
                          files[i],
                          fit: BoxFit.contain,
                          fallback: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 8,
                              children: [
                                SpectrumIcon(
                                  files[i].kind == AttachmentKind.document
                                      ? SpectrumIcons.fileText
                                      : SpectrumIcons.image,
                                  size: 40,
                                  color: colors.subdued,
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
              ),
              Facts([
                w.fileSize(file.size),
                w.addedBy(
                  c.personName(file.person),
                  file.at,
                  c.repository.now(),
                ),
              ]),
              if (phone)
                StintPair(
                  first: SizedBox(width: double.infinity, child: remove),
                  second: SizedBox(width: double.infinity, child: close),
                )
              else
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [remove, close],
                ),
            ],
          );
        },
      ),
    );
  }
}
