import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/settings/store/boosts.dart";
import "package:shell/settings/widget/settings_field.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/small_switch.dart";

class BoostEditor extends StatefulWidget {
  const BoostEditor({required this.boost, super.key});

  final BoostView boost;

  @override
  State<BoostEditor> createState() => _BoostEditorState();
}

class _BoostEditorState extends State<BoostEditor> {
  late final _name = TextEditingController(text: widget.boost.name);
  late final _patterns = TextEditingController(
    text: widget.boost.patterns.join("\n"),
  );
  late final _font = TextEditingController(text: widget.boost.font ?? "");
  late final _css = TextEditingController(text: widget.boost.css);
  late final _script = TextEditingController(text: widget.boost.script);
  late String _scheme = widget.boost.colorScheme;
  late List<String> _zaps = List.of(widget.boost.zaps);
  late bool _allowSensitive = widget.boost.allowScriptsOnSensitive;

  @override
  void didUpdateWidget(BoostEditor old) {
    super.didUpdateWidget(old);
    if (old.boost.zaps.length != widget.boost.zaps.length) {
      setState(() => _zaps = List.of(widget.boost.zaps));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _patterns, _font, _css, _script]) {
      c.dispose();
    }
    super.dispose();
  }

  BoostView _current() => BoostView(
    id: widget.boost.id,
    name: _name.text.trim().isEmpty ? "Boost" : _name.text.trim(),
    patterns: _patterns.text.split("\n").map((p) => p.trim()).toList(),
    enabled: widget.boost.enabled,
    colorScheme: _scheme,
    font: _font.text.trim().isEmpty ? null : _font.text.trim(),
    zaps: _zaps,
    allowScriptsOnSensitive: _allowSensitive,
    css: _css.text,
    script: _script.text,
    matchesCurrent: widget.boost.matchesCurrent,
  );

  void _save() {
    final scope = Caffeine.of(context);
    boostSaved(scope, _current());
    scope.fire(boostEdited, null);
  }

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: [
        SettingsField(controller: _name, hint: "Name"),
        SettingsField(
          controller: _patterns,
          hint: "URL patterns, one per line, * matches anything",
          lines: 2,
        ),
        SettingRow(
          label: "Colour scheme",
          control: Choice(
            value: _scheme,
            options: const {"auto": "As is", "dark": "Dark", "light": "Light"},
            onChanged: (v) => setState(() => _scheme = v),
          ),
        ),
        SettingsField(controller: _font, hint: "Font family, optional"),
        const SectionLabel("ZAPPED ELEMENTS"),
        for (final (index, zap) in _zaps.indexed)
          Row(
            children: [
              Expanded(
                child: Text(
                  zap,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: context.palette.text),
                ),
              ),
              IconButton(
                iconSize: 14,
                onPressed: () => setState(() => _zaps.removeAt(index)),
                icon: Icon(Icons.close, color: context.palette.muted),
              ),
            ],
          ),
        TextButton.icon(
          onPressed: () {
            boostSaved(Caffeine.of(context), _current());
            unawaited(api.startZapPicker());
          },
          icon: const Icon(Icons.highlight_alt, size: 14),
          label: const Text("Zap an element on the page"),
        ),
        const SectionLabel("CSS"),
        SettingsField(
          controller: _css,
          hint: "Custom CSS",
          lines: 6,
          mono: true,
        ),
        const SectionLabel("JAVASCRIPT"),
        SettingsField(
          controller: _script,
          hint: "Custom JavaScript",
          lines: 6,
          mono: true,
        ),
        SettingRow(
          label: "Run script on pages with password or payment fields",
          control: SmallSwitch(
            value: _allowSensitive,
            onChanged: (v) => setState(() => _allowSensitive = v),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () =>
                  boostDeleted(Caffeine.of(context), widget.boost.id),
              child: Text(
                "Delete",
                style: TextStyle(color: context.palette.danger),
              ),
            ),
            TextButton(
              onPressed: () => unawaited(api.exportBoost(widget.boost.id)),
              child: const Text("Export…"),
            ),
            TextButton(
              onPressed: () => Caffeine.of(context).fire(boostEdited, null),
              child: const Text("Cancel"),
            ),
            TextButton(onPressed: _save, child: const Text("Save")),
          ],
        ),
      ],
    );
  }
}
