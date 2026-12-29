import "dart:async";
import "dart:io";

import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/sidebar/widget/action_menu.dart";
import "package:shell/sidebar/widget/pressable.dart";

class ExtensionsTray extends StatelessWidget {
  const ExtensionsTray({super.key});

  @override
  Widget build(BuildContext context) {
    final shown = context
        .state(extensions)
        .where((e) => e.enabled && e.hasAction)
        .toList();
    if (shown.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
      child: Wrap(
        spacing: 2,
        children: [
          for (final extension in shown)
            ExtensionButton(key: ValueKey(extension.id), extension: extension),
        ],
      ),
    );
  }
}

class ExtensionButton extends StatelessWidget {
  const ExtensionButton({required this.extension, super.key});

  final ExtensionView extension;

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return Tooltip(
      message: extension.name,
      child: GestureDetector(
        onSecondaryTapUp: (details) =>
            _menu(context, api, details.globalPosition),
        child: Pressable(
          child: InkWell(
            borderRadius: BorderRadius.circular(7),
            onTap: () => _perform(context, api),
            child: SizedBox(
              width: 28,
              height: 26,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ExtensionIcon(path: extension.iconPath, size: 16),
                  if (extension.badge.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 1,
                      child: _Badge(text: extension.badge),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _perform(BuildContext context, SidebarHost api) {
    final box = context.findRenderObject();
    if (box is! RenderBox) {
      return;
    }
    final origin = box.localToGlobal(Offset.zero);
    unawaited(
      api.extensionAction(
        extension.id,
        origin.dx,
        origin.dy,
        box.size.width,
        box.size.height,
      ),
    );
  }

  Future<void> _menu(BuildContext context, SidebarHost api, Offset at) =>
      showActionMenu(context, at, [
        PopupMenuItem(
          enabled: extension.hasOptions,
          value: () => api.openExtensionOptions(extension.id),
          child: const Text("Options…"),
        ),
        PopupMenuItem(
          value: () => api.toggleExtensionOnSite(extension.id),
          child: const Text("On this site: turn off or on"),
        ),
        PopupMenuItem(
          value: () => api.setExtensionEnabled(extension.id, false),
          child: const Text("Disable"),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: () => api.removeExtension(extension.id),
          child: const Text("Remove"),
        ),
      ]);
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(
      color: context.palette.accent,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 8,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
  );
}

class ExtensionIcon extends StatelessWidget {
  const ExtensionIcon({required this.path, required this.size, super.key});

  final String? path;
  final double size;

  @override
  Widget build(BuildContext context) {
    final file = path;
    if (file == null) {
      return Icon(Icons.extension, size: size, color: context.palette.muted);
    }
    return Image.file(
      File(file),
      width: size,
      height: size,
      errorBuilder: (_, _, _) =>
          Icon(Icons.extension, size: size, color: context.palette.muted),
    );
  }
}
