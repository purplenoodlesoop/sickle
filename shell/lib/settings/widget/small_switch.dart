import "package:cupertino_ui/cupertino_ui.dart";
import "package:shell/app/theme.dart";

class SmallSwitch extends StatelessWidget {
  const SmallSwitch({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 36,
    height: 22,
    child: FittedBox(
      child: CupertinoSwitch(
        value: value,
        activeTrackColor: context.palette.accent,
        onChanged: onChanged,
      ),
    ),
  );
}
