#!/usr/bin/env python3
"""Pixel C (hs_pixel) with the other release order of its control lines: AZ first, then RST, then EVEN.

Why: on the drawn pixel the lines that switch when AZ is released couple into the floating nodes
(AZB -> X 1.6 fF against AZi -> X 0.5 fF; AZi -> VLOG 1.8 fF; AZ -> gon 0.8 fF). In the order of pixel_tests.ACK
(RST released, AZ 3 us later, EVEN 2 us later) X is already floating when AZ switches, the charge stays on it and
VDIFF ends about 0.4 V away from its reset level: the pixel fires at every enable. Released the other way round, X is
still held on VDIFF by the reset switch while AZ switches, and the disturbance of VLOG has time to die out.

RST, AZ and EVEN are pins of the tile (ui[0], uio[6], uio[7]) and VON / VOFF are analog pins, so this is a matter of
how the board drives the chip. What changes in the pixel: the step of the reset switch on VDIFF (about +85 mV) is no
longer inside the auto-zero, so VOFF has to cover it, and the pixel needs a long hold after every event.

The board model here switches in nanoseconds. That matters: a RST edge slower than about 100 ns lets X sample VLOG in
the middle of its own disturbance, which shifts VDIFF by 0.1 V.
"""
import math

import numpy as np

import harness as H
import pixel_tests as P

ACK = """
* board model, AZ released first. Three one-shots: RC discharge, then a fast collapse below 1.6 V, so the lines
* switch in nanoseconds. Any event starts RST, AZ (both high) and EVEN (low).
Vinit init 0 PWL(0 3.3 {tinit} 3.3 {tinit1} 0)
Bev ev 0 V = 1.65 * (1 + tanh(({evsrc} - 1.65) / 0.04))
Bchg cap 0 I = -(3.3 - v(cap)) * 1e-4 * (1 + tanh((v(ev) - 1.65) / 0.1))
Bcol cap 0 I = v(cap) * 2e-5 * (1 - tanh((v(cap) - 1.6) / 0.02))
Ccap cap 0 10f
Rdis cap 0 {rdis}
Brst RST 0 V = 1.65 * (1 + tanh((max(v(cap), v(init)) - 0.8) / 0.1))
Bchg2 cap2 0 I = -(3.3 - v(cap2)) * 1e-4 * (1 + tanh((v(ev) - 1.65) / 0.1))
Bcol2 cap2 0 I = v(cap2) * 2e-5 * (1 - tanh((v(cap2) - 1.6) / 0.02))
Ccap2 cap2 0 10f
Rdis2 cap2 0 {rdis2}
Baz AZ 0 V = 1.65 * (1 + tanh((v(cap2) - 0.8) / 0.1))
Bchg3 cap3 0 I = -(3.3 - v(cap3)) * 1e-4 * (1 + tanh((max(v(AZ), v(RST)) - 1.65) / 0.1))
Bcol3 cap3 0 I = v(cap3) * 2e-5 * (1 - tanh((v(cap3) - 1.6) / 0.02))
Ccap3 cap3 0 10f
Rdis3 cap3 0 {rdis3}
Beven EVEN 0 V = 1.65 * (1 - tanh((v(cap3) - 0.8) / 0.1))
.ic v(cap)=0 v(cap2)=3.3 v(cap3)=3.3
"""

# operating points that were found to work on the drawn pixel (typical corner, 27 C): thresholds and the three times
# (AZ high after an event, RST high after an event, EVEN low after RST). The times follow the photoreceptor, which is
# ten times slower at 100 pA than at 1 nA.
SET = {"1n": dict(iph=1e-9, VON=0.5, VOFF=2.0, t_az=50e-6, t_rst=200e-6, t_ev=120e-6, tw=4e-3),
       "100p": dict(iph=100e-12, VON=1.0, VOFF=2.5, t_az=300e-6, t_rst=2.5e-3, t_ev=2e-3, tw=30e-3)}


def ack(tinit, t_rst, t_az, t_ev, evsrc="both"):
    k = 1 / math.log(3.3 / 1.6) / 1e-14
    src = {"both": "max(v(ON), v(OFF))", "on": "v(ON)", "off": "v(OFF)"}[evsrc]
    return ACK.format(tinit=tinit, tinit1=tinit + 10e-9, rdis=t_rst * k, rdis2=t_az * k, rdis3=t_ev * k, evsrc=src)


def t_step(variant, name, setting="1n", up=1.5, down=0.667, **kw):
    """+50 % at 2 tw, back at 3 tw (up = down = 1: no change, every event is a false one)"""
    s = SET[setting]
    iph, tw = s["iph"], s["tw"]
    i1, i2 = iph * up, iph * up * down
    T1, T2, T3 = 2 * tw, 3 * tw, 4 * tw
    body = f"""
Ilight PD 0 dc {iph:.4g} pwl(0 {iph:.4g} {T1:.6g} {iph:.4g} {T1+1e-6:.6g} {i1:.4g} {T2:.6g} {i1:.4g} {T2+1e-6:.6g} {i2:.4g} {T3:.6g} {i2:.4g})
{ack(tw / 4, s['t_rst'], s['t_az'], s['t_ev'])}
.ic v({{xnode}})=0
.control
tran 0.5u {T3:.6g} uic
wrdata tr.txt v(VLOG) v(VSF) v(VDIFF) v(ON) v(OFF) v(RST)
quit
.endc
"""
    r = H.run(name, P.deck(variant, body, bias=dict(VON=s["VON"], VOFF=s["VOFF"]), **kw), timeout=3600)
    if not r.ok or "aborted" in r.out or not (r.rundir / "tr.txt").exists():
        return dict(_ok=False, reason="transient failed")
    t, (vlog, vsf, vdiff, on, off, rst) = H.wrdata(r.rundir, "tr.txt")
    if t[-1] < T3 * 0.99:
        return dict(_ok=False, reason="transient stopped early")
    on_e, off_e = P.events(t, on, off)
    g = tw * 0.5
    n_rst = int(np.sum(np.diff((rst > 1.65).astype(int)) > 0))
    k = np.searchsorted(t, T1 - 0.02 * tw)
    return dict(_ok=True, setting=setting, iph=iph, von=s["VON"], voff=s["VOFF"],
                n_on=sum(1 for x in on_e if T1 < x < T2), n_off=sum(1 for x in off_e if T2 < x < T3),
                wrong=sum(1 for x in on_e if T2 < x < T3) + sum(1 for x in off_e if T1 < x < T2),
                before_step=sum(1 for x in on_e + off_e if g < x < T1), resets=n_rst,
                lat_on=next((x - T1 for x in on_e if T1 < x < T2), float("nan")),
                lat_off=next((x - T2 for x in off_e if T2 < x < T3), float("nan")),
                vlog=float(vlog[k]), vsf=float(vsf[k]), vdiff_park=float(vdiff[k]))


def t_ramp(variant, name, setting="1n", i0=1e-9, i1=10e-9, t_ramp=40e-3, **kw):
    """decade ramp up and down with the board model of this file (pixel_tests.t_ramp with the acknowledge replaced)"""
    s = SET[setting]
    old = P.ack
    P.ack = lambda tinit=50e-6, tack=None, evsrc="both": ack(tinit, s["t_rst"], s["t_az"], s["t_ev"], evsrc)
    try:
        r = P.t_ramp(variant, name, i0=i0, i1=i1, t_ramp=t_ramp, bias=dict(VON=s["VON"], VOFF=s["VOFF"]), **kw)
    finally:
        P.ack = old
    r.update(setting=setting, von=s["VON"], voff=s["VOFF"])
    return r
