import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/settings/store/boosts.dart";
import "package:shell/settings/widget/boost_editor.dart";
import "package:shell/settings/widget/small_switch.dart";
import "package:shell/sidebar/store/panel.dart";
import "package:shell/sidebar/widget/panel_header.dart";

class BoostsPanel extends StatelessWidget {
  const BoostsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final all = context.state(boosts);
    final editing = context.state(editingBoost);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelHeader(
          title: "Boosts",
          onClose: () => panelClosed(Caffeine.of(context)),
        ),
        Expanded(
          child: editing != null
              ? BoostEditor(boost: editing, key: ValueKey(editing.id))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  children: [
                    TextButton.icon(
                      onPressed: () => boostCreated(Caffeine.of(context)),
                      icon: const Icon(Icons.add, size: 14),
                      label: const Text("Boost this site"),
                    ),
                    if (all.isEmpty)
                      Text(
                        "A Boost restyles a site: colours, font, hidden "
                        "elements, your own CSS and JavaScript.",
                        style: TextStyle(
                          fontSize: 11,
                          color: context.palette.muted,
                        ),
                      ),
                    for (final boost in all) _BoostRow(boost: boost),
                    const SizedBox(height: 12),
                    const _ImportRow(),
                  ],
                ),
        ),
      ],
    );
  }
}

class _BoostRow extends StatelessWidget {
  const _BoostRow({required this.boost});

  final BoostView boost;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => Caffeine.of(context).fire(boostEdited, boost),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          children: [
            Icon(
              Icons.auto_fix_high,
              size: 14,
              color: boost.matchesCurrent
                  ? context.palette.accent
                  : context.palette.muted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    boost.name,
                    style: TextStyle(fontSize: 12, color: context.palette.text),
                  ),
                  Text(
                    boost.patterns.join(", "),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: context.palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            SmallSwitch(
              value: boost.enabled,
              onChanged: (value) => unawaited(
                api.saveBoost(
                  BoostView(
                    id: boost.id,
                    name: boost.name,
                    patterns: boost.patterns,
                    enabled: value,
                    colorScheme: boost.colorScheme,
                    font: boost.font,
                    zaps: boost.zaps,
                    allowScriptsOnSensitive: boost.allowScriptsOnSensitive,
                    css: boost.css,
                    script: boost.script,
                    matchesCurrent: boost.matchesCurrent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImportRow extends StatefulWidget {
  const _ImportRow();

  @override
  State<_ImportRow> createState() => _ImportRowState();
}

class _ImportRowState extends State<_ImportRow> {
  final _url = TextEditingController();

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: _url,
          style: TextStyle(fontSize: 12, color: context.palette.text),
          decoration: InputDecoration(
            isDense: true,
            hintText: "Import from URL or file path",
            hintStyle: TextStyle(fontSize: 12, color: context.palette.muted),
            filled: true,
            fillColor: context.palette.raised,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 7,
            ),
          ),
          onSubmitted: (text) => _import(context, text),
        ),
      ),
      TextButton(
        onPressed: () => _import(context, _url.text),
        child: const Text("Import"),
      ),
    ],
  );

  void _import(BuildContext context, String text) {
    if (text.trim().isEmpty) {
      return;
    }
    boostImported(Caffeine.of(context), text.trim());
    _url.clear();
  }
}
