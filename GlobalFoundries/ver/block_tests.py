#!/usr/bin/env python3
"""Support-block battery: photocurrent emulator, bias generator, monitor buffer, analog mux."""
import re
import numpy as np
import harness as H


def _grab(txt, pat):
    return [float(x) for x in re.findall(pat, txt.lower())]


# ---------------------------------------------------------------- emulator: per-pixel current vs IPH
def t_emu(name, corner="typical", temp=27, mismatch=False):
    """emu_mirror + one emu_sink into a PD node held at the photoreceptor's PD voltage (0.42 V): I(PD) vs IPH, STEP ratio, floor."""
    cur = [1e-7 * 10 ** (k / 2) for k in range(0, 7)]   # 0.1 .. 100 uA
    body = """
xm VDD IPH VSS EMU_SRC emu_mirror
xs PD EMU_SRC EMU_EN STEP VSS emu_sink
V1 VDD 0 3.3
Rvss VSS 0 1u
Ven EMU_EN 0 3.3
Vstep STEP 0 0
Vpd PD 0 0.42
Iph VDD IPH 1u
.control
"""
    for c in cur:
        body += f"alter Iph dc={c:.4g}\nop\nprint i(Vpd) v(IPH) >> emu.txt\nalter Vstep dc=3.3\nop\nprint i(Vpd) >> emus.txt\nalter Vstep dc=0\n"
    body += "alter Ven dc=0\nalter Iph dc=10u\nop\nprint i(Vpd) >> emuoff.txt\n"
    body += "alter Ven dc=3.3\nalter Iph dc=0\nop\nprint i(Vpd) >> emuoff.txt\nquit\n.endc\n"
    r = H.run(name, H.header(corner, temp, mismatch, title="emulator") + body)
    if not r.ok:
        return dict(_ok=False)
    ipd = _grab((r.rundir / "emu.txt").read_text(), r"i\(vpd\)\s*=\s*([-+0-9.e]+)")
    viph = _grab((r.rundir / "emu.txt").read_text(), r"v\(iph\)\s*=\s*([-+0-9.e]+)")
    ipds = _grab((r.rundir / "emus.txt").read_text(), r"i\(vpd\)\s*=\s*([-+0-9.e]+)")
    off = _grab((r.rundir / "emuoff.txt").read_text(), r"i\(vpd\)\s*=\s*([-+0-9.e]+)")
    ipd = [-x for x in ipd]; ipds = [-x for x in ipds]
    return dict(_ok=True, iph=cur, ipd=ipd, ipd_step=ipds, ratio=[a / b for a, b in zip(ipd, cur)],
                step_ratio=[a / b for a, b in zip(ipds, ipd)], viph=viph,
                floor_en_off=-off[0] if off else float("nan"), floor_iph0=-off[1] if len(off) > 1 else float("nan"))


# ---------------------------------------------------------------- bias generator
def t_bias(name, corner="typical", temp=27, mismatch=False, ibias=1e-6):
    body = f"""
xb VDD IBIAS VSS VDB IB_SF IB_BUF biasgen
V1 VDD 0 3.3
Rvss VSS 0 1u
Iin 0 IBIAS {ibias:.4g}
* loads: the diffamp PMOS replica on VDB, 4 SF bias diodes on IB_SF, the obuf diode on IB_BUF
XMrep vdbd VDB VDD VDD pfet_03v3 L=2u W=2u nf=1
Vdbd vdbd 0 1.0
XMsf1 IB_SF IB_SF VSS VSS nfet_03v3 L=1u W=2u nf=1 m=4
XMbuf IB_BUF IB_BUF VSS VSS nfet_03v3 L=1u W=2u nf=1
.control
op
print v(VDB) v(IB_SF) v(IB_BUF) i(Vdbd) v(IBIAS) i(V1) > b.txt
quit
.endc
"""
    r = H.run(name, H.header(corner, temp, mismatch, title="biasgen") + body)
    if not r.ok:
        return dict(_ok=False)
    txt = (r.rundir / "b.txt").read_text().lower()
    g = lambda k: (_grab(txt, rf"{k}\s*=\s*([-+0-9.e]+)") or [float("nan")])[0]
    # IB_SF / IB_BUF currents: PMOS sources into NMOS diodes -> measure via supply difference is messy; use diode currents
    body2 = body.replace("print v(VDB)", "print @m.xmsf1.m0[id] @m.xmbuf.m0[id] v(VDB)")
    r2 = H.run(name + "_i", H.header(corner, temp, mismatch, title="biasgen") + body2)
    t2 = (r2.rundir / "b.txt").read_text().lower() if r2.ok else ""
    isf = (_grab(t2, r"@m\.xmsf1\.m0\[id\]\s*=\s*([-+0-9.e]+)") or [float("nan")])[0]
    ibuf = (_grab(t2, r"@m\.xmbuf\.m0\[id\]\s*=\s*([-+0-9.e]+)") or [float("nan")])[0]
    return dict(_ok=True, vdb=g(r"v\(vdb\)"), v_ibias=g(r"v\(ibias\)"), i_vdb_replica=-g(r"i\(vdbd\)"),
                i_sf_total=isf, i_buf=ibuf, idd=-g(r"i\(v1\)"))


# ---------------------------------------------------------------- monitor buffer: DC error, bandwidth, step into the TT switch
def t_obuf(name, corner="typical", temp=27, mismatch=False, ibuf=10e-6):
    body = f"""
xb VDD VIN IB VSS VOUT obuf
V1 VDD 0 3.3
Rvss VSS 0 1u
Ib VDD IB {ibuf:.4g}
Vin VIN 0 dc 1.0 ac 1 pulse(0.5 1.5 10u 10n 10n 20u 40u)
Rsw VOUT PAD 500
Cpad PAD 0 5p
.control
dc Vin 0 3.3 0.05
wrdata dc.txt v(PAD)
op
ac dec 20 100 100meg
wrdata ac.txt vdb(PAD)
tran 0.02u 60u
wrdata tr.txt v(VIN) v(PAD)
meas tran t_rise when v(PAD)=1.4 rise=1
meas tran t_fall when v(PAD)=0.6 fall=1
meas tran idd avg i(V1) from=1u to=9u
quit
.endc
"""
    r = H.run(name, H.header(corner, temp, mismatch, title="obuf") + body)
    if not r.ok:
        return dict(_ok=False)
    vin, (pad,) = H.wrdata(r.rundir, "dc.txt")
    err = pad - vin
    f, (g,) = H.wrdata(r.rundir, "ac.txt")
    k3 = np.where(g < g[0] - 3)[0]
    ok = (vin >= 0.15) & (vin <= 2.3)
    return dict(_ok=True, vin=vin, vout=pad, err_max_mv=float(np.max(np.abs(err[ok])) * 1e3),
                f3db=float(f[k3[0]]) if len(k3) else float("nan"), t_rise=r.get("t_rise", float("nan")) - 10e-6,
                t_fall=r.get("t_fall", float("nan")) - 30e-6, idd=-r.get("idd", float("nan")), f=f, g=g)


# ---------------------------------------------------------------- analog mux: on-resistance and off leakage of one tgate path
def t_amux(name, corner="typical", temp=27, mismatch=False):
    body = """
xm VDD IN0 IN1 IN2 IN3 S0 S1 VSS OUT amux4
V1 VDD 0 3.3
Rvss VSS 0 1u
Vs0 S0 0 0
Vs1 S1 0 0
Vin0 IN0 0 1.0
Vin1 IN1 0 2.0
Vin2 IN2 0 2.0
Vin3 IN3 0 2.0
Iload OUT 0 1u
.control
foreach v 0.2 0.5 1.0 1.5 2.0 2.5 3.0
  alter Vin0 dc=$v
  op
  print v(OUT) v(IN0) i(Vin1) >> mux.txt
end
quit
.endc
"""
    r = H.run(name, H.header(corner, temp, mismatch, title="amux") + body)
    if not r.ok:
        return dict(_ok=False)
    txt = (r.rundir / "mux.txt").read_text()
    vout = _grab(txt, r"v\(out\)\s*=\s*([-+0-9.e]+)")
    vin = _grab(txt, r"v\(in0\)\s*=\s*([-+0-9.e]+)")
    ileak = _grab(txt, r"i\(vin1\)\s*=\s*([-+0-9.e]+)")
    ron = [(a - b) / 1e-6 for a, b in zip(vin, vout)]
    return dict(_ok=True, vin=vin, ron=ron, ron_max=max(ron), off_leak=max(abs(x) for x in ileak))
