import Foundation

extension MediaScript {
    private static let videoRules = [
        "visibility:visible", "position:fixed", "inset:0", "top:0", "left:0", "width:100vw",
        "height:100vh", "max-width:none", "max-height:none", "min-width:0", "min-height:0",
        "margin:0", "padding:0", "transform:none", "object-fit:contain", "background:#000",
        "z-index:2147483647", "opacity:1",
    ]

    private static let ancestorRules = [
        "transform:none", "filter:none", "perspective:none", "will-change:auto", "contain:none",
        "backdrop-filter:none", "clip-path:none", "position:static", "z-index:auto",
        "overflow:visible", "opacity:1", "isolation:auto", "mix-blend-mode:normal", "mask:none",
        "clip:auto",
    ]

    private static func important(_ rules: [String]) -> String {
        rules.map { $0 + "!important" }.joined(separator: ";")
    }

    /// Where the picture of a video sits in the viewport, in CSS pixels: the element's
    /// box narrowed to the frame its content is fitted into.
    static let region = """
    (v) => {
      const r = v.getBoundingClientRect();
      let x = r.left, y = r.top, w = r.width, h = r.height;
      const vw = v.videoWidth, vh = v.videoHeight;
      const fit = getComputedStyle(v).objectFit;
      if (vw > 0 && vh > 0 && w > 0 && h > 0 && fit !== 'fill' && fit !== 'cover') {
        const ratio = vw / vh;
        if (w / h > ratio) { const n = h * ratio; x += (w - n) / 2; w = n; }
        else { const n = w / ratio; y += (h - n) / 2; h = n; }
      }
      return { x, y, rw: w, rh: h, iw: innerWidth, ih: innerHeight };
    }
    """

    /// Marks the playing video for picture-in-picture without touching the page's layout,
    /// and answers where it is, when the whole of it is in view and large enough to show
    /// scaled; otherwise answers nothing and leaves the page alone.
    static let frame = """
    (() => {
      const videos = Array.from(document.querySelectorAll('video'));
      const area = (x) => x.clientWidth * x.clientHeight;
      const v = videos.find(x => !x.paused && !x.ended)
        || videos.sort((a, b) => area(b) - area(a))[0];
      if (!v || window.__sicklePip) return null;
      const r = (\(region))(v);
      const inside = r.x >= -2 && r.y >= -2 && r.x + r.rw <= r.iw + 2
        && r.y + r.rh <= r.ih + 2 && r.rw >= 200 && r.rh >= 100;
      if (!inside) return null;
      v.setAttribute('data-sickle-pip', '');
      window.__sicklePip = { video: v, ancestors: [], framed: true };
      return r;
    })()
    """

    static let fill = """
    (() => {
      const videos = Array.from(document.querySelectorAll('video'));
      const area = (x) => x.clientWidth * x.clientHeight;
      const v = videos.find(x => !x.paused && !x.ended)
        || videos.sort((a, b) => area(b) - area(a))[0];
      if (!v) return { w: 0, h: 0 };
      if (!window.__sicklePip) {
        const ancestors = [];
        for (let e = v.parentElement; e && e !== document.documentElement; e = e.parentElement) {
          ancestors.push({ el: e, style: e.getAttribute('style') });
          e.style.cssText += ';\(important(ancestorRules));';
        }
        v.setAttribute('data-sickle-pip', '');
        const style = document.createElement('style');
        style.id = 'sickle-pip';
        style.textContent = 'html, body { overflow: hidden !important; }'
          + ' html, body { background: #000 !important; }'
          + ' body * { visibility: hidden !important; }'
          + ' html, body, body * { cursor: default !important; }'
          + ' video[data-sickle-pip] { \(important(videoRules)); }';
        document.documentElement.appendChild(style);
        window.__sicklePip = { video: v, ancestors };
      }
      return { w: v.videoWidth, h: v.videoHeight };
    })()
    """

    static let unfill = """
    (() => {
      const pip = window.__sicklePip;
      if (!pip) return;
      for (const { el, style } of pip.ancestors) {
        if (style === null) el.removeAttribute('style'); else el.setAttribute('style', style);
      }
      pip.video.removeAttribute('data-sickle-pip');
      const style = document.getElementById('sickle-pip');
      if (style) style.remove();
      delete window.__sicklePip;
    })()
    """

    static let progress = """
    (() => {
      const all = Array.from(document.querySelectorAll('video, audio'));
      const m = (window.__sicklePip && window.__sicklePip.video)
        || all.find(x => !x.paused) || all[0];
      if (!m) return { t: 0, d: 0, w: 0, h: 0 };
      const framed = window.__sicklePip && window.__sicklePip.framed
        ? (\(region))(m) : {};
      return Object.assign(framed, { t: m.currentTime || 0,
        d: isFinite(m.duration) ? m.duration : 0, w: m.videoWidth || 0, h: m.videoHeight || 0 });
    })()
    """

    static func seek(to seconds: Double) -> String {
        """
        (() => {
          const all = Array.from(document.querySelectorAll('video, audio'));
          const m = (window.__sicklePip && window.__sicklePip.video)
            || all.find(x => !x.paused) || all[0];
          if (m) m.currentTime = \(max(0, seconds));
        })()
        """
    }
}
