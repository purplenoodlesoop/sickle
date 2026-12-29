import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/settings/widget/settings_panel.dart";

class WebsiteDataSection extends StatelessWidget {
  const WebsiteDataSection({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("WEBSITE DATA"),
        Text(
          "Cookies, storage and caches. Clearing signs you out; "
          "history, tabs and site permissions are kept.",
          style: TextStyle(fontSize: 11, color: context.palette.muted),
        ),
        TextButton(
          onPressed: () => unawaited(api.run("action:clearSiteData", "")),
          child: const Text("Clear data for this site…"),
        ),
        TextButton(
          onPressed: () => unawaited(api.run("action:clearAllData", "")),
          child: const Text("Clear all website data…"),
        ),
      ],
    );
  }
}
