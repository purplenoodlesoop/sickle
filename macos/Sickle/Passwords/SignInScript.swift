import Foundation

/// Finds the fields of a sign-in in an isolated world, where the page sees neither the script nor
/// what it is given. It says nothing until a click or the Tab key of the person at the Mac goes
/// into
/// such a field, and fills in only what can be seen.
enum SignInScript {
    static let handler = "sickleSignIn"

    static let fill = "return globalThis.sickleSignIn?.fill(token, origin, username, password)"
        + " ?? false"

    static let source = """
    (() => {
      if (globalThis.sickleSignIn || !self.origin.startsWith('https:')) return;
      const post = (message) =>
        window.webkit.messageHandlers.\(handler).postMessage(message);
      const isInput = (element) => element instanceof HTMLInputElement;
      const hints = (field) =>
        (field.getAttribute('autocomplete') ?? '').toLowerCase().split(/\\s+/);
      const texts = ['text', 'email', 'tel'];
      let pressed = null;
      let tabbed = false;
      let current = null;

      const active = () => {
        let element = document.activeElement;
        while (element?.shadowRoot?.activeElement) element = element.shadowRoot.activeElement;
        return element;
      };

      const inputs = (root) => [...root.querySelectorAll('*')].flatMap((element) =>
        isInput(element) ? [element] : element.shadowRoot ? inputs(element.shadowRoot) : []);

      const peers = (field) =>
        field.form ? [...field.form.elements].filter(isInput) : inputs(document);

      const opaque = (field) => {
        let opacity = 1;
        for (let at = field; at; at = at.parentElement ?? at.getRootNode().host) {
          opacity *= Number(getComputedStyle(at).opacity);
        }
        return opacity > 0.1;
      };

      const seen = (field) => {
        const box = field.getBoundingClientRect();
        if (box.width < 40 || box.height < 12 || !opaque(field)) return false;
        if (!field.checkVisibility({ visibilityProperty: true })) return false;
        const y = box.top + box.height / 2;
        return [0.5, 0.2, 0.8].some((part) => {
          const x = box.left + box.width * part;
          if (x < 0 || y < 0 || x >= innerWidth || y >= innerHeight) return false;
          const top = field.getRootNode().elementFromPoint(x, y);
          return top === field || top?.closest('label')?.control === field;
        });
      };

      const writable = (field) => !field.disabled && !field.readOnly && seen(field);

      const passwords = (field) => {
        const found = peers(field).filter((peer) => peer.type === 'password' && seen(peer));
        const old = found.filter((peer) => hints(peer).includes('current-password'));
        if (old.length) return old.slice(0, 1);
        return found.length === 1 && !hints(found[0]).includes('new-password') ? found : [];
      };

      const nameBefore = (password) => {
        const all = peers(password);
        return all.slice(0, all.indexOf(password)).reverse()
          .find((peer) => texts.includes(peer.type) && seen(peer)
            && !hints(peer).includes('one-time-code'));
      };

      const signsIn = /user|log.?in|sign.?in|identifier|account/i;

      const asksForName = (field) => {
        if (hints(field).includes('username')) return true;
        if (hints(field).some((hint) => hint.startsWith('new-') || hint === 'one-time-code')) {
          return false;
        }
        if (field.type === 'search' || peers(field).some((peer) =>
          peer.type === 'password' && seen(peer))) return false;
        const form = field.form;
        return signsIn.test(field.name) || signsIn.test(field.id)
          || field.type === 'email' && !!form && signsIn.test(
            [form.id, form.getAttribute('name'), form.getAttribute('action')].join(' '));
      };

      const kind = (field) => {
        if (!isInput(field)) return null;
        const [password] = passwords(field);
        if (field.type === 'password') return field === password ? 'password' : null;
        if (!texts.includes(field.type)) return null;
        if (password && nameBefore(password) === field) return 'password';
        return asksForName(field) ? 'username' : null;
      };

      const entered = (field, pointer) => {
        const found = kind(field);
        if (!found) return;
        const box = field.getBoundingClientRect();
        current = { token: crypto.randomUUID(), field, kind: found };
        post({
          at: current.token, rect: [box.left, box.top, box.width, box.height], pointer,
          password: found === 'password',
        });
      };

      const left = () => {
        if (current) post({ left: current.token });
      };

      const aim = (event) => {
        const [element] = event.composedPath();
        return isInput(element) ? element
          : element instanceof Element ? element.closest('label')?.control : null;
      };

      document.addEventListener('pointerdown', (event) => {
        pressed = event.isTrusted && event.button === 0 ? aim(event) : null;
      }, true);
      document.addEventListener('click', (event) => {
        const field = pressed;
        pressed = null;
        if (!event.isTrusted || !field) return;
        const pointer = [event.clientX, event.clientY];
        setTimeout(() => { if (active() === field) entered(field, pointer); });
      }, true);
      document.addEventListener('keydown', (event) => {
        if (!event.isTrusted || event.key !== 'Tab') return;
        tabbed = true;
        setTimeout(() => { tabbed = false; }, 100);
      }, true);
      document.addEventListener('focusin', (event) => {
        if (tabbed && event.isTrusted) entered(event.composedPath()[0], null);
        tabbed = false;
      }, true);
      document.addEventListener('focusout', (event) => {
        if (event.composedPath()[0] === current?.field) left();
      }, true);
      document.addEventListener('input', (event) => {
        if (event.composedPath()[0] === current?.field) left();
      }, true);
      document.addEventListener('scroll', left, { capture: true, passive: true });
      window.addEventListener('resize', left);
      window.addEventListener('pagehide', () => {
        if (current) post({ gone: current.token });
        current = null;
      });

      const type = (field, value) => {
        field.focus();
        field.select();
        document.execCommand('insertText', false, value);
        if (field.value !== value) {
          field.value = value;
          field.dispatchEvent(new InputEvent('input', {
            bubbles: true, composed: true, inputType: 'insertText', data: value,
          }));
        }
        field.dispatchEvent(new Event('change', { bubbles: true }));
      };

      const fill = (token, origin, username, password) => {
        const at = current;
        if (!at || at.token !== token || self.origin !== origin || !at.field.isConnected
          || !writable(at.field) || kind(at.field) !== at.kind) return false;
        current = null;
        if (at.kind === 'username') {
          type(at.field, username);
          return true;
        }
        const [secret] = passwords(at.field);
        if (!secret || !writable(secret) || typeof password !== 'string') return false;
        const name = nameBefore(secret);
        if (name && username && writable(name) && name.value !== username) type(name, username);
        if (!secret.isConnected || secret.type !== 'password') return false;
        type(secret, password);
        return true;
      };

      globalThis.sickleSignIn = { fill };
    })();
    """
}
