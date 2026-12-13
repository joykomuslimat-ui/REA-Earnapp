# EarnApp Windows One-Liner Installer -- Self-Contained (Zero Python Required)
# Windows equivalent of gf1.txt (Linux)
#
# ONE-LINER (CMD as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"
#
# Local CMD (as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -File "e:\Project\REA-Earnapp\gf1-win.ps1"

param(
    [string]$ProxyInput = "",
    [string]$EarnAppToken = "",
    [string]$AuthMethod = "",
    [string]$DeviceName = "",
    [switch]$ForceReconfigure,
    [switch]$NewNode,
    [switch]$NoKillSwitch
)

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host ""
    Write-Host "  [!] Jalankan CMD / PowerShell sebagai Administrator!" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Cara:" -ForegroundColor Yellow
    Write-Host "  1. Klik kanan Start -> Terminal (Admin) / Command Prompt (Admin)"
    Write-Host "  2. Jalankan ulang command one-liner ini"
    Write-Host ""
    if ($Host.Name -eq 'ConsoleHost') { Read-Host "Tekan Enter untuk keluar" }
    exit 1
}

$ErrorActionPreference = "Stop"
Write-Host ""
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "  EARNAPP WINDOWS ONE-LINER INSTALLER (ZERO DEPENDENCY)" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "[*] Mendekode payload (native .NET GZip + Base64)..." -ForegroundColor Yellow

$PAYLOAD = @'
H4sIAAAAAAACCu29.bXvbNrIw/N2/AmG1.tdRYsmUnaaoet1Fs.JdHGL7osudndxMel.JVpiREtaUrTjTfzf.n5kBQ
AAkKFGO0+5z.7qa7iU0SwAAYDOZ9.vjvx/h37oRex6kk8.aUbNwZU/8aN56M6n.4dp3bPdB/0CHrOWG.k+Zsxt75k8
H0JmKv.4iBg3eO9t92nrBdP.Jl7AHrPjy0u/77tB.8tVLdzK48QfzEWtN.hv7EY+Xr7Qp2VzU7.OD1ic95JGf7djqb
9.cQT9QTfQt2zg+kG1.H0wjb6CggDW4caGj.t34QVLs3/rw/YuV2.5/oJtIZ/nm2wk/3O.5kHziEXupSd6yoAp.J1f
24Ad3Nqt5nzzo.IIhhVd25fz7x5ufx.bODOvfD8xp+ci8/O.+9Mr6hI6/YW99iYx.TjEajKvwUbVWq7HT.0/b+Bjue
BPjiexrH.nwyZG8mhHwmIZnN/.OgGImvF8Wj3wJ2M2.gKn158Etm08T+Nx+.fxpP5uzad9nUjeej.auhdAhaMqvPp2
Juw.TbY3nY59j8NUrm9t./Y2+dftz/9qTqz0L.p59uNxhvMvGuvRAW.5xpWFUYa+NFYrNIB.NqFvWUQLS5BPbuf+.l
Ye9NvjLan/kTobe.wyPdzA3dq/IazuQ9.YDaMflbq4IjtySye.s13mOBvmW7FMPZqY.5T0s7ujQm4+mA9vb.fe/a73
tHLsxOf0tT.Pyu9moZ978TrTyeX./jAOvdTrI+/maDrI.PJ0iXnK0XKusrZVa.YTgNm33c7A5snRd6.kz4NtzedzP1
J7Dlr.OMch7GmkfQB/4Juu.H3gTwAj17fsjb17r.eiEC3pn6k/mhO3GH.XnjWaHS9fhz681vo.bT7tTwPoQHxtPu/d
.zjz4vBdE9e21tct4.QsCxg+PX5dJVhbHP.7B187lXfTKM5c97/.cMZKVw6rwnJ4wxCQ.cbA3DaYh+6cXBNMb.dqd6
OH7LO0j38Din.h9ehB7umdfCueXJE.XaQ6eFQYhNbJiXUS./8jp4cQb/MzmoxB6.KV3pHb05YfyP0VHZ.2XXYD+zZd
iXb1d6t.i5NZm4e30Mi/ZOUS.tqmdtlkVaCKTv9VO.3JvTNs5xLwCqwju+.g//6LpKyz3drb07W.dOCBEsO6NDsd9q
59.tH/8rgt06tXpwYE8.3J2T43/8k7WPur3m.wUHrhAiuY4cv1W9C.FQUBY184yd3jJFen.sF80OtXstC3977vh.+H
Xo3qbBd+AQvGx2.W3w5EfEbHwjh3at9.d+5+kEeYLgM4DC/b.Ryz5llp+uPAn8AIQ.tJt6EUyHEbzZe/X6./FX7oKW
9IUJVw7ML.75Emn78yWsaxP6jN.P83h7VG3e6j12z76.MImiK7wQ4GVvu8vM.l8ltJb6ATcHLTPsC.VhI+qg0CnE63
1Tvt.nLf+0Upei6ukGnnz.eCY66XTpE9GJN7lu.dG+juXd1Mp3OP/Af.d7Y/iBukM73xwu4I.kP/Ddb229WGGv0f4.
uwT69Oj8qHnI10Ot.7xa8evXu/PXJ8WlH.f6UoFu5VPL98fjR9.Ob2CL4DGVY8vPsKt.xDgQtZ73CZC49+p5.a9KfD
oCKlkuXbhDB.Pbt2CQjh4mVcGjDA.pRdlWukNhpOGv3H7.KoD2RC+x4zb0x+hv.pEhsn26/KZyeKlFe.Vu24wEVAZ1
/YcTyv.HgH3sAbn6ztWfdA/.0GG31+qwOlyAdNkA.8HjbfM+m8opOLmM8.AgEeAX6Tlq+8KwC4.Op0Et5WHBwxWjDm
H.3lXsztlY3EJu5Isb.mp9+YDlgV2/caC/w.OfRA9S+m0+CsrF+d.nAKpB7Ve6F+VKxXA.vDd09/0MbzvJT6fJ.T+/
oJ7jGjpovD1rn.b7vwO9E2/aJDYuZs.OUDDPEAF/KUOv6yV.+pfDg6k78PDy5Wiy.toaNyz0vmovtlWe3.wmGsTqZz
lrl69Xdq.EhKZSqF7AyO8ANKJ.v7725lW8MOHmZKlB.WFWiLUMchl+bLH3H.IhGchi3AZIn6fBQa.ibg6mMw5LWB37
obz.8ntgh8KzrU+vWq9e.Veh5azIoO7+HTiVp.SEtGjatXRObX/7f8.4eZxZbdc+6FSWscF.xFm8Lx3iWy96Xz87.w
3Hkr9tnjE+O/03d.4ffrRPzP3xx3e+tn.Ype1553jE3he0WZg.UmbbU8beZnANuODI.v5rBBTeAD6/isTtp.5F0x9j
5h7SwQVxrm.UwFvqZye4Gm3dUIT.gb7KceSFjVR/4gO4.+O5sl9+7EQCjthF6.OA4QK088d5DA+Dqe.uDAzMWeQrn5
l5X/C.RzN46gOnjRzmlRvF.Y/XRhRvGFfb+n5uT.M8fcbDEE4qzc8fdH.k7N1fTMIFjqA2aUR.JzT1bSf1LV8w+7en
.8qha1zH7VDu+jsAz.1dk7S2edZreb7Yw/.XdSZQRbmYewZr4/f.EtGjNR/nY2JNrbc8.GXecunAykQwiF1y9.ylKQ
YicDkAq20iC/.DDB+CIdiEI/jybCR.y6PmnIoR/NuYTcO5.s+yDBiL9BCSVxsyN.optpOMhrQrzJ08bm.ZqbFiyXDI
QWcjhps.GEwv3KAWzvxZLQDh.UvJSV42dp1tb9Qai.S317h/p98vTZIl5w.8eKawp12Fg/NU8bX.2tEIoNkye7EpKq
lf.gvIg8iUa/QqLZJzH.EshJeH8KXuc09HX5.cy11ZOHjGoK7Zh7P.RLrE9x1Y7BRdgKen.sDPtyeU0QwtiX3Ys.P2
HVaBb4c7beWN9g.25YT/h6+BmnudOJF.fXfmIUvdJQBgKP/9.1lkl7yDHfm2PVAvV.oce28RQv7qoOJ91+.qMX5E+/
UcoA4P4/M.7TGm8yS9otQAYE6t.KIFL79IQixb1PHKj.EcF0+x2t/XZ++3d5.7Z9o7Xds7VP0CGZY.hZNB/+p3QrP6
L7f6.n63qT7UP1bPHpXX5.VY2Yi+idPx+V12uA.pvI5MBfqqcQgkHuZ.Q2dHkEl/4I7ZtRuA.lJPca6Qkg02NGZAF.
lw2mV66PdPRujZ+U.jgHZh4GE5j3IM2f0.Opgjm2w8Gs7Zs6dP.d54akCDaC0iAN4oj.BlRy7LJ6lT5Nhizj./uis3
Ts+Tblkp5Jv.fWdO9FRQNjZAEiGo.mxhp4PtwWVx4ITyH.UV0+QWDOE4UbgO6F.Qj+W5ugB5qsZyPnI.0eO+Ixw4AN
xVqFXb.O2iDXBCCqIospNYR.8v9qrw2tlDY/jU2X.88kSRv1J87R3XD1o.H71lzbcgY0o9QPm4.020fHzUPQGThOz3
w.BX829rhCbyF7Zl4Y.Ej24IrHaAhYPPq7+.wlqf8K7An94AafZC.xqkBrDqQSak3hWth.c+BGo4upGw42lt0F.5si
EiwHsUgSXJ1zt.CEULF5XBKYvHLIK7.h5Uv/MhltEcTF1h0.2oh1KUTj8/VKbdm4.Jdje9sS8ZEgdzSct.J/iej75L
IwuOjs4G.b86xkX6WApRO71LK.SOND4xLg2KC0j5l7.YDBJA3tEJ5ZawAaz.ZMUBVWcR4fUGk8AP.vEs3DuYVx+iU5
kEd.82ngj2oWzFSG6m+z.lB4PlIm4+m+a+NAo.pofigiv/A4z9586b.uwb83bkTgkDnVHD+.8PD0rvGD+MOZ/VRf.u
tIKhQTqQEmvVe/f.bL1OAtc6f7rPyrrS.i7ACKeVjNCZU1hVl.X99vd6nBumXYw+nA.Y6gjoCnkmxukpq2g.qSE9jF
LCMW12Gt6Z.E8u1BOiKC32Kh+4k.BrA3mXG+aL5vTr6d.7mUbCFl3Pp0Jk9Bm.xBXcERAHQPvvmXt1.4eOuMDcKfKA
IbuSh.MF2BZTzZh6doC4PX.30wFMxmOPCA9SJ+E.0ep7JmDkIEbeFXzg.hrDcQzdkEkAE+Xu4.aG8mAcgiSOr6bkgq
.m+/YPpC1i8ArhAco.9gTehT+Cgz+Kg5iP.0t07FOSfrrHQi5Bl.YJGL+iI8BtwoAfQi.8OASU0A+orsK9STC.ksCc
IlA4Vn2JJF7d.e3RHPE48E/o/Wo+B.dRCgOEq9GHH1YrFB.NnQNKGqYjQfbXRQF.tGfd/bf6b/EMZxRN.Qych9Yiny
UQBFqmt.tEONiwzkDXAZviTi.6iQKZBxogCZc/yKe.ewMEF1hk7xxoBL4S.s8AftQnubDt5aiuC.LBlsAVi07NVu4H
kz.2ANUsw0iEC5wB4+8.ubSwQk+X0JJV5Q/7.xDBudOKLwO9vdEL/.GgBi1X1+3RzH8wuk.8tzWxZpkmrEOfwLE.59
rThzqJcZzXcEvM.mFJR50wzUQa/NuHl.ndjbvBt5oZfo81B/.B+g2C9xb2hIpGIpd.R4L4heVBuQQomAMs.ysALPPh
nq0b/AdZc.udGY1befiwfbv5Qm.eNHkNVRfLm9o3c06.Eus37gw4Ymnq4JTq.I1Ax7BRoySXXZ8B1.En/iN9MEbjG0
YnNm.VtPScgtKonCdBgMU.rMq6qlVaWRYsEOcf.KxkZnbpT0rkExJDN.xXaQ0SAZagGOJ5oH.4JlBYoAGfP7mpGno.
ClDIC9QrjZDAA7tL.7PDAHxK7qRv36foR.d3rNUcwQUHPYNUAt.cdnipdQPfFwWuAHw.lpYyA1o5BU/wW6fL.pmiKh
68rayX4+7y5.f9g+Om9zRTy3JAoN.92AGM0OeUCB9b6+D.Dzx+2KoH074bkNS1.s/P8JyKsgEUtuBDg.rEajHKrKvq
hlyhwQ.XPC51xwMQiInSiz8.XN/YuSt/qImfKp93.7lBQJKYy00wTKOvb.P36o0dlKRu0Ctvfn.ctgqHDRgc+qaipt
P.2+CyU+skvzEHXtO1.iV0PJELcEiCfA9in.Mfxabgu2oWH2CAJo.lU3nQOnmPgqT1RvU.HMMaohw4cPV7VSGA.Mt0
qhiGHZdlA7j2I.4fbmjESFG3COT9qv.2yDQJXtf6sdh0Prk.LbQH4jfc5KcuRyAC./HYczeezqLG56c78.mj/zL29r
03CIl4l8.4ffdycj9j08ynP6i.P/L6IP/U4Lj8ByQL.QHX8ILkAFVrKfdII.hQA7I9FwE40zmc6E.kep354ffHQcIw
/dJ.I1Z9wqqXETDp1T7H.7Sp6ngBdZE/h2ZX7.iX5nz1n1LTCMOFVB.DrOCzkETGMt/tHt7.x/stYvq30iBxVTRi.7
S5Xa+cTqUzv1GzZ.kSCpytxYavgzu4DN.Gqe04pqQlVakEaQ3.fas9Fh083nkXe0Rs.0i1qiUVQ+/o1aXfp.DT9+QE
DOGg2gK62r.2fwWOqN3aXOCWCns.dV/ws1I56M2sq/Ut.VkqqGpMDJ3RXemNT.iZU3oNIm9YiFJi3D.Vfrg1ljHC/0
xvBpP.J0Q4SOkD/BjISPtH.XVIuIY1JDjp34qo0.jAk530502kHRyXdn.eGVdADsc+iA2ldGn.YYMlnOYG4z4JG2wq
.JdOMF8I3NGCLJfwe.1/c2AytfMZBOLjzg.6HUKy4mjcsqRiAcX.ReB13UuvrCnbgw2l.eh8AQdJ+nWg6lrT9.GT8V
tmdiZziDQU9r.B4AO8A3qOOtb26Tx.xb2m/lgUgyzG8E4A.it4H4uvVnJ9ZCMsZ.TgSe0vwl0Hj785Y0.q/tSUp1cX
h7AjsGI.0M2OhWjWDaq5/WSL.VYG44lKx6pTPcRnh.BBEWCadwkXJwZOZ9.8oHb079zllGv9uR6.OvaqQFvQixXGZd
XT.0BegANHF/eQAwYvI.ewnsab/jAkcGa1bt.8ekAZ8vnoHnUkciz.liWhapek7O0N5HUt.aYeds+QwFOAriXS8.Bj
k8UPJ96TOOeQdn./1xjDktRP/Rn830/.lLaETrdLj/A2J9qn.P1DaGMJH5OxwqpUa.oQUxmzu1OpM+Skrt.rCMPnv/
kwi4FyB0e.QQP0kignU3AUZNIL.q8qFZPS4Ul5QG1oL.ZEUOjveaB81OZ7/Z.a8qGms8UfljJylwa.dOckYC1j/hKo
9SOw.N53diq1Ss+IuXHzX.DBxAoFAf7gLrxdXW.wXTsBgkqpFA1Q18U.T0TT6/c3+z79WN2u.bT+p1rfq1eHzn37s.
/+gOasBIOWKBeq3D.Dl8Q/hB/VMrY1qcZ.UJtqM+yPUFawNzEf.nnufHIWVefhfmlwI.AWFv5AcDWiVrRyfo.EQozx
3miythJNk/j.zfPkAlSQGlIzXC3P.nqwv21JT9z25ILx/.CIBzBtWoQXpYOrqy.h8SAIvxaAE1ATmTI.FutkTcO7yY
VaAyvm.6QTFMp0N+5Zrk1xO.fRLkjuA61QQRDaHV.J/Kikpawndo2M7wY.7TSkt91NkZDedrQS.BTFdJTdWboZyN4r
K.Vfdq8OzJN6AuMKFF.xAXnSx6gFtKighYe.hL4M/fkoviBr2qeP.boSK+XgzGWMzhNmA.BBltBiDXR/NNeeVs.5q1
VmoqoreBvlBKy.AF1KN9bebEcFadN8.4VFP+smc9GTsHxaf.d8tpn6vT/hK5zVuF.9auf+rl+6i04kXPo.xcQ2Fizn
ygdfzWLx.6de+y5KAHabclO3n.nzs2p0jAOwrDWHx+.df9nC2Mr+ll08GAU.6VedWmbLl/n6EQ2Q.wovL2zzMob65u
akJ.GEBi3LyIAfOjTf6k.ulWrP6nVMydKfM8f.81+KHFGjmfZ4XvB4.3iw8nrKbzOnUV/ge.rAPRqhVZhxvOOjwE.w
KuwDjeKmKg+Vicj.NzoZWYri+tcPh+Y5.pIqv2UYeVq1MpsRJ.yqdR2kTFSjzMHPXB.s4TvibLOpyMc/Uk0.d4MA8K
RsqEeq//Nb.6+QXriRBUM/hVySD.9dqPcNU+/dFQ1Q+C.v8P1Da+F0HsClE+E.oJHQm1AHqwcNqmuT.2z1yDOm3vpU
/Z+7d.wYcW/h30C9KfzIPa.NVo7pqZeXc1LqVEy.LbIab1zs3/AlC73o.yk+vaSPp2NG84QwN.TBIhk1XDqFe6Lubp
.Fv1RN5MS8ru4XSra.AN8q1TjMoRfeitgU.AdWGtovi53rt2U/b.juHaYypqhKtogJ3t.qv28CP3haD5w5y5t.KaDS
3O9vmogkYFCs.bP4tIkfQIoicgp2l.dVz3XmGbylzhiRg/.+4llPzJu3viHtLs5.WvCMZkYtQxECpGGo.GTbBqXkKw
oS0c4UO.qoHjySAeLaAQHNuJ.PXhJG4/usmxv/4go.f4YXy6hbLfpDQNHy.+0PYsbNG4wRN6eWF.G7XJ6ocvN1gdMP
Xw.ZUUSuG+jZX5CWmby.MOQGHB6aw8pwqVJI.BJMuVu2Dg/Puu3Zv.7w37nhmWtYcHLsVY.qlCizP2SBAA5yY+1.C3
fsLPHeoCgCf+Jp.Yq+jgjR2S503Qqp1.VDgGPO2YT9FfHp6e.pr5tdrvw9J182vpH.p7XXa+2f77dP4AdY.sV3DhCA
/y6zzrnJv.c9a45T5l0vzM1EQe.A8XS3+4a3yLuSmNR.+7iGxAiQkXzQmkFA.PZSTFdxQ3cKPSdxg.Zc1kMCjecu6G
Q29+.DowRBl1uGGGa53ga.6fnC7cBjtMfRLokC.aait/YY2lqeA/b04.8FGQkg5B5AF2FbsM.HgCvAUcZnYN56MS3.
80MjIHgQvgKlNovq.AI4OCDeclNQ3XL+M.aLwO0Emyxu2DyssJ.L0tJ6/Czf8f+tYvb.0GDkW1bloSAR3Kbc.gWJ4W
T8feP0p6tej.ER7xnCQPj9nlomQO.urvaY+nOJuwZtWJR.9DzKGE8PY0VjjfeO.j161X8NR7L0xAoux.FzOE+KR1cN
zcP391.0Hyd/bIWeniZ8HBh.Gcib/SyrElsrdfff.5jfIcQ4TTQEn9Nma.TUVkdPe00zr5rd09.PjlHFKJvRLsPGgL
B.1wL4bm//+LSX/VjB.bXwLl+aCb8+9UPa9.f9Q9f9ncewt3GK22.Oc9JdH7h9sdwM34E.hhO7b568biENTMV1.8/4
NWgJ9H787op2x.fZyiMGt6dHSybmaM.NH7Q7jB9Yes/Pa/V.0QerLt4fNrtvtffb.T5/Wtp8+QRctI8g6.PYIeag04
1Tv55/l+.66D5T/HZU0DJN629.t+cgDsG+NQ/wYX1r.rXTY/Mf5q2b7QPW4.zdcUrhZgxrri4Yuy.87xG/3Fmlv5zK
rLX.VkcFs8vrLMdNxHyZ.chUxX9rdRdI9XHKO.oXblOZQXg2uQGohH.cB/uqYlxhw75HpYR.78R2p6sAryRv38IC.t
F8bO+UkLzsnrd/O.+V1Lu2m8PGq19uGo.NrVxucggP2h1ztv7./9C73kreJTf0+V4T.VtbsGQ2j570W/IUc.ZWpYAF
g4Z5/jdwln.bNfAiQN1n6h5SRzM.2HmVaeNAmc6voqHS.8fH4Zud9iVjPfXLw.FHGP67fwp3p4WB0M.2Js3jaurRhS
tVzCx.RjTMhK5QT8rIzZqD.QTooO0Wbqr+5QewJ.EIrEaRteIGpq6IlS.PZgOkXdRk5zBkBsU.tvTsCUzZ/fTydk5s
.3dPtJ9vPn28Vcm7C.TjKeTZe+UERxThO/.WSyaJOI6tOSS+aWv.C18JdFbxaw7XqNR8.Sc9LPmYP34Dktnx0.1dEX
cttObYyYwtId.yPNfyvroaFlmUMYV.XFwqLtdg5dXFTNEp.wq2C+76KEFCQwOJg.rgX+E+pEqcXJdlh4.akpzELo3y
Oai6oAP.UkkhCQcM/czktwh1.P0HVbAYB8dk98ghw.CTaQjcsiNDAwe6vo.AYTOd6TPsAG0PDNB.ypGPVn1BooJMsB
D+.LfePtzYwouuCqND6.NAMy5g04OWt31MH1.Z7rnDvxa0L/L9MTJ.p9zQY87BL4qUqc3l.suLXo2BFC0sm1/+B.qd
fijtgU//xC87wr.iLQPgIs52GORY9et.lAxhR2nUJvj6Myfb.QFuGjDrJ6nakD6Mu.pDyKZZ4vMRgJz0sg.1THgvtl
zZAfLhW+F.RRsEmSl6LyC9NKaH.OugObbE8YZF+wOTT.RqMdIddwHJJXaBm+.0lA+CXIWv4vI8VYm.bjyqGCAcumOv
SkLn.aRgoCEaar95M+znW.n99ov0RAa3jSNh7K.7xg0ItbRTUJc+swb.3QEzWiqbawEriJlI.0g9nN5UXpc8jjEWc.
3TlZamb2qT7UZ0zx.P6PbCDjo4DUg1I17.a+U0Sjz8I/HvP6Ff.q/tAfSjGicu9/ifm.iJiSzS2HVYW3+yv3.yg9ue
Xz3Ej//rGEu.e2LOa210cr10+4B3.vhuRG6ASm5BnsTU6.AuR+M50tfw+9yVk4.qUNsAtqdholx7sVn.tH7ibH2yrv
AYBVyl.Qw+wos8eG4CLh3fZ.PovaGWlDcngPDQle.mAsoJ6nECupHTj7l.FWmscvKt+dxsctme.DLxPqnseiM/b+fx
l.HiOWhlx5zt9lUPZk.MKMEoyA4WbG1/02D.Uf68gJSCGELz13Gj.n4lAybLBOuUwicSJ.F02Da0EZdeYHE7ak.nZe
Th4Xc6iWASaM7.23a6AHMqTGB/EvGo.ABTnxJzw/lEgLdsv.kzhR4DVhNvR+Mw3H.91t4hFSfF/5ea3fE.WL2pSFGw
aPE53uvr.j8Lpy1vM80AERWc+.tUtneLMhjps4aNnM.QsidYu4E+mV4k2ES.jRg//Jqi+7jyKPm/.LcZP8b+CAKCga
Njn.eNewHPn9AkTsitPF.Omu/YklnOQNmeKpV.x8jrN4X8ZCxANMus.for1z873nktpQoAi.cC+e0OhRmW/xPJ60.z
V2+d2BnpvEqwZ2c.N+jXUQ8of9lOfuG5.KRJQF2FFLsRS3Sl2.7SlhhtZnDlAaYEYs.gGXo3Pl+3dDb1qEX.IG3xJf
gj53yvSer0.rEwgUYybzAAIzXjM.m4HnPN9sgul/Kl5n.NABw37wkE4B25DXZ.O2U/yFDW1IWGDllR.SjIWzEpz4M7
QFaxw.pDiyL3HEL7DTmWIs.uCebwRrfLUoeSYAN.Y3/AE0gmXN5reJTW.sQxp1iDfvHl7cNj4.0P0nIMDhh704DAFe
.hDacBkC2Pog8BNGH.Xn/mzz50MIG2h9bR.D0n30Qca1OS0S9w7.5Sji6um0SK8tvIDF.KsFrnSSeCsDDzLxw.fsvM
9jL5Af6NQHth.TjaJmvpigWcIxkAB.xtAOc031JOIxkLxp.wu4ly8ApCqx7coMW.FJ4qNaNLL0oFRnJU.e7yblgR0d
l3y6ecZ.Hj2RG3B1uMDAMSvb.V7Q/6s+Y5p+lZHRK.b9mdwTTLyaZkQ1f5.PEjQ4Mu3VB3y1eqM.0kfuCweLCUPPe9
Mq.91CjZHBSsivzNayg.uDsDVHlSQBuCQ5fT.VGGDj1dYIwKCyrgK.fcjMHgYdWvtvoBnd.+6F2CmOZYSrM1Xen.+b
JoPoVpqfWxKkXT.hHkZZQ7dG+EfaVGR.pq3E1RP3ZiVLhExR.ikNk1J3yUkhg+CLx.8lU4vSLMNBooVSq2.FH6DHFV
t5FATA+Cb.HHW7AmagyIJPOJ5D.GTjvS18QBbANvSqq.4ODomOrN05hSyHbE.eSwFmCQsHMv1R0nC.xLk9AP9egKdh
fmGC.USk4iaXUz3A/zKBm.ASdEfybc5DYvgzga.DeDCyhW1rARKoGe1.3elN22i6tAlHpYuU.6J6Iw0AvMYrWI9mp.
9tqTcjxZFwVn9L4Z.hu4tehxiWRD89qJi.qHa5yfT9S38uoKFi.E73pKQC0sw2fb2T4.TAk1tgTAO2Vpd712.AxPqV
K8AIoftfexj.77xFITjLeSsw8W7w.20pNKgfKlYy6q/Wp.H8QDb4BMwAnWNonk.Qr8/Oyt5/O2ePwgT.Xfl3cpZMvB
0ABxFt.7rX3T9BLdD5l0TRE.YwX67QSUeIuzGCF1.z9x+OAUEl/x2NS25.8jWiZAOwBDorq6X6.mMy5O7MVQpMk0bd
5.NskkUSvvUeZo3VzX.GOoZ6cRtSVqFcE7v.C9rmrEBw/faidK+c.WmZzvu5s6x35s6P4.iimmQ50eOQ31LQkq.LBm
UgyDThUjc39JC.suWjT6/EH1itUcDK.O5jCTnQAt0P1Akmh.9pUGH8/Sxk2PCCn/.lkBRH3nwiLOD/PPH.rFyuXtBW
4ofZETSe.S2ENcKXvO929GG7y.K85bnL34zMjEl3T9.M2vxzB44pG6zLQkM.3iUCm/T5xVDLU1+Y.enLAAShdeeFQN
Erj.q39NyMq7zVjQeUO5.5VyaRbu2f80t2XSJ.yM/eV+tnmAkX1qWe.uYwlDEtmLztOFgAe.tJI1SN9z/B33zzBA.y
Bk9gTDp2GoYLwl6.oNZL0koMtpmG5Hdk.XUY+TGYZjeUSnViy.8dCgaNMslTPkOmlW.tb3Uh8DFd3LMqGrJ.PA0Opu
YlP3icRFxp.xQ3EV9XAY0+2f3ry.07Mft396WjEZyWJz.SBFWx+aVQF2ZKuHZ.LLitKnc9zZOIK+l1.0yQ+QXvHhii
9AUcJ.Uxm+jbSPQmlRUfd2.vk+YbL+WJuL8cWbT.TXc4MrANRDpFJ735.D5V9L83C/RGZA03t.gzHpXW3KpmHigDnv
.0V2ee8ufsaPpxB3P.cd0svvRblZoNoTmm.CNQRuwd8HeLeZ4EQ.ZP2VmHD3BfZ7V9t0.LZcwNiRPIWMChtwk.WIyO
G/Gko9JfGhYM.qDQIoonjdPNtr/0K.I0iEMzotOIVlxHNK.Geyz3w43D3rdvYpN.Gru86V73hSyWJO88.nEXw1Ckga
fHmwokN.f04EX0TBE57zDjGQ.iSSFRYbQlv2eeNWa.8EyivTBewKHradv4.evN8iSEeB8oVGLhB.zOCeHcYCKykP3N
iD.OQLVsmPvLnsZTPtj.UYpPzyys1Sh8VBEj.vvXiyXAYB7DH1u52.eWcDH297FIE1dpKo.VkN0VDUzOvB0VgO/.6t
JhGo/iCDNBUlZt.4Zx/ut9hzS780m72.WoB6gXuLWfE2Kec3.jOVeYQI8jG8CpLr2.EesIvSXoDFAOCwQO.XT0Aysh
USpCUYaDN.3l6nwmhFjo8O2kct.duXh4voyPGDuTmYU.SjFxR+xi2p+Gj5KJ.dVuHp03mAk86xjog.gYth2T6bTCdV
DDDg.tR+/p3WlTI5YsiJk.8+ncDdg08EawYSGO.8e5Vh3f6UBSQ0wGA.oxdPyOZNkJAXtuDr.q/XtZ8blg17ZUi1e.
JafyH4130s18O3Nt.CfYKMIW4fD5MXTqD.cH/v7R+NX5/9JH3S.N+vP6MmP27X6M/5g.m4+HD55rn2xvPxF9.PKFfT
Sg2d7YBELEz.9RqnR5FX9SfVAaru.Goj8uPreGGWICKSI.DEJsMK3k5gal8A+8.odu/Zd39tzzJIt9x.ucF8axOs02
LOrrwr.sdvxzL114bvz06P2.HjpgA1GcCbcbBo/Y.BZl3aTSRbwz1Wk93.Kklug7E3aH3yUglO.gF/suUTnMTHwz4w
J.vXwSt3G3Yfn26PT5.M/hY6vBVEApDLWbE.yp+eP6uozEnpFXLs.vbaaq/SqLbKTB+Wz.Jwv6uwd8xfozIeMJ.Xdb
s+jZtXwzeb04j.cq0PjK6JTZQxk79A.QNaUX85N9sDrOYBl.hEb1bbeK/VePpkd0.sp0sYfjdYDCq3GmV.KmAK4s2q
4jbg5Lsq.F4LgS7UmyiEVXhlq.UpQLu8/88Fh969mZ.PjFAshqN7eol/Gks./8upFJp+cn1v11jz.4OD4neCF5qF76
Y+B.+lO6VSrUJMkGv3tc.odWnW0QLAULzehLv.U1lbeXmJVUDStXBx.Fy2sYIFN1BCG40K3.EiY6EIsRTKczDK5i.2
j2Jl+YeT2ty7/kd.iH6/dpIZDEldY41G.HW6r5wWQQcz8iZw5.1oD+nu2/2QOh9bfD.Gzf02FGzxzYZZY7h.tusQ83
jiF89+rD57.fv/FaB497Dqoi77I.EbgHxDjprwU5qTSM.vKSYAPn9wS4+o3wK.z1bYt6dy3zBVc5nY.UMJQ7kX4mMm
MzfSe.0pirfM733jjoq4og.P9hSAKere0A6CLxT.aBNlxmshMRZx77sf.+Vczp6G+6gqwIq+j.TWNzQcECOxl/JvGA
.c2iaADH2mAhvxOQH.PLqRlblUM5hEPInC.93qQdsg9K6mOHhdf.flaMZFZW+V7nTQG9.5u5MSRQgc5Bo+F0d.fwRh
J3p0b7SDqVVh.Wt/iACYUxLD5aofT.ebrjfDOqAvPqPSBh.odP0kPMSu/+jxDEc.QEjHgF0yWrSh0jlI./FLJ1B6LZ
IMUO69w.TatnIDRCRX2UE62R.3uDxVx9wAnDpbjzA.jjhywvysa1uiT20V.EvBcbs/bN6fd025K.t7FcjWFqLLBUD+
pO.UFyEn+AioSKY1JQ3.gMcX3sC9/3lOSsk8.0Knm/LTMJpA658VQ./CdYQ1Rzov5QV0Mt.VltlNImGOsVgrEkR.k1
VqPYjOzg6kkDds.Cr01q0oYda1rViXw.Ky0bBdehllNjctXb.Brs0C4LV2Bt3cuuS.0PBY4FeODhjeK6qh.kO0xXmy
bwDFuwhVc.c2zO0MruoBVX+qMU.7A9pIMgq6c35EiXt.9We4XmbYw3HYnkl/.+xm3rXDHbJ4P7RAV.NU+0HFUpxfa8
P8ut.l4AH1ZtHNRg3VTeh.BIIihRf2Z7WX3tCf.iLCWsgaSgIbcOMQ/.mu11OqYO3LDWjG4n./XeuPwd8GQReDX88.
nnhlNYMNlnaX49Vw.xpRxncLmCZIWls4T.cLhhRSmuaTgZFIqx.Tsb8a3TgNQdYae6a.jpcEBqkg07vsbvHq.EPYQC
bFR9vi9it2N.TOw++fCX1X5X+O4a.ah9rhgXAKbyT4gkp.j6ikWrn02Z/RWcRj.qFkoLZFPa9KddIVq.K7nOcDJnvz
R0yj6T.psmARCX2LoenIUbz.G3GRtBK0BqwUYxSi.jHIcOWkHkG9e6yWp.120mwUoSOfuz6yda.Ymd6FhFNyDwdwTX
p.YRqf9BtMDJR+li5l.sMuepT9JChtghpT0.S1VlRl/p3530dzEt.P3zlzX7X/KArizL/.8VI2ZbUs1Y9T2Abn.94l
TSdWzwTI12798.X0910M8NIFBR5Mci.sltUplnoVZ6QjnNW.9aPEF+zQnbhDshXV.sG7kFYWR1iiV0onX.n4YDXrv9
vNb61Peo.Om7tEPg5aKOVMy6d.p+u331VsLq+Ji2um.aKgWqF5WcxOLxpz8.2jGwTnpUw1Qv4V22.stSWhAULCUc2y
FxS.CJXeYJEXel6/iAAI.P5aBAbCdbFrCYv14.cmNUSYm8zAqZoLY9.PNnV1pBY9M9/Epnz.KPljkn3ovZld58zg.E
UTGnV3lzyCeoI8P.+5vWDXcSWktRQziq.LUEQYdwixM8kl8sy.fn6LElYc5q+tYuXP.7lHDyp+tFEAKn+cX.rLLk2s
zFS6pSmchL.eoBfOiWUVjk79ar2.xo1an/yUG5lgmdLf.IjNdrvycfYEcGdJV.6Kj8lFhJxb3aJ7Ww.mudXl+XUD0O
yCLuW.JSSXVVGhVFbKFScc.Q3OFcXjF8qho4JTW.UHRzsHnwTcgoR2OY.jFnKhQQ+XO48EhH5.oLEwP0dkJWv4Oos+
.CmQBhVYc9rqPQJYt.a1TJ+k2lPFaw85nF.ZypV8xVa8UCOAj7g.ifQpirefsVI56QH9.FZLKwmXhC8HLYJGL.UtYZ
KZ3SI4rhGs4s.Bw4g9yS1CGv65CPd.3TKbNEdUFPYGzclt.XlJlsd7UW55fmky2.ll7WzB4AGLrXUIZw.nXCAvmIrc
vPEdPM6.Lp74yrpmmUw1C5Eh.KeKMlbs5PugooPxR.o3xfq7UHmdZCMD+6.gTsBnK3ZeRLOvWkL.UdHocpJ5TwmumS
jV.SRIGSmDsHbSaR6cA.xiFp8EShVrE8spia.ea/wBMBmwGvayWDG.ETedaBCBTQela/ef.JTOhIpXf6YqlBvt7.8+
h184iNyK9Mz3FK.5itLymRemFe4J9Zl.n4mjlaj2jXVIPfKS.clEDxyt+y3rkEoPc.uRuLVLEgFk+GXi3l.TWp3PzV
r7iYhYOmg.GKWhUmTpxBsCtfbC.amsyBDa/dU2RXd1p.DCezPUAyd+l7IetM.b7ywO/KCoIZXL9V4.E5qpz8nu3y1X
cyJq.7K78x6F2TCUfFOq/.ajWT7FumiaUGel7b.x4ZCFZeiKpN60rcd.78qdwPLD7kTe3HdB.nP9s5vW8i6jCtOAR.
4bWWC/Qucu49N60Q.wc3IJ1UIEiB9U/X8.iOkkjDkfmYlhF38k.MsKu5eVQ1BLp5ngm.83grPeHuSvcsb3gG.vVFNv
svAHWqG4g20.AsRwXMYUmRWH6FJ4.4YZxQkc0tZDUfsAB.1/IWWqJr8BuV+AN+.e6+lCXfO7O/QuuSc.pReB5oBFq8
+YTHZN.h/7aDfwBM/J/VTYY.L/6YQh9jKtolYFYI.19PPGl/3M7n0tdXo.vNFTomanmhY5Sp1O.XgM+/2yDU70BDwZ
Q.jTCXunMmU5qbTzWt.hZGTrfNuUY+Yhz3b.I3+a12OSCI5q1aoe.swni9J5tbxN1Sc5A.MrO7AXoNsd/1J9Fb.77Z
syQjvVLRBs2+T.QXkmLkcNTsRCHx9z.w8tUyPpEjZzx2hTN.55nJpVJL3ZlUAnHF.DCB7jDZSODtcLYyv.A6zPYz4a
ztmzp093.ni44SaRg5mK7dpoa.iJ3f6qQo4qAjC9dk.2ZNRZqJ0TCzLaWVj.DrWGlRxVkyURptbK.evSHN0KiSOWzs
0x5.eLNgM3oJEzPg5imR.ReTSj/wx0ucJ+cT/.gVRNi7RAnxPhK/w9./UImR6xhlBQolj4l.HJ/QMGRJvomxvshd.a
s4K6SVJZZ1i1AaW.LkmUhz/bosJ10Urj.QnHp+4IwUGc61619.h8I2DpWX/1Ie+lX8.j6zzEf082JR4fwtm.JQa0TU
ymetA3veeF.vBa1zpm7N2TnNrZ6.E2sucp5dE861C0Ym.Gd9Np3LDC9NyPmSD.zBKmos7wNoD/adeA.mGNWO6F0ANl
z1zzt.HVfhvB8fHcEJP2O8.yo3EYwDxj2ckOL2X.60YZMWxp2+0aA/uH.FqHNmgnersM3v9lV.e2SDPoPqScNlyF4I
.0fVJ5aC6Npu1XOzR.wIKL0oJFawaaoOUB.ZezJMP7oJ64NnTdo.Se107rQNqxiYIR5j.c1g4zTkqNT5wdsCL.5R4H
bJ93XelKg4xG.ZRH+GzJFqqpEUbFC.sIRYZqJBmhCLtabi.pHKpp6tSrJpP3Xpw.OxoLI5QEefBUajD3.P+RMGxAfv
5VQClmZ.wHzEhB0KUAE1W4Rb.DX3jnbXFubeFK1TF.ylfAfI9PzlJeYpnS.jH7Sy7ciahYVFDf2.xzYr/8LDwQ/k6R
Gd.R6lu09yJyj5mRdmF.3UciYySMraRO53w7.aoZDm/W+Wh14qDNC.K8DvTpKSKGsmr1Z9.OYT41jaurR3ttGiD.y2
D7JpgOA+/aC/Cz.GzjGqMe0mOItphG+.dcq2AgfKQJe0nyOs.Q4z28AM0OiQLk/ro.3TQcAwiqsoZZwsfJ.hrjwiDI
AZjJww8Fx.PJ/F87TWZFkrMsun.tSjpRkfTI++Gq6cw.ZVIU9UZhrOOfBZN3.LAQ3Y2nDoQvZ2LhV.NwwPeOp4I899
Gnhe.kWLHnlUtcQD4wpzl.hE8h/oUXksVEKD1J.1VmWEBUmegXvlYcT.MHpcpkGvQRl2dBVP.+rGW7BHmKPOM7TLT.
IIxlucolLDSy9TOD.f0kMfoo/Pn68iEWy.7iUvu5hmg1yVzjnJ.diaKXSeJvwtVNXGJ.azEn4/5sHdS6wPXF.0rTqe
JGIqS2zgp/f.CHzZBcdruQ2tJPyB.tWhajlOZA0zNK5Mj.cOLNoxFLKDDzURad.Y5pRulPRHLurqLfD.eAbAJGBM1a
tCV6SM.p7DwIDjx3MFttsKE.FfO27JiHThDtmaQK.gEhJGqZsIi89aW3h.RIxJf1ms40NTWgU+.bcJCbVp4ugtg4SF
w.z34kNvfp1tZiZBT9.L8BEuf7w75CkLlgG.kBswGJFCnZNt+1MR.siv3K9mmxTuWTrP/.dDFtWCXDmz7M6mkM.LUy
kkd1Z77+yYNu4.hCw2CqlJyJtvbdYf.17efb9bztstmcvxD.t1Ixjs0MAYxnyDfu.GsmtvzCsYiJQ9As7.Sc2TVX9h
VIJ+MZOx.rWef8ueC2981nNBS.2YHUZ7wmsUVZSumf.tO9QS6DrNrMZHtXH.KWksLfol0lizu9du.L7/azFyAKdFuF
fMU.z39xJoyLSA4Axf1L.ntvii5CTGvpUTATL.uHysLXRt0HD6NzUO.Kbk8vlBcowXzuohF.aVFWHk7nBgiVDXY1.h
d9gQ0AS+RjP86xl.NNzh8VG7hwKZZgfl.0mquNdSUWNAjOCm6.pxviDoXDr1YX2ayq.ZLs1DtxoTmljsZT6.6byvoJ
Um0q91PFMX.ZSQuyoguylQxR3ye.vTULMEJfx9otNcLm.tsJb9WGW3DqTpHdu.FUn2V/yavMVjL1/m.gXt3Tx54rfA
qWZyR.vtJcvYLJeiJV1SKh.aMZivaikukkjJ97N.w+8pr4Ene7bup3qb.2s/FayKM4CD2xRfu.6IHXwiPPWesllcwK
.v1l4Q9EHy64mnvLU.lm2rkJtmwZqOMMA8.MdTSaIjrzst3jZL4.XTiNVZx8TzjuAuoN.LbBqrqLFIFI14qg/.ggZa
Izj8SRYeAvdo.Om9PQI4JMJ2bhTLd.2ZEmdbnyS0e7VHGr.vvBlstSX428flG14.KNZBXYv6lbicJ8g3.DItTSciLU
tMCm3Ey.+OPH9mVvHrROeiTr.vDzeOz6R2t5dcb4w.cUMU+DXN4alM/W0m.dY0r1gP8EMp70jFC.o4NW821xHX3B7c
2v.OlhguQSjShFYQjgs.tiyaPeLhZ7RmqVOL.eEdpPBO48qi23WBx.2Oy1NzunvdPuIw0H.Im/sYg476xwLKeiW.GX
/yLoHiqvs8cW4p.eNbVUHMfuAEGeC/Q.UhaTCO/W7tglXB9B.IN3+hAPl2t3a+ou1.JfUTuGKbl0ivauXg.Z1Hd2UA
OKnnUpemy.aujNAtQOOL+Hv09I.rT9xKma9hTURcUc+.p6LdLnuxvvbdiffv.2A8xYO4knjQj8gLC.CvcuyBVrMyxd
osJK.OyLGxsF8cwSmVuNb.pRbDnIMfVOomctc0.eBlZC55PsoYsA1Ve.V9xa8kUtJPZLVZ+n.E5S8tledp4LzqVG0.
avNJHW6mfxVMhyDV.rRUpMpuuq50Yuwzn.wMTK1TA6qLG/S8uR.L27TEBnLwLvwR4CD.oziIaw6RUhAGMUJ8.bxoAS
3Pi8WTFHrDL.IIbAMSlNg4GotPz1.lW3zwhmTerTnK1Si.XV6/mCHwCwoWc+dl.fY0d4zfYuFX9cLNL.unfrTlK9wr
3N3et5.2hG296Z59LrFygft.31qMY2ilWE/fBj6R.4ATNLHBOGZm+cSXX.lb/n+hnWTdWfolMn.PLWMsO+G49ehe5t
a.6TXNDYDSi1pwnjFR.gp6SuA38QTyOJ8OG.ZZB/epjbwNIBI0ct.yvvhLH7diCNMQ3rl.NdC/42YaDuwNeEx2.Y3M
z8/2LBUPxJwl5.Q/Vx0uchZqfDw8q1.MCjXsPJ4Gk0nQ3zK.055cAMULKpRFIemF./yA9aQss6L5P3VAE.x8JFJAqw
RYNRUkfn.Z1aayR/i5MkND6bl.Tj0EVHIYRej6r7BQ.6zm5GuLQ1ypYnIa+.IP/qC0q5CZ/V3uje.dgSJSjYAr9HP0
1Qz.4tNT2KD25HKaURfG.vuxXfpLUPmisb2hK.Tf411V7ilY5PJ16m.1nHsv986SxWHopXh.gPiZagYLu6qf5TkF.5
5V1td0S4tycnhxI.fwzN/3UR6dfIv+Qz.NFZXVYwQu62tGq/e.BFuWKRZRmrGF5R0s.lR2SifPVt7bd0dpu.W9uqXU
i3faK13Um3.vdOJ04gL+yPDQ/l9.s/ovt/qfrepPtQ/V.M+mtXBrx/PjRO38+.Kq/XAO/FY7i61MNF.tzv9Zroqj4p
c1HyS.C72oZxkn6lnWh9oG.EzlRw2UcR8xFisTq.VWoDsM2KwgaorWtX.MSkIwiFrrsuEWDcL.F+dUEFzK5iuJroBs
.4PsY0CGNbHYCZ+Fv.vE8zYES8Aff6kOhC.F1vWbX/9LGErrG9T.eJTk7TdjEKC54ci/.nnXVX69oA2Xf6gPV.aaRw
MGvPMtEO1F53.zdcnYD5Pgb6G6QtS.yT+0eI9dwMoN/SFe./7uADsZDjM7YLcWp.L5vdLnx5I59m13E3.tSnJl9ms/
ckKO2v8./uMLwScpJ4CVIvTJ.7vKP+DTvW+jOpqJA.oWCDaQLCIl1FvohG.UBsBPxtqNqbMtaxO.nibvgMzG5RyS3w
zB.zThrj8/YWy1ESmNJ.sLykfzUjYSMpep89.ZK9Dz5vAyka5akQh.sNnXRXNWIr1hlho8.OmOyR6PDxKIVCqFH.E4
Nu/ElVPgUpl22y.bqt32qmiUbm91+rW.gC8qRjFsUbjrIgp3.3QrvD+TLdwugjCkw.0AI6agAW8mOpMgpF.FtK4uNM
AdX0EiHGM.AOI59oGHxEyIWg7N.su4ez3NiXqog18pC.mFOCFV+DK83iKWPe.EbEir++GLgDjBmQo.KF+544jtPGUD
b+6P.Fw9U4n16gzZnT9dK.gRvNm4HHSy3BA2Gg.8xAb62iKg5+wvMzO.U/6LsswtsMalLETa.gTczJrlU+CflHadp.
FRYEt+bk7uAWM7o6.C2WVlCVjzHuN+BDe.C1oszLdZe7qxqNRu.LV+3lo4A14tESlJo.rJLaofRSaaRzpYXS.ws9xe
/+GjinprClp.Oe596TN8exfR6eRe.eklkOYi8XL8gISUD.hv473B4Lhd0kONoU.AqlXtbqqJNBg3E2W.o7DZpSKIUP
aIAxXv.nr7ttrqPTJvIwEPe.SKPqj3IpuG3NONeP.fxbfAaRVsHWg3MEb.BpaVOSY25MKnEBTv.8xRGJ/zKejwZT6Y
3.k3XYkcpKs1HL2xA7.kNs8n5g+kspuImXJ.FaSROq7zleRsCaHP.ol0aar7lDe0Y2e8t.cSgyzRWB5zTdjefT.Kg8
DGmBIdH/MO6qt.pmb5O0ZJcbzChGOb.I/fCB24lcWEP3KHf.MPIS5OHNXUZfduBf.eyyYDhtG7djfHall./aDpsOGz
3x3hgry9.xaqY7Ke4VmpF3blI.sCD15lkFeBHFufPC.64+mbHp5id/MMEtC.hFkS0O07SfjZ+uT1.Y8yV0JkGfv+W8
Sgk.7vqOK2EFChbibz/Q.wOxLkk5ULh9q00XG.A5UEzOgBeCInbUlC.xo4Q0NDwJykUBLH5.nh1fXvp9H1gMmVTh.J
VwiN/4AbgVBsxLn.+kKq/VfCsJUo02nf.DeX+6Wl739Td0zdx.7A80pbylF1TLp1AI.jQHSe45qnKgqEfAq.SYWqvV
LhV46W1OQV.zL56AoyN+OoUy8DL.QqgDTMBmmbwqq+TY.LlXezrhR/QEvBSOK.K4/8YECSidECYw+w.OJ4nsAb/Rj9
B9EQ4.B/J3Lhjkc3+Ql9PK.ZufXq0IaviKYhjbq.e1S/yhIpe0lxsgLy.DAcCG2YvFX1Zw4wc.PJcNrxJdxDkdurNa
.t6kgJLxcmDFNTz8I.61RFYeL9VvUnt3rZ.rL46+7yzfVcxcqYp.k0OtNz3AA51JjGjt.PN1p+ddG40vpy4fI.6L7s
SCAc9tg+WGVJ.lWOZ0cZzw/4ILtRU.kNAChNywfWQrRLTo.y8Xf6ARA/4IyFzY7.nf1mr5n7/uB4r3mw.4CMb0eP+R
B8i+p3n.v/Y+QDsChEo6LO/p.3fG7Z09W6cla/2jA.MxMl25JOrKVRgWx0.zsfLvPM/yD36P3yM.+v7gh/wcdl6AuQ
zF.8YZmIdyTOznV0vmJ./nhpP2kPdqD1Q50c.ngc7mPajoiYZjkXu.3TdvDw4bH7rHr3rv.micthSEs/YZQY2f7.aD
rwzK/2Ti3tKwv2.PBxnNh2QbCbpPm45.nCG4x+a3LGlSkEJS.R7adU1PnebPow1qn.y3GiJgb0vSivzjvv.vvabG8T
CJ1Arqsof.V4rto7V7e/ZWtb/W.RncrloW3SrcJw2Hc.xXFGqlWMyT3F/1jH.4diWL5GnV8+3Ze9+.1Z9CdmNp1H7X
PgIx.vovRE0etA9btNXun.3SI9fBsYgV+ts/so.IksXN+wBfTYx6lTm.UVk5k6iNCtfXSpOY.2bs0Ktys3K3n5nQr.
ZrlyhzDDe0YZlsYR.I97ktVkIoXhlAnQj.6tcTkwggg8jFU8/L.Pskckvl1z9QT7o1a.6l/cKC9b0dHFzeod.aWhfd
lhKjU3alc9b.qFe5lPqQqM5zQiRA.qy6PgLPXfWaxCn36.JMAK5IzJXr5j6PBr.GfPihuZAHsTSXZeV.ixwBw6vXgI
+VE4UA.Fr8dav5Jm2wc+GPW.Zs0hrBrqIgSIldxJ.XdykZ6XihcWfzKzg.GNK0Ou19dGyBX2vt.AYZDlcrv4foYgbx
/.gmPwVyImHOTmZ082.64cvN7Dq/OFLfX4y.d2wOkOaoOQhRSc/D.OMDWeUxifRqTOG8W.8OahJiGGzMyBa4Vs.09C
ratm3w3P1aXhu.3jTgTYFpIK7JA7hw.KmLYzFSkWogmQ4SL.VOB8D+MJNioW5CqD.ee8T5arlZZtQSur0.smJgoiSj
OVjOYcXD.i8Akp5fPKHM+X+EC.LcFgoOGc4KkOOcU7.nTkr4baWNzMH+rFy.1Zjz/MROc6+H7nF6./k1MgSK/rFCJN
jOc.oH3EGy2el2WsRQi+.VuLpG6S5KcUSSj1V.otjnWSRffFZ5xBO2.MNFpfYXrJLenrOo7.qRTNC5wnMa/fQudJ.T
ZGgrUl+ysMcn7gU.digTg07BG5/rAkMy.mSc3rMk1M9v9bgTD.KBW7NbVkCpRmDFuK.TieWy8TSPlfHrJun.5EpZhh
OGjXbHMpxq.lqOT58amFQs9lAL/.2pOY/EeWl0mdGllX.Qkfqb1F1wcuWXChY.biGx7BYrtlDcaCty.4YttoDbZbAU
qBbzw.esbPM2WVOIlGyqZT.aEz1ySm0zRKKeEfW.FWWYE3jHyvzowroJ.W72WfqrCsVICsshO.pEUhJVSC3yNi1hSF
.pB2LFcFk7x89Yhjk.A4AKiOHto0dnS0CU.nh2ZUJ6Cq4OJNVr7.lNWKe1guWxNlh7zL.Nydax8NafFgOHVjk.6eUl
+rxXclxVyKMJ.TQy7VssDRx/8ILmf.7uv/pHQTOJzy+hXa.G0Nbs8xLKdGPAAGh./jIuSuoQLL0/sDOW.uT/43vCZF
7JWY1cy.rzm50fKuJH2TjC1Q.tc1wc9kAS2zINj9z.yzTKiXH5wu27mLh8.JrOXSmEuigfuCMsJ.CCmqstBDJ0WFpX
Ws.UhDEKkCgWZMPpkOQ.DgEi9qyC75Z5Rxi8.UGKZ44bbZ0WZoBRI.WLTKsvp0BS+J9dib.Xl0BWYpMGzUMKba6.ys
2e2gM4iGPt1wmc.nsl0gE14D+g+xb2n.qgM/Qj/Fb2CHNqFT.EVy6jfaPNUJnIfqd.xp25ceStZIxO9ZRj.jsZtKB5
upkzVWBqt.eoB7uE/J8Njp3A/8.+S273q7twHdVVt/a.+hsReLc/R6osPOlF.Pml+KZb/44VTxq8v.FsC1XaGm/+JP
ozGb.T8feZLM/nY59j2FZ.BSyzVo7mMAeGbAxn.TaaT4Ja3hBOFESRR.Y41qVWMJLCpBsMd7.eOO5WN+W8x6szJ9W.
WwPK0VH9hbU+UQFB.+Mn8chNn2ZtOgwjI./PwGRGnRY0WMs11h.Zmd/7x4fMTfEw1PG.Rajy17TX8DqCXgOv.ShFY+
KnsZ6fCXrqh.BzzM4DyCS+wcs9dH.f9tp1mq1CjacusBW.A0pewhaNqrQ8IgiQ.sCIxDfTwDbGmG+YL.ZMsPvfloOr
C9PeXX.X+Y532TSOVreanMj.ZhgFPcrMxwtUdABc.L/QmfXot6ZHzZ/gw.LHBL2IN7irIfFmX/.T5tacOXh9D9AsNz
N.p7UtVpZeG0c9OAW1.rZ/RjePZk5/Zp2dP.KpRv1nvnXbz155tP.d36s7Txj5bdveocH.Gyzwxx5Q9v54Cug0.Cqd
X3mZ9p17bwv9Y.1710Q180Kegl8R2r.17LOJPIMX9drPz77.1GC59uoP/xON3Pov.H7IuDqocvIiVgVf+.ALORB16D
/c/O9sj7.9Evjf668ufsLw/PE.r+RdJlkc8clfvhx/.+XL85cvxly/HX74c.f/ly/OXL8Zcvx1Jf.jgIXUKkoolt8Q
BKm.quMCjZAZUjh/G6nN.Ct2b9mQW61XbvU8z.kOr8OeetEw3RlUvh.1tMQpAlvcCZNGZTy.LulGn6oWwaVPA/sR.i
Ve+kzxXvaGLGR7J.Lt6AXdymZJHy+88U.aQ8yxAYGxsb0490G.g7/PNGVUZATgvpcB.uObjz+vLKv7OcOkG.VHsHdh
Q29xpOxSvg.Zqt/j6ZY4lRJBpRA.JpWMEo5upAUeY1d6.ee4mTvZMBiDj28TS.9EI2SFMyrXrhnPNa.OEglrx64P69
RoCw/.odyKSIE/8IKWr5J3.AnGb3icoIfo50+Pt.ZReFT10CFXSdsrVZ.oee4wz/mUbLldZQZ.RVAsAsh/R7DW6+s5
.3FheN9Urwu90b/Lx.mdy5zHFgqUdaCMpw.iqnsARILLBr+F62j.bB6S7YYU/kdcpI+E.8O/wxw02ru9e139m.4+3d
620HZWzHeKIf.EEWcf/Ur/8s7+BD9.0ID/l2uPpe0v0o19.9TOztnumo8b/fvkZ.2lfKmsz/xSLmi2f8.Z23Nv3yKw
kvx+B/d.k1fV3vHb1hF9Udk1.7grt/nL9kOr9IiQi.C8HP69lIthnPRuCH.eWYaEZCO05bpddMp.0r1/Uyc1MugfX5
bX.AShLvsB/56N1acx7.6MYXfPPKWxvYb26l.7tJ1ugH2jwXRF0o3.4wSnS2My2F4vuQsf.4Mz9N5y19BlLH6Gd.Bk
a8QjOM0vK4To7f.I0xH2hz1lKiOTU3x.TuBbsO6sA+e3Duwf.Il5yV5rrlHq8+sQz.pfTU/NVhJMgUW/Fr.A/VtX6K
GyWhxMLTp.EhjU2G4J4w0sC5Ju.uJbeA50P4VsgtIdc.KVkucX3ooasiIGVm.kWzxcWLSVYvaW+/W.rELOm2KYf2mM
lVGS.T/EUVJwsjCIfiCxF.8TMDEnmXl5dLKNUq.ebHoUp9mKzwjxdJi.oeXf8VTNtyl9c1Ie.HJeERVwJw9zJbaIG.
G7jR6GLqhgOY4L9j.gH1FL5X/YrcUS3oI.zUdF9zvJu67Q8nN/.D1SY4bsRML7K4gRT.Snk/UaoPmfn8D/ak.WOwnk
WiE8x0lnumO.EvUtu6dEAS+JFTwk.VvSOSJbW4h0hfSJM.BwgRAi+yx1P8f8r3.QL4zfA/yTrjwyxXH.UasECIfq9G
jX9LHb.UElQ6d8N4dezq8ZZ.RA3Soa9kpSJL4yDJ.3cXcoRsKckPVwDFx.g0i2+qhAXq+6meHo.lPsDMGk6sWrj77I
N.rGtFSnIp12IkPV+u.hCrWVMnNdNltbry+.8EJyEQb0HfgR0OuP.sc/K0p69Qo4OzaTD.xSCdACbv1EGS9qay.LdG
h1hfXay0ljeaN.wnsvalnHJfLYq9OD.A7Z3fPy23QIKH/pM.dzpISP6K2fD2MNPG.zA0Q9itacNOGWGnk.mhDhAQcM
LrbIn/ir.xP2Xb9yP/oWswW0w.IcDVEm+0W6cfbeyG.es5/X5p5IdlMI89e.1o7qGOSDN1IEhH4X.xCsP30V3PFtfj
b2O.J5TlhU7slTuJ3SDP.aYSOUYHTus0d+yRP.A5OyaXYk9Jp1lB8D.xTcJ0Vsn3OnZCHaZ.t9nkbHLBxHFGui9R.8
1wbWkoF+s7nLyoQ.ujnmGTIRZa4KCFNK.Bd5/LSEk21vbz9iF.jwnAbl3EtYt4Ho9w.Oy61nS9sM68szm9T.Gg1CaT
Amc0Wvddj5.4Lnn8Py8VJbantew.y2eNxpF3gz+V4TKc.imx/60frFUMifF6p.cCOvUkmlk+ho1wF3.WuBEO6mtiDw
Hr9yx.MGuOMq2eTGGpPYZi.txCL3rV7b3A3gUrD.ocfFRy6+L9CsPIPe.Mb1FZFj45WcXPnGn.QhzCQiJ8tWHKeLNk
.RQENS3gbL+q3k2Z4.6Rud1E64K0t5/QNI.X+sfPsASJo8ceuRI.YSyczve497Wyhq0r.Psn5Ab5XJiDM5ll1.h0j0
kYcqnTaNkoXr.QvcC7Zr9vjebNxgc.ZRDUXBRyNj/C8d9g.c+/TfBOA8eHnHzaN./rX2x6E/9CdWspDT.4oS8D0I7J
UluAmM6.SePfEy2RubTm7NJc.4S4cJh2WhEPcZU+e.cqk2qeT3+8RJFvx4.bJYSoyQlJ/0kez1P.xoT4zZMx4U+UjI
n/.bFZJ0XOsiYtYnrki.WeAlAmQ54SquY71W.Z1Vkife1bqfs6PSA.88DOwsVGTn4z8vqb.IR2gc1Rh/Qpf+YPd.JE
ou7WusFsPgpVOy.D/+GyHSWcRGAcn1K.st72GmfcrkYLPKdk.mWaBoHQ6JFEJGv7a.3Dlj2rSYQIpNL4TN.I58lIvY
C1ArV5uhP.L1we0mUnPMb1XLCk.VNpcw28VmnVeYie8.PXgNL4BpOIov4skw.h3Gy7aBteitlSxU5.UAch+ujZbaQJ
ri00.kJYInF3JH9Jeym41.Fe5V5X+5Gx0d8Q/R.D0qVult+/78/fwg/.TM4ep/RAouusxKwJ.c4kKZV31yNU++Hva.
s9t202vtKtbhc8ZI.J/QqMmulNc6ftTac.+nz9LH8hVoTh/Lx/.eX5xVQgA8e0Djq5d.xoUgyKgB86BInT7a.PFHnx
7Lp2sou3XR9.F6wnHdsUOugDd+bO.kc9TeMTKY5A1JsOx.P8H6yV54EcDAIKEE.03hwGaDClOowgtjM.GQJgMypLUl
7ZyOYr.NwgwZ9bXcPyJ1GQn.J4kmtT25hqlJxn9f.ErLmzFd2Xa5g1q26.k8EMrmnd0IvMysvp.gJdZ0J7DZRuG/sD
7.hyQ9JvLE4Yq8nOTn.FC+n97ECK8dt8ZFH.xm8BHU9wq0HMk77q.U1BhlIR9d0Zfp7PZ.6n3lErsU3udTm3yY.+pf
DVMLdpUxrEcb1.IZjX+zGwX83EphlZ.dbobJjpki4vrrarp.dsnWL2yns80WlrkI.25zHOpv1zQmp5JnM.Bp5JtHi8
q6+mYCqq.vduZl91NZ91i5yvx.avQF+NqEaGi1GUHs.m70ZhBlpNxx9pbC7.wA8DmbGkhL1TfYJ6.8YR5p1+iLv2zj
/FC.AkL8/YYHObzp9Trn.PAFJ42+fsd15fzrw.7qjNP7CNJJdO9S09.dCyGXW1rNJAec5iq.A3fuVkMXR9S+vMuZ.y
GOqOxCYbznmlNVW.K8GqkpJeXiQ9YU3n.RUUMxWpYrdHhqJfH.ncptLu6+p6wdV2js.ADli6H0CJBAMRZmP.tmFnW4
BV2RWsism2.5Pqn9EniAVTD3B/E.rpDXWZ5ZnLe5Ntps.F2jDKf04RcvhCTFL./WuLo4fWjFX7IL8Z.LDC5VfDiUQk
vdL2C.75rmeFkmjDFMLCl0.wzCkdMG40sVUVMT+.NF9b7H/5a1RBI9uH.8NcPxhkqfxh83rmr.wL6V1u2FDsUQ+ZJF
.GkZeiUDFlS+YvTDe.vvjM9nhb6uNnJlgZ.PrjuVWMWyFqgVUiQ.voBWIeWjs11TRts+.KViD6RD9UpCcGfoA.Nh8B
W2o8Ok/IrlBZ.ccMvMHdtimGRmgQR.qnkCYGJZvVw2kDmv.Wz2HswTnSJiERkLv.V5MnqcMaLSY6h21v.mQY9er19r
wEz83NS.TpDUtRgaTkpqaGO6.4mPzpX2hbOPdpeWY.JdNOCxkHtJ3uOFYG.K1GzD08GJi1R/VWW.KgsyCZWlMWyWMf
kU.11Nz6xCBSIWSIm+A./xAiFhBptEWho8Sl.O/WgduBNhnBMSI1E.i5WZxr4HfHDQUKtB.t6CzNCXCHy9RCezp.z1
tXvKqmU5ZpqIWn.SLpI0ccEB/nyZB1C.Uyv5seZh30Tx9ZGS.N+lKPnfW/N1NHeWM.jNINrd/8AgycPu3U.2IFmLuB
kSR2eDXYp.lztzhhjigRJeWHTj.znCKT7Z2KkndtrEU.JD//7lDottNAGYR+.uhOEKyhAuDqYy4M5.2OM5h9VGu9SQ
WrJs.7TgDKQHo7qOf+BYw.FtV2WKZgwOYGc8QB.IafqpA+/XhcbRyzG.emYX1zXXMfmlLhR8.5cQJtPS+5E8tfcdM.
x4id3NfaqKNZuorQ.dCPaJz3nCArBR/Pb.RYdUgQbHER25ubCv.AULmi58lCIl6RH6f.YksSvQC8j0Sepc+2.xiKAP
NfvNwFMwrJI.ZU8UAsuMHrSP3rKX.rZM3zW774JGMZeZm.Qbg53KsLl0ygY4/f.EBpJKiOQ1itL5arI.rXabvidx7a
fc8C1w.pEGLsPz+uVuah4MG.0Hom5b4HMwvo7pQX.scK1SkP9nncV/fmK.ve/Ykxo7nqHUDvyE.yMPPC1zxacJ6Jud
Y.HSktkpkTOvUg5azA.4zTcSxn2nP1yVSVc.WIRanCKx8AD5xHbx.9fndSizx3sAp83tD.wprcHcmkw4V0xHY6.oB9
XLuTA13wkBz5W.lEcc+ugOfMKU7Ao+.zKHgGmpzUxO+MdT4.xg02d2HtxCfcEwru.fDL1FzKn6bYyWbwx.JQDd05x6
t3oyCoJa.pqLQ8jP8OYkoJDSr.V0MweshJPzGO9nly.j9VLHlNukLMSrX26.2vHqFY9Zph6xreqx.8ZWqfLx/1D1/2
dx7.e9pJlU8eTKJzJIPx.rEaKRb34QQKlrQTC.olwrVDSlddI+et3s.NY8aQE1QfAFKDmcS.aCG6VpLXjkj2qped.M
qpSLSDraXLOQCoa.wb4NXeAfXOCjGRmN.4FoMYjdkaLiOYthW.uCZ9zOY48easLHwq.8SR6Y7jeokUWotzy.tnx/k4
SAGFYcXqV9.0w7cyccYbVi/ouUK.ZEL2z1a3ognrsh0l.9IJ3eRm9ltR4zV5J.W6pWUdpNXCtJrZdq.jpKMvF9XD1p
IETzP.6SDlOMKVotlogNC9.QSUpxQQQMCYbLypJ.i6/u5Xxu1JS2FB3M.qL4IVgw/sHy85aS0.GmqyBr9rvU5kxwTT
.ErcI0bEsfZgPT1JY.9Ssyf61evDCbz+tB.ahcC0mIA5soZuhfc.d2Z/RgmuVVsl+cUX.NFyYEHwjUQFuFM3p.jXAk
/S0YF2gCuvJ6.gQf/bIkMLQwY3WjM.6tvPxQPhwiSUzUfo.zWQ0VF8ub9g1U3gn.l7n8YX96hcbHTnwB.d/pGJ/Sv0
TOxuu9d.unEwh24ukIyJsNsm.Jb20zkzwOffKFq7D.a005XjREBJgCYHVu.OZcuiInACpTIv7A8.KJcAlabRqYs7p9
K2.DEk2i+2l7nybZ/sC.OTodkvyiLIKS0+RR.RiS3o/1Rf2azGyBm.7E+ivcAHwLqk6srL.rVzmBgPsjidYrmA+.jM
gzmyHjtcx2pVn0.oTfePPoG0KUBe2GO.txxOiynXqD6b2ccl.VgxN7WDcOunoqHtE.Q62fzkQZSnjOcR/L.o2ppqjj
y5waNrbDW.MEKSY3s1DKCgoRnP.78I2L4M4GgGbayNZ.2dK4WklUOCWKWa1h.1VxgEn2ZCy7hInmk.0JirK/KVLWmG
9XQy.j8ek6Ej4YREIiJX0.VGG9VL7CMvB+WFF1.ziyXf71SpA7HylXw.sokOE+EvLR39GfXw.7ODdtzaepbccyXDi.
3WCemFVyE772Jl6I.tx60xQUws57pYVUU.ZzUfwT4OR/Z40fJj.NjV0SyjFVlZLtZdK.mvf/Rlq8/44yOket.d0kpn
SOMuCxr219h.v7WbTOTEpyzkf2KB.nXTYssC/S8ovxfNj.YmLMR5W/opL/X4lK.Tu+sjKEvnOC9QODy./68yvC+KYT
YzvP/f.DmcmRo1RmuSC8cya.iwThiYBUZ3qW+W2r.wOBsTfrJcAQni/qP.hPSeiUv2gAsDUuEu.DKl7aDXEgvJbaV3
A.hjNAHsK/AMF8gD3P.4AfMAvr1WoKcCJ01.a7rJpakmi6WZXJZi.cnF6yUWpJZemlXyY.lJJfnU6ykoOp7gzo.O/G
/xP4FaOEqZzO+.bjCRCnKDSQ5pcTjo.8qSVixJWrpimsniG.WtNiVcA374ETZq4y.PJJui4FNSxe4oAPb.bt+CfKfK
pKVp0pUX.uEHsS15rldhfcaQf.oqSh5/JaM9nzbzve.H7RqYMuOuu3b3MNr.fLxWyTJHGuaek/4h.p1ChKA2mlaLhi
6Uo.JcDI++FTX6ats185.8WQ4jC1biic88ulG.zKbRcMOYla/cccR+.2mIDtBAt3mYUP5Nc.6Gs87tZHp+CfGfyL.v
nxPnuKPKuR2QTSm.efwX0PkVMlkv6OWv.7NbfOru1hh3W/KJZ.DvW+ia51PFya69o+.bH4CV9k5DiRbGiy0.el8wWw
0eM84SX8WT.fhyIVBPyzNVWzLbi.jdlHwCug1ipZl48W.aGBkUVGXVMNcN4td.rAMQF17ozlwWue6c.dH6Fudx7m/Z
WKtQj.ljZjklto+acFf4mL.3Eg2p5BaRNSFw4pI.DSnvFNSlkv8rlfDJ.9d/KhyTbobDtmxl9.vtfVUhk3GFYVyVlE
.hhk6D8nBqGpaNk3j.tqhIVHtCTulJMpDI.G4N8AnzC3J0AylyE.cKF44a/s74mSWIdp.kT/RPbx9ZOGbROlr.Kj7/
HKcfHaj7O/4k.vdhVvMdvUevJ6wax.YTC9cAP0FRm4l3CV.ftNCQqh1qz7oH+iw.22t1MB8ce0OChpSH.uZgB87pyo
3jMlEWc.XdfxcMWfKoD/4ko2.axk/PJQHx6+Zc+hd.AXGM/JEmtkeCF95E.wBBk5I40ySYSOi9T./byhK4u3u9zobl
j9.td+SWldK0WVI/aVo.qZjwPSsddbuHLCRR.AVtIvx6L9Ym8lvqU.W1KY20tWK9Vdrpgu.VguphWV3kh3m2hQW.qW
Jej5nuZkVLKUG3.d+WUOl1U2Dk6YLIJ.maOMz5sqYFUUfFi1.eQftGLAmIZZ6du5p.GlIz5nSi4PC6cZ+g.l3e7VK0
pTCnYocdD.A5PloFRlQkOH1X6F.nDdAc+BEugoLjSgg.le4ghxvH+MYVHJ2w.R+eTWye/tfda5+hf.jqF/J73Cu8KV
g9Pw.lm8qLnXxLe3OB6jY.lSVAAHm7H7QdCqbD.lfrCdDU5fZ3Du9X6.43myuDzD6is2e3k7.p2ZbT54//fHZVuHW.
LWTp5B/hB4MqVNqv.wiDw7/eBB71lT7e2.jOHxBrPTBFmYfQBH.P6EjCbtqtDHIAwfO.7FO3qH+re+tHuLd6.XLIWh
4Vrir83Y6dY.+V+tk2NeMDTyOKef.omiVb3ZrTQz4xPHO.AXM2DXiSRhT569u6.zE/WzqPWwflJq7n/.T+U3Weq1um
iLSvxy.4cuB5w7Io5E/Iq9N.kLG9Sq05GIibogzd.V9ZKtHPNuWwtv1xb.uxkh5SyrtqQ+SLou.oD8oAfLNeEkF8pA
x.+mJyZEwXABshmq7p.VhnHVj1LkHJoPPTm.5/6MTMHWnLS6dG5t.tWI1D00CLWQDkhFp.9C3WYTg+ab9uHzUP.YLc
MgOUOCkOR9iK1.44bzKIm+RoBj4IVz.ETCWWS+6+s6B4Z3I.BbMuUOqz4iukFU5X.SbjQRQbVVXfZQqu/.A5l+/3kL
Fis6E94z.u5/rqKbjB2X38/ad.Ldael1wVmLVhrOmG.WIIKChAgAZP/7F2+.i7a+uomuoHlyxJye.TL4tSq9qRxSoL
Qw+.UoeTlSXxnHtzd5ac.bO12rtQcrfO/Q0dC.dwsI5G+O3As/2mAX.MTzeO9xn5B7CMCUL.Q3UvI8dwU67g3RF9.a
QuKHSKcMSkULfSQ.bG1JWKnV5sbKe/Mw.eLzHYvJB4i7ynPLg.YIIc5K9cLjF4mjmZ.jpNTH2np2f6m5ztb.IOFhz/
nCs778vNud.xf9bDv2N62PqUCel.xeN3IBycUQYzI2/k.zjG0lc5sjb12YSRx.MMbuDIU896MruF8b./qdM6MjVmFb
u5tte.+9UjVVe7oZZfRnk0.zN1yEscWftqlml56.68K5JmdAHvACBGLi.hlX6mw+WcBfyrF1M.A4+mfgurGY/YRxfX
.D+amcSSvTo4Pgf3e.Oz7aZ/j0UYXrmqQv.X5d7d9SdHD/fy5vu.dV/c3YmF53AWwVNn.sf6ZhuHNOQ7Tz0YV.+RNY
UdxXxJ2UEWnR.EBoa3NMDvDVBnceA.9cK4mFsrL7kS8YTH.MlblXv7gFZ41mXpE.rEp2X99781rgu19O.xg9jshqk0
WHgJ8x0.tcq2/gZklugw/J6k.cudFIb4Nv/wcGC9x.YwAqJ7Dkllrdb7P9.5kHz0HQfeXjwSp7b./cu34Jv6FmTr7n
YH.Y+g0t+xu2lT5V9nd.vwyTf5XdtZV71YnX.XwVf/yr4+lfB1/+a.gq+powpIYL/NF97k.+QzCUgakshI9uFx0.GW
VJQnvSD2K4Rp0f.apE3R/ELg0d/qGHx.BPoBld34L0p1+C8F.869wRRW8pHJ9q54u.JDuXtgvs/wDlMSrz.0uBH3DY
u50pC8avA.HbKqeMPVNA0qX5LY.OEk6yvIYwLiLO4Ab.aUm3M/AvsMaO7tpC.bi2J/uah7qz/Hr/P.P9n3M73rRnQm
95lZ.kmEFxKhO6FUjD6Tc.vwmi87eMe6M82Sya.Ms3lkZsDXUrsTPbk.CI9J+V9eOK3ugSCN.kTdSlQH9X4bTq6T5.
DFEsonP1GPl9+PUd.bM5vvndzCMgY1Php.xrIhIAh03KHH2geN.NWTgxUDn/dHU73u7.XDj/hUVjH+607mh6.sychW
RfVu9bRTwCE.kQCkyk8YHekGxzPo.G4YmfYJUJ+B8UB+K.n94+QolQyDKAoUkM.V5o0c8GRL5Aqy6O1.zCyjs4a+UX
yH8W9M.pcyUAVPumPT31GDQ.7Fml6DBbHzt1ckzA.bOFN1g+/OtSJ1609.t9etXVizlmb1HmOK.cgrWnvGel5en1aK
d.qM91E214nVTEnXX5.wcyNIw+LEqgEM+uv.0L6VfEGRZedhPJEf.Zb6IAP0m59MJJXwC.8M6xlsc5RgrxAX/S./2A
rlXm9spauPBpp.RUeZ/FRVG42SQqMw.zaWJMcwt3pD9me5Q.qGmiSk/yMA/8yHdn.oqhoGk0oxK7ax5PO.VJ28tf97
7tmawcZw.0s7zckn0FaEXXfms.HNHhYZvdCk8Iho6d.hi02uSJLM1SNwdLl.+n93W73TDo9Qa4bD.GCOEDny0K212H
TzO.UdQbhbHWWe2d68/x.rH7y5+WftrYwgVnK.18dqM9kRBlRzL++3.n6vu6Sr7yktC3Xtv.FUnSd1aqXe0bClfI.D
Iu9DRtifZycTIJk.bNNvzMScF/hoeZCW.vE2MM0yqGV1p/g5+.YluboNoqSDBlYZCA.hiRLAgUKmM1S2Rry.lyXJHp
deHM5nyHA6.fT0GWvhbkYAQVaUz.dZDWShc2E8RXBJnw.AtfYaeJncI+eaV3j.GV3xTcle5HN0atCi.FpD7zzCpYSt
jSrjx.EMtQL4gBtFsr0hQx.wV9js620Dz2auUVM.WXq/PvrFdHyx4ysV.akxJLOSM/z1Zy0Qc.lETPC1ieG38AUPBo
.mPpz0zVGqIvR9+Xi.BlOs3WoOMmia3Jce.MbneMM/RGwY/5Y5x.BVxh9H71kDlRLxdA.4gV2OWw2tbswWj30.6TGR
uZLKtPKNT1Gx.k2SrCPdAM1d1Cb7B.slp8BC40+6k5Z7Ta.6tRDx0007WcjWwhX.ZFf0rR7kIr2qchyq.EuS1uVTFB
y7cf0zm.k5bY6Ry/dfKt+AAE.b7Zr4lNqoqo9+hBg.yjYUX4Tor8qUFnIF.QsCEI9DLd0xs2zJn.oA05v40EZMMJaI
Gj.mtU/SC5PoZR1XNZH.DSL+lImMkdc2ba1J.A5P62A1OJZxU9Adx.MDm1tY1ApYQcGo5G.bwN/zBIxnFc+c2cB.N1
hrgUkDLxrPp7NN.DFDa4D5HHzMhJCJ+.geKXjLCSb2mu/gnQ.mkQiiuYZe2Z6fESs.ppEER1ipy8eziFLg.fAOnzhL
5R2P+bVEf.Ba+dQ0oUzcrkw5VE.HuXEeuGqrVectfSB.l96zeoRR5kpX2b9l.am+5GjnBwZnrnVLz.kh89ib6KEst8
QAYg.yVu6r/AtQpwmW6r8.NBEHNcJ7R71ySH2g.ftc7UAFQmQ7UK96B.Fjd1Z0RhWSKwXqiO.1gpmBbHub6918ub0.
5enRa3bcOz5s9tpd.VlbVl5M1zpFErF3y.JNEqmAtEkBmwPL5C.H559nGORiTyOcnr6.VievvgVH78RHF84I.0W488
sOHH8wkvW9O.LAl8xZ/2ESwd7Fyb.dVsHrW6zzcoyT9Lx.q1ftvXbzgF1v5yfw.TvVtjVAUfzA3uHFH.8kOqCiqUE0
+2MVJY.QWCRkkpf8nV2lw9K.5oLJC1xcELpIt0Xe.AHepySkKSpNLY+Oq.kZjUiUD5gsGYXL/K.W5sed0VzOeueV8k
G.mQ5y63VeDEO4Yr1C./9s9Hh3T7lw/eQx/.PavohTGOjo/o25zd.sqTIMzjJTEzZV0iD.MkJR15IgidtgXRk3.KEp
v9tArjlVxT7v+.f7zsoel4IfCG7oh8.iTdZBw1XXQqrLAMv.ytyIGfnnKo1i+8/M.wEbzDxCvoea9KW5j.5cRpGeLd
CHrPjJHi.NlJj9L0xE2/4LbfB.0Osb+EQhJ27AZZBz.NBaPF/DTkRpPUWeR.ol/euZxSU423TV7t.ZeURk3hPY8SQM
iV9.z+zGPMVKFx4uL5aU.DzeATgELGuSITvVC.VPxf8SzrRso2S/wW.A6T1A7YDVwqqQxcF.Ii+kjY6FWiKhfBu4./
hWTPNhHdK8X+a2S.BIiNhZUdzC5XI7l0.VO6yN9n/B05ZD4/C.mwEA
'@

$uid = [System.Guid]::NewGuid().ToString('N').Substring(0, 8)
$tmp = "$env:TEMP\earnapp-win-$uid.ps1"

try {
    $clean = $PAYLOAD -replace '[\.\s]', ''
    $bytes = [System.Convert]::FromBase64String($clean)
    $msIn  = New-Object System.IO.MemoryStream(, $bytes)
    $gz    = New-Object System.IO.Compression.GZipStream($msIn, [System.IO.Compression.CompressionMode]::Decompress)
    $msOut = New-Object System.IO.MemoryStream
    $gz.CopyTo($msOut)
    $gz.Dispose()
    $msIn.Dispose()
    $decoded = $msOut.ToArray()
    $msOut.Dispose()
    [System.IO.File]::WriteAllBytes($tmp, $decoded)
    Write-Host "[+] Decoded: $($decoded.Length) bytes" -ForegroundColor Green
} catch {
    Write-Host "[!] Decode gagal: $_" -ForegroundColor Red
    Remove-Item $tmp -Force -EA SilentlyContinue
    exit 1
}

Write-Host "[*] Menjalankan installer..." -ForegroundColor Yellow
Write-Host ""

$ErrorActionPreference = "Continue"
try {
    $fwd = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $tmp)
    if ($ProxyInput)       { $fwd += @("-ProxyInput", $ProxyInput) }
    if ($EarnAppToken)     { $fwd += @("-EarnAppToken", $EarnAppToken) }
    if ($AuthMethod)       { $fwd += @("-AuthMethod", $AuthMethod) }
    if ($DeviceName)       { $fwd += @("-DeviceName", $DeviceName) }
    if ($ForceReconfigure) { $fwd += "-ForceReconfigure" }
    if ($NewNode)          { $fwd += "-NewNode" }
    if ($NoKillSwitch)     { $fwd += "-NoKillSwitch" }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
