import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/sidebar/widget/sidebar_pane.dart";

class PanelHeader extends StatelessWidget {
  const PanelHeader({required this.title, required this.onClose, super.key});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(12, Device.phone ? 4 : titleBarInset, 6, 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.palette.text,
            ),
          ),
        ),
        Tooltip(
          message: "Back",
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onClose,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.close, size: 15, color: context.palette.muted),
            ),
          ),
        ),
      ],
    ),
  );
}
