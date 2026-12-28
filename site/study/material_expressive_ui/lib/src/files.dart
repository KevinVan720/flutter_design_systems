part of '../stint_material_expressive.dart';

/// A sheet: on a phone from the bottom, on a wider window a dialog [width]
/// wide in the middle of it.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  double width = 560,
}) {
  Widget heading(BuildContext context) => Semantics(
    header: true,
    child: DefaultTextStyle.merge(
      style: context.type.headlineSmallEmphasized,
      child: title,
    ),
  );
  return context.isPhone
      ? showExpressiveBottomSheet<T>(
          context,
          skipPartiallyExpanded: true,
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: heading(context),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    4,
                    20,
                    20 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: builder(context),
                ),
              ),
            ],
          ),
        )
      : showExpressiveDialog<T>(
          context: context,
          builder: (context) => Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.min(
                    width *
                        MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
                    1000,
                  ),
                ),
                child: _Group(
                  color: context.colors.surfaceContainerHigh,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                        child: heading(context),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                          child: builder(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
}

/// A project's files in their folders.
class _Files extends StatelessWidget {
  const _Files(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final folders = {for (final file in files) file.folder.$1: file.folder};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (final folder in folders.values)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _Heading(w.text(folder), small: true),
              ),
              _Rows([
                for (final file in files)
                  if (file.folder.$1 == folder.$1)
                    _Row(
                      selected: file == chosen,
                      leading: ExpressiveIcon(
                        _signs[fileSign(file.kind)]!,
                        selected: file == chosen,
                        size: 20,
                      ),
                      title: w.text(file.name),
                      onPressed: () => onChosen(file),
                    ),
              ]),
            ],
          ),
      ],
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: ExpressiveIcon(
          file.kind == AttachmentKind.document
              ? ExpressiveSymbols.description
              : ExpressiveSymbols.image,
          size: 20,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
    return SizedBox(
      width: 48,
      height: 40,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            if (file.picture == null)
              icon
            else
              Semantics(
                image: true,
                label: context.words.text(file.name),
                child: AttachmentPicture(file, fallback: icon),
              ),
            if (file.uploading)
              ColoredBox(
                color: colors.surface.withValues(alpha: .7),
                child: Center(
                  child: SizedBox.square(
                    dimension: 22,
                    child: ExpressiveCircularProgressIndicator(
                      value: file.sent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A task's files, one at a time: a swipe, the arrow keys or the buttons under
/// them turn to the next.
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
  final RawCarouselController pager;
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

  Widget _slide(Attachment file) {
    final w = widget.c.words;
    return Semantics(
      label: w.text(file.name),
      image: file.picture != null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ColoredBox(
          color: context.colors.surfaceContainerHighest,
          child: AttachmentPicture(
            file,
            fit: BoxFit.contain,
            fallback: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  ExpressiveIcon(
                    file.kind == AttachmentKind.document
                        ? ExpressiveSymbols.description
                        : ExpressiveSymbols.image,
                    size: 40,
                    color: context.colors.onSurfaceVariant,
                  ),
                  Text(
                    '${fileType(file)}${w.dot}${w.noPreview}',
                    textAlign: TextAlign.center,
                    style: context.kit.text(context).quiet,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files;
    final words = RawWidgetsLocalizations.of(context);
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
                builder: (context, box) => RawCarousel(
                  controller: widget.pager,
                  itemCount: files.length,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                  layoutBuilder: (_, viewport, controls) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height:
                            math.min(
                              box.maxWidth,
                              viewerWidth(context, chrome: 360, inset: 96),
                            ) *
                            3 /
                            4,
                        child: viewport,
                      ),
                      if (controls.count > 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ExpressiveIconButton(
                              const ExpressiveIcon(
                                ExpressiveSymbols.chevronLeft,
                              ),
                              tooltip: words.previousImageTooltip,
                              onPressed: controls.previous,
                            ),
                            Text(
                              w.fileOf(controls.page + 1, controls.count),
                              style: context.type.labelLarge,
                            ),
                            ExpressiveIconButton(
                              const ExpressiveIcon(
                                ExpressiveSymbols.chevronRight,
                              ),
                              tooltip: words.nextImageTooltip,
                              onPressed: controls.next,
                            ),
                          ],
                        ),
                    ],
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
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 8,
                children: [
                  context.kit.button(context, w.removeFile, () {
                    Navigator.pop(context);
                    widget.onRemove(file);
                  }, act: StudioAct.danger),
                  context.kit.button(
                    context,
                    w.close,
                    () => Navigator.pop(context),
                    act: StudioAct.main,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
