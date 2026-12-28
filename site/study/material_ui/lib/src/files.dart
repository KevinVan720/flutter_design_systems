part of '../stint_material.dart';

/// A sheet: on a phone from the bottom, on a wider window a dialog [width]
/// wide in the middle of it.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  double width = 560,
}) {
  Widget content(BuildContext context, {required bool phone}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(24, phone ? 0 : 24, 24, 16),
        child: Semantics(
          header: true,
          child: DefaultTextStyle.merge(
            style: context.type.headlineSmall,
            child: title,
          ),
        ),
      ),
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: builder(context),
        ),
      ),
    ],
  );
  return context.isPhone
      ? showModalBottomSheet<T>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SafeArea(top: false, child: content(context, phone: true)),
          ),
        )
      : showDialog<T>(
          context: context,
          builder: (context) => Dialog(
            constraints: BoxConstraints(
              maxWidth: math.min(
                width * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
                1000,
              ),
            ),
            child: content(context, phone: false),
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
    return Card(
      child: Column(
        children: [
          for (final folder in folders.values)
            ExpansionTile(
              key: PageStorageKey('folder-${folder.$1}'),
              shape: const Border(),
              initiallyExpanded: true,
              leading: const Icon(Icons.folder_outlined),
              title: Text(w.text(folder), style: context.type.titleSmall),
              children: [
                for (final file in files)
                  if (file.folder.$1 == folder.$1)
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsetsDirectional.only(
                        start: 32,
                        end: 16,
                      ),
                      selected: file == chosen,
                      selectedTileColor: context.colors.secondaryContainer,
                      selectedColor: context.colors.onSecondaryContainer,
                      leading: Icon(_signs[fileSign(file.kind)], size: 20),
                      title: Text(
                        w.text(file.name),
                        style: context.type.bodyMedium,
                      ),
                      onTap: () => onChosen(file),
                    ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  static const width = 52.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          file.kind == AttachmentKind.document
              ? Icons.description_outlined
              : Icons.image_outlined,
          size: 20,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
    return SizedBox(
      width: width,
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
                    child: CircularProgressIndicator(
                      value: file.sent,
                      strokeWidth: 3,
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

/// Where files are chosen, or dropped where a mouse carries them.
class _Upload extends StatelessWidget {
  const _Upload({
    required this.label,
    required this.hint,
    required this.over,
    required this.onPressed,
  });

  final String label, hint;
  final bool over;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card.outlined(
      color: over ? colors.primaryContainer : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: over ? colors.primary : colors.outlineVariant,
          width: over ? 2 : 1,
        ),
      ),
      child: _Told(
        label: label,
        hint: hint,
        onTap: onPressed,
        child: ListTile(
          // Its sign and its words stand over those of the files.
          contentPadding: const EdgeInsetsDirectional.only(end: 16),
          horizontalTitleGap: 12,
          leading: SizedBox(
            width: _FileMark.width,
            child: Icon(Icons.upload_file, color: colors.primary),
          ),
          title: Text(label, style: TextStyle(color: colors.primary)),
          subtitle: Text(hint),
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
        borderRadius: BorderRadius.circular(12),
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
                  Icon(
                    file.kind == AttachmentKind.document
                        ? Icons.description_outlined
                        : Icons.image_outlined,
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
                            IconButton(
                              tooltip: words.previousImageTooltip,
                              onPressed: controls.previous,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Text(
                              w.fileOf(controls.page + 1, controls.count),
                              style: context.type.labelLarge,
                            ),
                            IconButton(
                              tooltip: words.nextImageTooltip,
                              onPressed: controls.next,
                              icon: const Icon(Icons.chevron_right),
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
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.error,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onRemove(file);
                    },
                    child: Text(w.removeFile),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(w.close),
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

/// The pictures of a talk over the whole window.
void _showPictures(
  BuildContext context,
  List<RawViewerImage> pictures,
  int first,
) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  Widget dressed(Widget child) =>
      themes.wrap(Material(type: MaterialType.transparency, child: child));
  navigator.push(
    RawImageViewerRoute(
      images: pictures,
      initialIndex: first,
      paddingOf: (context, size) {
        final edge = MediaQuery.paddingOf(context);
        final side = size.width >= 700 ? 80.0 : 0.0;
        return EdgeInsets.fromLTRB(
          math.max(side, edge.left),
          edge.top + 72,
          math.max(side, edge.right),
          edge.bottom + 16,
        );
      },
      loadingBuilder: (context, progress) =>
          dressed(CircularProgressIndicator(value: progress)),
      errorBuilder: (context, retry) => dressed(
        IconButton(
          tooltip: context.words.retry,
          onPressed: retry,
          icon: const Icon(Icons.refresh),
        ),
      ),
      layoutBuilder: (context, details, pictures) =>
          dressed(_Pictures(details, pictures)),
    ),
  );
}

class _Pictures extends StatelessWidget {
  const _Pictures(this.details, this.pictures);

  final RawImageViewerDetails details;
  final Widget pictures;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final image = details.image;
    Widget shown(Widget child) => IgnorePointer(
      ignoring: !details.showsControls,
      child: ExcludeFocus(
        excluding: !details.showsControls,
        child: AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: context.still ? Duration.zero : Durations.short4,
          child: child,
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: details.presence,
          child: ColoredBox(color: context.colors.surface),
        ),
        pictures,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: shown(
            AppBar(
              automaticallyImplyLeading: false,
              leading: CloseButton(onPressed: details.close),
              // The picture says both to a screen reader.
              title: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (image.title case final title?)
                      Text(title, style: context.type.titleMedium),
                    if (details.count > 1)
                      Text(
                        words.positionLabel(details.index + 1, details.count),
                        style: context.kit.text(context).small,
                      ),
                  ],
                ),
              ),
              actions: [
                if (details.hasMouse) ...[
                  IconButton(
                    tooltip: words.zoomOutTooltip,
                    onPressed: details.zoomOut,
                    icon: const Icon(Icons.zoom_out),
                  ),
                  IconButton(
                    tooltip: words.zoomInTooltip,
                    onPressed: details.zoomIn,
                    icon: const Icon(Icons.zoom_in),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (details.hasMouse && wide && details.count > 1)
          for (final (align, tip, icon, act) in [
            (
              AlignmentDirectional.centerStart,
              words.previousImageTooltip,
              Icons.chevron_left,
              details.previous,
            ),
            (
              AlignmentDirectional.centerEnd,
              words.nextImageTooltip,
              Icons.chevron_right,
              details.next,
            ),
          ])
            Align(
              alignment: align,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: shown(
                  IconButton.filledTonal(
                    tooltip: tip,
                    onPressed: act,
                    icon: Icon(icon),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
