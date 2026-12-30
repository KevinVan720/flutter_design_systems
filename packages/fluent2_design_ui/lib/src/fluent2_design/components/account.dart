// The host app's account, as the chrome shows it (the avatar, the bell and
// its count). Host vocabulary: the package exports it from its host library,
// beside ui_core's host.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import '../icons.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button/button.dart';
import '../styled.dart';
import 'icon/icon.dart';

/// The person who is signed in, shown in the app's bars: an avatar with [name],
/// and a bell for notifications. Give it to a [Fluent2AccountScope].
///
/// ```dart
/// Fluent2Account(name: 'Ines Duarte', initials: 'ID', meta: 'ines@northwind.example', unread: 3, onProfile: (context) => Navigator.of(context).pushNamed('/profile'))
/// ```
@immutable
class Fluent2Account {
  /// An account with [name].
  const Fluent2Account({
    required this.name,
    required this.initials,
    this.meta,
    this.image,
    this.unread = 0,
    this.onProfile,
    this.onNotifications,
    this.profileLocation,
    this.notificationsLocation,
  });

  /// The name of the person.
  final String name;

  /// One or two letters, shown when there is no [image].
  final String initials;

  /// A second text under the name, such as an email address.
  final String? meta;

  /// A picture; the initials when null.
  final ImageProvider? image;

  /// How many notifications are unread, shown on the bell.
  final int unread;

  /// Called when the avatar is pressed.
  final void Function(BuildContext context)? onProfile;

  /// Called when the bell is pressed; null shows no bell in the bars.
  final void Function(BuildContext context)? onNotifications;

  /// The path of the profile page, for [showsProfile]. A name after a colon
  /// stands for anything, as in "/:root/profile".
  final String? profileLocation;

  /// The path of the notifications page, for [showsNotifications]. Written like
  /// [profileLocation].
  final String? notificationsLocation;

  /// Whether [path] is the profile page or a page below it.
  bool showsProfile(String path) => _shows(profileLocation, path);

  /// Whether [path] is the notifications page or a page below it.
  bool showsNotifications(String path) => _shows(notificationsLocation, path);

  static bool _shows(String? at, String path) {
    if (at == null) return false;
    if (!at.contains('/:')) {
      return path == at || path.startsWith(at.endsWith('/') ? at : '$at/');
    }
    List<String> parts(String p) => [
      for (final s in p.split('/'))
        if (s.isNotEmpty) s,
    ];
    final want = parts(at);
    final have = parts(path);
    if (have.length < want.length) return false;
    for (var i = 0; i < want.length; i++) {
      if (!want[i].startsWith(':') && want[i] != have[i]) return false;
    }
    return true;
  }
}

/// Gives the [Fluent2Account] to the bars of the app. Put it above the
/// navigator.
///
/// ```dart
/// Fluent2AccountScope(account: account, child: child)
/// ```
class Fluent2AccountScope extends InheritedWidget {
  /// Gives [account] to [child].
  const Fluent2AccountScope({
    required this.account,
    required super.child,
    super.key,
  });

  /// The account.
  final Fluent2Account account;

  /// The account above [context]; null when there is none.
  static Fluent2Account? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<Fluent2AccountScope>()
      ?.account;

  @override
  bool updateShouldNotify(Fluent2AccountScope oldWidget) =>
      account != oldWidget.account;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Fluent2Account>('account', account));
  }
}

/// The number on the bell.
class _BellCount extends StatelessWidget {
  const _BellCount(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      height: 16,
      padding: EdgeInsets.symmetric(horizontal: t.spacing.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.colors.statusDangerBackground3,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.colors.neutralBackground1),
      ),
      child: Text(
        count > 99
            ? '${RawWidgetsLocalizations.of(context).formatDecimal(99)}+'
            : RawWidgetsLocalizations.of(context).formatDecimal(count),
        textScaler: TextScaler.noScaling,
        style: t.caption2Strong.c(t.colors.neutralForegroundOnBrand).line(12),
      ),
    );
  }
}

/// The bell of the app's bars, with the number of unread notifications.
class Fluent2Bell extends StatelessWidget {
  /// The bell for [account].
  const Fluent2Bell({required this.account, this.style, super.key});

  /// The account with the unread notifications.
  final Fluent2Account account;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.iconButton].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final open = account.onNotifications;
    final n = account.unread;
    return Fluent2IconButton(
      const Fluent2Icon(Fluent2Icons.alert),
      semanticLabel: n > 0
          ? Fluent2Localizations.of(context).notificationsUnread(n)
          : Fluent2Localizations.of(context).notifications,
      onPressed: open == null ? null : () => open(context),
      badge: n > 0 ? _BellCount(n) : null,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties.add(DiagnosticsProperty<Fluent2Account>('account', account));
  }
}
