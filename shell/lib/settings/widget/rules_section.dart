import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/store/rules.dart";
import "package:shell/settings/widget/rule_editor.dart";
import "package:shell/settings/widget/settings_panel.dart";

class RulesSection extends StatelessWidget {
  const RulesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final all = context.state(rules);
    final editing = context.state(editingRule);
    final current = context.state(spaceView);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: SectionLabel("AIR TRAFFIC CONTROL")),
            if (editing == null)
              TextButton.icon(
                onPressed: () => Caffeine.of(context).fire(
                  ruleEdited,
                  RuleView(
                    id: "",
                    spaceId: current?.spaceId ?? "",
                    tier: "today",
                    littleWindow: false,
                  ),
                ),
                icon: const Icon(Icons.add, size: 14),
                label: const Text("Rule"),
              ),
          ],
        ),
        if (editing != null) RuleEditor(rule: editing),
        if (all.isEmpty && editing == null)
          Text(
            Device.phone
                ? "Rules send links to a Space or folder."
                : "Rules send links to a Space, folder or Little window.",
            style: TextStyle(fontSize: 11, color: context.palette.muted),
          ),
        for (final rule in all) _RuleRow(rule: rule),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.rule});

  final RuleView rule;

  @override
  Widget build(BuildContext context) {
    final all = context.state(spaces);
    final space = all.where((s) => s.id == rule.spaceId).firstOrNull;
    final match = [
      if (rule.domain case final String d when d.isNotEmpty) d,
      if (rule.pattern case final String p when p.isNotEmpty) p,
      if (rule.sourceApp case final String a when a.isNotEmpty) "from $a",
    ].join(" · ");
    final target = rule.littleWindow
        ? "Little window"
        : "${space?.name ?? "?"} · ${rule.tier}";
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => Caffeine.of(context).fire(ruleEdited, rule),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    match.isEmpty ? "(matches nothing)" : match,
                    style: TextStyle(fontSize: 12, color: context.palette.text),
                  ),
                  Text(
                    "→ $target",
                    style: TextStyle(
                      fontSize: 11,
                      color: context.palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              iconSize: 14,
              onPressed: () => ruleDeleted(Caffeine.of(context), rule.id),
              icon: Icon(Icons.delete_outline, color: context.palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}
