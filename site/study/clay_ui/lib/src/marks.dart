part of '../stint_clay.dart';

const _signs = {
  StudioSign.add: LucideIcons.plus,
  StudioSign.back: LucideIcons.arrowLeftDir,
  StudioSign.close: LucideIcons.x,
  StudioSign.check: LucideIcons.check,
  StudioSign.again: LucideIcons.rotateCcw,
  StudioSign.more: LucideIcons.ellipsis,
  StudioSign.edit: LucideIcons.pencil,
  StudioSign.delete: LucideIcons.trash2,
  StudioSign.move: LucideIcons.folderInput,
  StudioSign.complete: LucideIcons.circleCheck,
  StudioSign.selectSeveral: LucideIcons.listChecks,
  StudioSign.picked: LucideIcons.squareCheck,
  StudioSign.notPicked: LucideIcons.square,
  StudioSign.filters: LucideIcons.listFilter,
  StudioSign.play: LucideIcons.play,
  StudioSign.pause: LucideIcons.pause,
  StudioSign.printer: LucideIcons.printer,
  StudioSign.tour: LucideIcons.signpost,
  StudioSign.chat: LucideIcons.messageCircle,
  StudioSign.project: LucideIcons.folderPlus,
  StudioSign.task: LucideIcons.listPlus,
  StudioSign.entry: LucideIcons.clock3,
  StudioSign.write: LucideIcons.squarePen,
  StudioSign.talks: LucideIcons.messagesSquare,
  StudioSign.folder: LucideIcons.folder,
  StudioSign.text: LucideIcons.fileText,
  StudioSign.map: LucideIcons.map,
  StudioSign.picture: LucideIcons.image,
  StudioSign.sheet: LucideIcons.fileSpreadsheet,
  StudioSign.today: LucideIcons.sun,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folderKanban,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messageCircle,
  StudioSign.settings: LucideIcons.settings2,
  StudioSign.open: LucideIcons.circleDashed,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

/// The clay each teammate is made of.
const _clayOf = <String, ClayTint>{
  'maya': ClayTint.peach,
  'sam': ClayTint.butter,
  'noor': ClayTint.lilac,
  'inez': ClayTint.mint,
  'leo': ClayTint.rose,
  'quill': ClayTint.lilac,
  'tally': ClayTint.sky,
  'pin': ClayTint.butter,
};

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// Each project's sign and its clay.
const _projectMarks = [
  (LucideIcons.panelsTopLeft, ClayTint.sky),
  (LucideIcons.bookOpen, ClayTint.mint),
  (LucideIcons.shapes, ClayTint.butter),
  (LucideIcons.signpost, ClayTint.lilac),
  (LucideIcons.printer, ClayTint.rose),
];

/// The signs a new project can have.
const _newSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

(IconData, ClayTint) _markOf(BuildContext context, String project) =>
    switch (context.crew.signOf(project)) {
      (:final sign, :final hue)? => (
        _newSigns[sign % _newSigns.length],
        ClayTint.values[hue % ClayTint.values.length],
      ),
      null =>
        _projectMarks[math.max(
          0,
          everyProject.indexWhere((p) => p.id == project),
        )],
    };

/// A teammate, moulded: a person is a ball with their initials, an agent a
/// block with its sign.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.clayTheme.colors;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    if (sign == null) {
      return ClayAvatar(
        name: context.words.avatarName(name),
        size: size,
        tint: _clayOf[who],
      );
    }
    final fill = c.tint(_clayOf[who]!);
    return Semantics(
      image: true,
      label: name,
      child: SizedBox.square(
        dimension: size,
        child: ClaySurface(
          decoration: ClaySurfaceDecoration.raised(
            c,
            color: fill,
            radius: context.cornerOf(size * .3),
          ),
          child: Center(
            child: Icon(sign, size: size * .52, color: c.onColor(fill)),
          ),
        ),
      ),
    );
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _Key extends StatelessWidget {
  const _Key(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.plain = false,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// How far the room round a plain sign runs past it.
  static const inset = 10.0;

  /// That room, the same for a finger and a pointer.
  static const _slot = ClayStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(40)),
    tapTargetSize: Size.square(40),
  );

  /// On a piece of clay it is its sign alone until a pointer comes.
  final bool plain;

  @override
  Widget build(BuildContext context) => ClayTooltip(
    message: hint ?? label,
    child: plain
        ? ClayIconButton.plain(
            style: _slot,
            tooltip: label,
            icon: Icon(icon),
            onPressed: onPressed,
          )
        : ClayIconButton(
            tooltip: label,
            icon: Icon(icon),
            onPressed: onPressed,
          ),
  );
}

/// A field that starts with [value].
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ClaySpacing.medium,
        children: [
          for (final (name, value, onPressed) in terms)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ClaySpacing.medium,
              children: [
                SizedBox(
                  width: box.maxWidth * .36,
                  child: Text(name, style: text.quiet),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: onPressed == null
                        ? Text(value, style: text.reading)
                        : ClayLink(Text(value), onPressed: onPressed),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.clayTheme.colors, quiet = context.kit.text(context).quiet;
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: RawButton(
          onPressed: onPressed,
          semanticLabel: label,
          excludeSemantics: true,
          builder: (context, states, _) {
            final near =
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.focused);
            final ink = near ? c.text : c.textSecondary;
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ClaySpacing.tight,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  AnimatedRotation(
                    turns: !open
                        ? 0
                        : Directionality.of(context) == TextDirection.ltr
                        ? .25
                        : -.25,
                    duration: rawReduceMotionOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 150),
                    child: Icon(
                      LucideIcons.chevronRightDir,
                      size: 16,
                      color: ink,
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

/// One of Stint's pages on Clay's screen: in a wide window in the middle of its
/// room, its bar and its foot with it.
class _Page extends StatelessWidget {
  const _Page({
    this.topBar,
    this.scroll = true,
    this.bleeds = false,
    this.footer,
    required this.body,
  });

  final Widget? topBar;
  final bool scroll;

  /// Whether the [body] keeps the page's margins itself.
  final bool bleeds;
  final Widget? footer;
  final Widget body;

  static double marginOf(BuildContext context) =>
      ClaySpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) {
    final margin = marginOf(context);
    // The bar stays the one it is as a view that scrolls takes the place of one
    // that doesn't: the light of its switch goes from name to name.
    final topBar = KeyedSubtree(
      key: GlobalObjectKey(context),
      child: this.topBar ?? const SizedBox.shrink(),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // As wide as the page: a button there, or the field for a comment.
        final foot = footer == null
            ? null
            : SizedBox(
                width: math.min(
                  box.maxWidth - 2 * margin,
                  ClayMetrics.pageWidth,
                ),
                child: footer,
              );
        if (scroll) {
          return StandsAtItsEnd(
            child: KeyedSubtree(
              key: context.scrollKey,
              child: ClayScreen(
                topBar: InsidePage(child: topBar),
                footer: foot,
                body: InsidePage(child: body),
              ),
            ),
          );
        }
        return ClayScreen(
          topBar: topBar,
          footer: foot,
          scroll: false,
          fullBleed: true,
          body: Builder(
            builder: (context) {
              final media = MediaQuery.of(context);
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ClayMetrics.pageWidth + 2 * margin,
                  ),
                  child: bleeds
                      ? body
                      // What scrolls in the page goes on under a phone's dock.
                      : MediaQuery(
                          data: media.copyWith(
                            padding: media.padding.copyWith(
                              bottom:
                                  media.padding.bottom +
                                  RawShellInsets.of(context),
                            ),
                          ),
                          child: StintRoom(
                            padding: EdgeInsets.fromLTRB(
                              margin,
                              ClaySpacing.small,
                              margin,
                              0,
                            ),
                            child: body,
                          ),
                        ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// The bar over a page: its name, the way back before it and what can be done
/// after it.
Widget _barOf(
  BuildContext context, {
  Widget? mark,
  required String title,
  String? facts,
  VoidCallback? back,
  List<Widget> acts = const [],
  Widget? under,
}) {
  final text = context.kit.text(context);
  final one = StintTitle(
    title,
    style: context.clayTheme.textTheme.headline.copyWith(
      color: context.clayTheme.colors.text,
      fontSize: context.isPhone ? 20 : null,
    ),
  );
  return ClayTopBar(
    onBack: back,
    actions: acts,
    // On the line of the switch between the board and the list.
    bottom: under == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: ClaySpacing.small),
            child: under,
          ),
    title: Row(
      spacing: ClaySpacing.medium,
      children: [
        if (!context.isPhone) ?mark,
        Expanded(
          child: facts == null || barHasOneLine(context)
              ? one
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    one,
                    Text(
                      facts,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.quiet,
                    ),
                  ],
                ),
        ),
      ],
    ),
  );
}

/// The switch between a page's views, in a trough as every switch here.
class _Switch extends StatelessWidget {
  const _Switch({
    super.key,
    required this.open,
    required this.onChanged,
    this.wide,
    required this.tabs,
  });

  final int open;
  final ValueChanged<int> onChanged;
  final bool? wide;
  final List<Widget> tabs;

  static const _inset = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme, corners = theme.shapeScheme.corners;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: ClaySurface(
        decoration: ClaySurfaceDecoration.well(
          theme.colors,
          radius: corners.medium,
        ),
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: ClayTabBar(
            style: ClayStyle(
              // Where round ends are held, the chosen piece nests in its trough.
              shape: corners.fullMaxRadius == null
                  ? null
                  : WidgetStatePropertyAll(
                      corners
                          .copyWith(
                            medium: math.max(0, corners.medium - _inset),
                          )
                          .border(RawCorner.medium),
                    ),
              maximumSize: WidgetStatePropertyAll(
                Size(double.infinity, theme.controlHeight - 2 * _inset),
              ),
              // Four on a phone keep one size of word.
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: ClaySpacing.tight),
              ),
            ),
            expand: wide,
            selectedIndex: open,
            onTap: onChanged,
            tabs: tabs,
          ),
        ),
      ),
    );
  }
}

/// A talk over its field. It runs over the page's margins, so that no piece's
/// shadow is cut, and goes out softly over the field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final ground = context.clayTheme.colors.background;
    final margin = _Page.marginOf(context);
    final dock =
        RawShellInsets.of(context) + MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              talk,
              for (final top in [true, false])
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  top: top ? 0 : null,
                  bottom: top ? null : 0,
                  height: ClaySpacing.regular,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RawLinearGradient(
                          begin: top
                              ? Alignment.bottomCenter
                              : Alignment.topCenter,
                          end: top
                              ? Alignment.topCenter
                              : Alignment.bottomCenter,
                          colors: [ground.withValues(alpha: 0), ground],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        WithKeyboard(
          // Over the dock, or over the keyboard that covers it.
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              0,
              margin,
              math.max(0, dock - keyboard) + ClaySpacing.regular,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// The field one writes in: a hollow in the table, and beside it the ball that
/// sends, or listens while there are no words.
class _WriteField extends StatelessWidget {
  const _WriteField({
    required this.controller,
    this.focusNode,
    required this.hint,
    required this.triggers,
    required this.onSend,
    this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final List<RawMentionTrigger> triggers;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  void _send() {
    final words = controller.text.trim();
    if (words.isEmpty) return;
    controller.clear();
    onSend(words);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final field = ClayTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      semanticLabel: hint,
      minLines: 1,
      maxLines: 6,
    );
    return FieldAndButton(
      spacing: ClaySpacing.small,
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : ClayMentions(triggers: triggers, child: field),
      ),
      button: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final empty = controller.text.trim().isEmpty;
          return empty && onVoice != null
              ? _Key(LucideIcons.mic, label: w.speak, onPressed: onVoice)
              : ClayIconButton.filled(
                  tooltip: w.send,
                  icon: const Icon(LucideIcons.arrowUp),
                  onPressed: empty ? null : _send,
                );
        },
      ),
    );
  }
}

/// [child] itself, to be pressed: a teammate's picture on a task.
class _Pressed extends StatelessWidget {
  const _Pressed(this.label, {required this.onPressed, required this.child});

  final String label;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    // A control of its own on a piece that is one too.
    container: true,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) {
        final c = context.clayTheme.colors;
        final focused = states.contains(WidgetState.focused);
        final still = rawReduceMotionOf(context);
        return RawTapTargetPadding(
          child: AnimatedClaySurface(
            decoration:
                ClaySurfaceDecoration.flat(
                  c,
                  color: c.clay.withValues(alpha: 0),
                  radius: context.corners.fullMaxRadius ?? 100,
                ).copyWith(
                  shadowOpacity: 0,
                  lightOpacity: 0,
                  shadeOpacity: 0,
                  focus: focused ? 1 : 0,
                  focusColor: c.focus,
                ),
            child: AnimatedScale(
              scale: states.contains(WidgetState.pressed) ? .94 : 1,
              duration: still
                  ? Duration.zero
                  : const Duration(milliseconds: 90),
              child: child,
            ),
          ),
        );
      },
    ),
  );
}

/// [child], which comes up out of the table when it [isNew].
class _Appears extends StatelessWidget {
  const _Appears({required this.isNew, required this.child});

  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: isNew ? 0 : 1, end: 1),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    builder: (context, v, child) => Opacity(
      opacity: v,
      child: Transform.scale(
        scale: .97 + .03 * v,
        alignment: AlignmentDirectional.topStart.resolve(
          Directionality.of(context),
        ),
        child: child,
      ),
    ),
    child: child,
  );
}
