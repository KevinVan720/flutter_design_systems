part of '../stint_nothing.dart';

extension _Settings on _WorkspaceState {
  Future<void> signOut() async {
    final yes = await showNothingDialog<bool>(
      context: context,
      isAlert: true,
      builder: (ctx) => NothingDialog(
        title: Text(w.signOutMessage),
        actions: [
          NothingButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          NothingButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(w.signOut),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }

  Widget settings() {
    final p = c.settings;
    final me = c.personName('maya');
    final type = theme.textTheme;
    final languages = NothingMenu(
      semanticLabel: w.languageLabel,
      entries: [
        for (final l in StintLanguage.values)
          NothingMenuEntry(
            label: l.nativeName,
            onPressed: () => p.update(() => p.language = l),
          ),
      ],
      builder: (_, anchor) => NothingListTile(
        leading: const NothingIcon(NothingIcons.language),
        title: Text(w.languageLabel),
        trailing: Text(p.language.nativeName),
        onTap: anchor.toggle,
      ),
    );
    // Its words over the control, on the edge of the rows' own words.
    Widget piece(String title, Widget control, {String? aside}) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: type.body)),
              if (aside != null) Text(aside, style: type.secondary),
            ],
          ),
          control,
        ],
      ),
    );
    final prefs = _Section(
      title: w.preferences,
      rows: [
        piece(
          w.appearance,
          NothingSegmentedButton<Appearance>(
            expanded: true,
            semanticLabel: w.appearance,
            segments: [
              for (final a in Appearance.values)
                NothingSegment(value: a, label: w.appearanceName(a)),
            ],
            value: p.appearance,
            onChanged: (v) => p.update(() => p.appearance = v),
          ),
        ),
        piece(
          w.textSize,
          NothingSegmentedButton<double>(
            expanded: true,
            semanticLabel: w.textSize,
            segments: [
              for (final n in const [0.0, 1.0, 1.5, 2.0])
                NothingSegment(
                  value: n,
                  label: n == 0 ? w.system : w.percent(n),
                ),
            ],
            value: p.scale ?? 0,
            onChanged: (v) => p.update(() => p.scale = v == 0 ? null : v),
          ),
        ),
        languages,
      ],
    );
    final target = _Section(
      title: w.workWeek,
      rows: [
        piece(
          w.weekTarget,
          aside: w.duration(p.weekTarget),
          NothingSlider(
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
    );
    final account = _Section(
      title: w.account,
      rows: [
        NothingListTile(
          leading: NothingAvatar(
            initials: _initials(me),
            active: c.data.timer != null,
          ),
          title: Text(me),
          subtitle: Text(w.teamName),
        ),
        NothingListTile(
          title: Text(w.signOut, style: TextStyle(color: theme.colors.danger)),
          onTap: signOut,
        ),
      ],
    );
    final shortcuts = _Section(
      title: w.commands,
      rows: [
        for (final (label, key) in [
          (w.findCommand, LogicalKeyboardKey.keyK),
          (w.save, LogicalKeyboardKey.keyS),
        ])
          NothingListTile(
            title: Text(label),
            trailing: NothingKbd(stintShortcut(context, key)),
          ),
      ],
    );
    final about = _Section(
      title: w.about,
      rows: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            w.aboutDetail,
            style: type.reading.copyWith(color: theme.colors.inkMuted),
          ),
        ),
        NothingListTile(
          leading: const NothingIcon(NothingIcons.info),
          title: Text(w.takeTour),
          trailing: const NothingIcon(NothingIcons.chevronEnd),
          onTap: takeTour,
        ),
      ],
    );
    final way = _settingsOver
        ? NothingIconButton.plain(
            icon: const NothingIcon(NothingIcons.back),
            semanticLabel: RawWidgetsLocalizations.of(context)
                .backButtonTooltip,
            onPressed: () => go(_behind),
          )
        : null;
    final page = screen(w.settings, leading: way, actions: [command], (width) {
      Widget column(List<Widget> sections) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: sections,
      );
      // A phone has no keyboard to press the shortcuts on.
      if (width < 700 * em) {
        return column([prefs, target, account, if (!phone) shortcuts, about]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Expanded(child: column([prefs, target])),
          Expanded(child: column([account, shortcuts, about])),
        ],
      );
    });
    return PopScope<Object?>(
      canPop: !_settingsOver,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(_behind);
      },
      child: page,
    );
  }
}
