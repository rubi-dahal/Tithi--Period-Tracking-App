import 'package:material_ui/material_ui.dart';

/// An app-bar title that is never cut short: when it is too long for the
/// bar (a long translation, or large text), it shrinks just enough to fit.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}
