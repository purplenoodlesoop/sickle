import "package:caffeine/caffeine.dart";

abstract interface class Engine {
  Future<void> navigate(String tab, String url);

  Future<void> recreate(String tab);

  Future<void> reblock(String? tab);
}

class NoEngine implements Engine {
  const NoEngine();

  @override
  Future<void> navigate(String tab, String url) async {}

  @override
  Future<void> recreate(String tab) async {}

  @override
  Future<void> reblock(String? tab) async {}
}

final engine = Store<Engine>.accum((_) => const NoEngine());
