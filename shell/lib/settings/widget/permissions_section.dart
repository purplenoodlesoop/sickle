import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/settings/store/permissions.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/small_switch.dart";

/// Every answer given to a site's camera, microphone, location or notifications
/// request, with a switch to change it and a cross to forget it so the site
/// asks again.
class PermissionsSection extends StatefulWidget {
  const PermissionsSection({super.key});

  @override
  State<PermissionsSection> createState() => _PermissionsSectionState();
}

class _PermissionsSectionState extends State<PermissionsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        permissionsAsked(Caffeine.of(context));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final answers = context.state(permissions);
    final note = TextStyle(fontSize: 11, color: context.palette.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("SITE PERMISSIONS"),
        if (answers.isEmpty)
          Text(
            Device.phone
                ? "Sites you allow or refuse the camera, microphone or "
                      "location appear here."
                : "Sites you allow or refuse the camera, microphone, location "
                      "or notifications appear here.",
            style: note,
          )
        else ...[
          for (final answer in answers) _PermissionRow(answer),
          Text(
            "A change applies the next time the site asks; reload its tab. "
            "Forget one and the site asks again.",
            style: note,
          ),
        ],
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow(this.answer);

  final PermissionView answer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                answer.host,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                answer.title,
                style: TextStyle(fontSize: 11, color: context.palette.muted),
              ),
            ],
          ),
        ),
        SmallSwitch(
          value: answer.granted,
          onChanged: (value) =>
              permissionSet(Caffeine.of(context), (answer, value)),
        ),
        Tooltip(
          message: "Forget, so the site asks again",
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => permissionForgotten(Caffeine.of(context), answer),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.close, size: 13, color: context.palette.faint),
            ),
          ),
        ),
      ],
    ),
  );
}
