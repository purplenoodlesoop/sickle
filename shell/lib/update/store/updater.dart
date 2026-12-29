import "package:caffeine/caffeine.dart";
import "package:shell/update/model/notice.dart";
import "package:shell/update/store/updating.dart";

class Updater {
  const Updater(this._scope);

  final Scope _scope;

  Notice get current => _scope.read(notice);

  Stream<Notice> get notices => _scope.stream(notice);

  void follow() {
    if (Updating.service.isEmpty) {
      return;
    }
    _scope
      ..read(standing)
      ..read(consent)
      ..read(following)
      ..fire(updatesFollowed, null);
  }

  void press() => _scope.fire(updatePressed, null);

  void confirm() => _scope.fire(updateConfirmed, null);

  void decline() => _scope.fire(updateDeclined, null);
}
