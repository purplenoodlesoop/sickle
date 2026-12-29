import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/widget/blocking_section.dart";
import "package:shell/settings/widget/extensions_section.dart";
import "package:shell/settings/widget/links_section.dart";
import "package:shell/settings/widget/permissions_section.dart";
import "package:shell/settings/widget/rules_section.dart";
import "package:shell/settings/widget/shortcuts_section.dart";
import "package:shell/settings/widget/space_section.dart";
import "package:shell/settings/widget/sync_section.dart";
import "package:shell/settings/widget/theme_section.dart";
import "package:shell/settings/widget/website_data_section.dart";
import "package:shell/sidebar/store/panel.dart";
import "package:shell/sidebar/widget/panel_header.dart";

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PanelHeader(
        title: "Settings",
        onClose: () => panelClosed(Caffeine.of(context)),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!context.state(isPrivate)) ...const [
                SettingsCard(child: SpaceSection()),
                SettingsCard(child: ThemeSection()),
              ],
              const SettingsCard(child: SyncSection()),
              const SettingsCard(child: LinksSection()),
              const SettingsCard(child: RulesSection()),
              const SettingsCard(child: PermissionsSection()),
              const SettingsCard(child: BlockingSection()),
              const SettingsCard(child: WebsiteDataSection()),
              if (!Device.phone) ...[
                if (!context.state(isPrivate))
                  const SettingsCard(child: ExtensionsSection()),
                const SettingsCard(child: ShortcutsSection()),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

class SettingsCard extends StatelessWidget {
  const SettingsCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(
      color: context.palette.raised,
      borderRadius: BorderRadius.circular(10),
      boxShadow: context.palette.lift,
    ),
    child: child,
  );
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: Theme.of(context).textTheme.labelSmall),
  );
}

class SettingRow extends StatelessWidget {
  const SettingRow({required this.label, required this.control, super.key});

  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 120),
          child: Align(alignment: Alignment.centerRight, child: control),
        ),
      ],
    ),
  );
}

class Choice extends StatelessWidget {
  const Choice({
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String value;
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.background,
      borderRadius: BorderRadius.circular(7),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: options.containsKey(value) ? value : options.keys.first,
        dropdownColor: Theme.of(context).popupMenuTheme.color,
        style: TextStyle(fontSize: 12, color: context.palette.text),
        borderRadius: BorderRadius.circular(8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        focusColor: Colors.transparent,
        isDense: true,
        items: [
          for (final entry in options.entries)
            DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        ],
        onChanged: (chosen) {
          if (chosen != null) {
            onChanged(chosen);
          }
        },
      ),
    ),
  );
}
