import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/store/rules.dart";
import "package:shell/settings/widget/settings_field.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/small_switch.dart";

class RuleEditor extends StatefulWidget {
  const RuleEditor({required this.rule, super.key});

  final RuleView rule;

  @override
  State<RuleEditor> createState() => _RuleEditorState();
}

class _RuleEditorState extends State<RuleEditor> {
  late final _domain = TextEditingController(text: widget.rule.domain ?? "");
  late final _pattern = TextEditingController(text: widget.rule.pattern ?? "");
  late final _app = TextEditingController(text: widget.rule.sourceApp ?? "");
  late String _spaceId = widget.rule.spaceId;
  late String _tier = widget.rule.tier;
  late String? _folderId = widget.rule.folderId;
  late bool _little = widget.rule.littleWindow;

  @override
  void dispose() {
    _domain.dispose();
    _pattern.dispose();
    _app.dispose();
    super.dispose();
  }

  void _save() {
    String? clean(String text) => text.trim().isEmpty ? null : text.trim();
    ruleSaved(
      Caffeine.of(context),
      RuleView(
        id: widget.rule.id,
        domain: clean(_domain.text),
        pattern: clean(_pattern.text),
        sourceApp: clean(_app.text),
        spaceId: _spaceId,
        tier: _tier,
        folderId: _tier == "pinned" ? _folderId : null,
        littleWindow: _little,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = context.state(spaces).where((s) => !s.archived);
    final current = context.state(spaceView);
    final folders = current?.spaceId == _spaceId
        ? (current?.folders ?? [])
        : <FolderOption>[];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsField(
            controller: _domain,
            hint: "Domain, e.g. github.com",
            onBackground: true,
          ),
          SettingsField(
            controller: _pattern,
            hint: "URL pattern with *, optional",
            onBackground: true,
          ),
          SettingsField(
            controller: _app,
            hint: "Source app bundle id, optional",
            onBackground: true,
          ),
          const SizedBox(height: 6),
          SettingRow(
            label: "Open in",
            control: Choice(
              value: _spaceId,
              options: {for (final s in all) s.id: s.name},
              onChanged: (v) => setState(() {
                _spaceId = v;
                _folderId = null;
              }),
            ),
          ),
          SettingRow(
            label: "Tier",
            control: Choice(
              value: _tier,
              options: const {"today": "Today", "pinned": "Pinned"},
              onChanged: (v) => setState(() => _tier = v),
            ),
          ),
          if (_tier == "pinned" && folders.isNotEmpty)
            SettingRow(
              label: "Folder",
              control: Choice(
                value: _folderId ?? "",
                options: {"": "None", for (final f in folders) f.id: f.name},
                onChanged: (v) =>
                    setState(() => _folderId = v.isEmpty ? null : v),
              ),
            ),
          if (!Device.phone)
            SettingRow(
              label: "Little window instead",
              control: SmallSwitch(
                value: _little,
                onChanged: (v) => setState(() => _little = v),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Caffeine.of(context).fire(ruleEdited, null),
                child: const Text("Cancel"),
              ),
              TextButton(onPressed: _save, child: const Text("Save")),
            ],
          ),
        ],
      ),
    );
  }
}
