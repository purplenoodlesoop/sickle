import "package:material_ui/material_ui.dart";

Future<void> showActionMenu(
  BuildContext context,
  Offset at,
  List<PopupMenuEntry<void Function()>> items,
) async {
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final chosen = await showMenu<void Function()>(
    context: context,
    position: RelativeRect.fromRect(
      at & const Size(1, 1),
      Offset.zero & overlay.size,
    ),
    items: items,
  );
  chosen?.call();
}
