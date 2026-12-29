import "package:caffeine/caffeine.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "peek.freezed.dart";

@freezed
abstract class Peeked with _$Peeked {
  const Peeked._();

  const factory Peeked({required String url, @Default("") String title}) =
      _Peeked;

  static const blocker = "sickle:blocker";

  bool get blocking => url == blocker;

  String get place =>
      blocking ? "Ad blocking for this site" : Uri.tryParse(url)?.host ?? url;
}

final peekOpened = Event<String>();

final peekMoved = Event<({String url, String title})>();

final peekClosed = Event<void>();

final peek = Store<Peeked?>.accum((ctx) {
  ctx
    ..on(peekOpened).set((url) => Peeked(url: url))
    ..on(peekMoved).parallel((moved) async* {
      if (ctx.current case final current? when !current.blocking) {
        yield (_) => Peeked(url: moved.url, title: moved.title);
      }
    })
    ..on(peekClosed).set((_) => null);
  return null;
});
