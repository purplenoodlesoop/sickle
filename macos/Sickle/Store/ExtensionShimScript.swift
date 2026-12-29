import Foundation

nonisolated enum ExtensionShimScript {
    static let source = """
    (() => {
      const names = (list, map = (n) => n.toLowerCase()) =>
        Object.freeze(Object.fromEntries(list.map((n) => [n, map(n)])));
      const resourceTypes = names([
        'MAIN_FRAME', 'SUB_FRAME', 'STYLESHEET', 'SCRIPT', 'IMAGE', 'FONT', 'OBJECT',
        'XMLHTTPREQUEST', 'PING', 'CSP_REPORT', 'MEDIA', 'WEBSOCKET', 'WEBTRANSPORT', 'WEBBUNDLE',
        'OTHER',
      ]);
      const windowTypes = names(['NORMAL', 'POPUP', 'PANEL', 'APP', 'DEVTOOLS']);
      const answer = (value, callback) => {
        if (typeof callback === 'function') { callback(value); return undefined; }
        return Promise.resolve(value);
      };
      const silentEvent = Object.freeze({
        addListener() {}, removeListener() {}, hasListener() { return false; },
        hasListeners() { return false; },
      });
      const managedStorage = Object.freeze({
        get: (keys, callback) => answer({}, typeof keys === 'function' ? keys : callback),
        getBytesInUse: (keys, callback) => answer(0, typeof keys === 'function' ? keys : callback),
        getKeys: (callback) => answer([], callback),
        onChanged: silentEvent,
      });
      const extras = {
        runtime: {
          OnInstalledReason: names(['INSTALL', 'UPDATE', 'CHROME_UPDATE', 'SHARED_MODULE_UPDATE']),
          OnRestartRequiredReason: names(['APP_UPDATE', 'OS_UPDATE', 'PERIODIC']),
          PlatformOs: names(['MAC', 'WIN', 'ANDROID', 'CROS', 'LINUX', 'OPENBSD']),
          PlatformArch: Object.freeze({
            ARM: 'arm', ARM64: 'arm64', X86_32: 'x86-32', X86_64: 'x86-64', MIPS: 'mips',
            MIPS64: 'mips64',
          }),
          ContextType: Object.freeze({
            TAB: 'TAB', POPUP: 'POPUP', BACKGROUND: 'BACKGROUND',
            OFFSCREEN_DOCUMENT: 'OFFSCREEN_DOCUMENT', SIDE_PANEL: 'SIDE_PANEL',
            DEVELOPER_TOOLS: 'DEVELOPER_TOOLS',
          }),
        },
        declarativeNetRequest: {
          RuleActionType: Object.freeze({
            BLOCK: 'block', REDIRECT: 'redirect', ALLOW: 'allow', UPGRADE_SCHEME: 'upgradeScheme',
            MODIFY_HEADERS: 'modifyHeaders', ALLOW_ALL_REQUESTS: 'allowAllRequests',
          }),
          ResourceType: resourceTypes,
          DomainType: Object.freeze({ FIRST_PARTY: 'firstParty', THIRD_PARTY: 'thirdParty' }),
          HeaderOperation: names(['APPEND', 'SET', 'REMOVE']),
          RequestMethod: names([
            'CONNECT', 'DELETE', 'GET', 'HEAD', 'OPTIONS', 'PATCH', 'POST', 'PUT', 'OTHER',
          ]),
          UnsupportedRegexReason: Object.freeze({
            SYNTAX_ERROR: 'syntaxError', MEMORY_LIMIT_EXCEEDED: 'memoryLimitExceeded',
          }),
          DYNAMIC_RULESET_ID: '_dynamic',
          SESSION_RULESET_ID: '_session',
          MAX_NUMBER_OF_DYNAMIC_RULES: 30000,
          MAX_NUMBER_OF_UNSAFE_DYNAMIC_RULES: 5000,
          MAX_NUMBER_OF_SESSION_RULES: 5000,
          MAX_NUMBER_OF_REGEX_RULES: 1000,
          MAX_NUMBER_OF_STATIC_RULESETS: 100,
          MAX_NUMBER_OF_ENABLED_STATIC_RULESETS: 50,
          GETMATCHEDRULES_QUOTA_INTERVAL: 10,
          MAX_GETMATCHEDRULES_CALLS_PER_INTERVAL: 20,
        },
        tabs: {
          TabStatus: names(['UNLOADED', 'LOADING', 'COMPLETE']),
          WindowType: windowTypes,
          MutedInfoReason: names(['USER', 'CAPTURE', 'EXTENSION']),
          ZoomSettingsMode: names(['AUTOMATIC', 'MANUAL', 'DISABLED']),
          ZoomSettingsScope: names(['PER_ORIGIN', 'PER_TAB']),
          TAB_ID_NONE: -1,
        },
        windows: {
          WindowType: windowTypes,
          WindowState: Object.freeze({
            NORMAL: 'normal', MINIMIZED: 'minimized', MAXIMIZED: 'maximized',
            FULLSCREEN: 'fullscreen', LOCKED_FULLSCREEN: 'locked-fullscreen',
          }),
          CreateType: names(['NORMAL', 'POPUP', 'PANEL']),
          WINDOW_ID_NONE: -1,
          WINDOW_ID_CURRENT: -2,
        },
        scripting: { ExecutionWorld: Object.freeze({ ISOLATED: 'ISOLATED', MAIN: 'MAIN' }) },
        contextMenus: {
          ContextType: names([
            'ALL', 'PAGE', 'FRAME', 'SELECTION', 'LINK', 'EDITABLE', 'IMAGE', 'VIDEO', 'AUDIO',
            'LAUNCHER', 'BROWSER_ACTION', 'PAGE_ACTION', 'ACTION',
          ]),
          ItemType: names(['NORMAL', 'CHECKBOX', 'RADIO', 'SEPARATOR']),
        },
        webNavigation: {
          TransitionType: names([
            'LINK', 'TYPED', 'AUTO_BOOKMARK', 'AUTO_SUBFRAME', 'MANUAL_SUBFRAME', 'GENERATED',
            'START_PAGE', 'FORM_SUBMIT', 'RELOAD', 'KEYWORD', 'KEYWORD_GENERATED',
          ]),
          TransitionQualifier: names([
            'CLIENT_REDIRECT', 'SERVER_REDIRECT', 'FORWARD_BACK', 'FROM_ADDRESS_BAR',
          ]),
        },
        webRequest: {
          ResourceType: resourceTypes,
          OnBeforeRequestOptions: names(['BLOCKING', 'REQUEST_BODY', 'EXTRA_HEADERS']),
          MAX_HANDLER_BEHAVIOR_CHANGED_CALLS_PER_10_MINUTES: 20,
        },
        storage: {
          AccessLevel: Object.freeze({
            TRUSTED_CONTEXTS: 'TRUSTED_CONTEXTS',
            TRUSTED_AND_UNTRUSTED_CONTEXTS: 'TRUSTED_AND_UNTRUSTED_CONTEXTS',
          }),
          managed: managedStorage,
        },
        alarms: { MAX_NUMBER_OF_ALARMS: 500 },
      };
      extras.menus = extras.contextMenus;
      const root = globalThis.chrome || globalThis.browser;
      if (!root) return;
      const hold = [root];
      for (const [name, added] of Object.entries(extras)) {
        let space;
        try { space = root[name]; } catch (_) { continue; }
        if (!space || typeof space !== 'object') continue;
        const proto = Object.getPrototypeOf(space);
        const home = proto && proto !== Object.prototype ? proto : space;
        hold.push(space, home);
        for (const [key, value] of Object.entries(added)) {
          if (key in space) continue;
          try {
            Object.defineProperty(home, key, { value, configurable: true, enumerable: true });
          } catch (_) {}
        }
      }
      Object.defineProperty(globalThis, '__sickleHold', { value: hold, configurable: true });
    })();
    """
}
