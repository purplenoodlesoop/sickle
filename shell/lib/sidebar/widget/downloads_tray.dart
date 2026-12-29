import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";

class DownloadsTray extends StatelessWidget {
  const DownloadsTray({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.state(downloads);
    if (items.isEmpty) {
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
        children: [for (final item in items) _DownloadRow(item: item)],
      ),
    );
  }
}

class _DownloadRow extends StatelessWidget {
  const _DownloadRow({required this.item});

  final DownloadView item;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    final done = item.state == DownloadState.done;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: done ? () => api.downloadAction(item.id, "open") : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                ),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                key: ValueKey(item.state),
                switch (item.state) {
                  DownloadState.running => Icons.downloading,
                  DownloadState.paused => Icons.pause_circle_outline,
                  DownloadState.done => Icons.check_circle,
                  DownloadState.failed => Icons.error_outline,
                },
                size: 15,
                color: switch (item.state) {
                  DownloadState.failed => context.palette.danger,
                  DownloadState.done => context.palette.accent,
                  _ => context.palette.muted,
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: context.palette.text),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child:
                        item.state == DownloadState.running ||
                            item.state == DownloadState.paused
                        ? Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: LinearProgressIndicator(
                              value: item.progress > 0 ? item.progress : null,
                              minHeight: 2,
                              color: context.palette.accent,
                              backgroundColor: context.palette.faint,
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
            if (done) ...[
              _Action(
                icon: Icons.folder_open,
                tip: "Reveal",
                onTap: () => api.downloadAction(item.id, "reveal"),
              ),
              _Action(
                icon: Icons.link,
                tip: "Copy path",
                onTap: () => api.downloadAction(item.id, "copyPath"),
              ),
            ],
            if (item.state == DownloadState.running) ...[
              _Action(
                icon: Icons.pause,
                tip: "Pause",
                onTap: () => api.downloadAction(item.id, "pause"),
              ),
              _Action(
                icon: Icons.close,
                tip: "Cancel",
                onTap: () => api.downloadAction(item.id, "cancel"),
              ),
            ] else if (item.state == DownloadState.paused) ...[
              _Action(
                icon: Icons.play_arrow,
                tip: "Resume",
                onTap: () => api.downloadAction(item.id, "resume"),
              ),
              _Action(
                icon: Icons.close,
                tip: "Dismiss",
                onTap: () => api.downloadAction(item.id, "dismiss"),
              ),
            ] else
              _Action(
                icon: Icons.close,
                tip: "Dismiss",
                onTap: () => api.downloadAction(item.id, "dismiss"),
              ),
          ],
        ),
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
