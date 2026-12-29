import "dart:async";

import "package:flutter/services.dart";
import "package:flutter_caffeine/flutter_caffeine.dart";
import "package:material_ui/material_ui.dart";
import "package:shell/app/theme.dart";
import "package:shell/bridge/store/view.dart";
import "package:shell/mobile/store/find.dart";
import "package:shell/sidebar/widget/pressable.dart";

class FindRow extends StatefulWidget {
  const FindRow({super.key});

  @override
  State<FindRow> createState() => _FindRowState();
}

class _FindRowState extends State<FindRow> {
  final _query = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _focus.requestFocus();
        }
      }),
    );
  }

  var _matchCase = false;
  String? _tab;

  void _search({bool backwards = false}) => Caffeine.of(context).fire(
    findSearched,
    (query: _query.text, backwards: backwards, matchCase: _matchCase),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tab = context.state(tiers)?.selected?.id;
    if (_tab != null && tab != _tab && _query.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
    _tab = tab;
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final result = context.state(found);
    final count = _query.text.isEmpty || result == null
        ? ""
        : result.total == 0
        ? "No matches"
        : "${result.current} of ${result.total}";
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: palette.raised,
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.only(left: 14, right: 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _query,
                      focusNode: _focus,
                      textInputAction: TextInputAction.search,
                      cursorColor: palette.accent,
                      style: TextStyle(fontSize: 16, color: palette.text),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: "Find in page",
                        hintStyle: TextStyle(color: palette.muted),
                      ),
                      onChanged: (_) => _search(),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  Text(
                    count,
                    style: TextStyle(
                      fontSize: 13,
                      color: result?.total == 0
                          ? palette.danger
                          : palette.muted,
                    ),
                  ),
                  _Tool(
                    label: "Aa",
                    on: _matchCase,
                    onTap: () {
                      setState(() => _matchCase = !_matchCase);
                      _search();
                    },
                  ),
                ],
              ),
            ),
          ),
          _Icon(
            icon: Icons.keyboard_arrow_up,
            onTap: () => _search(backwards: true),
          ),
          _Icon(icon: Icons.keyboard_arrow_down, onTap: _search),
          _Icon(
            icon: Icons.close,
            onTap: () => Caffeine.of(context).fire(findClosed, null),
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.85,
    child: GestureDetector(
      onTap: () {
        unawaited(HapticFeedback.selectionClick());
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: on ? context.palette.selected : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: on ? context.palette.text : context.palette.muted,
          ),
        ),
      ),
    ),
  );
}

class _Icon extends StatelessWidget {
  const _Icon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.85,
    child: IconButton(
      icon: Icon(icon, size: 24),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      color: context.palette.text,
      onPressed: () {
        unawaited(HapticFeedback.selectionClick());
        onTap();
      },
    ),
  );
}
