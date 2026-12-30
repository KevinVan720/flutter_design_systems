part of '../stint_hologram.dart';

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
  StudioSign.today: LucideIcons.house,
  StudioSign.tasks: LucideIcons.listChecks,
  StudioSign.projects: LucideIcons.folderKanban,
  StudioSign.time: LucideIcons.clock3,
  StudioSign.chats: LucideIcons.messageCircle,
  StudioSign.settings: LucideIcons.settings2,
  StudioSign.open: LucideIcons.circleDashed,
  StudioSign.light: LucideIcons.sun,
  StudioSign.dark: LucideIcons.moon,
};

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

const _projectSigns = [
  LucideIcons.panelsTopLeft,
  LucideIcons.bookOpen,
  LucideIcons.shapes,
  LucideIcons.signpost,
  LucideIcons.printer,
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

IconData _signOf(BuildContext context, String project) => switch (context.crew
    .signOf(project)) {
  (:final sign, hue: _)? => _newSigns[sign % _newSigns.length],
  null =>
    _projectSigns[math.max(0, everyProject.indexWhere((p) => p.id == project))],
};

/// A teammate in a round pane. It is lit while an agent is at work.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = context.holo, c = theme.colors, crew = context.crew;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    // Beside what was said the face says who, not what goes on now.
    final work =
        sign != null &&
        crew.stateOf(who) == RawWorkState.working &&
        !_Quiet.of(context) &&
        context.findAncestorWidgetOfExactType<TalkView>() == null;
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: HologramSurface(
          kind: HologramSurfaceKind.control,
          states: {if (work) WidgetState.selected},
          // One stands over another.
          raised: true,
          radius: size / 2,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: sign != null
                  ? Icon(
                      sign,
                      size: size * (size < 26 ? .66 : .52),
                      color: c.ink,
                    )
                  : Text(
                      initialsOf(context.words.avatarName(name)),
                      textScaler: TextScaler.noScaling,
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.caption.copyWith(
                        fontSize: size * .34,
                        height: 1,
                        fontVariations: const [FontVariation.weight(600)],
                        color: c.ink,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What is held goes back a little.
class _Pressed extends StatelessWidget {
  const _Pressed(this.states, {required this.child});

  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: states.contains(WidgetState.pressed) ? .985 : 1,
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 90),
    child: child,
  );
}

/// The switch between a page's views, in a tray as every switch here.
class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.label,
    required this.open,
    required this.onChanged,
    required this.wide,
    required this.names,
    this.badges = const {},
  });

  final String label;
  final int open;
  final ValueChanged<int> onChanged;
  final bool wide;
  final List<String> names;

  /// How much is new or waits in some of them, and the same in words.
  final Map<int, (int, String)> badges;

  /// Beside the name in each.
  static const side = 16.0;

  /// The light of a name in [states], or null for the look's own. Where the
  /// theme leaves the tray's frame in brackets the name has its light alone:
  /// brackets of its own would stand doubled in the frame's.
  static HologramLight? _light(
    HologramThemeData theme,
    Set<WidgetState> states,
    double radius,
  ) {
    final line = theme.effects.outline;
    if (line >= 1) return null;
    final light = HologramLight.of(
      HologramSurfaceKind.segment,
      states,
      colors: theme.colors,
      effects: theme.effects,
      radius: radius,
    );
    return light.copyWith(
      edge: light.edge * line,
      bloom: light.bloom * line,
      outline: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.holo, c = theme.colors;
    // As the switch between the board and the list.
    final high = context.isPhone ? 44.0 : 40.0;
    Widget tab(int i) => RawTabGroupTab<int>(
      value: i,
      builder: (context, states, _) {
        final here =
            i == open ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        // Under a mouse only the name lights.
        final lit = {
          ...states.difference(const {WidgetState.hovered}),
          if (i == open) WidgetState.selected,
        };
        final radius = theme.corner(8);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: _Pressed(
            states,
            child: HologramSurface(
              kind: HologramSurfaceKind.segment,
              states: lit,
              light: _light(theme, lit, radius),
              radius: radius,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: high - 6),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: wide ? 4 : side),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              names[i],
                              semanticsLabel: switch (badges[i]) {
                                (_, final said) => '${names[i]}, $said',
                                null => null,
                              },
                              maxLines: 1,
                              softWrap: false,
                              style: theme.textTheme.label.copyWith(
                                color: here ? c.ink : c.inkMuted,
                              ),
                            ),
                          ),
                        ),
                        if (badges[i] case (final count, _))
                          ExcludeSemantics(child: _Count(count)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    return HologramSurface(
      kind: HologramSurfaceKind.control,
      radius: theme.corner(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: RawTabGroup<int>(
          groupValue: open,
          onChanged: onChanged,
          semanticLabel: label,
          child: Row(
            mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (final (i, _) in names.indexed)
                wide ? Expanded(child: tab(i)) : Flexible(child: tab(i)),
            ],
          ),
        ),
      ),
    );
  }
}

/// How much is new or waits.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.label = ''});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) => count == 0
      ? const SizedBox.shrink()
      : HologramBadge(
          label: context.words.number(count),
          semanticLabel: label,
          tone: HologramTone.info,
        );
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _Key extends StatelessWidget {
  const _Key(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.raised = false,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// How far the room round a plain sign runs past it.
  static const inset = 10.0;

  /// In an outline of its own, for what a page is for.
  final bool raised;

  @override
  Widget build(BuildContext context) => HologramTooltip(
    message: hint ?? label,
    child: HologramIconButton(
      icon: Icon(icon),
      semanticLabel: label,
      outlined: raised,
      onPressed: onPressed,
    ),
  );
}

/// A plain sign that ends a line: it ends where the words under it do, not the
/// room round it that takes the press.
class _AtEnd extends StatelessWidget {
  const _AtEnd({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(
      Directionality.of(context) == TextDirection.ltr
          ? _Key.inset
          : -_Key.inset,
      0,
    ),
    child: child,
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
        spacing: 12,
        children: [
          for (final (name, value, onPressed) in terms)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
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
                        : HologramLink(Text(value), onPressed: onPressed),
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
    final c = context.holo.colors, quiet = context.kit.text(context).quiet;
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
            final ink = near ? c.ink : c.inkMuted;
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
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

/// One of Stint's pages: its bar and what is on it, on the wall, in the
/// middle of a wide window.
class _Page extends StatelessWidget {
  const _Page({
    required this.bar,
    this.scroll = true,
    this.bleeds = false,
    this.footer,
    required this.body,
  });

  final Widget bar;
  final bool scroll;

  /// Whether the [body] keeps the page's margins itself.
  final bool bleeds;
  final Widget? footer;
  final Widget body;

  /// As wide as what is on a page gets.
  static const widest = 1080.0;

  static double marginOf(BuildContext context) =>
      switch (MediaQuery.sizeOf(context).width) {
        < 600 => 20,
        < 1040 => 28,
        _ => 40,
      };

  @override
  Widget build(BuildContext context) {
    final margin = marginOf(context), media = MediaQuery.of(context);
    final side = EdgeInsets.symmetric(horizontal: margin);
    Widget held(Widget child) => Align(
      alignment: Alignment.topCenter,
      heightFactor: scroll ? 1 : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widest + 2 * margin),
        child: child,
      ),
    );
    return Column(
      verticalDirection: VerticalDirection.up,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (footer case final footer?)
          SafeArea(
            top: false,
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widest + 2 * margin),
                child: Padding(
                  padding: side.copyWith(top: 12, bottom: 20),
                  child: SizedBox(width: double.infinity, child: footer),
                ),
              ),
            ),
          ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: _Fades(
              foot: context.isPhone,
              child: scroll
                  ? StandsAtItsEnd(
                      child: SingleChildScrollView(
                        key: context.scrollKey,
                        child: InsidePage(
                          child: held(
                            StintRoom(
                              padding: side.copyWith(
                                top: 22,
                                bottom: 56 + media.padding.bottom,
                              ),
                              child: body,
                            ),
                          ),
                        ),
                      ),
                    )
                  : held(
                      bleeds
                          ? body
                          : StintRoom(
                              padding: side.copyWith(top: 22),
                              child: body,
                            ),
                    ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: widest + 2 * margin),
              child: bar,
            ),
          ),
        ),
      ],
    );
  }
}

/// What scrolls goes out in the dark of the room, not at an edge.
class _Fades extends StatelessWidget {
  const _Fades({this.foot = false, required this.child});

  /// Whether it goes out at its foot too.
  final bool foot;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ground = context.holo.colors.room;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        for (final top in [true, if (foot) false])
          Positioned(
            left: 0,
            right: 0,
            top: top ? 0 : null,
            bottom: top ? null : 0,
            height: 20,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                    end: top ? Alignment.bottomCenter : Alignment.topCenter,
                    colors: [ground, ground.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The bar over a page: its name, the way back before it and what can be done
/// after it.
class _Bar extends StatelessWidget {
  const _Bar({
    this.mark,
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
    this.under,
  });

  final Widget? mark;
  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The switch between the page's views.
  final Widget? under;

  static const height = 72.0;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), phone = context.isPhone;
    final margin = _Page.marginOf(context);
    // A sign without a ground ends where the page does, not the room round it.
    // What opens a menu is one, too; what has words has a ground.
    final plain = switch (acts.lastOrNull) {
      _Key(:final raised) => !raised,
      final last => last is Builder,
    };
    final name = StintTitle(
      title,
      style: context.holo.textTheme.headline.copyWith(
        fontSize: phone ? 22 : 28,
        height: 1.25,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: margin - (back == null ? 0 : _Key.inset),
            end: margin - (plain ? _Key.inset : 0),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: height),
            child: Row(
              spacing: 12,
              children: [
                if (back case final back?)
                  _Key(
                    LucideIcons.arrowLeftDir,
                    label: RawWidgetsLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: back,
                  ),
                if (!phone) ?mark,
                Expanded(
                  child: facts == null || largeText(context)
                      ? name
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            name,
                            Text(
                              facts!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.quiet,
                            ),
                          ],
                        ),
                ),
                ...acts,
              ],
            ),
          ),
        ),
        if (under case final under?)
          Padding(
            // On the line of the switch between the board and the list.
            padding: phone
                ? EdgeInsets.fromLTRB(margin, 0, margin, 6)
                : EdgeInsets.fromLTRB(margin, 22, margin, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: phone
                  ? SizedBox(width: double.infinity, child: under)
                  : under,
            ),
          ),
      ],
    );
  }
}

/// A talk over its field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final margin = _Page.marginOf(context);
    final foot = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _Fades(foot: true, child: talk)),
        WithKeyboard(
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              4,
              margin,
              math.max(0, foot - keyboard) + 20,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// The field one writes in, a well for the words, and beside it the button
/// that sends, or listens while there are no words.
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
    final field = HologramTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      semanticLabel: hint,
      minLines: 1,
      maxLines: 6,
    );
    return FieldAndButton(
      spacing: 10,
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : HologramMentions(triggers: triggers, child: field),
      ),
      button: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final empty = controller.text.trim().isEmpty;
          return empty && onVoice != null
              ? _Key(
                  LucideIcons.mic,
                  label: w.speak,
                  raised: true,
                  onPressed: onVoice,
                )
              : HologramTooltip(
                  message: w.send,
                  child: HologramIconButton(
                    icon: const Icon(LucideIcons.arrowUp),
                    semanticLabel: w.send,
                    outlined: true,
                    selected: !empty,
                    onPressed: empty ? null : _send,
                  ),
                );
        },
      ),
    );
  }
}

/// [child], which comes up when it [isNew].
class _Appears extends StatelessWidget {
  const _Appears({required this.isNew, required this.child});

  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: isNew ? 0 : 1, end: 1),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
    builder: (context, v, child) => Opacity(opacity: v, child: child),
    child: child,
  );
}
