import "dart:async";

import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/mobile/mobile_host.dart";
import "package:shell/mobile/store/link_menu.dart";
import "package:shell/mobile/store/peek.dart";
import "package:shell/mobile/widget/action_sheet.dart";
import "package:shell/overlay/widget/menu_entries.dart";

class LinkSheet extends StatelessWidget {
  const LinkSheet({super.key});

  static MenuItemEntry _entry(String label, Future<void> Function() run) =>
      MenuItemEntry(label, () async {
        await run();
        return false;
      });

  @override
  Widget build(BuildContext context) {
    final pressed = context.state(linkMenu);
    if (pressed == null) {
      return const SizedBox.shrink();
    }
    final scope = Caffeine.of(context);
    final host = scope.read(mobileHost);
    final link = pressed.link;
    final image = pressed.image;
    Future<void> copy(String text) =>
        Clipboard.setData(ClipboardData(text: text));
    final entries = <MenuEntry>[
      if (link != null) ...[
        _entry("Open in new tab", () => host.openTab(link)),
        _entry("Open in background", () => host.openTab(link, select: false)),
        _entry("Peek", () => scope.fire(peekOpened, link).settled),
        const MenuDividerEntry(),
        _entry("Copy link", () => copy(link)),
        _entry("Share link", () => host.pages.share(link, pressed.title ?? "")),
      ],
      if (image != null) ...[
        if (link != null) const MenuDividerEntry(),
        _entry("Open image in new tab", () => host.openTab(image)),
        _entry("Copy image link", () => copy(image)),
        _entry("Save image", () => host.pages.download(image)),
      ],
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => scope.fire(linkMenuClosed, null),
          child: const ColoredBox(color: Color(0x73000000)),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: ActionSheet(
            title: pressed.title?.trim().isNotEmpty == true
                ? pressed.title!
                : link ?? image ?? "",
            entries: entries,
            onClose: () => scope.fire(linkMenuClosed, null),
          ),
        ),
      ],
    );
  }
}
