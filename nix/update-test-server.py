"""The server of update-test.sh: the updates, a page that tells what it is like, and a slow download."""

import sys
import time
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

port, feed, download = int(sys.argv[1]), sys.argv[2], sys.argv[3]
visits = 0

ONE = "<title>one</title><script>setTimeout(() => { location.href = '/two'; }, 1500);</script>"

TWO = """<title>two</title><body style="height: 5000px"><script>
  const say = (what) =>
    fetch(`/said/${what}?history=${history.length}&scroll=${Math.round(scrollY)}`);
  addEventListener("load", () => setTimeout(() => { %s }, 2500));
</script>"""

FIRST = """
  scrollTo(0, 700);
  setTimeout(() => { say("first"); location.href = "/slow"; }, 1000);
"""


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *arguments):
        super().__init__(*arguments, directory=feed)

    def page(self, text: str) -> None:
        body = text.encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def slow(self) -> None:
        self.send_response(200)
        self.send_header("Content-Type", "application/octet-stream")
        self.send_header("Content-Disposition", f'attachment; filename="{download}"')
        self.send_header("Content-Length", "40")
        self.end_headers()
        self.log_message("download begins")
        for _ in range(40):
            self.wfile.write(b".")
            self.wfile.flush()
            time.sleep(0.5)
        self.log_message("download ends")

    def do_GET(self) -> None:
        global visits
        if self.path == "/one":
            self.page(ONE)
        elif self.path == "/two":
            visits += 1
            self.page(TWO % (FIRST if visits == 1 else 'say("second");'))
        elif self.path == "/slow":
            self.slow()
        elif self.path.startswith("/said/"):
            self.page("")
        else:
            super().do_GET()


ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
