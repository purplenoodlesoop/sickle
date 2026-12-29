import "dart:async";

import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/core/core_port.dart";
import "package:shell/settings/store/sync.dart";
import "package:shell/settings/widget/settings_field.dart";
import "package:shell/sidebar/widget/text_prompt.dart";
import "package:sickle_core/sickle_core.dart" show SyncProblem;

class SyncStart extends StatefulWidget {
  const SyncStart({super.key, this.note});

  final String? note;

  @override
  State<SyncStart> createState() => _SyncStartState();
}

class _SyncStartState extends State<SyncStart> {
  final _server = TextEditingController();
  String? _problem;
  var _busy = false;

  @override
  void dispose() {
    _server.dispose();
    super.dispose();
  }

  Uri? get _address {
    final text = _server.text.trim();
    final uri = Uri.tryParse(text.contains("://") ? text : "https://$text");
    return uri == null || uri.host.isEmpty ? null : uri;
  }

  Future<void> _attempt(Future<void> Function() work) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await work();
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _problem = error is PlatformException
              ? "Couldn't open the code scanner. Use Link with a PIN instead."
              : error.syncProblem,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _withServer(Future<void> Function(Uri server) work) async {
    final address = _address;
    if (address == null) {
      setState(() => _problem = "Enter your sync server's address first.");
      return;
    }
    await _attempt(() => work(address));
  }

  @override
  Widget build(BuildContext context) {
    final syncer = context.state(corePort, listen: false).syncer;
    final scan = context.state(codeScanner);
    final note = TextStyle(fontSize: 11, color: context.palette.muted);
    final note_ = widget.note;
    final problem = _problem;
    if (syncer == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note_ != null) Text(note_, style: note),
        Text(
          "Sync Spaces, tabs, the archive and history through your own "
          "server. Everything is encrypted on this device first.",
          style: note,
        ),
        const SizedBox(height: 6),
        SettingsField(controller: _server, hint: "Sync server address"),
        if (problem != null)
          Text(
            problem,
            style: TextStyle(fontSize: 11, color: context.palette.danger),
          ),
        TextButton(
          onPressed: _busy ? null : () => _withServer(syncer.begin),
          child: const Text("Start syncing"),
        ),
        TextButton(
          onPressed: _busy
              ? null
              : () => _withServer((server) async {
                  final pin = await askText(
                    context,
                    title: "Enter the PIN shown on your other device",
                    confirm: "Link",
                    hint: "4 digits",
                  );
                  if (pin != null && pin.trim().isNotEmpty) {
                    await syncer.linkWithPin(server, pin.trim());
                  }
                }),
          child: const Text("Link with a PIN…"),
        ),
        TextButton(
          onPressed: _busy
              ? null
              : () => _attempt(() async {
                  final code = scan != null
                      ? await scan()
                      : await askText(
                          context,
                          title: "Paste the link code from your other device",
                          confirm: "Link",
                        );
                  if (code != null && code.trim().isNotEmpty) {
                    await syncer.linkWithCode(code);
                  }
                }),
          child: Text(
            Device.phone ? "Scan a link code…" : "Paste a link code…",
          ),
        ),
      ],
    );
  }
}
