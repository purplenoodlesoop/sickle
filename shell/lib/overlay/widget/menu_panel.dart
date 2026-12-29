import "dart:async";

import "package:caffeine/caffeine.dart";
import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/mobile/widget/action_sheet.dart";
import "package:shell/overlay/model/menu.dart";
import "package:shell/overlay/store/menu.dart";
import "package:shell/overlay/widget/menu_entries.dart";
import "package:shell/settings/model/shortcut_label.dart";
import "package:shell/sidebar/widget/text_prompt.dart";

class MenuLayer extends StatelessWidget {
  const MenuLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final request = context.state(menu);
    if (request == null) {
      return const SizedBox.shrink();
    }
    return Positioned(
      left: request.x,
      top: request.y,
      child: MenuPanel(key: ValueKey(request), request: request),
    );
  }
}

class MenuPanel extends StatelessWidget {
  const MenuPanel({required this.request, super.key});

  final MenuRequest request;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    final entries = switch (request.kind) {
      MenuKind.tab => _tabEntries(context, api),
      MenuKind.folder => folderEntries(api, request.id),
      MenuKind.split => _splitEntries(context, api),
    };
    if (Device.phone) {
      return ActionSheet(
        title: _title(context),
        entries: entries,
        onClose: () => menuClosed(Caffeine.of(context)),
      );
    }
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          menuClosed(Caffeine.of(context));
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: () {},
        child: Material(
          color: context.palette.raised,
          elevation: 16,
          shadowColor: Colors.black54,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 200, maxWidth: 300),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries)
                    switch (entry) {
                      MenuItemEntry() => _MenuRow(entry: entry),
                      MenuDividerEntry() => Divider(
                        height: 9,
                        thickness: 1,
                        indent: 10,
                        endIndent: 10,
                        color: context.palette.faint,
                      ),
                    },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _title(BuildContext context) {
    final view = context.state(tiers);
    return switch (request.kind) {
      MenuKind.tab => view?.locate(request.id)?.$1.title ?? "Tab",
      MenuKind.folder => view?.item(request.id)?.folderName ?? "Folder",
      MenuKind.split => "Split View",
    };
  }

  List<MenuEntry> _tabEntries(BuildContext context, SidebarHost api) {
    final view = context.state(tiers);
    final found = view?.locate(request.id);
    if (found == null) {
      return const [];
    }
    final (tab, tier) = found;
    return tabEntries(
      api,
      tab: tab,
      tier: tier,
      selected: context.state(selectedTab),
      isPrivate: context.state(isPrivate),
      otherSpaces: context
          .state(spaces)
          .where(
            (s) => !s.archived && s.id != context.state(spaceView)?.spaceId,
          )
          .toList(),
      askEmoji: () => askText(
        context,
        title: "Tab icon",
        confirm: "Set",
        initial: tab.emoji ?? "",
        hint: "An emoji, or empty for the favicon",
      ),
    );
  }

  List<MenuEntry> _splitEntries(BuildContext context, SidebarHost api) {
    final view = context.state(tiers);
    final item = view?.item(request.id);
    if (item == null) {
      return const [];
    }
    final today = view?.today.contains(item) ?? false;
    return splitEntries(
      api,
      id: request.id,
      grid: item.splitLayout == "grid",
      today: today,
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.entry});

  final MenuItemEntry entry;

  @override
  Widget build(BuildContext context) {
    final action = entry.action;
    final shortcut = action == null
        ? null
        : context.state(menuShortcuts)[action];
    return InkWell(
      onTap: () {
        final scope = Caffeine.of(context);
        if (!entry.waits) {
          menuClosed(scope);
          unawaited(entry.run());
          return;
        }
        unawaited(() async {
          final keepOpen = await entry.run();
          if (!keepOpen) {
            menuClosed(scope);
          }
        }());
      },
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              child: entry.checked
                  ? Icon(Icons.check, size: 14, color: context.palette.text)
                  : null,
            ),
            Expanded(
              child: Text(
                entry.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: entry.danger
                      ? context.palette.danger
                      : context.palette.text,
                ),
              ),
            ),
            if (shortcut != null && shortcut.key != null)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  shortcut.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: "Menlo",
                    color: context.palette.faint,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
