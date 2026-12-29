import "package:flutter/widgets.dart";

class Magnified extends StatelessWidget {
  const Magnified({required this.child, this.factor = 1.32, super.key});

  final double factor;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final query = MediaQuery.of(context);
      final size = Size(
        constraints.maxWidth / factor,
        constraints.maxHeight / factor,
      );
      return FittedBox(
        alignment: Alignment.topLeft,
        child: SizedBox.fromSize(
          size: size,
          child: MediaQuery(
            data: query.copyWith(
              size: size,
              padding: query.padding / factor,
              viewPadding: query.viewPadding / factor,
              viewInsets: query.viewInsets / factor,
            ),
            child: child,
          ),
        ),
      );
    },
  );
}
