import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/settings/store/extensions.dart";
import "package:shell/settings/widget/settings_field.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/small_switch.dart";
import "package:shell/sidebar/widget/extensions_tray.dart";

class ExtensionsSection extends StatelessWidget {
  const ExtensionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final installed = context.state(extensions);
    final notice = context.state(extensionNotice);
    final api = context.state(host, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("EXTENSIONS"),
        if (installed.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              "Paste a Chrome Web Store link, or press Add to Sickle "
              "on an extension's store page.",
              style: TextStyle(fontSize: 11, color: context.palette.muted),
            ),
          ),
        for (final extension in installed)
          _ExtensionRow(key: ValueKey(extension.id), extension: extension),
        const _InstallField(),
        Row(
          children: [
            TextButton(
              onPressed: () => unawaited(api.installExtensionFile()),
              child: const Text("Install from file…"),
            ),
            TextButton(
              onPressed: () => updatesChecked(Caffeine.of(context)),
              child: const Text("Check for updates"),
            ),
          ],
        ),
        if (notice != null)
          Text(
            notice,
            style: TextStyle(fontSize: 11, color: context.palette.muted),
          ),
      ],
    );
  }
}

class _ExtensionRow extends StatelessWidget {
  const _ExtensionRow({required this.extension, super.key});

  final ExtensionView extension;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    final error = extension.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          ExtensionIcon(path: extension.iconPath, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  extension.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  extension.version,
                  style: TextStyle(fontSize: 11, color: context.palette.muted),
                ),
                if (error != null) _Errors(text: error),
              ],
            ),
          ),
          if (extension.hasOptions)
            _Action(
              icon: Icons.tune,
              tip: "Options",
              onTap: () => unawaited(api.openExtensionOptions(extension.id)),
            ),
          _Action(
            icon: Icons.close,
            tip: "Remove",
            onTap: () => unawaited(api.removeExtension(extension.id)),
          ),
          const SizedBox(width: 4),
          SmallSwitch(
            value: extension.enabled,
            onChanged: (value) =>
                unawaited(api.setExtensionEnabled(extension.id, value)),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.tip, required this.onTap});

  final IconData icon;
  final String tip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tip,
    child: InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, size: 13, color: context.palette.muted),
      ),
    ),
  );
}

class _InstallField extends StatefulWidget {
  const _InstallField();

  @override
  State<_InstallField> createState() => _InstallFieldState();
}

class _InstallFieldState extends State<_InstallField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: SettingsField(
          controller: _controller,
          hint: "Chrome Web Store link",
          onBackground: true,
        ),
      ),
      const SizedBox(width: 6),
      TextButton(onPressed: _submit, child: const Text("Install")),
    ],
  );

  void _submit() {
    final link = _controller.text.trim();
    if (link.isEmpty) {
      return;
    }
    installLinkSubmitted(Caffeine.of(context), link);
    _controller.clear();
  }
}

class _Errors extends StatefulWidget {
  const _Errors({required this.text});

  final String text;

  @override
  State<_Errors> createState() => _ErrorsState();
}

class _ErrorsState extends State<_Errors> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final lines = widget.text
        .split(RegExp(r"(?<=\.)\s+(?=Unable|[A-Z])"))
        .where((line) => line.trim().isNotEmpty)
        .toList();
    final count = lines.length;
    final summary = count == 1 ? "1 load error" : "$count load errors";
    return InkWell(
      onTap: () => setState(() => _open = !_open),
      child: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _open ? Icons.expand_more : Icons.chevron_right,
                  size: 12,
                  color: context.palette.danger,
                ),
                Text(
                  summary,
                  style: TextStyle(fontSize: 11, color: context.palette.danger),
                ),
              ],
            ),
            if (_open)
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    line,
                    style: TextStyle(
                      fontSize: 10,
                      color: context.palette.muted,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
