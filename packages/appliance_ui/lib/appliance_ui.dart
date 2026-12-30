/// Appliance: components that look like a household appliance, of warm white
/// plastic (dark grey in dark mode), with buttons that go down, small lights
/// and one orange accent colour.
///
/// Put [ApplianceHost] in the `builder:` of an app, or use [ApplianceApp]; both
/// bring the theme and the toasts. A page is an [ApplianceScreen], or an
/// [ApplianceScaffold] with navigation, with its content on an [AppliancePanel]
/// or in an [ApplianceListGroup].
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';

export 'src/appliance.dart';
