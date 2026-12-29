import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";

class LiveDot extends StatelessWidget {
  const LiveDot({required this.live, super.key});

  final bool live;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 6,
    height: 6,
    child: live
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: context.palette.muted,
              shape: BoxShape.circle,
            ),
          )
        : null,
  );
}
