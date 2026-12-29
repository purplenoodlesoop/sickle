import "package:sickle_core/src/rules/rule.dart";
import "package:sickle_core/src/settings/settings.dart";
import "package:sickle_core/src/settings/site_answers.dart";
import "package:sickle_core/src/state/records.dart";
import "package:sickle_core/src/state/state.dart";

extension SettingsChanges on State {
  State visiting(String url, {required String title, required DateTime at}) =>
      withHistory(
        history.visiting(
          url,
          title: title,
          at: at,
          limit: settings.historyLimit,
        ),
      );

  State binding(String action, KeyCombo? combo) => withShortcuts(
    combo == null ? shortcuts.remove(action) : shortcuts.add(action, combo),
  );

  State settling(Settings Function(Settings) change) =>
      withSettings(change(settings));

  State answering(SiteAnswers Function(SiteAnswers) change) =>
      withSettings(settings.withSites(change(settings.sites)));

  State savingRule(Rule rule) => withRules(rules.saving(rule));

  State deletingRule(String id) =>
      withRules(rules.removeWhere((rule) => rule.id == id));

  State movingRule(String id, int to) => withRules(rules.moving(id, to: to));
}
