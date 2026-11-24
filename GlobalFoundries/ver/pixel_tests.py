#!/usr/bin/env python3
"""Pixel battery: DC transfer, steps, contrast ramps, threshold vs VON/VOFF, APS, AC, noise -- for tile pixels A/B/C.
Each test builds one deck, runs ngspice, post-processes wrdata files with numpy and returns a dict of numbers."""
import math, json, sys
import numpy as np
import harness as H

ACK = """
* behavioural acknowledge (board or periphery): an ON/OFF edge fires a RST pulse of ~TACK, independent of how the
* comparator output behaves afterwards (monostable: fast charge of cap, RC discharge). RST held high for t < TINIT.
* All logic levels are bounded tanh() functions, and every transient runs with uic (the initial operating point of
* pixel + behavioural ack failed at ss and -40 C; the long RST hold at the start covers the start-up from zero).
Vinit init 0 PWL(0 3.3 {tinit} 3.3 {tinit1} 0)
Bev ev 0 V = 1.65 * (1 + tanh(({evsrc} - 1.65) / 0.04))
Bchg cap 0 I = -(3.3 - v(cap)) * 5e-6 * (1 + tanh((v(ev) - 1.65) / 0.1))
Ccap cap 0 10f
Rdis cap 0 {rdis}
Brst RST 0 V = 1.65 * (1 + tanh((max(v(cap), v(init)) - 1.65) / 0.1))
* auto-zero line for pixel C: follows RST, releases AZ_HOLD after it
Bchg2 cap2 0 I = -(3.3 - v(cap2)) * 5e-6 * (1 + tanh((v(RST) - 1.65) / 0.1))
Ccap2 cap2 0 10f
Rdis2 cap2 0 {rdis2}
Baz AZ 0 V = 1.65 * (1 + tanh((v(cap2) - 1.65) / 0.1))
* event enable: low as soon as RST rises, while RST / AZ are high, and for EV_HOLD after AZ
Bchg3 cap3 0 I = -(3.3 - v(cap3)) * 5e-6 * (1 + tanh((max(v(AZ), v(RST)) - 1.65) / 0.1))
Ccap3 cap3 0 10f
Rdis3 cap3 0 {rdis3}
Beven EVEN 0 V = 1.65 * (1 - tanh((v(cap3) - 1.65) / 0.1))
.ic v(cap)=0 v(cap2)=3.3 v(cap3)=3.3
"""


AZ_HOLD, EV_HOLD = 3.0e-6, 2.0e-6
# board/periphery acknowledge (RST pulse) width. The A/B amplifier does not settle inside 1 us (theta measured 0.23 at
# 1 us vs 0.11 fully settled at 10 us with the same pins), so the ack is a system parameter: spec >= 10 us.
T_ACK = 10e-6


def ack(tinit=50e-6, tack=None, evsrc="both"):
    """evsrc: which line(s) trigger the acknowledge. A one-polarity ramp sweep uses only its own line, so that a
    saturated other comparator (nominal pin outside this corner's window) cannot hold the pixel in reset."""
    tack = T_ACK if tack is None else tack
    src = {"both": "max(v(ON), v(OFF))", "on": "v(ON)", "off": "v(OFF)"}[evsrc]
    return ACK.format(tinit=tinit, tinit1=tinit + 10e-9, rdis=tack / 0.693 / 1e-14, rdis2=AZ_HOLD / 0.693 / 1e-14, rdis3=EV_HOLD / 0.693 / 1e-14, evsrc=src)


def deck(variant, body, corner="typical", temp=27, mismatch=False, bias=None, extra=None, klu=False):
    body = body.replace("{xnode}", H.PIXELS[variant].get("xnode", "xp.x4.x"))
    inst, src = H.pixel_inst(variant, bias, extra)
    if H.PIXELS[variant].get("az") and "Baz AZ" not in body:
        src += "Vaz AZ 0 0\nVeven EVEN 0 3.3\n"
    return H.header(corner, temp, mismatch, title=f"pixel {variant}", klu=klu) + inst + "\n" + src + body


def events(t, on, off, tmin=0.0, tmax=None):
    return H.count_pulses(t, on, tmin=tmin, tmax=tmax), H.count_pulses(t, off, tmin=tmin, tmax=tmax)


# ------------------------------------------------------------------ 1. DC transfer: VLOG, VSF, Vpd vs photocurrent
def t_dc(variant, name, **kw):
    cur = [1e-12 * 10 ** (k / 2) for k in range(0, 11)]   # 1 pA .. 100 nA, half-decades
    body = "Ilight PD 0 dc 1p\nVrst RST 0 3.3\n.control\n"
    for i, c in enumerate(cur):
        body += f"alter Ilight dc={c:.4g}\nop\nprint v(VLOG) v(VSF) v(PD) v(VDIFF) i(V1) >> dc.txt\n"
    body += "quit\n.endc\n"
    r = H.run(name, deck(variant, body, **kw))
    vals = {"vlog": [], "vsf": [], "vpd": [], "vdiff": [], "idd": []}
    import re
    for key, pat in [("vlog", r"v\(vlog\)\s*=\s*([-+0-9.e]+)"), ("vsf", r"v\(vsf\)\s*=\s*([-+0-9.e]+)"),
                     ("vpd", r"v\(pd\)\s*=\s*([-+0-9.e]+)"), ("vdiff", r"v\(vdiff\)\s*=\s*([-+0-9.e]+)"),
                     ("idd", r"i\(v1\)\s*=\s*([-+0-9.e]+)")]:
        txt = (r.rundir / "dc.txt").read_text().lower() if (r.rundir / "dc.txt").exists() else ""
        vals[key] = [float(x) for x in re.findall(pat, txt)]
    out = dict(iph=cur, **vals)
    v = np.array(vals["vlog"])
    if len(v) == len(cur):
        out["mv_per_decade"] = [float((v[i + 2] - v[i]) * 1e3) for i in range(0, len(cur) - 2, 2)]
    out["_ok"] = r.ok and len(v) == len(cur)
    return out


# ------------------------------------------------------------------ 2. step response at one photocurrent
def t_step(variant, name, iph=1e-9, up=1.5, down=0.667, tack=T_ACK, tw=None, **kw):
    """+50 % at T, back (-33 %) at 2T, T = tw (200 us, or 1 ms below 30 pA): latency to the first ON/OFF, counts, spurious."""
    if tw is None:
        tw = 1e-3 if iph < 30e-12 else 200e-6
    i1, i2 = iph * up, iph * up * down
    T1, T2, T3 = 2 * tw, 3 * tw, 4 * tw
    body = f"""
Ilight PD 0 dc {iph:.4g} pwl(0 {iph:.4g} {T1:.6g} {iph:.4g} {T1+1e-6:.6g} {i1:.4g} {T2:.6g} {i1:.4g} {T2+1e-6:.6g} {i2:.4g} {T3:.6g} {i2:.4g})
{ack(tw, tack)}
.ic v({{xnode}})=0
.control
tran {tw/2000:.3g} {T3:.6g} uic
wrdata tr.txt v(VLOG) v(VSF) v(VDIFF) v(ON) v(OFF) v(RST) i(Vpix)
quit
.endc
"""
    r = H.run(name, deck(variant, body, **kw))
    if not r.ok or "aborted" in r.out or not (r.rundir / "tr.txt").exists():
        return dict(_ok=False, reason="transient failed")
    t, (vlog, vsf, vdiff, on, off, rst, i1v) = H.wrdata(r.rundir, "tr.txt")
    if t[-1] < T3 * 0.99:
        return dict(_ok=False, reason="transient stopped early")
    on_e, off_e = events(t, on, off)
    g = tw * 1.2
    sp_on = [x for x in on_e if g < x < T1 or x > T2 + 0.25 * tw]
    sp_off = [x for x in off_e if g < x < T1 or T1 + 0.25 * tw < x < T2]
    lat_on = [x - T1 for x in on_e if T1 < x < T2]
    lat_off = [x - T2 for x in off_e if T2 < x < T3]
    wrong_on = [x for x in on_e if T2 < x < T3]
    wrong_off = [x for x in off_e if T1 < x < T2]
    k = np.searchsorted(t, T1 - 0.05 * tw)
    idd = float(-np.mean(i1v[np.searchsorted(t, T1 - 0.25 * tw):k]))
    return dict(_ok=True, iph=iph, lat_on=lat_on[0] if lat_on else float("nan"), lat_off=lat_off[0] if lat_off else float("nan"),
                n_on=len(lat_on), n_off=len(lat_off), spurious=len(sp_on) + len(sp_off), wrong=len(wrong_on) + len(wrong_off),
                vlog=float(vlog[k]), vsf=float(vsf[k]), vdiff_park=float(vdiff[k]),
                dvlog=float(vlog[np.searchsorted(t, T2 - 0.05 * tw)] - vlog[k]), idd=idd, power_nw=idd * 3.3e9,
                t=t, vlog_w=vlog, vdiff_w=vdiff, on_w=on, off_w=off)


# ------------------------------------------------------------------ 3. contrast ramps: decade up, decade down
def t_ramp(variant, name, i0=100e-12, i1=1e-9, t_ramp=20e-3, tack=T_ACK, direction="both", **kw):
    """exponential ramp i0 -> i1 (-> i0); theta = mean ln-contrast per event inside the ramp (theta_*_count = ln(i1/i0)/N
    is kept as the coarse count-based figure); wrong-polarity events counted.
    direction: both | up | down (down starts at i1)."""
    npts = 40
    pts = []
    tcur = 1e-3
    if direction in ("both", "up"):
        for k in range(npts + 1):
            pts.append((tcur + t_ramp * k / npts, i0 * (i1 / i0) ** (k / npts)))
        tu0, tu1 = tcur, tcur + t_ramp
        tcur += t_ramp + 0.5e-3
    else:
        tu0 = tu1 = -1
    if direction in ("both", "down"):
        for k in range(npts + 1):
            pts.append((tcur + t_ramp * k / npts, i1 * (i0 / i1) ** (k / npts)))
        td0, td1 = tcur, tcur + t_ramp
        tcur += t_ramp
    else:
        td0 = td1 = -1
    istart = i0 if direction != "down" else i1
    pwl = " ".join(f"{tt:.6g} {ii:.5g}" for tt, ii in [(0, istart)] + pts)
    tend = tcur + 1e-3
    body = f"""
Ilight PD 0 dc {istart:.4g} pwl({pwl})
{ack(0.5e-3, tack, evsrc={'up': 'on', 'down': 'off', 'both': 'both'}[direction])}
.ic v({{xnode}})=0
.control
tran 0.5u {tend:.6g} uic
wrdata tr.txt v(VLOG) v(VDIFF) v(ON) v(OFF)
quit
.endc
"""
    r = H.run(name, deck(variant, body, **kw), timeout=3600)
    if not r.ok or "aborted" in r.out or not (r.rundir / "tr.txt").exists():
        return dict(_ok=False, reason="transient failed")
    t, (vlog, vdiff, on, off) = H.wrdata(r.rundir, "tr.txt")
    if t[-1] < tend * 0.99:
        return dict(_ok=False, reason="transient stopped early")
    on_e, off_e = events(t, on, off, tmin=0.6e-3)
    n_on_up = sum(1 for x in on_e if tu0 <= x <= tu1 + 0.3e-3)
    n_off_dn = sum(1 for x in off_e if td0 <= x <= td1 + 0.3e-3)
    wrong = sum(1 for x in off_e if tu0 <= x <= tu1) + sum(1 for x in on_e if td0 <= x <= td1)
    lnc = math.log(i1 / i0)
    def spacing(ev, ta, tb):
        """mean ln-contrast between consecutive events inside the ramp: (ln I_last - ln I_first) / (N - 1). Unlike
        ln(i1/i0)/N it is not quantised by the event count; unlike the median it is not biased by paired events."""
        e = [x for x in ev if ta <= x <= tb]
        if len(e) < 2:
            return lnc / len(e) if e else float("nan")
        return float((e[-1] - e[0]) / t_ramp * lnc / (len(e) - 1))
    out = dict(_ok=True, wrong=wrong, on_times=on_e, off_times=off_e, t=t, vdiff_w=vdiff, vlog_w=vlog, direction=direction)
    if direction != "down":
        out.update(n_on=n_on_up, theta_on=spacing(on_e, tu0, tu1), theta_on_count=lnc / n_on_up if n_on_up else float("nan"))
    if direction != "up":
        out.update(n_off=n_off_dn, theta_off=spacing(off_e, td0, td1), theta_off_count=lnc / n_off_dn if n_off_dn else float("nan"))
    return out


def t_thr_sweep(variant, name, von=(2.3, 2.4, 2.5, 2.6, 2.7), voff=(1.9, 2.0, 2.1, 2.2, 2.3), t_ramp=10e-3, jobs=2, **kw):
    """theta_ON vs VON (up ramps) and theta_OFF vs VOFF (down ramps)."""
    from concurrent.futures import ProcessPoolExecutor
    base = dict(kw.pop("bias", None) or {})
    tasks = []
    for v in von:
        tasks.append((f"{name}_von{v}", dict(direction="up", t_ramp=t_ramp, bias=dict(base, VON=v))))
    for v in voff:
        tasks.append((f"{name}_voff{v}", dict(direction="down", t_ramp=t_ramp, bias=dict(base, VOFF=v))))
    with ProcessPoolExecutor(jobs) as ex:
        futs = [ex.submit(_ramp_job, variant, n, dict(kw, **a)) for n, a in tasks]
        res = [f.result() for f in futs]
    out = dict(_ok=True, von=list(von), voff=list(voff),
               theta_on=[res[i].get("theta_on", float("nan")) for i in range(len(von))],
               wrong_on=[res[i].get("wrong", 0) for i in range(len(von))],
               theta_off=[res[len(von) + i].get("theta_off", float("nan")) for i in range(len(voff))],
               wrong_off=[res[len(von) + i].get("wrong", 0) for i in range(len(voff))])
    return out


def _ramp_job(variant, name, args):
    r = t_ramp(variant, name, **args)
    return {k: v for k, v in r.items() if k in ("theta_on", "theta_off", "wrong", "n_on", "n_off", "_ok")}


# ------------------------------------------------------------------ 4. APS frame (DAVIS only)
def t_aps(variant, name, iph=100e-12, texp=150e-6, **kw):
    """4 frames in constant light, then a +50 % step inside the 5th exposure. RST_B/TX_B active low (PMOS)."""
    if not H.PIXELS[variant]["aps"]:
        return dict(_ok=False, skipped=True)
    tf = texp + 60e-6
    rstb, txb = ["0 0"], ["0 0"]
    for f in range(5):
        t0 = 200e-6 + f * tf
        rstb += [f"{t0:.6g} 0", f"{t0+1e-6:.6g} 3.3", f"{t0+texp:.6g} 3.3", f"{t0+texp+1e-6:.6g} 0"]     # release reset (high) during exposure
        txb += [f"{t0+texp-2e-6:.6g} 0", f"{t0+texp-2e-6+1e-8:.6g} 3.3", f"{t0+texp+5e-6:.6g} 3.3", f"{t0+texp+5e-6+1e-8:.6g} 0"]  # TX off during readout window
    tstep = 200e-6 + 4 * tf + texp / 2
    tend = 200e-6 + 5 * tf + 50e-6
    body = f"""
Ilight PD 0 dc {iph:.4g} pwl(0 {iph:.4g} {tstep:.6g} {iph:.4g} {tstep+1e-6:.6g} {1.5*iph:.4g})
{ack(150e-6, T_ACK)}
.ic v({{xnode}})=0
.control
alter Vrstb pwl = [ {' '.join(rstb)} ]
alter Vtxb pwl = [ {' '.join(txb)} ]
alter Vsel dc = 3.3
tran 0.2u {tend:.6g} uic
wrdata tr.txt v(VLOG) v(VDIFF) v(ON) v(OFF) v(xp.vint) v(xp.vs) v(COL)
quit
.endc
"""
    r = H.run(name, deck(variant, body, **kw))
    if not r.ok or "aborted" in r.out or not (r.rundir / "tr.txt").exists():
        return dict(_ok=False, reason="transient failed")
    t, (vlog, vdiff, on, off, vint, vs, col) = H.wrdata(r.rundir, "tr.txt")
    if t[-1] < tend * 0.99:
        return dict(_ok=False, reason="transient stopped early")
    on_e, off_e = events(t, on, off, tmin=160e-6)
    ev_const = sum(1 for x in on_e + off_e if x < tstep)
    ev_step = [x - tstep for x in on_e if x > tstep]
    # swing: vint at the start vs end of exposure 2
    t0 = 200e-6 + 1 * tf
    k0, k1 = np.searchsorted(t, t0 + 3e-6), np.searchsorted(t, t0 + texp - 3e-6)
    vint_swing = float(vint[k0] - vint[k1])
    col_swing = float(col[k0] - col[k1])
    vlog_dist = float(np.max(np.abs(vlog[k0:k1] - vlog[k0])))
    return dict(_ok=True, events_in_constant_light=ev_const, step_latency=ev_step[0] if ev_step else float("nan"),
                vint_swing=vint_swing, col_swing=col_swing, vlog_disturbance=vlog_dist,
                t=t, vint_w=vint, col_w=col, vlog_w=vlog, on_w=on, off_w=off)


# ------------------------------------------------------------------ 5. AC: photoreceptor loop (peaking) and chain gain
def t_ac(variant, name, iph=1e-9, **kw):
    """small-signal from photocurrent to VLOG / VSF / VDIFF. The floating node X is held at the reset park voltage
    through 1 TOhm (DC only) so the diff amp sits where it is right after a reset."""
    body = f"""
Ilight PD 0 dc {iph:.4g} ac 1
Vrst RST 0 3.3
Vpark park 0 0.7
Rx {{xnode}} park 1T
.control
op
let vp = v(VDIFF)
alter Vrst dc = 0
alter Vpark dc = $&vp
op
ac dec 20 1 100meg
wrdata ac.txt vdb(VLOG) vp(VLOG) vdb(VDIFF) vp(VDIFF) vdb(VSF)
quit
.endc
"""
    r = H.run(name, deck(variant, body, **kw))
    if not r.ok:
        return dict(_ok=False)
    f, (glog, plog, gdiff, pdiff, gsf) = H.wrdata(r.rundir, "ac.txt")
    g0 = glog[0]
    peak = float(np.max(glog) - g0)
    k3 = np.where(glog < g0 - 3)[0]
    f3 = float(f[k3[0]]) if len(k3) else float("nan")
    kd = np.where(gdiff < gdiff[np.argmax(gdiff)] - 3)[0]
    kd = [k for k in kd if k > np.argmax(gdiff)]
    return dict(_ok=True, iph=iph, peaking_db=peak, f3db_vlog=f3, gain_chain_db=float(np.max(gdiff)),
                gain_diff_over_log_db=float(gdiff[0] - glog[0]), gain_sf_db=float(gsf[0] - glog[0]),
                f3db_vdiff=float(f[kd[0]]) if kd else float("nan"), f=f, glog=glog, gdiff=gdiff, gsf=gsf)


# ------------------------------------------------------------------ 6. noise: output noise at VDIFF referred to contrast
def t_noise(variant, name, iph=1e-9, **kw):
    """output noise at VDIFF (and VLOG) with the diff amp at its post-reset point; integrated 1 Hz - 10 MHz."""
    az = H.PIXELS[variant].get("az", False)
    # auto-zeroed comparators (C): gon / goff float in DC once AZ opens, so the OP cannot converge; take the AZ-closed
    # OP first (RST and AZ high), then park gon / goff and X at those values through 1 T ohm ties
    azpark = "Vpg1 pg1 0 0.7\nRg1 xp.gon pg1 1T\nVpg2 pg2 0 0.7\nRg2 xp.goff pg2 1T\n" if az else ""
    azctl1 = "alter Vaz dc = 3.3\n" if az else ""
    azctl2 = "let g1 = v(xp.gon)\nlet g2 = v(xp.goff)\nalter Vaz dc = 0\nalter Vpg1 dc = $&g1\nalter Vpg2 dc = $&g2\n" if az else ""
    body = f"""
Ilight PD 0 dc {iph:.4g} ac 1
Vrst RST 0 3.3
Vpark park 0 0.7
Rx {{xnode}} park 1T
{azpark}.control
{azctl1}op
let vp = v(VDIFF)
{azctl2}alter Vrst dc = 0
alter Vpark dc = $&vp
op
noise v(VDIFF) Ilight dec 20 1 10meg
print onoise_total inoise_total
setplot previous
wrdata noise.txt onoise_spectrum inoise_spectrum
noise v(VLOG) Ilight dec 20 1 10meg
let vlog_total = onoise_total
print vlog_total
quit
.endc
"""
    r = H.run(name, deck(variant, body, klu=False, **kw))
    if not r.ok:
        return dict(_ok=False)
    out = dict(_ok=True, iph=iph, onoise_total=r.get("onoise_total", float("nan")), inoise_total=r.get("inoise_total", float("nan")),
               vlog_noise_total=r.get("vlog_total", float("nan")))
    try:
        f, (on_s, in_s) = H.wrdata(r.rundir, "noise.txt")
        out.update(f=f, onoise=on_s, inoise=in_s)
    except Exception:
        pass
    return out


def find_trim(variant, name, target=0.2, corner="typical", temp=27, t_ramp=10e-3, jobs=2, bias=None,
              von=(2.2, 2.25, 2.3, 2.35, 2.4, 2.45, 2.5, 2.55, 2.6, 2.65, 2.7), voff=(1.9, 1.95, 2.0, 2.05, 2.1, 2.15, 2.2, 2.25, 2.3, 2.35, 2.4, 2.45, 2.5)):
    """VON / VOFF that give theta = target at this corner/temperature (log-linear interpolation of the sweep)."""
    bias = dict(bias or {})
    def interp(xs, ths):
        pts = [(x, th) for x, th in zip(xs, ths) if th == th and 0.02 < th < 1.5]
        if not pts:
            return float("nan")
        xs2 = np.array([p[0] for p in pts]); l = np.log(np.array([p[1] for p in pts]))
        lt = math.log(target)
        # interpolate between the two sweep points that bracket the target (closest pair), else take the nearest point
        best = None
        for i in range(len(pts) - 1):
            if (l[i] - lt) * (l[i + 1] - lt) <= 0 and l[i] != l[i + 1]:
                x = xs2[i] + (lt - l[i]) * (xs2[i + 1] - xs2[i]) / (l[i + 1] - l[i])
                d = abs(l[i] - lt) + abs(l[i + 1] - lt)
                if best is None or d < best[0]:
                    best = (d, x)
        if best is not None:
            return float(best[1])
        return float(xs2[np.argmin(np.abs(l - lt))])
    # sequential: VON first (the ON comparator saturates at fast corners with the nominal VON, which blanks every
    # OFF event), then the VOFF sweep with the trimmed VON applied
    # each pin: coarse sweep, then a fine sweep (+-30 mV, 10 mV steps for A/B; +-30 % for C) around the estimate, because
    # theta moves ~x2.5 per 20 mV on the voltage-biased comparators
    def fine_grid(v0, grid):
        step = 0.01 if max(grid) > 1.5 else max(0.01, round(0.1 * v0, 3))
        return tuple(round(v0 + k * step, 3) for k in range(-3, 4))
    def one_pin(pin, grid, b):
        kw = dict(t_ramp=t_ramp, jobs=jobs, corner=corner, temp=temp, bias=b)
        sw1 = t_thr_sweep(variant, name, **({"von": grid, "voff": ()} if pin == "VON" else {"von": (), "voff": grid}), **kw)
        key = "von" if pin == "VON" else "voff"; tkey = "theta_on" if pin == "VON" else "theta_off"
        v1 = interp(sw1[key], sw1[tkey])
        if v1 != v1:
            return v1, sw1
        g2 = fine_grid(v1, grid)
        sw2 = t_thr_sweep(variant, name + "_fine", **({"von": g2, "voff": ()} if pin == "VON" else {"von": (), "voff": g2}), **kw)
        v2 = interp(sw2[key], sw2[tkey])
        xs = list(sw1[key]) + list(sw2[key]); ths = list(sw1[tkey]) + list(sw2[tkey]); ws = list(sw1["wrong_" + key[1:]]) + list(sw2["wrong_" + key[1:]])
        order = np.argsort(xs)
        merged = {key: [xs[i] for i in order], tkey: [ths[i] for i in order], "wrong_" + key[1:]: [ws[i] for i in order]}
        return (v2 if v2 == v2 else v1), merged
    v_on, sw_on = one_pin("VON", von, bias)
    b2 = dict(bias, VON=round(v_on, 3)) if v_on == v_on else bias
    v_off, sw_off = one_pin("VOFF", voff, b2)
    sw = dict(_ok=True, von=sw_on["von"], theta_on=sw_on["theta_on"], wrong_on=sw_on["wrong_on"],
              voff=sw_off["voff"], theta_off=sw_off["theta_off"], wrong_off=sw_off["wrong_off"])
    return dict(von=v_on, voff=v_off, sweep=sw)
