part of '../stint_one_design.dart';

// The pages Settings opens.
enum _Setting { theme, week, about, commands }

extension _Settings on _WorkspaceState {
  Future<void> signOut() async {
    final yes = await showOneDialog<bool>(
      context: context,
      isAlert: true,
      builder: (ctx) => OneDialog(
        title: Text(w.signOutMessage),
        actions: [
          OneButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          OneButton(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(w.signOut),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }

  /// The settings and, beside them on a wide window, the open page of them.
  Widget settings() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => settingsNavigator.currentState?.maybePop(),
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: settingsNavigator,
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (ctx, _, _) => ListenableBuilder(
            listenable: Listenable.merge([c, setting]),
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                final list = _settingsList(pane: sideBySide);
                return RawListDetail<_Setting>(
                  sideBySide: sideBySide,
                  selectedItem:
                      setting.value ?? (sideBySide ? _Setting.theme : null),
                  onSelectedItemChanged: (to) => setting.value = to,
                  listWidth: _projectListWidth(panes.maxWidth),
                  listBuilder: (_) => sideBySide
                      ? StintPane.list(child: list)
                      : PopScope<Object?>(
                          canPop: false,
                          onPopInvokedWithResult: (didPop, _) {
                            if (!didPop) go(Place.today);
                          },
                          child: list,
                        ),
                  detailRouteBuilder: (builder) =>
                      OnePageRoute<void>(builder: builder),
                  detailBuilder: (_, page) => ListenableBuilder(
                    listenable: c.settings,
                    builder: (_, _) => sideBySide
                        ? StintPane.detail(
                            child: _settingPage(page, pushed: false),
                          )
                        : _settingPage(page, pushed: true),
                  ),
                  emptyDetailBuilder: (_) => const SizedBox.shrink(),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  Widget _settingsList({required bool pane}) {
    final p = c.settings;
    final here = setting.value ?? (pane ? _Setting.theme : null);
    final find = sought.text.trim().toLowerCase();
    bool fits(String name) => name.toLowerCase().contains(find);
    Widget disc(OneIconData icon, Color color) =>
        OneTile(icon: OneIcon(icon), color: color);
    Widget row(_Setting page, String name, Widget leading, [String? value]) =>
        OneListTile(
          leading: leading,
          title: Text(name),
          value: value == null ? null : Text(value),
          selected: page == here,
          onTap: () => setting.value = page,
        );
    final groups = [
      [
        if (fits(w.appearance))
          row(
            _Setting.theme,
            w.appearance,
            disc(OneIcons.sun, const Color(0xFF9ECB1F)),
            w.appearanceName(p.appearance),
          ),
        if (fits(w.weekTarget))
          row(
            _Setting.week,
            w.weekTarget,
            disc(OneIcons.target, const Color(0xFF6F59F9)),
            w.duration(p.weekTarget),
          ),
        if (fits(w.languageLabel))
          _Choice(
            leading: disc(OneIcons.globe, const Color(0xFF3979FF)),
            name: w.languageLabel,
            value: p.language.nativeName,
            entries: [
              for (final l in StintLanguage.values)
                OneMenuEntry(
                  label: l.nativeName,
                  checked: l == p.language,
                  onPressed: () => p.update(() => p.language = l),
                ),
            ],
          ),
      ],
      [
        // A phone has no keyboard to press them on.
        if (wide && fits(w.commands))
          row(
            _Setting.commands,
            w.commands,
            disc(OneIcons.search, const Color(0xFFEA5A85)),
          ),
        if (fits(w.about))
          row(
            _Setting.about,
            w.about,
            disc(OneIcons.infoFilled, const Color(0xFF7D7D82)),
          ),
        if (fits(w.signOut))
          OneListTile(
            leading: disc(OneIcons.user, const Color(0xFF7D7D82)),
            title: Text(w.signOut),
            onTap: signOut,
          ),
      ],
    ].where((rows) => rows.isNotEmpty);
    return screen(
      title: w.settings,
      pane: pane,
      pageKey: const PageStorageKey('settings'),
      foot: OneSearchField(
        floats: true,
        controller: sought,
        hintText: RawWidgetsLocalizations.of(context).searchFieldLabel,
        semanticLabel: RawWidgetsLocalizations.of(context).searchFieldLabel,
        onChanged: (_) => setting.touch(),
      ),
      leading: wide
          ? null
          : OneIconButton.plain(
              icon: const OneIcon(OneIcons.back),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: () => go(Place.today),
            ),
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (find.isEmpty)
                OneListGroup(
                  framed: !pane,
                  children: [
                    OneListTile(
                      title: Text(
                        c.personName('maya'),
                        style: theme.textTheme.title,
                      ),
                      subtitle: Text(
                        w.teamName,
                        style: TextStyle(color: theme.colors.accentInk),
                      ),
                      trailing: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          0,
                          9.5,
                          5,
                          9.5,
                        ),
                        child: face('maya', size: 64),
                      ),
                    ),
                  ],
                )
              else if (groups.isEmpty)
                OneStatusView(icon: OneIcons.search, title: Text(w.noMatches)),
              for (final (i, rows) in groups.indexed) ...[
                if (i > 0 || find.isEmpty)
                  pane
                      ? const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          child: OneDivider.dotted(),
                        )
                      : const SizedBox(height: _gap),
                OneListGroup(framed: !pane, children: rows),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingPage(_Setting page, {required bool pushed}) => screen(
    title: switch (page) {
      _Setting.theme => w.appearance,
      _Setting.week => w.weekTarget,
      _Setting.about => w.about,
      _Setting.commands => w.commands,
    },
    small: true,
    reading: true,
    pageKey: PageStorageKey('setting-${page.name}'),
    leading: pushed
        ? OneIconButton.plain(
            icon: const OneIcon(OneIcons.back),
            semanticLabel: RawWidgetsLocalizations.of(context)
                .backButtonTooltip,
            onPressed: () => setting.value = null,
          )
        : null,
    slivers: (width) => [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: switch (page) {
            _Setting.theme => _themePage(),
            _Setting.week => _weekPage(),
            _Setting.about => [
              OneListGroup(
                children: [
                  OneListTile(
                    title: const Text('Stint'),
                    subtitle: Text(w.aboutDetail),
                  ),
                  OneListTile(title: Text(w.takeTour), onTap: takeTour),
                ],
              ),
            ],
            _Setting.commands => [
              OneListGroup(
                children: [
                  for (final (label, key) in [
                    (w.findCommand, LogicalKeyboardKey.keyK),
                    (w.save, LogicalKeyboardKey.keyS),
                  ])
                    OneListTile(
                      title: Text(label),
                      trailing: OneKbd(stintShortcut(context, key)),
                    ),
                ],
              ),
            ],
          },
        ),
      ),
    ],
  );

  List<Widget> _themePage() {
    final p = c.settings;
    final dark = theme.colors.isDark;
    const sizes = [1.0, 1.5, 2.0];
    return [
      OneCard(
        style: const OneStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                for (final a in const [Appearance.day, Appearance.night])
                  Expanded(
                    child: Column(
                      spacing: 8,
                      children: [
                        GestureDetector(
                          excludeFromSemantics: true,
                          onTap: () => p.update(() => p.appearance = a),
                          child: _Preview(dark: a == Appearance.night),
                        ),
                        OneRadio<bool>(
                          value: a == Appearance.night,
                          groupValue: dark,
                          label: Text(w.appearanceName(a)),
                          onChanged: (_) => p.update(() => p.appearance = a),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: OneDivider(),
            ),
            _Switch(
              title: w.appearanceName(Appearance.system),
              value: p.appearance == Appearance.system,
              onChanged: (on) => p.update(
                () => p.appearance = on
                    ? Appearance.system
                    : dark
                    ? Appearance.night
                    : Appearance.day,
              ),
            ),
          ],
        ),
      ),
      OneCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(w.textSize, style: theme.textTheme.body),
            Row(
              spacing: 16,
              children: [
                const ExcludeSemantics(
                  child: Text(
                    'A',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                Expanded(
                  child: OneSlider(
                    value: sizes.indexOf(p.scale ?? 1).clamp(0, 2).toDouble(),
                    max: 2,
                    divisions: 2,
                    label: w.percent(p.scale ?? 1),
                    semanticLabel: w.textSize,
                    onChanged: (i) =>
                        p.update(() => p.scale = sizes[i.round()]),
                  ),
                ),
                const ExcludeSemantics(
                  child: Text(
                    'A',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _weekPage() {
    final p = c.settings;
    final total = c.totalMinutes(mondayOf(studyToday));
    return [
      OneListGroup(
        footer: Text(w.toTarget(total, p.weekTarget)),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OneListTile(
                title: Text(w.weekTarget),
                trailing: _Now(w.duration(p.weekTarget)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: OneSlider(
                  value: p.weekTarget / 60,
                  min: 5,
                  max: 60,
                  divisions: 55,
                  label: w.duration(p.weekTarget),
                  semanticLabel: w.weekTarget,
                  onChanged: (hours) =>
                      p.update(() => p.weekTarget = (hours * 60).round()),
                ),
              ),
            ],
          ),
        ],
      ),
    ];
  }
}

// What a slider or a row stands at now, in the accent.
class _Now extends StatelessWidget {
  const _Now(this.words);
  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    return Text(words, style: TextStyle(color: theme.colors.accentInk));
  }
}

// Which page of Settings is open.
class _OpenSetting extends ValueNotifier<_Setting?> {
  _OpenSetting() : super(null);

  /// Draws the list again: what is sought in it has changed.
  void touch() => notifyListeners();
}

// A page of the app in small, light or dark.
class _Preview extends StatelessWidget {
  const _Preview({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(84, 164),
    painter: _PreviewPainter(dark: dark),
  );
}

class _PreviewPainter extends CustomPainter {
  const _PreviewPainter({required this.dark});
  final bool dark;

  static const _dots = [
    [Color(0xFF3979FF), Color(0xFF3979FF)],
    [Color(0xFF4C6CFE), Color(0xFF6F59F9), Color(0xFFE85A1A)],
    [Color(0xFFA6D824), Color(0xFF66C13B)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final page = Paint()
      ..color = dark ? const Color(0xFF343B45) : const Color(0xFFE6E7EC);
    final card = Paint()
      ..color = dark ? const Color(0xFF5E646D) : const Color(0xFFFFFFFF);
    void box(double top, double height, double radius, Paint paint) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(7, top, size.width - 14, height),
            Radius.circular(radius),
          ),
          paint,
        );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(9)),
      page,
    );
    box(9, 16, 8, card);
    canvas.drawCircle(
      Offset(size.width - 16, 17),
      5.5,
      Paint()..color = dark ? const Color(0xFF969BA3) : const Color(0xFFC9CCD3),
    );
    var top = 34.0;
    for (final rows in _dots) {
      final height = rows.length * 13 + 5.0;
      box(top, height, 5, card);
      for (final (i, color) in rows.indexed) {
        canvas.drawCircle(
          Offset(16, top + 9 + i * 13),
          4,
          Paint()..color = color,
        );
      }
      top += height + 6;
    }
  }

  @override
  bool shouldRepaint(_PreviewPainter old) => dark != old.dark;
}
