part of '../stint_appliance.dart';

/// The sizes of the words are those of Appliance's own scale; nothing on a page is
/// outside them.
///
/// The clock 76, 60 on a phone; a figure 30; a page's title 22, on a phone the 17 of a
/// top bar; the name of a thing 17; a row, a key, a field and running words 16; the
/// line under a name, a date, a field's label 14; a legend 12: the head over a list, a
/// place under its sign, a count, a chart's days.

/// [theme] with one size for a kind of words wherever they are.
ApplianceThemeData _sized(ApplianceThemeData theme) {
  final type = theme.textTheme;
  return theme.copyWith(
    textTheme: type.copyWith(
      heading: type.heading.copyWith(fontWeight: FontWeight.w600),
    ),
    // A switch between pages says its names as large as a key does.
    selectorStyle: ApplianceStyle(
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: type.label.fontSize, height: type.label.height),
      ),
    ).merge(theme.selectorStyle),
    // A sheet's title is a page's.
    dialogStyle: ApplianceStyle(
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: type.title.fontSize, height: type.title.height),
      ),
    ).merge(theme.dialogStyle),
  );
}

/// What every plate keeps free round what is on it, and the glass on it too.
const _inset = 16.0;

/// What the marks of a list take: the words after them begin on one line.
const _markWidth = 28.0;

/// What is small: a date, a count beside a head.
TextStyle _small(ApplianceThemeData t) => t.textTheme.secondary.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// What stands at the end of a list's head, over the end of what is under it.
Widget? _aside(ApplianceThemeData t, Widget? trailing) => trailing == null
    ? null
    : Padding(
        padding: const EdgeInsetsDirectional.only(end: _inset),
        child: trailing is Text && trailing.data != null
            ? Text(
                trailing.data!,
                semanticsLabel: trailing.semanticsLabel,
                style: _small(t),
              )
            : trailing,
      );

/// A key's cap in [states], latched where it is chosen ([down]).
ApplianceSurfaceDecoration _cap(
  ApplianceThemeData t,
  Set<WidgetState> states, {
  bool down = false,
  double? radius,
}) {
  final c = t.colors, r = radius ?? t.radiusKey;
  final low = down || states.contains(WidgetState.pressed);
  return (low
          ? ApplianceSurfaceDecoration.keyDown(c, radius: r)
          : ApplianceSurfaceDecoration.key(c, radius: r))
      .copyWith(
        foreground: c.text,
        focus: c.focus.withValues(
          alpha: states.contains(WidgetState.focused) ? c.focus.a : 0,
        ),
      );
}

/// The face of a row, sunk while it is pressed or [chosen], faint under a
/// pointer.
ApplianceSurfaceDecoration _slot(
  ApplianceThemeData t,
  Set<WidgetState> states, {
  bool chosen = false,
  double? radius,
}) {
  final c = t.colors;
  final on = chosen || states.contains(WidgetState.pressed)
      ? 1.0
      : states.contains(WidgetState.hovered)
      ? .5
      : 0.0;
  Color at(Color color) => color.withValues(alpha: color.a * on);
  return ApplianceSurfaceDecoration(
    top: at(c.keyDownTop),
    bottom: at(c.keyDownBottom),
    lift: on == 1 ? -.6 : 0,
    travel: states.contains(WidgetState.pressed) ? .6 : 0,
    radius: BorderRadius.circular(radius ?? t.radiusPanel - 4),
    foreground: c.text,
    focus: c.focus.withValues(
      alpha: states.contains(WidgetState.focused) ? c.focus.a : 0,
    ),
  );
}

/// The window of a display, sunk into the plate it stands in.
ApplianceSurfaceDecoration _window(ApplianceThemeData t, {double? radius}) =>
    applianceWindowDecoration(
      t,
      ApplianceSurfaceDecoration.well(
        t.colors,
        fill: t.colors.display,
        radius: radius ?? t.radiusWell,
      ),
    );

const _agentSigns = {
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// A teammate's picture: people as they are, an agent as the sign its small
/// window shows.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    // It keeps its size beside words that grow.
    if (sign == null) {
      return MediaQuery.withNoTextScaling(
        child: ApplianceAvatar(name: name, size: size),
      );
    }
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: ApplianceSurface(
            decoration: _window(
              t,
              radius: cornerWith(
                t.shapeScheme.corners,
                math.max(4, size * .24),
              ),
            ),
            child: Icon(sign, size: size * .54, color: t.colors.onDisplay),
          ),
        ),
      ),
    );
  }
}

// The inks a bar's parts have on the glass, dark and light in turn.
Color _ink(ApplianceColors c, int i) {
  final traces = applianceTraces(c);
  return i < traces.length
      ? traces[i]
      : Color.lerp(traces[i % 2], c.display, .64)!;
}

Color _inkOf(BuildContext context, String who) => _ink(
  context.applianceTheme.colors,
  [
    for (final person in team) person.id,
    for (final agent in agents) agent.id,
  ].indexOf(who),
);

Color _projectInk(BuildContext context, String? project) => _ink(
  context.applianceTheme.colors,
  math.max(0, context.crew.c.projects.indexWhere((p) => p.id == project)),
);

const _projectSigns = {
  'studio': LucideIcons.panelsTopLeft,
  'guide': LucideIcons.bookOpen,
  'workshops': LucideIcons.shapes,
  'signs': LucideIcons.signpost,
  'fair': LucideIcons.printer,
};

/// A project's sign.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    final sign = Icon(
      _projectSigns[project] ?? LucideIcons.folder,
      size: small ? 18 : 20,
      color: small ? t.colors.textMuted : t.colors.text,
    );
    return ExcludeSemantics(
      child: small
          ? SizedBox(
              width: _markWidth,
              child: Center(child: sign),
            )
          : SizedBox.square(
              dimension: 40,
              child: ApplianceSurface(
                decoration: ApplianceSurfaceDecoration.well(
                  t.colors,
                  fill: t.colors.trough,
                  radius: t.radiusKey,
                ),
                child: sign,
              ),
            ),
    );
  }
}

/// A sign to press without a cap of its own, at the end of a line: its slot
/// comes under the pointer.
class _SignAct extends StatelessWidget {
  const _SignAct({required this.icon, required this.label, required this.act});

  final IconData icon;
  final String label;
  final VoidCallback? act;

  /// How far its slot runs past the sign. A sign that ends a line ends on the
  /// edge, its slot over it.
  static const over = 9.0;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    return ApplianceTooltip(
      message: label,
      child: RawButton(
        onPressed: act,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) => AnimatedApplianceSurface(
          decoration: _slot(t, states, radius: t.radiusSmallKey),
          child: SizedBox.square(
            dimension: 34,
            child: Icon(icon, size: 18, color: t.colors.text),
          ),
        ),
      ),
    );
  }
}

/// A row on a plate: words between what leads them and what stands at the end.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    this.leading,
    required this.words,
    this.trailing,
    this.act,
    this.selected = false,
    this.opensHere = false,
    this.onPressed,
  });

  final Widget? leading;
  final Widget words;
  final Widget? trailing;

  /// A control at its end, with a press of its own.
  final Widget? act;
  final bool selected, opensHere;
  final VoidCallback? onPressed;

  static const reach = 12.0;

  /// How far the slot of [act] runs past what is drawn in it: a face, or the dots
  /// of a menu. They end on the edge.
  static double _past(Widget? act) => switch (act) {
    GiveTo() => 4,
    StintRowMenu() || Row(children: [..., StintRowMenu()]) => _SignAct.over + 2,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    final line = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: reach,
        vertical: math.max(4, 10 + t.density.height(44) / 2 - 22),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          spacing: ApplianceSpacing.medium,
          children: [
            ?leading,
            Expanded(child: words),
            ?trailing,
            if (act != null) const StintRowSpace(),
          ],
        ),
      ),
    );
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: reach),
      control: act,
      past: _past(act),
      row: onPressed == null
          ? MergeSemantics(
              child: ApplianceSurface(
                decoration: _slot(t, const {}, chosen: selected),
                child: line,
              ),
            )
          : MergeSemantics(
              child: RawButton(
                role: opensHere ? RawButtonRole.button : RawButtonRole.link,
                onPressed: onPressed,
                selected: selected,
                builder: (context, states, _) => AnimatedApplianceSurface(
                  decoration: _slot(t, states, chosen: selected),
                  child: line,
                ),
              ),
            ),
    );
  }
}

/// Whether what a section holds stands on the housing by itself: plates of
/// their own.
class _OnHousing extends InheritedWidget {
  const _OnHousing({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnHousing>() != null;

  @override
  bool updateShouldNotify(_OnHousing old) => false;
}

/// A plate with [rows] under each other, a seam between two.
class _Plate extends StatelessWidget {
  const _Plate({required this.child, this.vertical = 4});

  final Widget child;

  /// What the plate leaves free over and under it.
  final double vertical;

  static Widget rows(BuildContext context, List<Widget> rows) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[if (i > 0) const _Seam(), row],
    ],
  );

  @override
  Widget build(BuildContext context) => AppliancePanel(
    padding: EdgeInsets.zero,
    child: StintRoom(
      padding: EdgeInsets.symmetric(horizontal: _inset, vertical: vertical),
      child: child,
    ),
  );
}

/// The line between two rows of a plate.
class _Seam extends StatelessWidget {
  const _Seam();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.applianceTheme.colors.hairline),
  );
}

/// Names and what they are, one to a line.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, value, onPressed) in terms)
          () {
            final line = Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ApplianceSpacing.regular,
                children: [
                  Text(name, style: text.quiet),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: text.quiet.copyWith(
                        color: onPressed == null
                            ? t.colors.text
                            : t.colors.signalText,
                      ),
                    ),
                  ),
                ],
              ),
            );
            return onPressed == null
                ? MergeSemantics(child: line)
                : RawButton(
                    onPressed: onPressed,
                    semanticLabel: '$name, $value',
                    excludeSemantics: true,
                    builder: (context, states, _) => AnimatedApplianceSurface(
                      decoration: _slot(t, states, radius: t.radiusSmallKey),
                      child: line,
                    ),
                  );
          }(),
      ],
    );
  }
}

/// The people and what they worked on, in columns that add up both ways.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.projects,
    required this.rows,
  });

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    final figures = t.textTheme.label.copyWith(
      color: t.colors.text,
      fontWeight: FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget cell(Widget child, {bool end = true}) => Padding(
      padding: EdgeInsetsDirectional.only(
        start: end ? 12 : 0,
        top: 9,
        bottom: 9,
      ),
      child: Align(
        alignment: end
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    Widget figure(int minutes, {bool all = false}) => cell(
      minutes == 0
          ? const SizedBox.shrink()
          : Text(
              w.duration(minutes),
              style: all
                  ? figures.copyWith(fontWeight: FontWeight.w600)
                  : figures,
            ),
    );
    Widget head(String text, {bool end = true}) => cell(
      Text(
        text,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: _small(t),
      ),
      end: end,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {0: FlexColumnWidth(2)},
        border: TableBorder(
          horizontalInside: BorderSide(color: t.colors.hairline),
        ),
        children: [
          TableRow(
            children: [
              head(w.name, end: false),
              for (final project in projects) head(c.projectName(project)),
              head(w.total),
            ],
          ),
          for (final (who, minutes) in rows)
            TableRow(
              children: [
                cell(
                  end: false,
                  Row(
                    spacing: ApplianceSpacing.medium,
                    children: [
                      ExcludeSemantics(child: _Face(who, size: 28)),
                      Flexible(
                        child: Text(
                          c.personName(who),
                          style: t.textTheme.label.copyWith(
                            color: t.colors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final minutes in minutes) figure(minutes),
                figure(sum(minutes), all: true),
              ],
            ),
          TableRow(
            children: [
              cell(
                Text(
                  w.everybody,
                  style: t.textTheme.label.copyWith(
                    color: t.colors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                end: false,
              ),
              for (final (i, _) in projects.indexed)
                figure(
                  sum([for (final (_, minutes) in rows) minutes[i]]),
                  all: true,
                ),
              figure(
                sum([for (final (_, minutes) in rows) sum(minutes)]),
                all: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A value that opens a small menu: the word, and an arrow after it.
class _Pick<T> extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return _MenuOver<T>(
      label: label,
      value: value,
      items: [
        for (final (option, name) in options) (option, name, null, false),
      ],
      onChosen: onChanged,
      // Its slot reaches past the line's end, where its arrow stands.
      anchorBuilder: (context, anchor) => Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? -10 : 10,
          0,
        ),
        child: RawButton(
          onPressed: anchor.toggle,
          semanticLabel: '$label: $name',
          excludeSemantics: true,
          expanded: anchor.isOpen,
          builder: (context, states, _) => AnimatedApplianceSurface(
            decoration: _slot(
              t,
              states,
              chosen: anchor.isOpen,
              radius: t.radiusKey,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.label,
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 16,
                    color: t.colors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Appliance's menu, opened from [anchorBuilder].
class _MenuOver<T> extends StatelessWidget {
  const _MenuOver({
    required this.label,
    this.alignEnd = true,
    this.value,
    required this.items,
    required this.onChosen,
    required this.anchorBuilder,
  });

  final String label;
  final T? value;

  /// Each with its words, what leads them, and whether it destroys something.
  final List<(T, String, Widget?, bool)> items;
  final ValueChanged<T> onChosen;
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Whether it ends where its key does, as a key at the end of a line needs.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: label,
    arrowKeyNavigation: true,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: ApplianceSpacing.tight,
      margin: ApplianceSpacing.small,
      matchAnchorWidth: false,
    ),
    motion: context.applianceTheme.motion.lid,
    anchorBuilder: anchorBuilder,
    overlayBuilder: (context, info) => ApplianceMenuReveal(
      animation: info.animation,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 200,
          maxWidth: math.min(320, info.maxSize.width),
        ),
        child: IntrinsicWidth(
          child: ApplianceMenuPlate(
            maxHeight: info.maxSize.height,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (option, name, leading, danger) in items)
                  RawButton(
                    checked: value == null ? null : option == value,
                    semanticLabel: name,
                    excludeSemantics: true,
                    onPressed: () {
                      info.close();
                      onChosen(option);
                    },
                    builder: (context, states, _) => ApplianceMenuRow(
                      label: Text(name),
                      states: states,
                      selected: value == null ? null : option == value,
                      isDestructiveAction: danger,
                      leading: leading,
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
