import "package:flutter/widgets.dart";

extension RowGeometry on BuildContext {
  double get rowTop {
    final box = findRenderObject() as RenderBox?;
    return box?.localToGlobal(Offset.zero).dy ?? 0;
  }
}
