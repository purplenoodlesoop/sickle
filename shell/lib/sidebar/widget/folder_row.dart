import "dart:async";

import "package:flutter/gestures.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/sidebar.g.dart";
import "package:shell/bridge/store/host.dart";
import "package:shell/sidebar/model/drag.dart";
import "package:shell/sidebar/store/drag.dart";
import "package:shell/sidebar/store/rename.dart";
import "package:shell/sidebar/widget/press_target.dart";
import "package:shell/sidebar/widget/rename_field.dart";
import "package:shell/sidebar/widget/row_geometry.dart";
import "package:shell/sidebar/widget/tab_row.dart";

class FolderRow extends StatefulWidget {
  const FolderRow({required this.item, super.key});

  final ItemView item;

  @override
  State<FolderRow> createState() => _FolderRowState();
}

/// The chevron turns on the click itself; the window's answer then confirms it.
class _FolderRowState extends State<FolderRow> {
  bool? _pending;

  ItemView get item => widget.item;

  @override
  void didUpdateWidget(FolderRow old) {
    super.didUpdateWidget(old);
    if (old.item.folderCollapsed != item.folderCollapsed) {
      _pending = null;
    }
  }

  void _toggle(SidebarHost api, bool collapsed) {
    setState(() => _pending = !collapsed);
    unawaited(api.toggleFolder(id));
  }

  String get id => item.folderId ?? "";

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    final collapsed = _pending ?? item.folderCollapsed ?? false;
    final editing = context.state(renaming) == id;
    final row = Container(
      height: rowHeight,
      padding: const EdgeInsets.only(right: 4),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            child: AnimatedRotation(
              turns: collapsed ? 0 : 0.25,
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOutCubic,
              child: Icon(
                Icons.chevron_right,
                size: 14,
                color: context.palette.muted,
              ),
            ),
          ),
          SizedBox(
            width: 20,
            child: Icon(
              Icons.folder_outlined,
              size: 16,
              color: context.palette.muted,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: editing
                ? RenameField(
                    initial: item.folderName ?? "",
                    onCommit: (name) => name.trim().isEmpty
                        ? Future<void>.value()
                        : api.renameFolder(id, name.trim()),
                  )
                : Text(
                    item.folderName ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.palette.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ],
      ),
    );
    if (editing) {
      return Padding(
        padding: EdgeInsets.only(left: 16.0 * item.depth),
        child: row,
      );
    }
    return Padding(
      padding: EdgeInsets.only(left: 16.0 * item.depth),
      child: _DraggableFolder(
        item: item,
        row: row,
        onToggle: () => _toggle(api, collapsed),
      ),
    );
  }
}

class _DraggableFolder extends StatelessWidget {
  const _DraggableFolder({
    required this.item,
    required this.row,
    required this.onToggle,
  });

  final ItemView item;
  final Widget row;
  final VoidCallback onToggle;

  String get id => item.folderId ?? "";

  @override
  Widget build(BuildContext context) {
    final api = context.state(host, listen: false);
    return Draggable<Dragged>(
      maxSimultaneousDrags: PressTarget.drags,
      data: Dragged.folder(id),
      onDragStarted: () => Caffeine.of(context).fire(dragStarted, null),
      onDragEnd: (_) => Caffeine.of(context).fire(dragEnded, null),
      affinity: Axis.vertical,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: context.palette.raised,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            item.folderName ?? "",
            style: TextStyle(color: context.palette.text),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: row),
      child: DragTarget<Dragged>(
        onWillAcceptWithDetails: (details) =>
            details.data != Dragged.folder(id),
        onAcceptWithDetails: (details) {
          switch (details.data) {
            case DraggedTab(id: final tab):
              unawaited(api.moveTab(tab, TierKind.pinned, id, 1 << 20));
            case DraggedFolder(id: final folder):
              unawaited(api.moveFolder(folder, id, 1 << 20));
          }
        },
        builder: (context, candidates, _) => Listener(
          onPointerDown: (event) {
            if (event.buttons == kPrimaryButton) {
              Caffeine.of(context).pressed(id);
            }
          },
          onPointerUp: (_) => Caffeine.of(context).released(id),
          child: GestureDetector(
            onSecondaryTapUp: (_) =>
                unawaited(api.folderMenu(id, context.rowTop)),
            onLongPress: () => unawaited(api.folderMenu(id, context.rowTop)),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onToggle,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: candidates.isNotEmpty
                      ? context.palette.hover
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: row,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
