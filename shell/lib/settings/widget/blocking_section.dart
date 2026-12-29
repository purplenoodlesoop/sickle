import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/store/blocking.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/small_switch.dart";

class BlockingSection extends StatelessWidget {
  const BlockingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.state(spaceView);
    final api = context.state(host, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("BLOCKING"),
        SettingRow(
          label: "Block ads and trackers",
          control: SmallSwitch(
            value: !(current?.blockingPaused ?? false),
            onChanged: (value) => unawaited(api.setBlockingPaused(!value)),
          ),
        ),
        if (Device.phone) ...[
          Text(
            "uBlock Origin with its default filter lists. Turn it off for a "
            "site that breaks from Ad blocking for this site.",
            style: TextStyle(fontSize: 11, color: context.palette.muted),
          ),
          TextButton(
            onPressed: () => unawaited(api.run("action:blockerSite", "")),
            child: const Text("Ad blocking for this site…"),
          ),
          TextButton(
            onPressed: () => unawaited(api.run("action:blockerSettings", "")),
            child: const Text("uBlock Origin settings…"),
          ),
        ] else
          Text(
            "EasyList and EasyPrivacy, refreshed daily. "
            "Turn blocking off per site from a tab's menu.",
            style: TextStyle(fontSize: 11, color: context.palette.muted),
          ),
        if (current?.blockingProblem case final problem?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              "Some rules could not be compiled: $problem",
              style: TextStyle(fontSize: 11, color: context.palette.danger),
            ),
          ),
        if (!Device.phone) ...[
          const SizedBox(height: 6),
          const _CustomRules(),
          TextButton(
            onPressed: () => unawaited(api.refreshFilters()),
            child: const Text("Refresh lists now"),
          ),
        ],
      ],
    );
  }
}

class _CustomRules extends StatefulWidget {
  const _CustomRules();

  @override
  State<_CustomRules> createState() => _CustomRulesState();
}

class _CustomRulesState extends State<_CustomRules> {
  final _controller = TextEditingController();
  var _loaded = "";

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.state(customRules);
    if (text != _loaded) {
      _loaded = text;
      _controller.text = text;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          minLines: 3,
          maxLines: null,
          style: TextStyle(
            fontSize: 11,
            color: context.palette.text,
            fontFamily: "Menlo",
          ),
          decoration: InputDecoration(
            isDense: true,
            hintText: "Custom rules in filter-list syntax, one per line",
            hintStyle: TextStyle(color: context.palette.muted, fontSize: 11),
            filled: true,
            fillColor: context.palette.raised,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(8),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () =>
                customRulesSaved(Caffeine.of(context), _controller.text),
            child: const Text("Save rules"),
          ),
        ),
      ],
    );
  }
}
