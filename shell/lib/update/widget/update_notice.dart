import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/device.dart";
import "package:shell/app/theme.dart";
import "package:shell/core/core_port.dart";
import "package:shell/sidebar/widget/pressable.dart";
import "package:shell/update/model/notice.dart";
import "package:shell/update/store/notice.dart";
import "package:shell/update/store/updater.dart";

class UpdateNotice extends StatelessWidget {
  const UpdateNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final notice = context.state(updateNotice);
    final updater = context.state(corePort, listen: false).updater;
    return AnimatedSize(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: notice is NoNotice || updater == null
          ? const SizedBox(width: double.infinity)
          : Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: context.palette.faint, width: 0.5),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
              child: _Line(notice: notice, updater: updater),
            ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.notice, required this.updater});

  final Notice notice;
  final Updater updater;

  @override
  Widget build(BuildContext context) => switch (notice) {
    NoNotice() => const SizedBox.shrink(),
    UpdateAvailable() => Row(
      children: [
        const _Sign(),
        const Expanded(child: _Text("A new Sickle is out")),
        _Answer("Update", onTap: updater.press),
      ],
    ),
    UpdateAsking(:final loss) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Sign(),
            Expanded(child: _Text(loss, lines: 4)),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _Answer("Not now", onTap: updater.decline, quiet: true),
            _Answer("Update", onTap: updater.confirm),
          ],
        ),
      ],
    ),
    UpdateFetching(:final progress) => _Working(
      "Downloading the new Sickle",
      progress: progress,
    ),
    UpdateInstalling() => _Working(
      Device.phone
          ? "Installing it. Open Sickle again after"
          : "Putting it in place",
    ),
    UpdateFailed(:final reason) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Sign(failed: true),
        Expanded(
          child: _Text("Sickle could not update itself. $reason", lines: 5),
        ),
        _Answer("Close", onTap: updater.decline, quiet: true),
      ],
    ),
  };
}

class _Sign extends StatelessWidget {
  const _Sign({this.failed = false});

  final bool failed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 4, right: 8),
    child: Icon(
      failed ? Icons.error_outline : Icons.arrow_circle_up,
      size: 15,
      color: failed ? context.palette.danger : context.palette.accent,
    ),
  );
}

class _Text extends StatelessWidget {
  const _Text(this.text, {this.lines = 1});

  final String text;
  final int lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      text,
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 12, color: context.palette.text),
    ),
  );
}

class _Answer extends StatelessWidget {
  const _Answer(this.label, {required this.onTap, this.quiet = false});

  final String label;
  final VoidCallback onTap;
  final bool quiet;

  @override
  Widget build(BuildContext context) => Pressable(
    child: InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 8,
          vertical: Device.phone ? 10 : 4,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: quiet ? context.palette.muted : context.palette.accent,
          ),
        ),
      ),
    ),
  );
}

class _Working extends StatelessWidget {
  const _Working(this.text, {this.progress});

  final String text;
  final double? progress;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 6, bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const _Sign(),
            Expanded(child: _Text(text, lines: 2)),
          ],
        ),
        LinearProgressIndicator(
          value: progress,
          minHeight: 2,
          color: context.palette.accent,
          backgroundColor: context.palette.faint,
        ),
      ],
    ),
  );
}
