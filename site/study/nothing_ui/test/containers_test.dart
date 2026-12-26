import 'package:nothing_ui/nothing_ui.dart';
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/containers.dart';

/// Northern Lights' containers are its panels. None may stand on another; a
/// field's well is a control, not a container.
void main() => checkContainers(
  look: 'Northern Lights',
  app: (launch, repository) =>
      StintNothing(launch: launch, repository: repository),
  kind: (widget) => widget is NothingCard ? 'panel' : null,
);
