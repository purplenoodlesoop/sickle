import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/widget/settings_panel.dart";

class SpaceSection extends StatelessWidget {
  const SpaceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.state(spaceView);
    final api = context.state(host, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel("THIS SPACE · ${current?.spaceName ?? ""}".toUpperCase()),
        SettingRow(
          label: "Archive Today tabs after",
          control: Choice(
            value: current?.archiveAfter ?? "day",
            options: const {
              "twelveHours": "12 hours",
              "day": "24 hours",
              "week": "7 days",
              "month": "30 days",
              "never": "Never",
            },
            onChanged: (value) => unawaited(api.setArchiveAfter(value)),
          ),
        ),
        SettingRow(
          label: "Peek links from",
          control: Choice(
            value: current?.peek ?? "pinned",
            options: const {
              "pinned": "Favorites and Pinned",
              "all": "Every tab",
              "off": "Nowhere",
            },
            onChanged: (value) => unawaited(api.setPeek(value)),
          ),
        ),
      ],
    );
  }
}
