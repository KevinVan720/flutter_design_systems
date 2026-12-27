# ant_design_ui

Ant Design for Flutter: white cards on pale grey, thin lines, one blue for what matters, and the wave after a click. A
wide window gets Ant Design's parts, a phone gets Ant Design Mobile's.

An independent Flutter version of the open-source Ant Design, not affiliated with or endorsed by Ant Group.

## A first app

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  AntApp(
    title: 'Hello',
    theme: AntThemeData.light(),
    darkTheme: AntThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: AntButton(
          type: AntButtonType.primary,
          onPressed: () => showAntMessage(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Making it yours

```dart
AntThemeData.light(
  primary: AntHue.purple.color, // or any colour: its ten steps are worked out
  density: AntDensity.compact, // the compact look, on a computer
  formFactor: AntFormFactor.desktop, // the same parts at every width
)
```

Below 600 the window has the phone's parts and sizes; `formFactor` keeps one of the two. An `AntStyle` changes one kind
of part in the theme, or one part where it stands.

## Licence

The values, shapes and icons come from [Ant Design](https://github.com/ant-design/ant-design), [Ant Design
Mobile](https://github.com/ant-design/ant-design-mobile) and [Ant Design
Icons](https://github.com/ant-design/ant-design-icons), all under the MIT licence. Its text is in `THIRD_PARTY_NOTICES`.
