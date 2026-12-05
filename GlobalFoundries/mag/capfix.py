"""Corrected capacitance rules for Magic extraction of GF180MCU layouts.

Two problems in the tools of the IIC-OSIC-TOOLS 2026.10 image (Magic 8.3.685, open_pdks 1689ac3):
 1. Magic 8.3.679 - 8.3.692 halve the sidewall coefficient twice (fixed in Magic 8.3.693, commit 9fd4ee5), so
    coupling between side-by-side wires and capacitor fingers comes out at half its value. Capacitance to substrate
    and between crossing wires is not affected.
 2. open_pdks recomputed all GF180 capacitance coefficients on 3 Nov 2026 (commit bb8c82e, sidewall mesh error in
    the "capiche" tool). Images up to 2026.11 still ship the older values.

tech_file() writes a copy of the installed tech file with the capacitance rules of open_pdks 1.0.622
(tech/gf180mcuD_caprules_1.0.622.txt) and the sidewall coefficients doubled when the Magic version has the bug.
On the committed MOM cells this reproduces Magic 8.3.693 + open_pdks 1.0.622 exactly; Magic 8.3.694 and later
give about 6 % less finger coupling (sidewall offsets no longer rounded to 0.1 um), which no tech file can emulate.

CAPFIX=0 in the environment switches all of this off (installed tech file as it is).
"""
import os
import re
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
RULES = os.path.join(HERE, "tech", "gf180mcuD_caprules_1.0.622.txt")
KEYS = ("areacap", "perimc", "sideoverlap", "sidewall", "overlap", "defaultareacap", "defaultperimeter",
        "defaultoverlap", "defaultsideoverlap", "defaultsidewall", "fringeshieldhalo", "sidehalo")
COEF = {"defaultsidewall": 3, "sidewall": 5}        # position of the coefficient on the line
BUGGY = ((8, 3, 679), (8, 3, 692))


def magic_version(magic="magic"):
    try:
        out = subprocess.run([magic, "--version"], capture_output=True, text=True, timeout=20).stdout
    except Exception:
        return None
    m = re.search(r"(\d+)\.(\d+)\.(\d+)", out)
    return tuple(int(x) for x in m.groups()) if m else None


def sw_factor(ver):
    return 2.0 if ver and BUGGY[0] <= ver <= BUGGY[1] else 1.0


def _cap_lines(lines):
    return [i for i, l in enumerate(lines) if l.split() and l.split()[0] in KEYS]


def _words(line):
    out = []
    for t in line.split():
        try:
            float(t)
        except ValueError:
            out.append(t)
    return out


def patch(src, dst, rules=RULES, factor=2.0):
    """copy src -> dst with the rules file's capacitance values and sidewall x factor. Returns a short summary."""
    lines = open(src).read().split("\n")
    idx = _cap_lines(lines)
    replaced = False
    if rules:
        new = [l for l in open(rules).read().split("\n") if l.strip() and not l.startswith("#")]
        if len(new) != len(idx):
            raise SystemExit(f"capfix: {src} has {len(idx)} capacitance rules, {rules} has {len(new)}")
        for i, n in zip(idx, new):
            if _words(lines[i]) != _words(n):
                raise SystemExit(f"capfix: rule mismatch\n  installed: {lines[i].strip()}\n  new:       {n.strip()}")
            lines[i] = n
        replaced = True
    nsw = 0
    for i in idx:
        t = lines[i].split()
        if t[0] in COEF and factor != 1.0:
            k = COEF[t[0]]
            t[k] = f"{float(t[k]) * factor:.4f}"
            lines[i] = " " + " ".join(t)
            nsw += 1
    open(dst, "w").write("\n".join(lines))
    return dict(tech=dst, rules=os.path.basename(rules) if replaced else None, sidewall_factor=factor,
                rules_changed=len(idx) if replaced else 0, sidewall_rules=nsw)


def tech_file(pdk_root, pdk, outdir, magic="magic"):
    """corrected tech file for this Magic, or None when CAPFIX=0. Returns (path or None, info dict)."""
    ver = magic_version(magic)
    info = dict(magic=".".join(map(str, ver)) if ver else "?", capfix=False)
    if os.environ.get("CAPFIX", "1") == "0":
        return None, info
    src = f"{pdk_root}/{pdk}/libs.tech/magic/{pdk}.tech"
    text = open(src).read()
    newer_pdk = re.search(rf"^\s*include\s+{pdk}-extract", text, re.M) is not None   # split tech = new values
    fac = sw_factor(ver)
    if newer_pdk and fac == 1.0:
        return None, info
    os.makedirs(outdir, exist_ok=True)
    dst = os.path.join(outdir, f"{pdk}_capfix.tech")
    info.update(patch(src, dst, rules=None if newer_pdk else RULES, factor=fac), capfix=True)
    return dst, info


if __name__ == "__main__":
    import json
    import sys
    root, pdk = os.environ.get("PDK_ROOT", "/foss/pdks"), os.environ.get("PDK", "gf180mcuD")
    path, info = tech_file(root, pdk, sys.argv[1] if len(sys.argv) > 1 else "_chk")
    print(json.dumps(info, indent=1))
