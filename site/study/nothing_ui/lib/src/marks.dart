part of '../stint_nothing.dart';

const _projectIcons = [
  NothingIcons.widgets,
  NothingIcons.document,
  NothingIcons.palette,
  NothingIcons.flag,
  NothingIcons.picture,
];

/// The signs a new project can have.
const _newProjectIcons = [
  NothingIcons.star,
  NothingIcons.language,
  NothingIcons.coffee,
  NothingIcons.bell,
  NothingIcons.contrast,
  NothingIcons.calendar,
  NothingIcons.link,
  NothingIcons.grid,
];

NothingIconData _projectIcon(BuildContext context, String project) =>
    switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _newProjectIcons[sign],
      null =>
        _projectIcons[math.max(
          0,
          everyProject.indexWhere((p) => p.id == project),
        )],
    };

/// A teammate's shade of ink in a bar: a look in black and white tells the parts
/// apart by how dark they are.
Color _shadeOf(BuildContext context, String? who, int at) {
  const strengths = [1.0, .6, .36, .8, .22, .48, .7, .14];
  final c = context.colors, i = who == null ? at : everybody.indexOf(who);
  return Color.lerp(c.card, c.ink, strengths[i % strengths.length])!;
}

/// A teammate's picture: a person's initials on a grey disc, an agent's glyph of
/// dots on a dark one, which plays while the agent works.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, name = crew.c.personName(who);
    if (agentOf(who) == null) {
      return NothingAvatar(
        size: size,
        semanticLabel: name,
        initials: initialsOf(context.words.avatarName(name)),
      );
    }
    // Beside a message it plays while that one is on its way, on a task while
    // it is at that task.
    final message = context
        .findAncestorWidgetOfExactType<MessageLine>()
        ?.message;
    final task = context.findAncestorWidgetOfExactType<GiveTo>()?.task;
    final works = context.findAncestorWidgetOfExactType<NeedsYou>() != null
        // It waits for its answer.
        ? false
        : message != null
        ? !message.arrived && !message.stopped
        : task != null
        ? crew.stageOf(task) == Stage.working
        : crew.stateOf(who) == RawWorkState.working;
    return Semantics(
      image: true,
      label: name,
      child: _Glyph(who, size: size, works: works && size >= 28),
    );
  }
}

/// A button with a sign for its words, which stand beside it under a pointer: a
/// disc in a bar, the sign alone where it is [plain].
class _Tool extends StatelessWidget {
  const _Tool(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.plain = false,
  });

  final NothingIconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final bool plain;

  @override
  Widget build(BuildContext context) => NothingTooltip(
    message: hint ?? label,
    child: (plain ? NothingIconButton.plain : NothingIconButton.new)(
      icon: NothingIcon(icon),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );
}

/// Names and what they are.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final list = NothingDescriptionList(
      stacked: largeText(context),
      items: [
        for (final (name, value, onPressed) in terms)
          NothingDescription(
            term: Text(name),
            details: onPressed == null
                ? Text(value)
                : NothingLink(onPressed: onPressed, child: Text(value)),
          ),
      ],
    );
    return _On.of(context) == null ? NothingCard(child: list) : list;
  }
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

enum _Ground { card, group }

/// What a part of a page stands on already: a card, or a place in a group of
/// rows, which is a card too. Nothing is framed twice.
class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  final _Ground ground;

  static _Ground? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground;

  @override
  bool updateShouldNotify(_On oldWidget) => ground != oldWidget.ground;
}

/// A card that says so to what stands on it.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      // Its room hears a press beside a sign that ends on the edge.
      NothingCard(
        style: const NothingStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        child: StintRoom(
          padding: const EdgeInsets.all(16),
          child: _On(_Ground.card, child: child),
        ),
      );
}

/// What a line of words offers: a word of it, as Undo after what was done.
class _Word extends StatelessWidget {
  const _Word(this.label, {required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.ink;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => NothingSurface(
        face: NothingFace(
          fill: ink.withValues(alpha: 0),
          radius: 6,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
        ),
        child: Text(
          label,
          style: context.kit
              .text(context)
              .quiet
              .copyWith(
                color: ink,
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation.weight(500)],
                decoration: TextDecoration.underline,
                decorationColor:
                    states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)
                    ? ink
                    : ink.withValues(alpha: .4),
              ),
        ),
      ),
    );
  }
}

/// Rows a hair apart, each on its own piece.
class _Group extends StatelessWidget {
  const _Group(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) =>
      _On(_Ground.group, child: NothingListGroup(children: rows));
}

/// How far a project is: a bar for each of its steps, dark up to [now].
class _Steps extends StatelessWidget {
  const _Steps({required this.names, required this.now});

  final List<String> names;
  final int now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, text = context.kit.text(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 7,
            children: [
              for (final i in names.indexed)
                Expanded(
                  child: SizedBox(
                    height: 8,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: i.$1 <= now ? c.bar : c.dotOff,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  names[now],
                  style: text.quiet.copyWith(color: c.ink),
                ),
              ),
              Text(
                RawWidgetsLocalizations.of(context)
                    .tourStepLabel(now + 1, names.length),
                style: text.quiet,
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
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final c = context.colors, quiet = context.kit.text(context).quiet;
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = active ? c.ink : c.inkMuted;
          return NothingSurface(
            face: NothingFace(
              fill: c.ink.withValues(alpha: 0),
              radius: 6,
              focus: states.contains(WidgetState.focused) ? 1 : 0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  NothingIcon(
                    open ? NothingIcons.chevronDown : NothingIcons.chevronEnd,
                    size: 16,
                    color: ink,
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
