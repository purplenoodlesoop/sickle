import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/store/panel.dart";
import "package:shell/sidebar/widget/panel_header.dart";
import "package:shell/sidebar/widget/tab_icon.dart";

final archiveSearched = Event<String>();

final archiveQuery = Store<String>.accum((ctx) {
  ctx.on(archiveSearched).set((text) => text.trim().toLowerCase());
  return "";
});

final shownArchive = Store<IList<ArchivedView>>.derive((s) {
  final q = archiveQuery(s);
  return archive(s)
      .where(
        (entry) =>
            q.isEmpty ||
            entry.title.toLowerCase().contains(q) ||
            entry.url.toLowerCase().contains(q),
      )
      .toIList();
});

class ArchivePanel extends StatelessWidget {
  const ArchivePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.state(shownArchive);
    final api = context.state(host, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PanelHeader(
          title: "Archived",
          onClose: () => panelClosed(Caffeine.of(context)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
          child: TextField(
            onChanged: (text) =>
                Caffeine.of(context).fire(archiveSearched, text),
            style: TextStyle(fontSize: 12, color: context.palette.text),
            decoration: InputDecoration(
              isDense: true,
              hintText: "Search archived tabs",
              hintStyle: TextStyle(color: context.palette.muted, fontSize: 12),
              filled: true,
              fillColor: context.palette.raised,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final entry in entries) _ArchivedRow(entry: entry, api: api),
              if (entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    "Nothing archived yet",
                    style: TextStyle(color: context.palette.muted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArchivedRow extends StatelessWidget {
  const _ArchivedRow({required this.entry, required this.api});

  final ArchivedView entry;
  final SidebarHost api;

  @override
  Widget build(BuildContext context) {
    final when = DateTime.fromMillisecondsSinceEpoch(entry.archivedAtMillis);
    final tab = TabView(
      id: entry.id,
      url: entry.url,
      title: entry.title,
      live: false,
      loading: false,
      selected: false,
      hasHome: false,
      awayFromHome: false,
      localhost: false,
      audible: false,
      muted: false,
      hasVideo: false,
      autoplayAllowed: false,
      pictureInPicture: true,
      blocking: true,
      faviconUrl: entry.faviconUrl,
      canGoBack: false,
      canGoForward: false,
      translated: false,
      activatedAtMillis: entry.archivedAtMillis,
    );
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => api.restoreArchived(entry.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            TabIcon(tab: tab),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: context.palette.text),
                  ),
                  Text(
                    _ago(when),
                    style: TextStyle(
                      fontSize: 11,
                      color: context.palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: "Remove",
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => api.removeArchived(entry.id),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close,
                    size: 13,
                    color: context.palette.muted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _ago(DateTime when) {
    final diff = DateTime.now().difference(when);
    if (diff.inMinutes < 1) {
      return "just now";
    }
    if (diff.inHours < 1) {
      return "${diff.inMinutes} min ago";
    }
    if (diff.inDays < 1) {
      return "${diff.inHours} h ago";
    }
    return "${diff.inDays} d ago";
  }
}
