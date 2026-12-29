import "dart:async";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/widget/tab_icon.dart";

class MediaTray extends StatelessWidget {
  const MediaTray({super.key});

  @override
  Widget build(BuildContext context) {
    final playing = context.state(playingTabs);
    if (playing.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.palette.faint, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final tab in playing) _MediaRow(tab: tab)],
      ),
    );
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow({required this.tab});

  final TabView tab;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          TabIcon(tab: tab, size: 14),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => unawaited(api.selectTab(tab.id)),
              child: Text(
                tab.mediaTitle ?? tab.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: context.palette.text),
              ),
            ),
          ),
          _Control(
            icon: Icons.pause,
            tip: "Pause",
            onTap: () => unawaited(api.mediaAction(tab.id, "toggle")),
          ),
          _Control(
            icon: tab.muted ? Icons.volume_off : Icons.volume_up,
            tip: tab.muted ? "Unmute" : "Mute",
            onTap: () => unawaited(api.mediaAction(tab.id, "mute")),
          ),
          _Control(
            icon: Icons.forward_10,
            tip: "Skip ahead",
            onTap: () => unawaited(api.mediaAction(tab.id, "skip")),
          ),
        ],
      ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({required this.icon, required this.tip, required this.onTap});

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
        child: Icon(icon, size: 15, color: context.palette.muted),
      ),
    ),
  );
}
