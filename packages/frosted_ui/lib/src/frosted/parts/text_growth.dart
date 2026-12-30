import 'package:flutter/widgets.dart';

/// How much an avatar, a tag or an icon grows with the reader's text size, from
/// 1 to 2. For Frosted's own components.
double frostedTextGrowth(BuildContext context) =>
    (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.0);
