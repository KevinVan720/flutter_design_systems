part of '../stint_civic.dart';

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

/// The shade a teammate's hours are drawn in, from the colour of an action to
/// nearly the page's.
Color _shadeOf(BuildContext context, String? who, [int i = 0]) {
  final t = context.civicTheme;
  const shades = [0.0, .5, .25, .75, .38, .85, .12, .62];
  final at = who == null ? i : math.max(0, everybody.indexOf(who));
  return Color.lerp(t.action, t.background, shades[at % shades.length])!;
}

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// Each project's sign.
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

/// A project's sign.
IconData _signOf(BuildContext context, String project) => switch (context.crew
    .signOf(project)) {
  (:final sign, hue: _)? => _newSigns[sign % _newSigns.length],
  null =>
    _projectSigns[math.max(0, everyProject.indexWhere((p) => p.id == project)) %
        _projectSigns.length],
};

/// A project's sign on a tint of the action's colour, or an agent's on the
/// colour itself.
class _Tile extends StatelessWidget {
  const _Tile({required this.size, this.solid = false, required this.child});

  final double size;
  final bool solid;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: solid ? t.action : t.secondaryFill,
          shape: t.shapeScheme.corners.border(RawCorner.small),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: solid ? t.onAction : t.onSecondary),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// A teammate: a person is their initials, an agent its sign.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), sign = _agentSigns[who];
    return sign == null
        ? CivicAvatar(name: context.words.avatarName(name), size: size)
        : Semantics(
            image: true,
            label: name,
            child: _Tile(
              size: size,
              solid: true,
              child: Icon(sign, size: size * .56),
            ),
          );
  }
}

/// How much there is to do or to read, at a row's end.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.waits = false, required this.label});

  final int count;

  /// Whether it waits for Maya.
  final bool waits;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme, text = context.kit.text(context);
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return Semantics(
      label: label.isEmpty ? null : label,
      excludeSemantics: true,
      child: Container(
        height: 24 * scale,
        constraints: BoxConstraints(minWidth: 24 * scale),
        padding: const EdgeInsets.symmetric(horizontal: 7),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: waits ? t.action : t.secondaryFill,
          shape: t.shapeScheme.corners.border(RawCorner.full),
        ),
        child: Text(
          context.words.number(count),
          maxLines: 1,
          textScaler: TextScaler.linear(scale),
          style: text.heading.copyWith(
            height: 1.1,
            color: waits ? t.onAction : t.onSecondary,
          ),
        ),
      ),
    );
  }
}

/// The type of a link in a line of small words: as large as they are.
TextStyle _linkOf(BuildContext context) => context.kit
    .text(context)
    .reading
    .copyWith(color: context.civicTheme.action);

/// A link among words that are none: the room under it for its line and its
/// focus lifts it, and here it stands on their line.
class _InLine extends StatelessWidget {
  const _InLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 4), child: child);
}

/// Words that open what they name: Civic underlines them.
class _LinkWords extends StatelessWidget {
  const _LinkWords(this.words, {this.style});

  final String words;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return CivicUnderlined(
      style: (style ?? context.kit.text(context).row).copyWith(
        color: t.action,
        decoration: TextDecoration.underline,
        decorationColor: t.action,
        decorationThickness: t.underline.thickness,
      ),
      child: Text(words),
    );
  }
}

/// Round what can be done in the band over a page, which has no room for a
/// button's face: its words stand on the band, as Stint's own do.
class _OnBand extends InheritedWidget {
  const _OnBand({required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_OnBand>() != null;

  @override
  bool updateShouldNotify(_OnBand old) => false;
}

/// A button. The one that finishes is filled, the others are tinted, and one
/// that only leads on or takes back is a link, as large as the words round it.
class _Act extends StatelessWidget {
  const _Act(
    this.label, {
    required this.onPressed,
    this.act = StudioAct.plain,
    this.sign,
    this.small = false,
    this.wide = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final StudioAct act;
  final Widget? sign;
  final bool small;

  /// Whether it is as wide as what it stands in.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    // The words say it.
    final icon = sign == null ? null : ExcludeSemantics(child: sign);
    if (_OnBand.of(context)) {
      return _BandLink(icon, label, onPressed: onPressed);
    }
    return switch (act) {
      StudioAct.main => CivicButton(
        icon: icon,
        expand: wide,
        onPressed: onPressed,
        child: Text(label),
      ),
      StudioAct.quiet => _InLine(
        child: CivicLink(
          textStyle: small ? _linkOf(context) : null,
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
      _ => CivicButton.secondary(
        icon: icon,
        expand: wide,
        isDestructiveAction: act == StudioAct.danger,
        onPressed: onPressed,
        child: Text(label),
      ),
    };
  }
}

/// A sign that is a button; its words stand beside it under a pointer.
class _Sign extends StatelessWidget {
  const _Sign(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final button = CivicTooltip(
      message: hint ?? label,
      excludeFromSemantics: true,
      child: CivicIconButton(
        icon: Icon(icon),
        semanticLabel: label,
        onPressed: onPressed,
      ),
    );
    return _EndsLine.of(context) ? _AtEnd(child: button) : button;
  }
}

/// Round the last of what can be done with a page: a sign there ends on the
/// page's edge, as a button does.
class _EndsLine extends InheritedWidget {
  const _EndsLine({required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_EndsLine>() != null;

  @override
  bool updateShouldNotify(_EndsLine old) => false;
}

/// A sign at the end of a line: it ends where the words under it do, not the
/// room round it that takes the press.
class _AtEnd extends StatelessWidget {
  const _AtEnd({required this.child});

  /// How far that room runs past the sign.
  static const inset = 12.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(
      Directionality.of(context) == TextDirection.ltr ? inset : -inset,
      0,
    ),
    child: child,
  );
}

/// [child] with Civic's mark of the focus round it while it is [shown]: the
/// yellow ring of a field with its black line within, which is seen on white
/// too. The line lies [out] of the child's edge, or within it.
class _FocusRing extends StatelessWidget {
  const _FocusRing({
    required this.shown,
    this.round = false,
    required this.out,
    required this.child,
  });

  final bool shown, round;
  final double out;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      child,
      Positioned.fill(
        left: -out,
        top: -out,
        right: -out,
        bottom: -out,
        child: IgnorePointer(
          child: CivicWell(
            focused: shown,
            circle: round,
            edge: 0,
            edgeColor: const Color(0x00000000),
            fill: const Color(0x00000000),
          ),
        ),
      ),
    ],
  );
}

/// A row to be pressed, to the sides of its card. Under a pointer it is a
/// little darker; the keyboard's focus is Civic's ring within it.
class _PressRow extends StatelessWidget {
  const _PressRow({
    super.key,
    this.label,
    required this.onPressed,
    this.checked,
    this.expanded,
    this.selected = false,
    this.padding,
    required this.child,
  });

  /// What is heard; null: the words in it.
  final String? label;
  final VoidCallback onPressed;
  final bool? checked, expanded;

  /// Whether what it opens stands beside it, or it is picked.
  final bool selected;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    checked: checked,
    expanded: expanded,
    selected: selected,
    semanticSelected: selected ? true : null,
    semanticLabel: label,
    excludeSemantics: label != null,
    builder: (context, states, _) {
      final t = context.civicTheme;
      return ColoredBox(
        color: selected
            ? t.secondaryFill
            : states.contains(WidgetState.pressed)
            ? t.surface
            : states.contains(WidgetState.hovered)
            ? Color.lerp(t.background, t.surface, .6)!
            : t.background.withValues(alpha: 0),
        child: _FocusRing(
          shown: states.contains(WidgetState.focused),
          out: -CivicMetrics.focusRing,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding:
                  padding ??
                  EdgeInsets.symmetric(
                    horizontal: _inset(context),
                    vertical: CivicSpacing.s12,
                  ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: child,
              ),
            ),
          ),
        ),
      );
    },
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

/// Names and what they are, to look up.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CivicSpacing.s12,
      children: [
        for (final (name, value, onPressed) in terms)
          _Fact(
            name,
            onPressed == null
                ? Text(value)
                : Align(
                    alignment: AlignmentDirectional.topStart,
                    child: CivicLink(
                      textStyle: _linkOf(context),
                      onPressed: onPressed,
                      child: Text(value),
                    ),
                  ),
          ),
      ],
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
    final c = context.civicTheme, quiet = context.kit.text(context).quiet;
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
                states.contains(WidgetState.pressed);
            final focused = states.contains(WidgetState.focused);
            final ink = focused
                ? c.onFocus
                : near
                ? c.textPrimary
                : c.textSecondary;
            return CivicSurface(
              fill: c.focus.withValues(alpha: 0),
              focused: focused,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: CivicSpacing.s4,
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
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The widest a page's content grows, in the middle of a wider window.
const _widest = 1120.0;

/// A row of a list: its mark, its name over what else there is to know, and at
/// its end a figure or a face, and what can be done with it, which is pressed by
/// itself.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    this.leading,
    required this.title,
    this.titleLines = 2,
    this.facts,
    this.factLines = 3,
    this.trailing,
    this.act,
    this.selected = false,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading;
  final String title;
  final int titleLines;
  final String? facts;
  final int factLines;
  final Widget? trailing, act;
  final bool selected;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), inset = _inset(context);
    final name = Text(
      title,
      maxLines: titleLines,
      overflow: TextOverflow.ellipsis,
      style: text.name,
    );
    final words = Row(
      spacing: CivicSpacing.s12,
      children: [
        if (leading case final leading?)
          ExcludeSemantics(
            child: SizedBox(
              width: 36,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: leading,
              ),
            ),
          ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CivicSpacing.s4,
            children: [
              // What a long press does is part of the row, as its words are.
              if (onHold == null)
                name
              else
                Semantics(onLongPress: onHold, child: name),
              if (facts case final facts?)
                Text(
                  facts,
                  maxLines: factLines,
                  overflow: TextOverflow.ellipsis,
                  style: text.quiet,
                ),
            ],
          ),
        ),
        if (trailing case final trailing?)
          DefaultTextStyle.merge(style: text.reading, child: trailing),
        if (act != null) const StintRowSpace(),
      ],
    );
    final padding = EdgeInsets.symmetric(
      horizontal: inset,
      vertical: CivicSpacing.s12,
    );
    final row = switch (onPressed) {
      final press? => _PressRow(
        onPressed: press,
        selected: selected,
        padding: padding,
        child: words,
      ),
      null => MergeSemantics(
        child: Padding(padding: padding, child: words),
      ),
    };
    return StintRow(
      // Its words begin where the card's do.
      reach: _InCard.of(context) ?? false
          ? EdgeInsets.symmetric(horizontal: inset)
          : EdgeInsets.zero,
      row: row,
      control: switch (act) {
        final act? => Padding(
          // A row's dots end where the words over the list do.
          padding: EdgeInsetsDirectional.only(
            end: inset - (act is Row ? _AtEnd.inset : 0),
          ),
          child: act,
        ),
        null => null,
      },
    );
  }
}

/// One of Stint's pages. In a wide window its name stands large at its head,
/// and goes with the page as it scrolls; on a phone and a tablet it stands in
/// the band over it.
class _Page extends StatelessWidget {
  const _Page({
    this.mark,
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
    this.under,
    this.scroll = true,
    this.bleeds = false,
    this.footer,
    required this.body,
  });

  /// Whose the page is, before its name.
  final Widget? mark;
  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The page's views, under its name.
  final Widget? under;
  final bool scroll;

  /// Whether the [body] keeps the page's margins itself.
  final bool bleeds;
  final Widget? footer;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final wide = context.desk.beside,
        margin = context.kit.margins(context).left;
    final pad = MediaQuery.paddingOf(context);
    Widget held(Widget child) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _widest + 2 * margin),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
    final head = !wide
        ? null
        : StintRoom(
            padding: EdgeInsets.fromLTRB(
              margin,
              back == null ? CivicSpacing.s32 : CivicSpacing.s16,
              margin,
              0,
            ),
            child: _head(context),
          );
    final below = under == null
        ? null
        : Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              wide ? CivicSpacing.s16 : CivicSpacing.s8,
              margin,
              0,
            ),
            // The switch between the views stays the one it is where one of them
            // scrolls with its head and the other under it, so that its line
            // goes from name to name.
            child: KeyedSubtree(key: GlobalObjectKey(context), child: under!),
          );
    final body = bleeds
        ? this.body
        : StintRoom(
            padding: EdgeInsets.fromLTRB(
              margin,
              wide ? CivicSpacing.s32 : CivicSpacing.s16,
              margin,
              0,
            ),
            child: this.body,
          );
    return ColoredBox(
      color: context.civicTheme.scaffoldBackground,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wide) _band(context),
            if (!scroll) ...[
              if (head != null) held(head),
              if (below != null) held(below),
              Expanded(child: _middle(body, margin)),
            ] else
              Expanded(
                child: StandsAtItsEnd(
                  child: SingleChildScrollView(
                    key: context.scrollKey,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: InsidePage(
                      child: held(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ?head,
                            ?below,
                            body,
                            SizedBox(
                              height:
                                  CivicSpacing.s48 +
                                  (footer == null ? pad.bottom : 0),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (footer case final footer?)
              RawToasterKeepClear(
                child: ColoredBox(
                  color: context.civicTheme.background,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Rule(),
                      held(
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            margin,
                            CivicSpacing.s12,
                            margin,
                            CivicSpacing.s12 + pad.bottom,
                          ),
                          child: footer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _middle(Widget body, double margin) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: _widest + 2 * margin),
      child: SizedBox.expand(child: body),
    ),
  );

  Widget _band(BuildContext context) {
    final text = context.kit.text(context);
    final onBand = _onBandOf(context);
    final name = StintTitle(title, style: text.name.copyWith(color: onBand));
    return StintUnderSigns(
      ground: _bandOf(context),
      child: CivicTopBar(
        leading: back == null
            ? null
            : CivicTopBar.backButton(context, onPressed: back!),
        title: Semantics(
          header: true,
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
                      style: text.quiet.copyWith(
                        height: 1.2,
                        color: onBand.withValues(alpha: .85),
                      ),
                    ),
                  ],
                ),
        ),
        actions: [for (final act in acts) _OnBand(child: act)],
      ),
    );
  }

  Widget _head(BuildContext context) {
    final text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (back != null) ...[
          CivicBackLink(onPressed: back!),
          const SizedBox(height: CivicSpacing.s8),
        ],
        // Enlarged, what can be done stands under the name.
        RawBesideOrUnder(
          spacing: CivicSpacing.s16,
          underSpacing: CivicSpacing.s12,
          end: acts.isEmpty
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: CivicSpacing.s16,
                  children: [
                    for (final (i, act) in acts.indexed)
                      i == acts.length - 1 ? _EndsLine(child: act) : act,
                  ],
                ),
          child: Row(
            spacing: CivicSpacing.s16,
            children: [
              ?mark,
              Expanded(
                child: Semantics(
                  header: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.civicText.headingXL),
                      if (facts case final facts?)
                        Text(facts, style: text.quiet),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The colour of the band over a page.
Color _bandOf(BuildContext context) {
  final t = context.civicTheme;
  return t.topBarStyle?.backgroundColor?.resolve(const {}) ??
      CivicTopBar.bandOf(t);
}

/// The ink of the words on the band.
Color _onBandOf(BuildContext context) {
  final t = context.civicTheme;
  return t.topBarStyle?.foregroundColor?.resolve(const {}) ??
      CivicTopBar.onBandOf(t);
}

/// The views of a page.
class _Tabs extends StatelessWidget {
  const _Tabs({
    super.key,
    this.label,
    required this.open,
    required this.onChanged,
    required this.tabs,
  });

  final String? label;
  final int open;
  final ValueChanged<int> onChanged;

  /// Each view's name, how much is in it, and how much in it is new, with what
  /// is heard for that.
  final List<(String, String?, (int, String)?)> tabs;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    // Its line runs from one edge of the page to the other.
    child: SizedBox(
      width: double.infinity,
      child: CivicTabBar(
        // Four of them have their place on a phone, in every language.
        style: context.isPhone
            ? CivicStyle(
                textStyle: WidgetStatePropertyAll(
                  context.kit.text(context).reading,
                ),
              )
            : null,
        selectedIndex: open,
        onTap: onChanged,
        tabs: [
          for (final (name, count, badge) in tabs)
            switch (badge) {
              (final fresh, final said) => CivicTab(
                label: Text('$name ${context.words.number(fresh)}'),
                semanticLabel: '$name, $said',
              ),
              null => CivicTab(
                label: Text(
                  count == null || context.isPhone ? name : '$name $count',
                ),
              ),
            },
        ],
      ),
    ),
  );
}

/// A talk over its field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    required this.margin,
  });

  final Widget talk, field;

  /// Beside the field.
  final double margin;

  @override
  Widget build(BuildContext context) {
    final foot =
        RawShellInsets.of(context) + MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: talk),
        WithKeyboard(
          // Over the window's foot, or over the keyboard that covers it.
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              CivicSpacing.s8,
              margin,
              math.max(0, foot - keyboard) + CivicSpacing.s16,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// A field and beside it the button that does something with what is in it.
class _WriteLine extends StatelessWidget {
  const _WriteLine({required this.field, required this.act});

  final Widget field, act;

  @override
  Widget build(BuildContext context) =>
      FieldAndButton(spacing: CivicSpacing.s12, field: field, button: act);
}

/// The field one writes in, and beside it the button that sends, or listens
/// while there are no words.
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
    final field = MergeSemantics(
      child: Semantics(
        label: hint,
        child: CivicTextField(
          controller: controller,
          focusNode: focusNode,
          hintText: hint,
          minLines: 1,
          maxLines: 6,
        ),
      ),
    );
    return _WriteLine(
      field: RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : CivicMentions(triggers: triggers, child: field),
      ),
      act: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final empty = controller.text.trim().isEmpty;
          return empty && onVoice != null
              ? CivicTooltip(
                  message: context.words.speak,
                  excludeFromSemantics: true,
                  child: CivicButton.secondary(
                    expand: false,
                    style: _square,
                    onPressed: onVoice,
                    child: Icon(
                      LucideIcons.mic,
                      semanticLabel: context.words.speak,
                    ),
                  ),
                )
              : _SendButton(onPressed: empty ? null : _send);
        },
      ),
    );
  }
}

/// A button with a sign for its words.
const _square = CivicStyle(
  padding: WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: CivicSpacing.s12),
  ),
);

/// Sends, in words, as every button of Civic says what it does; on a phone its
/// sign has to do.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => context.isPhone || largeText(context)
      ? CivicButton(
          expand: false,
          style: _square,
          onPressed: onPressed,
          child: Icon(LucideIcons.arrowUp, semanticLabel: context.words.send),
        )
      : CivicButton(
          expand: false,
          onPressed: onPressed,
          child: Text(context.words.send),
        );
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
        final picture = child;
        // A person's picture is round, an agent's square.
        final round = picture is _Face && !_agentSigns.containsKey(picture.who);
        return RawTapTargetPadding(
          child: _FocusRing(
            shown: states.contains(WidgetState.focused),
            round: round,
            out: CivicMetrics.focusEdgeGrowth,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: states.contains(WidgetState.pressed)
                    ? context.civicTheme.textPrimary.withValues(alpha: .3)
                    : null,
                shape: round ? BoxShape.circle : BoxShape.rectangle,
              ),
              child: child,
            ),
          ),
        );
      },
    ),
  );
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
        : const Duration(milliseconds: 120),
    builder: (context, v, child) => Opacity(
      opacity: v < .5 ? 0 : 1,
      child: Transform.translate(offset: Offset(0, 8 - 8 * v), child: child),
    ),
    child: child,
  );
}
