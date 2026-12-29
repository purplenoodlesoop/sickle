import Foundation

enum IconScript {
    static let find = """
    (() => {
      const links = Array.from(document.querySelectorAll('link[rel]'))
        .filter(l => l.href && /\\bicon\\b/i.test(l.rel) && !/mask/i.test(l.rel));
      const plain = links.filter(l => !/apple/i.test(l.rel));
      const size = l => {
        const m = /(\\d+)x(\\d+)/.exec(l.sizes && l.sizes.value || '');
        return m ? Number(m[1]) : (/svg/.test(l.type || l.href) ? 512 : 0);
      };
      const best = (plain.length ? plain : links).sort((a, b) => size(b) - size(a))[0];
      return best ? best.href : '';
    })()
    """
}
