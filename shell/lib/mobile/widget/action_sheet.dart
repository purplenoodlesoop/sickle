import "dart:async";

import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/overlay/widget/menu_entries.dart";

class ActionSheet extends StatelessWidget {
  const ActionSheet({
    required this.title,
    required this.entries,
    required this.onClose,
    super.key,
  });

  final String title;
  final List<MenuEntry> entries;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final height = MediaQuery.sizeOf(context).height;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, offset, sheet) =>
          FractionalTranslation(translation: Offset(0, offset), child: sheet),
      child: Material(
        color: palette.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height * 0.8),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.muted,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: palette.text,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 8),
                    children: [
                      for (final entry in entries)
                        switch (entry) {
                          MenuItemEntry() => _Action(entry, onClose),
                          MenuDividerEntry() => Divider(
                            height: 12,
                            indent: 24,
                            endIndent: 24,
                            color: palette.faint,
                          ),
                        },
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.entry, this.onClose);

  final MenuItemEntry entry;
  final VoidCallback onClose;

  IconData get icon {
    final label = entry.label;
    return switch (entry.action) {
      "renameTab" => Icons.edit_outlined,
      "duplicateTab" => Icons.content_copy_outlined,
      "pinTab" => Icons.push_pin_outlined,
      "favoriteTab" => Icons.star_outline,
      "resetHome" => Icons.home_outlined,
      "copyLink" || "copyLinkMarkdown" => Icons.link,
      "closeTab" => Icons.inventory_2_outlined,
      _ when entry.checked => Icons.check,
      _ when label.startsWith("Move to") => Icons.drive_file_move_outline,
      _ when label.startsWith("Set icon") => Icons.emoji_emotions_outlined,
      _ when label.startsWith("Set as home") => Icons.home_outlined,
      _ when label.startsWith("New folder") => Icons.create_new_folder_outlined,
      _ when label.startsWith("Delete") => Icons.delete_outline,
      _ when label.startsWith("Rename") => Icons.edit_outlined,
      _ when label.startsWith("Copy") => Icons.content_copy_outlined,
      _ when label.startsWith("Open") => Icons.open_in_new,
      _ when label.startsWith("Peek") => Icons.visibility_outlined,
      _ when label.startsWith("Share") => Icons.share_outlined,
      _ when label.startsWith("Save") => Icons.download_outlined,
      _ when label.startsWith("Archive") || label.startsWith("Unload") =>
        Icons.inventory_2_outlined,
      _ => Icons.circle_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = entry.danger ? palette.danger : palette.text;
    return InkWell(
      onTap: () {
        unawaited(HapticFeedback.selectionClick());
        if (!entry.waits) {
          onClose();
          unawaited(entry.run());
          return;
        }
        unawaited(() async {
          if (!await entry.run()) {
            onClose();
          }
        }());
      },
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  entry.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 17, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
