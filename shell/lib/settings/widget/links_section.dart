import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/small_switch.dart";

class LinksSection extends StatelessWidget {
  const LinksSection({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.state(spaceView);
    final api = context.state(host, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("LINKS"),
        if (!Device.phone)
          SettingRow(
            label: "Links from other apps open in",
            control: Choice(
              value: current?.externalLinks ?? "littleWindow",
              options: const {
                "littleWindow": "a Little window",
                "mainWindow": "the main window",
              },
              onChanged: (value) => unawaited(api.setExternalLinks(value)),
            ),
          ),
        SettingRow(
          label: "Apply routing rules within a Space",
          control: SmallSwitch(
            value: current?.rulesWithinSpace ?? false,
            onChanged: (value) => unawaited(api.setRulesWithinSpace(value)),
          ),
        ),
        TextButton(
          onPressed: () => unawaited(api.run("action:makeDefaultBrowser", "")),
          child: const Text("Make Sickle the default browser…"),
        ),
      ],
    );
  }
}
