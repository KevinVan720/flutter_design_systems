part of '../stint_fluent2_design.dart';

/// A form: on a phone a sheet from the bottom, on a wider window a panel [width]
/// wide that comes in at its end.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  double width = 400,
}) => context.isPhone
    ? showFluent2BottomSheet<T>(
        context,
        builder: (context) => Fluent2BottomSheet(
          title: title,
          child: SingleChildScrollView(
            child: Fluent2Form(child: builder(context)),
          ),
        ),
      )
    : showFluent2Sheet<T>(
        context,
        width: math.min(
          width * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
          MediaQuery.sizeOf(context).width - 48,
        ),
        builder: (context, close) => Fluent2Sheet(
          title: title,
          onClose: close,
          child: Fluent2Form(child: builder(context)),
        ),
      );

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
              _Heading(w.text(folder), small: true),
              _Rows([
                for (final file in files)
                  if (file.folder.$1 == folder.$1)
                    _Row(
                      selected: file == chosen,
                      leading: Fluent2Icon(
                        _signs[fileSign(file.kind)]!,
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
      color: colors.neutralBackground3,
      child: Center(
        child: Icon(
          file.kind == AttachmentKind.document
              ? Fluent2Icons.documentText
              : Fluent2Icons.image,
          size: 20,
          color: colors.neutralForeground3,
        ),
      ),
    );
    return SizedBox(
      width: 48,
      height: 40,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.corners.small),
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
                color: colors.neutralBackground1.withValues(alpha: .7),
                child: Center(
                  child: Fluent2Spinner(
                    size: Fluent2SpinnerSize.tiny,
                    value: file.sent,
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
        borderRadius: BorderRadius.circular(context.corners.large),
        child: ColoredBox(
          color: context.colors.neutralBackground3,
          child: AttachmentPicture(
            file,
            fit: BoxFit.contain,
            fallback: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Icon(
                    file.kind == AttachmentKind.document
                        ? Fluent2Icons.documentText
                        : Fluent2Icons.image,
                    size: 40,
                    color: context.colors.neutralForeground3,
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
                            Fluent2IconButton(
                              const Fluent2Icon(Fluent2Icons.chevronLeft),
                              semanticLabel: words.previousImageTooltip,
                              onPressed: controls.previous,
                            ),
                            Text(
                              w.fileOf(controls.page + 1, controls.count),
                              style: context.t.body1Strong,
                            ),
                            Fluent2IconButton(
                              const Fluent2Icon(Fluent2Icons.chevronRight),
                              semanticLabel: words.nextImageTooltip,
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
