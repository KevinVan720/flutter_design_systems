part of '../stint_frosted.dart';

extension _Look on BuildContext {
  /// The app round the page, as Frosted has it.
  _WorkspaceState get frosted => host as _WorkspaceState;

  FrostedTextTheme get type => frostedTheme.textTheme;
  FrostedColorScheme get ink => frostedTheme.colorScheme;

  /// A row's own words: a task, a file, a rule.
  TextStyle get rowStyle => type.bodyMedium.copyWith(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w500,
    color: ink.textPrimary,
  );

  TextStyle get quietStyle => type.bodySmall.copyWith(color: ink.textSecondary);
}

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// Each teammate's own hue, the same in every chart.
const _hues = <String, int>{
  'quill': 0,
  'tally': 6,
  'pin': 2,
  'leo': 0,
  'sam': 5,
  'noor': 3,
  'inez': 7,
  'maya': 1,
};

FrostedHue _hueOf(BuildContext context, String who) =>
    context.frostedTheme.hue(_hues[who] ?? 4);

/// The signs a new project can have.
const _projectSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

/// A teammate's picture. People are round with their initials, agents a
/// coloured tile with a sign, so that nobody takes one for the other.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who);
    final sign = _agentSigns[who];
    final hue = _hueOf(context, who);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: sign == null
              ? FittedBox(
                  child: FrostedAvatar(
                    initialsOf(name),
                    size: FrostedAvatarSize.small,
                  ),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size * .3),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [hue.a, hue.b],
                    ),
                    border: Border.all(color: const Color(0x59FFFFFF)),
                  ),
                  child: Icon(sign, size: size * .5, color: hue.foregroundDeep),
                ),
        ),
      ),
    );
  }
}

/// A project's sign and hue.
(IconData, FrostedHue) _signOf(BuildContext context, String project) {
  final crew = context.crew, t = context.frostedTheme;
  if (crew.signOf(project) case (:final sign, :final hue)?) {
    return (_projectSigns[sign], t.hue(hue));
  }
  final i = everyProject.indexWhere((p) => p.id == project);
  return (_projectIcons[math.max(0, i)], t.hue(math.max(0, i)));
}

class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (icon, hue) = _signOf(context, project);
    return FrostedIconMark(
      Icon(icon),
      hue: hue,
      size: small ? FrostedMarkSize.small : FrostedMarkSize.regular,
    );
  }
}

/// A card with a heading, and a command at its end.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => FrostedCard(
    padding: EdgeInsets.all(context.isPhone ? 16 : 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.type.titleLarge),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

class _Hairline extends StatelessWidget {
  const _Hairline();
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.frostedTheme.colorScheme.border),
  );
}

/// A value that opens a small menu, in a quiet button with an arrow.
class _PickOne<T> extends StatelessWidget {
  const _PickOne({
    required this.value,
    required this.options,
    required this.onChanged,
    required this.label,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (anchor) => FrostedButton.glass(
      size: FrostedButtonSize.small,
      semanticLabel: '$label: ${options.firstWhere((o) => o.$1 == value).$2}',
      onPressed: () async {
        final chosen = await FrostedMenu.show<int>(
          anchor,
          semanticLabel: label,
          items: [
            for (final (i, o) in options.indexed)
              FrostedMenuItem(i, Text(o.$2), checked: o.$1 == value),
          ],
        );
        if (chosen != null) onChanged(options[chosen].$1);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Flexible(
            child: Text(
              options.firstWhere((o) => o.$1 == value).$2,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(LucideIcons.chevronDown, size: 14),
        ],
      ),
    ),
  );
}
