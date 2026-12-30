// The demo account shell: who the app belongs to, as its chrome shows them
// (the bell and the avatar at a top bar's end, the sidebar's foot). App
// chrome, exported from the host library, not the main one.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../localizations.dart';
import 'avatar/avatar.dart';
import 'icon-button/round_button.dart';
import '../parts/styled.dart';
import '../theme.dart';

/// The person who uses the app, for the bell and the avatar in the top bar and
/// for the account at the bottom of the sidebar. A [FrostedAccountScope] above
/// the router gives it to them.
///
/// ```dart
/// FrostedAccount(name: Text('Maren Holt'), initials: 'MH', meta: Text('Profile and settings'), unread: 1, onProfile: (context) => Navigator.of(context).pushNamed('/profile'))
/// ```
@immutable
class FrostedAccount {
  /// An account with a [name] and [initials].
  const FrostedAccount({
    required this.name,
    required this.initials,
    this.meta,
    this.unread = 0,
    this.onProfile,
    this.onNotifications,
    this.profileLocation,
    this.notificationsLocation,
  });

  /// The name, shown in the sidebar.
  final Widget name;

  /// One or two letters for the avatar.
  final String initials;

  /// The text below the name.
  final Widget? meta;

  /// How many notifications are unread. With more than none the bell has a dot.
  final int unread;

  /// Opens the profile. The context is that of the button.
  final void Function(BuildContext context)? onProfile;

  /// Opens the notifications.
  final void Function(BuildContext context)? onNotifications;

  /// The path of the profile, where the account in the sidebar looks selected,
  /// as '/home/profile'. A segment such as `:root` stands for any other, as in
  /// '/:root/profile'.
  final String? profileLocation;

  /// The path of the notifications, written as [profileLocation]. No item of
  /// the sidebar looks selected there.
  final String? notificationsLocation;

  /// Whether [path] is the profile, or a page below it.
  bool showsProfile(String path) => _shows(profileLocation, path);

  /// Whether [path] is the notifications, or a page below them.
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

/// Gives the [FrostedAccount] to the bars and the sidebar. Put it above the
/// router.
///
/// ```dart
/// FrostedAccountScope(account: account, child: child)
/// ```
class FrostedAccountScope extends InheritedWidget {
  /// Gives [account] to [child].
  const FrostedAccountScope({
    required this.account,
    required super.child,
    super.key,
  });

  /// The account.
  final FrostedAccount account;

  /// The account at [context], or null. Without one the bars show no bell and
  /// no avatar.
  static FrostedAccount? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<FrostedAccountScope>()
      ?.account;

  @override
  bool updateShouldNotify(FrostedAccountScope oldWidget) =>
      account != oldWidget.account;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<FrostedAccount>('account', account));
  }
}

/// The bell and the avatar of an [account], for the end of a top bar. For
/// Frosted's own bars.
///
/// ```dart
/// FrostedAccountMarks(account: const FrostedAccount(name: Text('Maya Chen'), initials: 'MC'))
/// ```
class FrostedAccountMarks extends StatelessWidget {
  /// The bell and the avatar of an [account].
  const FrostedAccountMarks({
    required this.account,
    this.bell = true,
    this.avatar = true,
    this.bellKey,
    this.avatarKey,
    this.style,
    super.key,
  });

  /// The account.
  final FrostedAccount account;

  /// Whether it has the bell.
  final bool bell;

  /// Whether it has the avatar.
  final bool avatar;

  /// The key of the bell.
  final Key? bellKey;

  /// The key of the avatar.
  final Key? avatarKey;

  /// Its style, over [FrostedComponentThemes.appBar], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: FrostedChromeMetrics.barEndGap,
    children: [
      if (bell) _bellOf(context, account, key: bellKey),
      if (avatar) _avatarOf(context, account, key: avatarKey),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<FrostedAccount>('account', account))
      ..add(FlagProperty('bell', value: bell, ifFalse: 'bell: false'))
      ..add(FlagProperty('avatar', value: avatar, ifFalse: 'avatar: false'))
      ..add(DiagnosticsProperty<Key>('bellKey', bellKey, defaultValue: null))
      ..add(
        DiagnosticsProperty<Key>('avatarKey', avatarKey, defaultValue: null),
      );
  }
}

/// The bell of an [account].
Widget _bellOf(BuildContext context, FrostedAccount account, {Key? key}) {
  final open = account.onNotifications;
  return FrostedBell(
    key: key,
    unread: account.unread,
    onPressed: open == null ? null : () => open(context),
  );
}

/// The avatar of an [account].
Widget _avatarOf(BuildContext context, FrostedAccount account, {Key? key}) {
  final open = account.onProfile;
  return FrostedAvatar(
    account.initials,
    key: key,
    name: FrostedLocalizations.of(context).profileAndSettings,
    onPressed: open == null ? null : () => open(context),
  );
}

/// A bell for a top bar, which opens the notifications. With [unread] ones it
/// has a dot, and a screen reader reads how many there are.
///
/// ```dart
/// FrostedBell(unread: 1, onPressed: () => Navigator.of(context).pushNamed('/notifications'))
/// ```
class FrostedBell extends StatelessWidget {
  /// A bell with the number of [unread] notifications.
  const FrostedBell({
    required this.unread,
    required this.onPressed,
    this.style,
    super.key,
  });

  /// How many notifications are unread.
  final int unread;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Its style, over [FrostedComponentThemes.appBar], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.appBar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => FrostedIconButton(
    const Icon(FrostedGlyphs.bell),
    semanticLabel: FrostedLocalizations.of(context).unreadNotifications(unread),
    badge: unread > 0,
    onPressed: onPressed,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IntProperty('unread', unread))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}
