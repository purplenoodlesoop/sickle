import "dart:io";
import "dart:typed_data";

import "package:caffeine/caffeine.dart";
import "package:molt/molt.dart";
import "package:shell/update/model/consent.dart";
import "package:shell/update/model/notice.dart";
import "package:shell/update/model/standing.dart";

final updatesFollowed = Event<void>();
final updatePressed = Event<void>();
final updateConfirmed = Event<void>();
final updateDeclined = Event<void>();
final standingWorsened = Event<Standing>();
final stood = Event<Standing>();

typedef Conditions = ({
  Future<Standing> Function() standing,
  Future<bool> Function() allowed,
});

final conditions = Store<Conditions>.accum(
  (_) => (
    standing: () async => const Standing(watched: true),
    allowed: () async => true,
  ),
);

final standing = Store<Standing>.accum((ctx) {
  ctx.on(stood).set((now) => now);
  return const Standing(watched: true);
});

final following = Store<bool>.accum((ctx) {
  ctx.on(updatesFollowed).set((_) => true);
  return false;
});

final consent = Store<Consent>.accum((ctx) {
  Stream<Edit<Consent>> given(Standing standing) async* {
    if (await ctx.read(conditions).allowed()) {
      yield (_) => Consent.given(standing);
      updateWanted(ctx);
    } else {
      yield (_) => const Consent.none();
    }
  }

  ctx
    ..on(updatePressed).drop((_) async* {
      final now = await ctx.read(conditions).standing();
      if (now.within(const Standing())) {
        yield* given(now);
      } else {
        yield (_) => Consent.asked(now);
      }
    })
    ..on(updateConfirmed).drop((_) async* {
      if (ctx.current case ConsentAsked(:final standing)) {
        yield* given(standing);
      }
    })
    ..on(updateDeclined).set((_) => const Consent.none())
    ..on(standingWorsened).set(Consent.asked)
    ..on(update).parallel((now) async* {
      if (now is Available || now is Current) {
        yield (consent) =>
            consent is ConsentGiven ? const Consent.none() : consent;
      }
    });
  return const Consent.none();
});

final notice = Store<Notice>.derive((s) {
  if (!following(s)) {
    return const Notice.none();
  }
  return switch ((update(s), consent(s))) {
    (Available(), ConsentAsked(:final standing)) => Notice.asking(
      loss: standing.loss,
    ),
    (Available(), _) => const Notice.available(),
    (Fetching(:final progress), _) => Notice.fetching(progress: progress),
    (Installing(), _) => const Notice.installing(),
    (Failed(:final error), ConsentGiven()) => Notice.failed(reason: "$error"),
    (Current() || Failed(), _) => const Notice.none(),
  };
});

class CarefulInstaller extends Installer {
  const CarefulInstaller(this._free, this._freeSilently);

  final Future<bool> Function(CarefulInstaller) _free;
  final Future<bool> Function() _freeSilently;

  @override
  Future<Duration?> idle() async =>
      Updating._eagerly ? Installer.awayAfter : await super.idle();

  @override
  Future<bool> install(Uint8List document, File file) async =>
      await _free(this) && await super.install(document, file);

  @override
  Future<bool> installSilently(Uint8List document, File file) async =>
      await _freeSilently() && await super.installSilently(document, file);
}

class Updating {
  const Updating._();

  // The tasks that build a release pass both. Without them Sickle has no
  // updates.
  // ignore: do_not_use_environment
  static const service = String.fromEnvironment("SICKLE_UPDATES");

  // The other of the two.
  // ignore: do_not_use_environment
  static const _files = String.fromEnvironment("SICKLE_RELEASES");

  // Only the test of the updates passes this one.
  // ignore: do_not_use_environment
  static const _eagerly = bool.fromEnvironment("SICKLE_UPDATE_EAGERLY");

  static bool _unattended(Standing now) =>
      now.free && (_eagerly || !now.watched);

  static Set<StoreOverride> asked(Conditions now) => {
    conditions.overrideWith(Store.accum((_) => now)),
    ..._overrides,
  };

  static Set<StoreOverride> known(
    Store<Standing> now, {
    required Future<bool> Function() allowed,
  }) => {
    standing.overrideWith(now),
    conditions.overrideWith(
      Store.accum(
        (ctx) => (standing: () async => ctx.read(standing), allowed: allowed),
      ),
    ),
    ..._overrides,
  };

  static Set<StoreOverride> get _overrides => {
    updateFeed.overrideWith(
      Store.accum(
        (_) => Feed(
          push: Uri.parse("$service/${Platform.operatingSystem}"),
          files: Uri.parse(_files),
        ),
      ),
    ),
    updateFree.overrideWith(Store.derive((s) => _unattended(standing(s)))),
    updateInstaller.overrideWith(
      Store.accum(
        (ctx) => CarefulInstaller((installer) async {
          final now = await ctx.read(conditions).standing();
          final agreed = ctx.read(consent);
          if (agreed is! ConsentGiven) {
            return _unattended(now) && await installer.unattended();
          }
          if (now.within(agreed.standing)) {
            return true;
          }
          standingWorsened(ctx, now);
          return false;
        }, () async => _unattended(await ctx.read(conditions).standing())),
      ),
    ),
  };
}
