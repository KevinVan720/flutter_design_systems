part of '../stint_liquid_glass_design.dart';

/// A file's picture fitted in a square, as Quick Look's list of files shows them; a file it can't show, its kind's symbol. On its way, how far
/// it has got.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 37,
    child: file.uploading
        ? Center(
            child: SizedBox.square(dimension: 26, child: CustomPaint(painter: _Going(file.sent, _Ink.fill.at(context), _Ink.accent(context)))),
          )
        : AttachmentPicture(
            file,
            fit: BoxFit.contain,
            fallback: Icon(file.kind == AttachmentKind.picture ? CupertinoIcons.photo : CupertinoIcons.doc, size: 30, color: _Ink.secondary.at(context)),
          ),
  );
}

/// How far something has got, round a ring.
class _Going extends CustomPainter {
  const _Going(this.share, this.track, this.ink);

  final double share;
  final Color track, ink;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(1.5), line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(ring, 0, 2 * math.pi, false, line..color = track)
      ..drawArc(ring, -math.pi / 2, 2 * math.pi * share.clamp(0, 1), false, line..color = ink);
  }

  @override
  bool shouldRepaint(_Going old) => old.share != share || old.ink != ink || old.track != track;
}

/// The place to add files: a row of the list on a phone, elsewhere where they can be let go too.
class _Upload extends StatelessWidget implements _Bleeds {
  const _Upload({required this.label, required this.hint, required this.takesDrops, required this.over, required this.onPressed});

  final String label, hint;
  final bool takesDrops, over;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    if (takesDrops) {
      return Padding(
        // From where the words over it begin to where the lines end.
        padding: EdgeInsets.symmetric(horizontal: _inset(context).left, vertical: 12),
        child: GlassFileDrop(onChoose: onPressed, dragging: over, label: Text(w.dropFiles), buttonLabel: Text(w.addFiles)),
      );
    }
    return GlassListRow(
      leading: Icon(CupertinoIcons.paperclip, color: _Ink.accent(context)),
      title: Text(w.addFiles),
      subtitle: Text(hint),
      role: GlassRowRole.action,
      onTap: onPressed,
    );
  }
}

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
  static String _pathOf(ProjectFile file) => '${file.folder.$1}/${file.name.$1}';

  late final byPath = {for (final file in widget.files) _pathOf(file): file};
  late final folders = {for (final file in widget.files) file.folder.$1: file.folder};
  late final tree =
      RawTreeController<String>(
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
    return GlassTree<String>(
      semanticLabel: w.files,
      controller: tree,
      labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
      iconOf: (node) => context.kit.sign(switch (byPath[node]) {
        final file? => fileSign(file.kind),
        null => StudioSign.folder,
      }),
    );
  }
}

/// Opens [files] over the whole window as Quick Look opens: up from the foot, or with Reduce Motion fading in.
void _view(BuildContext context, List<Attachment> files, int first, {required ValueChanged<Attachment> onRemove}) {
  final c = context.crew.c, calm = rawReduceMotionOf(context);
  Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      fullscreenDialog: true,
      transitionDuration: Duration(milliseconds: calm ? 100 : 450),
      reverseTransitionDuration: Duration(milliseconds: calm ? 100 : 350),
      pageBuilder: (_, _, _) => _Viewer(c: c, files: files, start: first, onRemove: onRemove),
      transitionsBuilder: (context, animation, _, child) => calm
          ? FadeTransition(opacity: animation, child: child)
          : SlideTransition(
              position: Tween(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic)),
              child: child,
            ),
    ),
  );
}

/// A task's files one at a time, as Quick Look shows them over the whole window, on a phone and on a wide window alike: the page's ground under the file, white or black in the dark; a bar over it with Close at its start and the file's name;
/// keys at its foot. A tap on a picture takes the bars away and leaves it on black, as Quick Look's does, and another brings them back. A
/// file it can't show stands as its name, its kind and its size in the middle (22 bold, then lines of 15 in the grey, 20 apart).
class _Viewer extends StatefulWidget {
  const _Viewer({required this.c, required this.files, required this.start, required this.onRemove});

  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.start);

  // The bars put away by a tap on a picture, and the system's bars with them: Quick Look hides the status bar too.
  bool bare = false;

  void _bare(bool to) {
    setState(() => bare = to);
    SystemChrome.setEnabledSystemUIMode(to ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  @override
  void dispose() {
    if (bare) SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    pager.dispose();
    super.dispose();
  }

  // A file's name as Quick Look titles it, without its extension: its kind is said apart.
  static String _stem(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  Widget _slide(Attachment a, StintWords w) {
    final muted = TextStyle(fontSize: 15, height: 20 / 15, color: _Ink.secondary.at(context));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: a.picture == null ? null : () => _bare(!bare),
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _stem(w.text(a.name)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text('${fileType(a)}${w.dot}${w.noPreview}', textAlign: TextAlign.center, style: muted),
                Text(w.fileSize(a.size), textAlign: TextAlign.center, style: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files;
    final wide = MediaQuery.sizeOf(context).shortestSide >= 600;
    final fade = Duration(milliseconds: rawReduceMotionOf(context) ? 0 : 250);
    void close() => Navigator.pop(context);
    // Escape closes it: round the keys' own focus, so that it is heard wherever the focus is in the viewer.
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: ViewerKeys(
        pager: pager,
        count: files.length,
        child: ListenableBuilder(
          listenable: pager,
          builder: (context, _) {
            final i = pager.page.clamp(0, files.length - 1), a = files[i];
            void remove() {
              close();
              widget.onRemove(a);
            }

            Widget chrome(Widget bar) => IgnorePointer(
              ignoring: bare,
              child: AnimatedOpacity(opacity: bare ? 0 : 1, duration: fade, child: bar),
            );
            return AnimatedContainer(
              duration: fade,
              color: bare || _dark(context) ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
              child: Stack(
                children: [
                  // On a wide window a picture fills the height, so while the bars show it keeps between them, clear of the words in the bar,
                  // and takes the whole window when they go. On a phone it is as wide as the screen and stands between them already.
                  Positioned.fill(
                    child: AnimatedPadding(
                      duration: fade,
                      curve: Curves.easeOutCubic,
                      padding: wide && !bare
                          ? EdgeInsets.only(
                              // The bars are 44 high, a Mac's glass of 36 in their middle, and lie on the safe area's edges or 10 from the window's.
                              top: math.max(GlassNavigationBar.topOf(context), 10) + 44 + 8,
                              bottom: 44 + math.max(MediaQuery.paddingOf(context).bottom, 10) + 8,
                            )
                          : EdgeInsets.zero,
                      child: RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        slideLabel: (i, n) => w.fileOf(i + 1, n),
                        itemBuilder: (_, i) => _slide(files[i], w),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: chrome(
                      // Nothing scrolls under it, so no edge effect.
                      GlassNavigationBar(
                        scrollEdge: false,
                        title: Text(_stem(w.text(a.name))),
                        subtitle: Text(w.metaLine([w.fileSize(a.size), w.addedBy(c.personName(a.person), a.at, c.repository.now())])),
                        leading: [
                          GlassButtonGroup(
                            items: [GlassBarItem(icon: const Icon(CupertinoIcons.xmark), semanticLabel: w.close, onPressed: close)],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: chrome(
                      GlassToolbar(
                        semanticLabel: w.actions,
                        children: [
                          // A wide window's keys to the file before and after, and where it is among them.
                          if (wide && files.length > 1) ...[
                            GlassButtonGroup(
                              items: [
                                GlassBarItem(
                                  icon: const Icon(CupertinoIcons.left_chevron),
                                  semanticLabel: w.previousFile,
                                  onPressed: i > 0 ? () => pager.animateToPage(i - 1) : null,
                                ),
                                GlassBarItem(
                                  icon: const Icon(CupertinoIcons.right_chevron),
                                  semanticLabel: w.nextFile,
                                  onPressed: i < files.length - 1 ? () => pager.animateToPage(i + 1) : null,
                                ),
                              ],
                            ),
                            const GlassBarSpacer(),
                            Text(w.fileOf(i + 1, files.length), style: context.kit.text(context).row),
                          ],
                          const GlassBarSpacer(),
                          GlassButtonGroup(
                            items: [
                              GlassBarItem(
                                icon: Icon(CupertinoIcons.trash, color: _Ink.red.at(context)),
                                semanticLabel: w.removeFile,
                                onPressed: remove,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
