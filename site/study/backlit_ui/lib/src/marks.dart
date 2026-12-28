part of '../stint_backlit.dart';

const _signs = {
  StudioSign.add: BacklitIcons.add,
  StudioSign.back: BacklitIcons.back,
  StudioSign.close: BacklitIcons.close,
  StudioSign.check: BacklitIcons.check,
  StudioSign.again: _again,
  StudioSign.more: BacklitIcons.more,
  StudioSign.edit: BacklitIcons.edit,
  StudioSign.delete: BacklitIcons.trash,
  StudioSign.move: _move,
  StudioSign.complete: BacklitIcons.success,
  StudioSign.selectSeveral: _several,
  StudioSign.picked: _picked,
  StudioSign.notPicked: _notPicked,
  StudioSign.filters: _filters,
  StudioSign.play: BacklitIcons.play,
  StudioSign.pause: BacklitIcons.pause,
  StudioSign.printer: _printer,
  StudioSign.tour: _signpost,
  StudioSign.chat: BacklitIcons.chat,
  StudioSign.project: _folderAdd,
  StudioSign.task: _taskAdd,
  StudioSign.entry: BacklitIcons.clock,
  StudioSign.write: BacklitIcons.edit,
  StudioSign.talks: _talks,
  StudioSign.folder: BacklitIcons.folder,
  StudioSign.text: _text,
  StudioSign.map: _map,
  StudioSign.picture: BacklitIcons.picture,
  StudioSign.sheet: _sheet,
  StudioSign.today: BacklitIcons.home,
  StudioSign.tasks: _several,
  StudioSign.projects: BacklitIcons.grid,
  StudioSign.time: BacklitIcons.clock,
  StudioSign.chats: BacklitIcons.chat,
  StudioSign.settings: BacklitIcons.settings,
  StudioSign.open: _open,
  StudioSign.light: _sun,
  StudioSign.dark: _moon,
};

const _agentSigns = {'quill': _feather, 'tally': _tally, 'pin': _pin};

const _projectSigns = [_window, _book, BacklitIcons.grid, _signpost, _printer];

/// The signs a new project can have.
const _newSigns = [
  _leaf,
  _map,
  _camera,
  BacklitIcons.pipette,
  BacklitIcons.star,
  _tree,
  _horn,
  _shop,
];

BacklitIconData _signOf(BuildContext context, String project) => switch (context
    .crew
    .signOf(project)) {
  (:final sign, hue: _)? => _newSigns[sign % _newSigns.length],
  null =>
    _projectSigns[math.max(0, everyProject.indexWhere((p) => p.id == project))],
};

/// A teammate. A lamp burns behind an agent that is at work, and behind anybody
/// where the page tells who is.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final part = context.lit, c = part.colors, crew = context.crew;
    final name = crew.c.personName(who), sign = _agentSigns[who];
    // Beside what was said the face says who, not what goes on now.
    final said =
        _Quiet.of(context) ||
        context.findAncestorWidgetOfExactType<TalkView>() != null;
    final lit =
        _Runs.of(context) ||
        !said && sign != null && crew.stateOf(who) == RawWorkState.working;
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: BacklitSurface(
          effects: part.effects,
          face: BacklitFace(
            fill: c.raised,
            radius: size / 2,
            touch: 0,
            gap: size * .14,
            lamp: lit ? BacklitLamp(power: .3, gap: size * .16) : null,
            edge: lit && part.effects.light == 0 ? c.ink : null,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: sign != null
                  ? BacklitIcon(
                      sign,
                      size: size * (size < 26 ? .66 : .52),
                      color: c.ink,
                    )
                  : Text(
                      initialsOf(context.words.avatarName(name)),
                      textScaler: TextScaler.noScaling,
                      maxLines: 1,
                      softWrap: false,
                      style: part.textTheme.caption.copyWith(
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

/// What is held goes back a little towards the wall.
class _Pressed extends StatelessWidget {
  const _Pressed(this.states, {required this.child});

  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: states.contains(WidgetState.pressed) ? .985 : 1,
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 90),
    child: child,
  );
}

/// The switch between a page's views, in an opening as every switch here. The view
/// that is open is a panel; no lamp burns behind it.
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

  @override
  Widget build(BuildContext context) {
    final theme = context.lit, c = theme.colors;
    Widget tab(int i) => RawTabGroupTab<int>(
      value: i,
      builder: (context, states, _) {
        final here =
            i == open ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _Pressed(
            states,
            child: BacklitSurface(
              // Under a mouse only the name lights.
              states: states.difference(const {WidgetState.hovered}),
              effects: theme.effects,
              face: BacklitFace(
                fill: i == open ? c.raised : c.panel,
                radius: 17,
                touch: 0,
                opacity: i == open || states.contains(WidgetState.focused)
                    ? 1
                    : 0,
                line: states.contains(WidgetState.focused) ? 1 : 0,
                edge: i == open && theme.effects.light == 0 ? c.ink : null,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 34),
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
    return BacklitSurface(
      effects: theme.effects,
      face: BacklitFace.opening(fill: c.open, radius: 21, touch: 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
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
  const _Count(this.count, {this.label = '', this.waits = false});

  final int count;
  final String label;

  /// It asks for Maya: a lamp burns behind it.
  final bool waits;

  @override
  Widget build(BuildContext context) => count == 0
      ? const SizedBox.shrink()
      : BacklitBadge(
          active: waits,
          label: context.words.number(count),
          semanticLabel: label,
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

  final BacklitIconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  /// How far the room round a plain sign runs past it.
  static const inset = 10.0;

  /// That room, the same for a finger and a pointer.
  static const _slot = BacklitStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(40)),
    tapTargetSize: Size.square(40),
  );

  /// On a panel of its own, for what a page is for.
  final bool raised;

  @override
  Widget build(BuildContext context) => BacklitTooltip(
    message: hint ?? label,
    child: raised
        ? BacklitIconButton(
            icon: BacklitIcon(icon),
            semanticLabel: label,
            onPressed: onPressed,
          )
        : BacklitIconButton.plain(
            style: _slot,
            icon: BacklitIcon(icon),
            semanticLabel: label,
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

/// The style of a field with a button beside it: as high as the button, which
/// for a pointer is less than a field.
BacklitStyle? _beside(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch
    ? null
    : const BacklitStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, 42)),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(16, 10, 8, 10),
        ),
      );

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
                        : BacklitLink(onPressed: onPressed, child: Text(value)),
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
    final c = context.lit.colors, quiet = context.kit.text(context).quiet;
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
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 150),
                    child: BacklitIcon(
                      BacklitIcons.chevronEnd,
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
    // The bar is painted over the page: the light behind its keys falls on it.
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
                  ? SingleChildScrollView(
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

/// What scrolls goes out in the wall, not at an edge.
class _Fades extends StatelessWidget {
  const _Fades({this.foot = false, required this.child});

  /// Whether it goes out at its foot too.
  final bool foot;
  final Widget child;

  static const _over = 40.0;

  @override
  Widget build(BuildContext context) {
    final ground = context.lit.colors.wall;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        // The light ends softly under the bar, and at the sides goes on past the
        // window's edge.
        Positioned(
          left: -_over,
          right: -_over,
          top: 0,
          bottom: 0,
          child: BacklitWall(
            isPainted: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _over),
              child: child,
            ),
          ),
        ),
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
      style: context.lit.textTheme.headline.copyWith(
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
                    BacklitIcons.back,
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

/// The field one writes in, an opening in the wall, and beside it the button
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
    final field = BacklitTextField(
      style: _beside(context),
      controller: controller,
      focusNode: focusNode,
      hintText: hint,
      semanticLabel: hint,
      minLines: 1,
      maxLines: 6,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 10,
      children: [
        Expanded(
          child: RawEnterToSend(
            controller: controller,
            onSend: _send,
            child: triggers.isEmpty
                ? field
                : BacklitMentions(triggers: triggers, child: field),
          ),
        ),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final empty = controller.text.trim().isEmpty;
            return empty && onVoice != null
                ? _Key(
                    BacklitIcons.microphone,
                    label: w.speak,
                    raised: true,
                    onPressed: onVoice,
                  )
                : BacklitTooltip(
                    message: w.send,
                    child: BacklitIconButton.primary(
                      icon: const BacklitIcon(BacklitIcons.arrowUp),
                      semanticLabel: w.send,
                      onPressed: empty ? null : _send,
                    ),
                  );
          },
        ),
      ],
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
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
    builder: (context, v, child) => Opacity(opacity: v, child: child),
    child: child,
  );
}
