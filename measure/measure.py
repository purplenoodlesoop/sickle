#!/usr/bin/env python3
"""Measure Sickle against Safari on this Mac: idle CPU, memory footprint, cold launch.

Each browser runs alone, so every WebKit helper process alive during a run belongs
to it. Power needs root: run `sudo powermetrics --samplers tasks -i 5000 -n 6`
by hand while a scenario is open if you want it.
"""

import argparse
import datetime
import json
import os
import pathlib
import shutil
import subprocess
import sys
import time

CONTAINER = pathlib.Path.home() / "Library/Containers/app.sickle/Data"
PROFILE = CONTAINER / "Library/Application Support/Sickle"
SNAPSHOT = CONTAINER / "tmp/measure"
PAGE = "https://en.wikipedia.org/wiki/Rainbow"
SESSION_TABS = 12
SETTLE = 20
SAMPLES = 6
INTERVAL = 5


def run(args, **kwargs):
    return subprocess.run(args, capture_output=True, text=True, **kwargs)


def processes():
    out = run(["ps", "-axo", "pid=,rss=,comm="]).stdout
    rows = []
    for line in out.splitlines():
        parts = line.split(None, 2)
        if len(parts) == 3:
            rows.append((int(parts[0]), int(parts[1]), parts[2]))
    return rows


def webkit_helpers():
    return {pid for pid, _, comm in processes() if "com.apple.WebKit" in comm}


def footprint(pid):
    out = run(["/usr/bin/footprint", "-p", str(pid)]).stdout
    for line in out.splitlines():
        if line.strip().startswith("phys_footprint:"):
            value = line.split(":", 1)[1].strip()
            number, unit = value.split()
            scale = {"KB": 1 / 1024, "MB": 1, "GB": 1024}[unit]
            return float(number) * scale
    rss = next((rss for p, rss, _ in processes() if p == pid), 0)
    return rss / 1024


def cpu_sample(pids, seconds):
    if not pids:
        return 0.0
    args = ["top", "-l", "2", "-s", str(seconds), "-stats", "pid,cpu"]
    for pid in pids:
        args += ["-pid", str(pid)]
    out = run(args).stdout
    block = out.split("PID")[-1]
    total = 0.0
    for line in block.splitlines():
        parts = line.split()
        if len(parts) >= 2 and parts[0].isdigit():
            try:
                total += float(parts[1])
            except ValueError:
                pass
    return total


def wait_for(predicate, timeout):
    start = time.monotonic()
    while time.monotonic() - start < timeout:
        if predicate():
            return time.monotonic() - start
        time.sleep(0.1)
    return None


def quit_all():
    for name in ("Sickle", "Safari"):
        run(["pkill", "-x", name])
    time.sleep(3)


def measure_tree(main_pid, helpers_before):
    helpers = webkit_helpers() - helpers_before
    pids = [main_pid] + sorted(helpers)
    cpu = [cpu_sample(pids, INTERVAL) for _ in range(SAMPLES)]
    memory = sum(footprint(p) for p in pids)
    return {
        "processes": len(pids),
        "cpu_percent_mean": round(sum(cpu) / len(cpu), 2),
        "cpu_percent_max": round(max(cpu), 2),
        "footprint_mb": round(memory, 1),
    }


def sickle_run(app, scenario):
    helpers_before = webkit_helpers()
    SNAPSHOT.parent.mkdir(parents=True, exist_ok=True)
    for stale in SNAPSHOT.parent.glob("measure-*.png"):
        stale.unlink()
    env = dict(os.environ, SICKLE_SNAPSHOT=str(SNAPSHOT), SICKLE_SNAPSHOT_AFTER="0")
    started = time.monotonic()
    subprocess.Popen(
        [str(app / "Contents/MacOS/Sickle")],
        env=env,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    sidebar = SNAPSHOT.parent / "measure-sidebar.png"
    launch = wait_for(sidebar.exists, 60)
    pid = int(run(["pgrep", "-x", "Sickle"]).stdout.split()[0])
    time.sleep(SETTLE)
    windows = window_count("Sickle")
    result = measure_tree(pid, helpers_before)
    result["cold_launch_seconds"] = (
        round(launch - 1.0, 2) if launch is not None else None
    )
    result["windows"] = windows
    return result


def safari_run(urls):
    helpers_before = webkit_helpers()
    window_checker()
    started = time.monotonic()
    run(["open", "-a", "Safari"] + urls)
    window = wait_for(lambda: has_window("Safari"), 30)
    pid = int(run(["pgrep", "-x", "Safari"]).stdout.split()[0])
    time.sleep(SETTLE)
    windows = window_count("Safari")
    result = measure_tree(pid, helpers_before)
    result["cold_launch_seconds"] = round(window, 2) if window is not None else None
    result["windows"] = windows
    return result


CHECKER = pathlib.Path(os.environ.get("TMPDIR", "/tmp")) / "sickle-windowcheck-3"


def window_checker():
    if CHECKER.exists():
        return CHECKER
    source = CHECKER.with_suffix(".swift")
    source.write_text(
        "import CoreGraphics\n"
        "let owner = CommandLine.arguments[1]\n"
        "let list = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String: Any]]\n"
        "print(list.filter { ($0[kCGWindowOwnerName as String] as? String) == owner"
        " && ($0[kCGWindowLayer as String] as? Int) == 0"
        ' && (($0[kCGWindowBounds as String] as! [String: Any])["Height"] as! Double) >= 400'
        ' && (($0[kCGWindowBounds as String] as! [String: Any])["Width"] as! Double) >= 600 }.count)\n'
    )
    run(["swiftc", "-O", "-o", str(CHECKER), str(source)])
    return CHECKER


def window_count(owner):
    counts = []
    for _ in range(5):
        result = run([str(window_checker()), owner])
        try:
            counts.append(int(result.stdout.strip() or 0))
        except ValueError:
            counts.append(0)
        time.sleep(0.2)
    return max(counts)


def has_window(owner):
    return window_count(owner) > 0


def urls_in(node):
    if isinstance(node, dict):
        own = [node["url"]] if isinstance(node.get("url"), str) else []
        return own + [u for v in node.values() for u in urls_in(v)]
    if isinstance(node, list):
        return [u for v in node for u in urls_in(v)]
    return []


def session_urls():
    session = json.loads((PROFILE / "session.json").read_text())
    spaces = json.loads((PROFILE / "spaces.json").read_text())
    active = next(
        (s for s in spaces if s["id"] == session.get("activeSpace")), spaces[0]
    )
    favorites = PROFILE / "favorites.json"
    found = urls_in(json.loads(favorites.read_text()) if favorites.exists() else [])
    found += urls_in(active["pinned"]) + urls_in(active["today"])
    unique = list(dict.fromkeys(u for u in found if u.startswith("http")))
    return unique[:SESSION_TABS]


def with_profile(scenario, action):
    spaces = PROFILE / "spaces.json"
    session = PROFILE / "session.json"
    settings = PROFILE / "settings.json"
    backups = {p: p.read_bytes() for p in (spaces, session, settings) if p.exists()}
    try:
        if scenario == "page":
            seed_page(spaces, session, settings)
        else:
            pause_blocking(settings, False)
        return action()
    finally:
        for path, data in backups.items():
            path.write_bytes(data)


def seed_page(spaces, session, settings):
    now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    space_id = "measure-space"
    tab = {
        "id": "measure-tab",
        "url": PAGE,
        "title": "Rainbow",
        "customTitle": None,
        "emoji": None,
        "home": None,
        "scrollY": 0,
        "createdAt": now,
        "activatedAt": now,
    }
    spaces.write_text(
        json.dumps(
            [
                {
                    "id": space_id,
                    "name": "Measure",
                    "icon": "circle",
                    "archiveAfter": "day",
                    "archived": False,
                    "pinned": [],
                    "today": [{"tab": {"_0": tab}}],
                    "selected": "measure-tab",
                    "peek": "pinned",
                }
            ],
            indent=2,
        )
    )
    session.write_text(
        json.dumps({"openSpaces": [space_id], "activeSpace": space_id}, indent=2)
    )
    pause_blocking(settings, True)


def pause_blocking(settings, paused):
    data = json.loads(settings.read_text()) if settings.exists() else {}
    data["blockingPaused"] = paused
    settings.write_text(json.dumps(data, indent=2))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--app", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument(
        "--scenario", choices=["page", "session", "both"], default="both"
    )
    args = parser.parse_args()
    app = pathlib.Path(args.app)
    scenarios = ["page", "session"] if args.scenario == "both" else [args.scenario]
    record = {
        "date": datetime.date.today().isoformat(),
        "machine": run(["sysctl", "-n", "machdep.cpu.brand_string"]).stdout.strip(),
        "macos": run(["sw_vers", "-productVersion"]).stdout.strip(),
        "commit": run(["git", "rev-parse", "--short", "HEAD"]).stdout.strip(),
        "settle_seconds": SETTLE,
        "samples": SAMPLES,
        "sample_seconds": INTERVAL,
        "power": "not measured: powermetrics needs root",
        "latency": "not measured: no input automation",
        "scenarios": {},
    }
    for scenario in scenarios:
        urls = [PAGE] if scenario == "page" else session_urls()
        quit_all()
        sickle = with_profile(scenario, lambda: sickle_run(app, scenario))
        quit_all()
        safari = safari_run(urls)
        quit_all()
        record["scenarios"][scenario] = {
            "tabs": len(urls),
            "sickle": sickle,
            "safari": safari,
        }
        print(f"{scenario}: sickle {sickle} | safari {safari}", file=sys.stderr)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    (out / f"{record['date']}.json").write_text(json.dumps(record, indent=2))
    (out / "latest.md").write_text(markdown(record))
    print(markdown(record))


def markdown(record):
    lines = [
        f"# Measurement {record['date']}",
        "",
        f"Commit {record['commit']}, macOS {record['macos']}, {record['machine']}. "
        f"Idle sampled {record['samples']} times over {record['sample_seconds']} s each after "
        f"{record['settle_seconds']} s. Power: {record['power']}. Latency: {record['latency']}.",
        "",
        "The window count is every window of at least 600 by 400 points on any Space. "
        "Safari may restore windows from an earlier session on top of the scenario. "
        "The session scenario opens the active Space of whoever measures in Sickle and the same pages in Safari.",
        "",
        "| Scenario | Browser | Windows | Processes | Idle CPU mean % | Idle CPU max % | Footprint MB | Cold launch s |",
        "|---|---|---|---|---|---|---|---|",
    ]
    for name, data in record["scenarios"].items():
        for browser in ("sickle", "safari"):
            m = data[browser]
            lines.append(
                f"| {name} | {browser} | {m['windows']} | {m['processes']} | {m['cpu_percent_mean']} "
                f"| {m['cpu_percent_max']} | {m['footprint_mb']} | {m['cold_launch_seconds']} |"
            )
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    main()
