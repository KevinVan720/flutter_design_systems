import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/centred_sheet_route.dart';

/// How the page around was opened. [MinimalAppBar] and [MinimalScaffold] use it
/// to show a back or a close button by themselves.
enum MinimalRouteChrome {
  /// A first page, without a button.
  root,

  /// A page opened from another one, with a back button.
  pushed,

  /// A page in a sheet, with a close button.
  sheet;

  /// How the page around [context] was opened.
  static MinimalRouteChrome of(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route is RawBottomSheetRoute || route is MinimalCentredSheetRoute) {
      return sheet;
    }
    return route?.impliesAppBarDismissal ?? false ? pushed : root;
  }
}
