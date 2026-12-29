import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/core/core_port.dart";
import "package:shell/settings/store/sync.dart";
import "package:shell/settings/widget/settings_panel.dart";
import "package:shell/settings/widget/sync_linking.dart";
import "package:shell/settings/widget/sync_start.dart";
import "package:sickle_core/sickle_core.dart" as core;

class SyncSection extends StatelessWidget {
  const SyncSection({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.state(syncStatus);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel("SYNC"),
        switch (status) {
          core.SyncOff(:final note) => SyncStart(note: note),
          core.SyncWorking(:final server) => _Server(
            server: server,
            detail: "Connecting…",
          ),
          core.SyncFailed(:final server, :final problem) => _Server(
            server: server,
            detail: "Can't reach the server: $problem",
            problem: true,
          ),
          core.SyncLive(:final server, :final peers) => _Live(
            server: server,
            peers: peers.toList(),
          ),
        },
      ],
    );
  }
}

class _Server extends StatelessWidget {
  const _Server({
    required this.server,
    required this.detail,
    this.problem = false,
  });

  final String server;
  final String detail;
  final bool problem;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        Uri.tryParse(server)?.host ?? server,
        style: TextStyle(fontSize: 13, color: context.palette.text),
      ),
      Text(
        detail,
        style: TextStyle(
          fontSize: 11,
          color: problem ? context.palette.danger : context.palette.muted,
        ),
      ),
      const _Stop(),
    ],
  );
}

class _Live extends StatelessWidget {
  const _Live({required this.server, required this.peers});

  final String server;
  final List<core.Peer> peers;

  @override
  Widget build(BuildContext context) {
    final syncer = context.state(corePort, listen: false).syncer;
    final note = TextStyle(fontSize: 11, color: context.palette.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Synced through ${Uri.tryParse(server)?.host ?? server}, "
          "end-to-end encrypted.",
          style: note,
        ),
        const SizedBox(height: 6),
        for (final peer in peers)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      peer.name,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.palette.text,
                      ),
                    ),
                    Text(
                      peer.me ? "This device" : "Seen ${_ago(peer.lastSeen)}",
                      style: note,
                    ),
                  ],
                ),
              ),
              if (!peer.me && syncer != null)
                TextButton(
                  onPressed: () => unawaited(syncer.unlink(peer.id)),
                  child: const Text("Unlink"),
                ),
            ],
          ),
        const SyncLinking(),
        const _Stop(),
      ],
    );
  }

  static String _ago(DateTime at) {
    final gone = DateTime.now().difference(at);
    return switch (gone) {
      _ when gone.inMinutes < 1 => "just now",
      _ when gone.inHours < 1 => "${gone.inMinutes} min ago",
      _ when gone.inDays < 1 => "${gone.inHours} h ago",
      _ => "${gone.inDays} days ago",
    };
  }
}

class _Stop extends StatelessWidget {
  const _Stop();

  @override
  Widget build(BuildContext context) {
    final syncer = context.state(corePort, listen: false).syncer;
    return TextButton(
      onPressed: syncer == null ? null : () => unawaited(syncer.stop()),
      child: const Text("Stop syncing"),
    );
  }
}
