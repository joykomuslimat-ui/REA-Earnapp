# EarnApp Windows One-Liner Installer — Self-Contained (Zero Python Required)
# Windows equivalent of gf1.txt (Linux)
#
# ONE-LINER (CMD as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"
#
# Local CMD (as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -File "e:\Project\REA-Earnapp\gf1-win.ps1"

param(
    [string]$ProxyInput = "",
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
H4sIAAAAAAACCu19.a3vaSLLwd35Fj4YT.w8TCxo6TDPP47BCb.JGxszAN4srOJX0cG.GTSAxJFEHE/G//1U.9b2lF
mDH2TkfXmY3.Bqmv1dXVde8fe/7/.LIPYT4jbW4bNpDma.B2GQpLGXRnHpR3L4.qB9okLS8OGwuFuQp.6Z8dvesfkG
4cfbkl.g2UY+jPSDpPUm838.mFxHMXkfhKPoJsFq.r5ezmfhNcMyfvZkf.piS6JuPr+uXIH0Yj.f1RLJqRyEoTLL1W
s.5LJqvKPBeYekrJsK./N1LouE0gXFAq9C7.qOAFM3c4ixJ/JLt7.DQC6gVGRd8Fs5vZv.gnQI3bS7n59Bbfjz.fJv
0jrs7J80OSbxr.n7fUXKaRC/XDWeSN.5LT7x+9I5SaKoeco.JNcA+Ynsp3tEdshv.3b7eQOyPYTkAHqF/.YzQSwnzJ
4G3v7PzN.W/LZj4PrAIa8oMBk.s2StnASfff44oSMP.wjHxwts0mPvkc+A1.2Et3OPHCsf/4S77w.Ym9eKRH4fAC8g
t4v.ynTJ2+FimZJD4jjb./C0d3kX5dRQP/R4s.aHgdjJexn3nd8W86.MPfs0wgXh61NqVoq.lVtxHMXNYRpEYTf2.r
/3YD4c+dtdPo4VT.wjGMAfqJ9hI++D5A.xJrdHkVhCpjkO6UP.HT+t9f34czD0u1EQ.pqde6I39+KLR6PvD.ZRykt9
BaGg2jGTTA.S5vPB7cLH4oPZkl9.r1S6XoZ0YOTk7E2l.PK8S8pW8h+K++zZK.UuJ8+OmClOcOcQEU./jiOluHoKJr
Bhvjd.n82iG3KnWjh7xxrI.tvC0oIU3se+HegPv.m70ObSLTwA8bD6HV.61kn8a+CFnr+6BeS.TmJopTzXG3rbI+xj
.NFRxDh3yE3m+V803.dXTr4WRKaXwLlYJr.Uiljndp5m7heOCLi.V63n3Zy3cY5HM9+L.WcN38N/Qw7389a70.tlfS
Bw90CuDS7HZh.h78+PzmRxKp39q/f.SbvTHzRPTlo98vqs.R963O8dn7/uOfXiZ.Zummpsgd+sOU/MUI.zhEjODp9+
UsU5fsf.9rylh2Mvnr6Jvdvs.+B3YAa+a/RbhSH3U.+EgR3psfe6n3kRMS.RnRhM7xqd4goSut9.vApCeA742Tefz6
Jx.Ai/6x81BU7zww8+N.k7Oj5gnAC5+L5j+O.oC8ofPT6zeXr9klL.tUJJTg13OLw+P28f.X77WO1kug1Et/ZLC.y0
6/f6pG0O58DJNk.XvO/wLYsD/b6xHgn.qTovACuDRF8VuIHN.uwxro9mMzuFdZtIj.PPmCq2Xqjy6H0Rzo.k3+ZjKa
8tW7/svWv.ljbn/i2szLwXRelH.9nV/7yOn5d3oxo/7.E9grHz/Xa7sfF/g7.wd9i7Oedy07zlMJE.rcYuvHn9/vIN
UPWu.9kaRNlzXZXr9shO9.iuZQAoihe3b1B6IS.G0Jt4H8BjB+8ftkK.4UgEclspX3uzBE6l.EhypvodHV3lEgpD8.
WqGz3iYIGvgXFxv+.0KWtwl6hBBY7aEO7.hP6LZIwcw3E4BPbg.lqIj0E2366UTAo3+.Rc6WqduBM7cEm/JH.4j7qB
xrsD1pdUodT.jTENAT1Cdgg9YRPv.M2whdmo8ft8AHOKc.+vOll5IpP5m8JOAn.K6MOtVoN0eQtPdR+.IeVuV347l9
/e029w.PnWar05al+/68JsS.Lv0EQ0rl7DpAoHxY.OvxRhx+l8vB6fAJz.hXkeEraspRJWrgz8.JOXLIHZblZFAN4x
S.kjtT9XfqNBaLXo69.G+jhV6CL+PONn7p4.GiK/lemEuALNCOIc./GyS7AGKRC6KW4B5.AlVZL7SnWRDiqVy+.rA3
iYN5PvTitfABe.JL7Y/fK69fp1lT5v.haOK8yl2qrIiBRmt.7M4pDd/6f5WPN0+r.h5XaT9XyFgIQZ/Gh.fIpv/eRD
/eIC+xE/.9y4Imxz7lzaH5bco.hb98e9YfbF3wQ0R7.3j3rwfOqNgOT6tqe.EvIuhzBA0ZNgvoDT.awQF58upFzaKD
hB7.mwA7y4irDfMpH2+5.kp3geb/VoxOBtirL.xI8bmfZ4gSrgXdUy.svcTGIxaRmjhbIZY.2fO9kRzjm2Xowcz4.n
EGw+Aep/A6FFvA0.gH0bwve5lyynqtCV.Fy+r5MPvO+GFYy42.7wJxVqz4h054saUv.Bh0L3YB50FBEqlQz.ZbuZsg
xg9rLnYqta.4Zh/qm1fh+OZauy9.pbFus9/PN8aermrM.IAtpvPSN12fvKOWi.MJ8WY2JNwVvsjDtG.XRiZkJ0IgKt
XeQqy.2c4ApIKlNGgoAYwf.w6YYLafLcNwoZEAL.dsUE/jYWUZw66wo0.EOlDb+43Fl6SgEQ2.KqpCOYqDxs5Orsav
.a7pDChhNGmQ8i668.WS1eBIvaLJoGgv2Z.N/YPdnfrDUSX+t4+.bffZwfNVfN5q4JqS.lbYXT81dxmDtaATQ.rKn9
0rcCxVetoCS9.DESTfwCQjP1YBiEI.RSLOm5zHgS78lTJb.FgrXcLglc3tKsRHf.dwHYGboAT89hZdrh.dZSjBctAN
CyKEDdZ.zIKUbDW2tsmeZYd/.gNIgqp2HfjL0Fj7y.y306AOgq+LB7US3a.yMugdgQrBmAZ+2QP.d/Hqpuqw0+2bmu
8/./k6BA2TpNDGXx5jO.syxEaQUYcwaidLj0.XXbEvEa9iNxoRDBb.f1+rv1dc/31R/Wda./X1b/Qw9ghm6sDPo.X/
1MaLr/9tw/d92f.ax/di6flLVGqRpmL.5H2QTipbNUBT8RyY.C/VUYBAItcShe4eT.yWDkTclnbwaSiTzX.qAoIFnV
JgCx4ZBTN.vQDp6F2J7ZSuMbKP.IzGaDyCGXNDXsxTZ.WePROCXPDw72D4yR.INrzkQBvtEwIUMmp.R+ouLSq7rOD6
6Kzd.ezZNATL+Ep8bzZ9z.ykZGSCI4deM9jYIA.DosrP4bn0KvHJpiR.NvVfOW6nsZloTP/y.TwNXxskUoEDQCnQd.
DufzrPaCytkTrezX.7vld4yf+QYTKMGia.4I2MEG1Wceiu/z9k.q06Zyi329JhUdMGd.qhkRG56iOrC6pbB3.67jdp
xW2kI9CMf27.yUV7IBehcksoOWeI.k0+IN78KcHDES2YB.qVx5iY98c5U8Ra0l.8VDjC6+/m8gUjicg.DgS4X/SBJf
4cHnux.R7yxFxMxLBzoEyLV.pjMvHHoxFayU9Jow.6dUxtRjbuiC918cT.SXuG6hPt13KB6rwk.ApFCbAQEncu1fAT
6.EMKtRaIB/EeZCKjw.0E+gZAe3jiO1D9hR.gSrBKZKQaO+ywRVd.9/x59Nl3O34q1NK9.5QzKvoHNtSBKe1DQ.jxT
QcQK5Rux13k/8.2JeyG8pqxwGcOt4t.nbdgAjhoEff/IkWj.XDMomEMKRMif+fBn.t0b/g6UBGWFK6nsv.+YO9/y6H
uOGKKqqS.6yvSQ8Htz3x/QWD1.QUAeJcAWwG44hqZg.vt4wRQ06bpXhLEAR.GDAUCUQMaIdyL+pQ.uQL/t26fwLRjL
F0t.leHfy+bxabtz2Waa.AKan5CL2aAEQQAmI.r8TgqHvEtIKoC3VP.oqE3oxRvf//lzzC2.1IOptZLUu5oFyQSI.j
h2YikPMrRouSuo3.R6OYIpk6l77Wt/fv.Kh9r/Fv16/4dnlT0.qMhV0060+t6LjzW6.4LLXPizBMBXdurD6.QGHrmo
zNpm0wiRk4.iTJmxyVdnOn7cLbg.koD0MoJ1msLPSpsT.s4bZIpyALolSOJvT.AE8z9wZFV4AhHKje.yCNTpP3MjFA
THLGm.GFZkrICQbkObZLYE.GsbIW5Wpgc567Tft.TvNErn15uIxnrS/+.SvUhlmEaQkXuADMZ.vZuk6SIBFttbBLVg
.EVzf1qJ4jMRGvAiG.Xjjx/gQpA0iO/mI4.8YcgdtSA8P4Zhd5N.QgtI0qfQUqyTpk/i.w86x1kxH5IQRY0sO.ySfn
p0/ArP0F9FvO.1X1G3OsETlCXa7xd.tDvBZiUH8GzufaG/.yUvivoPTC6fK96jR.F8Wckyaccv9qD47O.jlv0RN7ND
onJwoi1.h0yu5hud8dxVm1Av.W6fV1m0JyqGaC0sr./kKuYLGmGbFc4+ez.nDwd6c3QqsBF89F7./+qIEptsjVqXA/
uD.VvoNFS/pG7b9gICA.2AF0pTVfpLfQGH2X.1WdwSGGrx/y8FdKJ.v7BC63tASsg6csNx.5lmvbHLRRR0qdnZA.mf
WrIPHIPLtxa6Tr.x8EUXk2jkBIO4LyB.+/VRkXzc6VPuFmmM.3Ogjqu+uNowJOd+P.j9tHPi7wFsgxXQWh.Fwd+Qip
oCNkmksfY.JsyWsa0bhavfT+/N.YfYEAXqbGxwDEfB0.V/5sOddJKqOGysYn.MA1Ohpnf9679iibe.z7aVsD8CCqT9
ROlE.VzxpBApLIr7hotFy.JFmOvAlB4g6keQhU.1K85v5DYT5dxyBGO.zksMBo9xVpOO9qEk.Uad71yewEtAjNLNv.
oX51g/ztPdsFOb6P.iooZyGtsSusoIPDK.SAG5JdXBnon/JQAx.Ty/nrCND7fBzNPVd.IBLoCgL9Evc8DvhQ.gHriO
rEBwYvEfwVS.3bDrxQnCzB2w6QDf.hHMo5SmfWhPB0vsj.ccqKLS8Lc6aRmpt4.jysYYVGL7vg3IETM.lNhQ/op93s
GWvXSU.7qCcDONgkR4HsdBB.dPt9+ggPYUqy9AdK.iKsgi4YMGaJwtUaR.gBq49mt1IgySSjWh.owpuW3nOlmfI1HW
g.AlpXKnIKjhqZsJ26.TKpBO6wyeW5rNQqN.rspAigWref5dG90l.ZdbX8Wxy1DrCH0WL.W75UalbMXMtWzcAB.HBR
sxsQDjomMgGqQ.WTT1ZhIVMoiZoxKK.laHTGw53hgH96u7V.9p659d26O37584vh.C29UA/7H4QAatE67.DCDsIX5V
2tLWlwUc.SW4zHk6QxbdXMR9e.+l+c7PzK4RXn4o8m.wWxEYWKt1kOnEJgn.zgpN+o5cKo2BLmLe.UcVgyFtA/58/2
1q3.gKaiPryiWP4YAy7o.VNv72W7pRhUtcIWa.tH4BUsy8OUHeVSdZ.GpaFVwoGVjzTyYdl.Otv2BdYmuZ7WSFRO.4
AjUpAUNfVURcQgx.fRkSiz1ieCjYKcZg.r58hGIO95F70wnSD.2L53NfeGybOuNx89.f/YdaAlMaBUpwflS.5w4LIV
GOe49CTcZB.OlleoTS08+UPL4nC.2e1yR/axE8NsQMxL.dmYgfCfpjjhgdopg.laUZainYG6Uj2oAK.ZStrb/YSKyV
KV25s.WSu3r2VPP63e3Za9.naq9/Qr5wVuF4/ff.46m+xy0YULDF+cS2.VwDv3ttczWL1XtfK.5Tf8PlEeR/bdzlyU
.Mhv+PfWLXL1bdVcm.C4vK21m1zaAX4SGV.AbOlZLHKQhvIxsBl.dR5nC9/c3NT4GECI.27laAuYnO+yJu1ur.P6vV
c/uHl2eP2Y9N.NqRRTXucWjfjzcrN.KCrl9qIOzwewBZQO.3ZMtuGFswWMM+D5s.wY0iHaqN+xONG51o.rEVovfTjI
XUBYWIw.2y7CoXsTJb5viimS.NlEOiceZo955nsw9.o8py1KV8Rm8SqZIQ.enFAE/TrIZUltDAl.zKed2geb3TaaqA
xX.earIwOFf/tbqISGs.117A0XrwwtCfj2b/.hOMaXnMBtge079RP.J9GICbCSPvgwGG9B.VaI7Iy+ZXEVePEId.qj
zNE8eQZOu7xXCg.PAzvmunH2Q+kQLkH.NQqNyFR2q3kpVUeu.Rl4NjQvwmw24Ddmk.wxbjwIw1YL5WlLiS.P4Kphyu
3zYzWJtif.Ev8LLApsWkqOj447.sFDJPCCv4mA8SdF5.AZYlGU2PYJqwR1Nf.MaX6WcVb8Ucr3Wm3.S0UcKTfBbVLb
p17N.SGg+9lpNt8VW+l4j.QC/g0jcwtkxZaUCF.oYH5KPRpT9X8NjXK.UZ9kjXZRWwc8yh+U.aKX+cArju2g0emhW.
r1AlBWsTe6qd+OEY.hr9D6qevtkkdWIzT.Vw6nFhlmQRuZ6FHu.8m/riLdKtW3YbJa4.M7x0XaqnhcaXkxzx.CGRIE
EPHisD3qlTW.lRM/XS502woltXzn.u/StK6opeaasdFJ9.LKKcavGtMsDAphzE.t9xlmreyrZEl/r1e.e/7znjKq5L
WI3CNq.ho0dKgJ1RfcX+spT.GgWzTYPhTmbwbAxq.7MWMkehBAcXZsK2s.J7FogHsSa+su34jF.R6+Vg136sVplFNX
j.veeLWBYj58qIH2pA.KDC05LSIEgabnLAa.uTU9gxm7khmg5F2Y.7jGPwFnEpZtXEVOk.sJSlod38SI7w9Ys/.qXK
EbQtKpBOubH/x.J0FHQ+9q5qNWGxGc.sONUkO1Ov90X2+Gz.H/47ozNQISAEcSX5.+ML9d7D4yHrUtQTZ.gqTy5eXz
qln8W/UB.bJywRIsXfzJ9rLFv.L1/8eSlm62SWgU1O.xzJhoRV2CTpSBS0G.JVwfYFEAVEh/Co8F.SVPuGfygpqI5F
0jc.ZmNm05QlAZaxuQl5.ue50nCu5t79bd7/o.2pgNxKIXLrLNUTze.8XZEZ2owTq7/ezVn.jEgfulM02ieq7y9G.B
TdSc3XEHoA/KA64.t2Tvv5/UV4A1ByvV.a2YLm8SNopHcxbxX.dkChU7Q/Cjyxwxje.APMFZ5jas2X/iw13.AZMu+Z
5kozAoEquz.Med/DxRkLWfgJL0X.NsB9RqEk2ZJbQa4b.WzZxqsCq0S6dlW0W.rF9ZMmn90TQnduah.xGXNVQzdeu0
jIyB6.z3L5V00hJ5EGXChV.oBKiqcbY6d1oAmqG.w8vjxraC8bZOVzZG.GcHCXfnxBGSsGYyX.L/6DebnvZ+x+Ro3d
.NBKG+ZGwECVSgeWm.oSFEuGG2T04u++/b.g6O3gJCGg8/jDy7D.H6uQqhz7LgOhHPm1.duVNnTXugzSaIgh9.TbHv
qGCVQ3R+3daf.YljKIXq8Gk8xbgCe.nmfKNvt9ePpePG39.q9s6GrSOL4/bPfgC.EDs0PBlEsRycD5UL.rFOqMknH9
Kz6StRE.ngId1N8eGmVxgwif.lfZZDQ8YQELqhduc.zWgLFQnBbdUsfJXx.jtWSqWahMZupF4/9.9BIOJgwY3TYiTC
+R.ZaPPVy4HbpgjhnYy.GqahlvY7unocAPYP.lrMAlcfCIxWwO8E4.QwIPgjAFKezopM1D.SL6fky4dBMsEoIZS.Wy
R1GI4+EObOUVZl.mL0c0XgLRid4X+am.pNxsM+kcWjKBQ4Mk.1AOThcTI9A2ZpA64.xQtSOTwl16tSNmiu.KFDUYyk
VuDdGbVWa.ABX+zyKpcfcIxmN9.QPXRWed1+w1sxcFb.I8QYWzGjn3utk7Pm.8eXrk+abfMla7CM/.xmKdefQxyRfL
G/1o.dHNxhdWBzoAT+mzN.qiIA/Lzb6v3W7p/1.LhGFaBle76OGQFCa.D74/OD47H+QLq3Eb.ZeFQXlH20o9F28ed.
/uWr5tG78y6DtjnP.MLm88obT5aL2RxJh.RPug2XvTQhrIqLZZ.3KQl0PbZ+w5dGVvh.DIUpaTHdCm5maDcW.aHeJD
tj6zy9rdfRP.rvP3p83+O+393sFB.be/gGbov67HhuR70.EHHAqUHv98vj1knz.d17sAFDybevo3WW7.M4B1a57gw/
puqXza./Nfl62b7RLW4x2AK.RwsI7CL6/9eK87JG./2PaDvqfUxWttrp9.WV8cZwXequbLjMeq.+dLutZpt4ZpxDLW
5.79DEH0yj2EA8gvPw.SE2M+ZWK9wBGPBPb.3b4aeFW+fQcAaL8x.VsqRL7u91m+X7Kyl.q2m87LRax7BVm1q/.TKc
kCrS6l+3jf+lN.78p38oS+PGoCZM2W.0a3rctCCf5BjzXQL.A+aRKZdYTmpP7FZH.vqEeEuUviIMZ66/S.iZwoh755
MlZ2TRbn.7XwoU5bzmGpFefzn.1i183NNTdzQib982.5vNGkmxVMXtIMmYS.iBatQ1tSLnqkORpl.g9MztMn9zZstf
T6E.TeLVDWdUNTV0iHVP.ojHyLmqSC+hym4Zv.PX8GU/a+vLpNKVt3.sPds7+XL3Y18rLGR.nIP1dcDlIsZpYpnV.+
itpoICaTAl9HegK.Ojk6q4ouhWNUCGIc.nrzPAb452N1d37tq.CGWxXNYAPoW1K1Dk.Rp13FdZS6aDegnNx.X4vFfu
1gprI/dwpl.cSE8FDb2k+Us1RIg.UNRJMsDJN7jx1JRq.OfZukM1F3TLrpJpB.EjYwdHcXZXHUQ4mq.+UwKvNgD8ik
w8Xgm.Kld4iOTMbK2qB1I6.P1KFt21A6zM0ZOIJ.KNRXJGzIhafjv2L9.WG0DI/oeiAqtLwsf.hXBGztpdtXGDhe5P
.DD83dDM3/YiLKTe0.WLDxN0XKzOIyWfHb.UbCqhWcv0Ow0Mg0f.9E1E48B/1QIANkTa.R8DFAuyxyLFbVkqG.Y0dp
1Cb4BgsnX0ED.Q87kYHWa1rtRB1IR.xTL3F++MCs9rRqpj.wEOz/ogG1gvfCou2.6chM0XsF6aV9+mh1.79IlFjss0
TeYeNpo.tBPkGs5iGpxSgVIa.ystgb/6bR9C3cvHz.SdUYwqk39V0qdJ7H.MzWCiRZBsNC+L/Xn.N9qPBGjNnDIqLK
WB.Y9CIpY5uYsTlr6zS.HTCj5YoJC4AgZmTJ.PlzcVH8tf53cNcpf.F3dOnpqZbaqC+oxp.AOrkNgEOevYGEOrG.u7
VyGmUWGinDDHv0.p3sM1CcIPSH3Bl+I.w+Mtd3Yd4vKgu9fe.PJjdsjj3NeGGefek./I65rLUx1ubaGwLe.BV7C7OJ
SbEKexVap.A8j9Nlqsfw+tiVk4.mU1sDrQfxVJL/OtX.9PjC2QbUn4SFSiKU.Tn3AiiF5agycP7zL.t7mptxVdkALe
Q0OC.X00AikkqsYK2Iyaf.iekwoCzLms/NKtft.cOR/Uc2zhASsXsBe.FjFi2ZGrAL67HMr2.RguaYxQEJyu2Dr9r.
TOzfFxe7IYbQ+eu4.McwFwubZYJ1ymESi.5yfR7DOnjDrzg4lr.siFV8uFG0X1igLLS.nW05PRhzJlrxOExY.cCKKc
3xOeP6oIa1b.L5M40eQMFLOhdcys.+jDA40j1eeHvWrvL.+xpE7OBZCXyG9zr8.UTh9dYsJNShB0ZlP.7dAZ32zz7c
Y3Wj7D.EnKnwIuzH+ObHJNo.xL9jaRr5zpRH8v+2.+HfF/3ICgIKi4cPB.mgZwFLcLIyJzRhfr.pP2ayMYKOszxVPf
t.o6jdDPJTYwGiWQ76.GdY/P98HgtIcAYrA.g2VIe08qbInTZdg2.V/nBSQ9yle+T+IDx.BsM66gHFjz35g8JF.DXU
VVhSOWKg7+aod.UMzQ2iwYlDYwI5LR.0nXhfL+t6z1r1yuQ.dnMQ/Cfn/KBJ6vSs.QodEQ+1FJkSoxkLv.DTxnSXUl
pv+teJ3T.AMB584qaAOzRwxn7.QY6yZg40dAJIMpIx.Z1aaI2+BTgobZ1FB.9mWZsAPsfKEYC+bP.b7DGd6uSaNKBj
ZfB.iCXSlFzeG3iU1bGM.6axBvnn77uS08bH/.OyDA6cejZRzDeHG0.cTQDsvWRe+EmHwfD.RbD42MUs3j5aRz/K.5
pOPtFOT0y4z98VO.wtTTWZFeAzwfi1WC.1xqRHgrAwyz8OL0l.Zn2RfQf/xUH7sT3H.TrWmSqzwHsQIbsAY.usJMUx
0mLBUDqyrZ.PQkGRlEA7vIE3VB4.qtaMJv0kk5+BodrT.w6wkoLPrgk+/zPHo.Um5A6DCBgWFWvq3k.eDJcEM0jXcn
oNM1n.fwHTrMhFyWfQYPOg.ggYD31p1yDerM8p/.MO9/ACZ0nQ4il/nk.06R4QrKrMBhWUdxd.AKo820Abgl1XslRh
.m/W3sUYEBJWpC22I.1FIGHSr9X6AZ/Yeh.dgZjiWEqLNR3Z/my.JI1gWgo+VqVoljCv.o8yxd8MjQiwq0qyV.2O15
N/eyRIhUrdhF.Tt0pDgU5hr8EXr6O.oznFTKOCUqViTe5Y.zlDVRg41MQDKFKjb.1WBGiiwEFMcLKAPj.fWkJSgFsX
d8XVbBz.DMXx0yymbGQ7UtEJ.bGCCsDAs1x/JxJGp.PQ/QgwaeHfOv5jCq.G05iLfUznP5yqLmB.p3qw4G5yO9ezZT
IZ.wYFVKGpZCRRHT7fd.HURtNF3ahKPyVUZ0.l+Iw0EvMAeJT2an2.xhdyPLUucs7oQzOO.vVv0NPQReFD2qmqo.dp
nJ9MOrIOWjoTdq.DKJzGND+HhTfzvGZ.YtRYEwberQi762dv.Zo460yoMkY3twzLA.1lmNjcZZKYJA6N9g.2WpNKAc
q1Zy6q/Vl.OFuO/BEyAT28YCUR.gP5wcVH22dujYBRL.XfmPYpaEvx0BB5Hs.HLWPexgLk0YkieKU.ZrqfL2Y0iSJj
MWLa.PPGGcQQILvhtNyu5.MhjRnEcAAp2V1TKO.hSmLd7GOMONNi2WL.bJIyYS1rUeSq3dnS.GOoF1YnbktVy4Zy+.
39A2Zx0E02+vSnvL.qGU+9+3+nt5QsOgs.50QxHWr3iGmoslRQ.IbJTNgSRtUzg/q6W.YkY8+vKafwBakxmp.7GNaT
94AnA7uFZJC.rZQ2PupJR5jpEUfK.ytKhqEI+PGLsICv+.lFQq7hVdSiyY70Hj.uRTWAFf6ods/WsJJ.Pme8xcWvXw
k18cmm.fyEtlmAMu9RttmWO.wYeUwMo2/zLU8rSt.bWyCDaA89+Mxr5TF.1+AzRVbWbM6CziqK.JWfSLNq1g8/Mkk0
P.EVHsg1u/wIzAAJd6.7jAWY1gze9GwBAA8.aEkYZM859o75ZxhD.KOhdjlA2bDWMlzk9.UPAStBK9yKOY+h1Z.wci
6yYHRABdvxJIU.kHaKNs1yJUeuZTXX.9lLvAoHvFJhRFch8.bRxEzUsUeCrjzrVL.Hngpd+aTZ3s/P/v5.+Yu9nw+q
JiO52Rwy.hNWxeSXQpkyV8GIx.u3WVu57mScSU9Lpp.Ep+gvQOeXUXRDE6M.EEOa3iVaoVhYVNS5.XewTJupnQyL44
9yi.m+5w1MCGsahQeORk.F/+xMtOamgBjAIda.96aR4IQ4H9B1nXmu.X5BOFHrTFOdg8Wvf.rdZsyMVWjS8jh2TA.Q
rG+8sWhllixKnd/.AewPtQVQoWq0IvXa.MSZgyDClxwQa5x06.Z4NWg7TDnCP0Nnk1.A6GUxEuM6GuevG/+.znLVxs
HIJ016pxd9.V+MtvffJEk4m/wuG.Fhq8xg5G1jHuhJpM.+X5Jogav6pJB7F1f.B0MSxcGYWplBxroG.UYho/rCkonx
fqwTP.nFkULdBbF97sveDG.6JdVEiSk08Lg0Suc.gT/K9QI8EU1TQvAG.vkrv9VH95/rLnVkQ.Tl36vLpNjt8eAYF5
./sJ9/hJ/geRZ4f6s.O9yZtXGwX93mTROa.W7bCGl1Ie+OOkTAb.2sFBCz/QhgrUKB5x.8+SERCkI9YRnTGQZ.5KEZ
fMN8/OmNgiRa.plcYoQNSLpsktPnq.5OzoXetYd3j/gaFp.GOEVhtQ8SlukDruc.BXTre88NOoUOvEKD.6tI1eGG8E
6uyl6Nw./CRm46TDVO7Bjcae.e+2/uG5cw2f1P9jL.tT/cbTTc9YVZjaqc.Jwh0zBzKerYz2YZe.grvweWEzHLXD69
hT.g64Lnwfm1qywjv58./rNwvd6pP6dPXuzV.6s/Zgz0GK3zwUiuy.t/eMt/GM/jQhuLO/.51SNZMiccmyWUFWf.Az
2eVAPYsoolrtcI.iiTIRh2/g6PuM2Zd.x+1fwTg+TFkNW2UH.sRmxG04TjBfD5Fe4.5xNjl+LlI7BdYHdI.T+EcsdL
TgQuHdPdd.38XOB0ddJ0/OPkmi.6zLPPHqXocB5lwVk.cJLlimhkGdPgyusW.oXW9LboDhIyf2xUb.0dB7T/D8+HtO
EFrX.22KoT10gEH3dA4qG.B8/YPRBwJP/9wDjY./1vA4dB+TU8Jk178.zaBBevnokMnBQkxK.UORN6eumDMZejQVi.
JVQn4t4g96AHYOnx.VvoVuZyAQ7XBcIEE.m0l/BkUzqLZGJjnv.tRmN1HqgJJJXNukj.AyfGh8HauxhNJs9b.pCjA2
/iLFGkk4xXa.XSCRLKQN+XPGqyBv.gBQ0kQzCA/Di9/4j.EciHkEPlTkVpCUyB.nnv7+z/v2uiJiWCV.opNXLcDGSI
UWAXpa.cWDjAYVTAcaOAvdg.nx5OD4MvEAAYD04z.+XvgXAhC03iylrTf.F5gCYTVoajyqBOi9.thjXxEsRSK/w1HT
q.Ly+kGUIW115GTDOo.29HZSKh+oV7lFwHz.griV626ZvoaXTlYl.sKBXKYl7k/RatA4q.czgcczUjXR9osSbc.G+G
6Yrar8e3b8e7e.+FeEh3L1NRzkINxU.WL/TxWZBYHPEFY/v.iofCZsK5SsTKjCTG.pTUqrDFiC4S4+rDN./zjMmZX3
WENci7cz.lROe//wNJFY7NTck.C+VRmECVEy/c7Nx9.CKAfhfH7RlBTLvD+.AJXQ2ZjKmgjePjrF.keB5tbyaobTO7
5R4.GDCxuUeDJR/btx9X.j4iOOgfGtAk76PBF.0zWZ6o/Kn34csWcz.35s+EDsfgfcuPsU1.dchmezGr00RlYcmq.x
XytcdbNd4P2a1K5.Nq+aq5G3Xnjr0YwI.T3kKlQJtJbyHfb6D.SjJ+yWrwZxBOxYV+.Wb9ZpaLmB+Jj6nfz.el1zDN
QPhLNtptf6.WdxeCHfpBVONM79a.lsDzFJmKZ1oauoyX.SDpcFN66g3fG+cAM.QL+Z23fKXkxNZlC7.9sofByGPSqh
oQ+Kj.oVZ4/kcznUVT2oAX.15rJbTh87wUpLNxo.5tfw61noV9QMtknW.24lyKhHNVsSinulI.WniZIh+HF1eVrZ92
.J2L6MFTFmH+NXlqo.8V3CWhFN18R1qBjB.u/xqsTuG7B7ufKHs.4VdVuxcQX33qgl1R.611lq2twmtYAecAp.ZJeW
ITVvUdJSKX8N.FnRT4H7QDEyWwJWS.8Aa8x51dhb5M4sIY.YacSbcqqskO6XY+u.x+cxSshGWBuFBIUB.KS8xiEwEq
U2crP3+.u98YJq+dNnMYyRyC.weLzMy2nIH2WUJqQ.ezqJblwfs7Bk36Ba.Ifsse4/OIXmeLSJv.1cEEF9mX6q4yHd
Kf.nGy5JQU/lPIXnzQ3.1uqqzJ7sQrSKAov7.RwTL4HwKnWrmVjS8.7AyzomUaGBb6f6sg.4DMemMvvN1vpFCxJ.xy
Vxg0S68px6oTem.1pxac8kuxovCGs2E.0/OHUTxiV5Bf1lpU.D4IvT+Gkgzrarbzl.y+w15HdVm8ei9FDk.IeUZd1u
2iBU1Nw40.4hTfQAZw0p3SI/0m.6opVcLXEm68kHPkY.YUEhVHT6KifionYR.AXD8eJkYDNvJpx7d.rB1fLIy64ago
MD4X.k3SEO9ttjSnz8vVv.InM+ze8qk8d8MJOj.XBg8Ak+YcqjM0fwJ.SvXkv7RmmBhfylBD.2KotThCh302In0ku.
12X0/R4XIbIxf+td.iMHiATchBot7xf9B.8eJrDy35dAvxkt6A.K6/u1eOzshl9tAuu.M69qb72k9SXIeAFx.lilbF
hncSvWX/Avk.yJCuQkOVA8pKKu7V.PqmVtwF/85W/+maQ.QDgsAqG68Fi6g3we.ckupuN5YvxV5TbJ7.rMwzmn8eSv
dzdATB.3hYZPxDjEmWzlw3c.Wqn802r2Os1u94Jo.ExkF8g7pCs/7xm4a.pD4e1ZpjYUpbYbKE.o+hxwcGx7vMw542
u.Y6rIAZV3p9FACLvW.6bE7hC2uNCwr3oMh.ac1a0V/R5srGcpy2.THKVSxyyYgndmM2K.fA48nr3PuO4lByFE.Mhu
EHjqPFWP7w5t5.XBTOYxKGt4Uyfoy2.cnTSanbOoZVTf36F.OSMn6n5zmTfXpGgs.c6gZKZd1wFswP8Zs.hjJEtmw0
q0Z5LSnN.lGL9R12J0CD/bHbe.NDtk4i0Awrqxjt4N.Ycm1OvdgcoT7UtVF.m4k/gVUZezw3Lr1H.2b+KgHn00DeGJ
J6H.14GyFRLrTvOZsxyT.IJCFY7+W3VdWv7Wq.cUWkjB3JetMrfYVa.wh69acSP3VYIQrvf.+kxDQvrREjZQe4Qk.5
TrwY9KNbvy4P/Fn.sxoSfXq1JVf+fJWr.f7deu4OocXjvj0Pr.EZW1jKt6XDd3F4LI.L0kr6Akxn7JVPmKq.IgSFK7
IB0rJdf+6F.AH5YncRPAw8Eya9m.QsC7hF7bzrkTeK0l.EbxLnAfPTbuz5WYS.UCEcc+zoi6onVstm.bysoZGaUXF2
Ip5Is.FSVf0zJwFrg0skAN.PVPnJjRYEgtW8QJa.oxetXM+8sXZx+TaZ.Y7rXFO8jvg7GS3ov.Dl6XY6SivysZcjds
.cC3hmcUtH8uojAHw.64OWX9i5sL9Dw6Bz.kQUCncN7IJsXRGTJ.pZv+szcLRsRIHFTd.JuzO2wz6GFPRSPjM.B0EA
KDlg3Sghet5K.o/QwfyIpaHTf6rkU.81PNMrvlbreoApt/.vsK5XoF5EatKmITZ.uRC5kM2nmrxsJHPq.vl/VIiZwz
rfInha1.KDNI0bu2VYv5zFJ6.y7a3UlAv6EikhDaG.XkPs94IweeffViyp.pJ2q1mn+reyUpfBx.VOeUWOj9Y1JpkU
NV.n6iRbFqbovk8N7lM.Tpo7k0ogrpiRJ0/R.Bg57hykk8fUMrzcz.H42VKbpoJ1HVJhMY.td3UQOz8XjtFEQcd.WT
hvb81il3PvN7Gs.oJYtykGrWC1Qclgy.6Gm1rFt/fMMZ+Uwi.LMuUxzcrFmMgmZiR.f+1h7keWfuA6SIIp.0udwCcz
O8j9I1X4k.XS9hAg/aya9oDhny.hP6g5ii8Fkbetx6z.ND8cn9AkYcnah0GC.yF3qtt4MSDLpaqhd.FEEnM2zhd1s4
qS78.aFwogn7ICQNtrKrJ.4Vo5zKKHXRUlzhOb.fgO9xOr58HYebUqs.vRWz4h3aJiZixPVF.H/gxu8JG58y9G2+W.
XeodvI6W8eyaIKwd.MCI78WE2BxQemJb9.ISrkQJgJV8HTAP6n.HQN8jpmNYCgi8vuu.eT44c2G/n3U6sMMv.CLtDS
eAxDPE/z0gw.ei/gRkPpbfmeswDS.8SRb0CK0WVNI27XH.ZplDtUa20edQXVZc.h+wbIbo+qQJU12ZT.KsQebVhwUF
qwyBTW.UeeNMnY4Xv4RSOt2.9y3a8LrdO23BqgZm.8MdYHQCnzJPZ/oGz.A16scDtg/aLjSleB.5JKGrsJ/Q6bIpKP
f.VKzgLCHmp8c7Xax2.gqqTScKcTWd/30TM.1o3b1VgYriQoGk+1.BnP/j+xpY8Rn78Qo.uaxMh/kD4RYQQAXU.R1H
caugL75RWJ+3l.NzJUrXwFzPesd2Fe.9267R0i08r2ImkUF.xczMS5t9eeXmYBvy.vEP3o9CXaZd9VwJM.p3AIq49E
xsg0Wc3s.znQvacZjm93YdUc+.6ozQGvPJkblM8gZa.1w1EF7ysrV9bPbrS.vA6CwVZmFo1p0AwW.u4FtjBpIixHYo
pRn.S6e0+rChDHTJeGO6.AIclWmJPAsxtLwCT.KfQ+iqcwBJWS37z7.w8mW7/ksvAwGE468.eHS2TBfLNKs1WVeL.G
oSzWpRspU7U8W+Y.egpzrSTJYBIvS6WV.mLxvIbg5Gw92vZF1.h9kT4/iE5Zw2EmRn.B89S2e/b0zFJ0/Nf.xFlP+B
Ti4z1bqErk.Sk+q6qyIEW1M9DY8.Vx5PwBgwmQYdxzye.hWi+DIdLLUsczFEk.KDokpikS7/OplPGG.gt1fCPylYvA
Bfn36.dBWLZF1Ldqdnlg3y.VB5YmSaJ3aGmMgZv.dB2CR7kWczLeL9ZO.rQCur5amVcOrREwN.zGr87ERgYOccr+U0
.tJLwR9aiackRhde+.mlcuuVjop8mESApM.ApRFU8xPSM9UTON6.qKi3Q1jqMJmiUF10.k70aUE+20fO90W3e.wmTF
vF075qH5vb0Q.VAEQSeZvyWcA0rNd.bpzBTbaXxzrWNY0B.Z9OmWKhNC3f3Blh4.CtxzkPDFPdjdXY2M.vP0VmCjgD
3/HVOoC.MIDcgB6hC1SByGX7.WxGyL9ZLLtPqFcvm.5z5YTRvukxpK7+b+.+c8sTKSRFlZvv7pi.2ZiEzBcKqUnMqu
/u.1J/W917u1IuWy2Zy./I8upWIcmzkCuFwg.33hoZMX9i+D1BxxF./yK9zDyJ+994+Dpr.mIw9PW1NkHJu/9Bw.f8
qkFVHF2H3XFmUp.zRujlUMtga7bzKeG.U4Uz0lhW9JPSWLN/.1G6vP9rMJGIZ0e4+.5qmzzkm707rgxkUk.B4DiwXU
wRUPUX1xO.auhTMREs52ix2gtB.w+nfVD9UyeUzQDGN.FszrasnvJCSVcZQa.Q6huk3kEv2BBQBL5.Y5kWWctod6dn
nfYA.BTLNDsqk1UJrqCmx.oC+qvK1LN8SdcldT.7SJV8zoW26lx4iUp.zTc5gMrn6VCNVphI.v9XlSR2UCT8oE3pQ.
Zm6Bw+f5U3MDRujb.WLu1RtjCWniqPg7I.rTORrTOriFxf/lO+.xW0vXhYN9+6BPHBp.Yyjl5vDN5up7mKxD.oarmm
QhzFmvxofPK.QMakkaF/8/hryi7P.Ei1b11O9zaznaphw.IziIfcsrb/LIsPCp.z6b1kJKzwjIrTyha.YN3RxITO0b
SfCrhv.7FFV5S5adjhlzhNG.Z7VzBEf3F2YcafD+.LTcy8TKPeV4+1pmp.zgP9LFh/GBZbRDk6.0lVDcWGFsVR2/vS
p.HfjNk1ZvQJn8V2dH.Zz2h5jzkiAXPvWQW.1DRPnwptb0feBFq1.Yu5jaK2pcg0qnbSa.7zZXTm+4vMX3dG0A.Ls6
h0aAXLhVtBhZN.Ef/4MypZbnZEvKOJ.7+S4isiVXVN/2hy0.d7rng/P+DxoOJP7U.wzRe1jlupJlaZ/Uo.on6b66yL
5Ji1w7NC.Q8195M0wo8oK9dxm.otBd6Y5cB6E3mwl/.N+45WLorbf1aKq1J.Oa7fW565gtvZRt4h.e+O2G/uLGcrFz
qf4.U0gV2qFTNVOUl3iU.E/W2NG7q7vn/swxi.DFLqLcNmQv1f8FJo.Dzjq0gKz/atQvi6P.a3CcKr8M+2EXYR8a.l
7PbLsCWJbSLrxmt.oVvo0H7pu7iomd7R.nOlFu6DZuNdalmL3.WZc2uZcxexWtNPMY.bnHSvtMwGqiRfwqb.SRAmKa
AJCMLAUs38.q2ACSDhZzpY15twN.YhAGIB9FMzjMezx9.nA+MIjDgsE/K0WzE.Lyf99ssgi0LI5BWO.l/e4vHH9lZ8
EB7/i.jk/mtqvD2DF+wcLd.1wM1D9KjWy/MtAoH.N/MLZylSyNHbZudN.i1RO2r+1CMPQ6mYt.fZ/xsS1IDQywTwk1
.+iIkt5Sn49YFXjWo.P0V3Rnhq6eHYi6dv.Yu82A+mSZgDHDm04.Twi/tZnHkI+W02U4.blg6+d3HRB+WBgh1.UWpg
JKuz+nVjmfgx.apMb6NlwE8UjewUW.B9vY2cmV/3VFV+yJ.JG+oOJVtnnrJcoqb.lekfkKMnlWmUROEY.ny7DdDmFp
7CPqzRy.XbbCvggf0g0AehzQ.ZmjwwUogUgqwSzuj.N7g4v7AcO/TLUj65.YQGMzJ2FDkpuRh4u./A8A1FZBfPwyDr
Sk.7+dxwMm/KoF9Y7Ha.W93PjGX7kQHe8NrI.98Ouz4Sn57BA7fA6.yinKloFoVxSR6cIb.W9uaOo+VpteVsMtB.z0
M/dz3oMviwe5G5.T4VChg0kyCUAX9lU./aLIHbboJkTbKcH3.zXnvRHgiaJ6fq0i/.Rv4Fo6HxuirJOl9t.DWrswhN
Yslx+9fKC.rMyIbkmGLifOoG+t.u6/V3bPWVauQrftM.q7ufrXunE6cJE3Mn.hm/uh6b7b8/9c9f9.ufbRvRB+uuWJ
fl31.Vm2rKh7D0aUerjrd.6S/TSXeyyUEtElOt.8B9e5NyHF3nvYduY.qPswHMbLhHhIkUid.pROCsS02HRugtq5X.
xEQMOA5xTbFI9XWz.EjjnnOACBxMSQXT5.yEZBgKEMwrxkJ3AW./sY37uwW6EIPtrzD.+taFZCusbzN4JFNd.m973U
N1wYd/KO6lv.VbWO8m/1juq0p3i0.aC9yfv60vu6Urk/A.fJ4ZeglDxjMJF7RI.h0PAym39IR7/h4AO.xkOMSzgsLz
Mlm/0+.lLwRT23XUZuLIkvm.k2tLCDsldv4xQIj7.rtkEMDObPtlDVohN.86F3Q9l0FCgUbBNN.QFilrLj/Hdn0uSl
z.rbtaSpN3QGZjcg6V.3wzBzdhrTy/IOy04.SGNJ8Ea2YL6gwoa8.Jzq/yd7Evh8CZItD.X7nAZodLNvI1Tw1+.uCC
iRaNBacuJudCj.iUE3QeiKpyDlkh3S.bw3Ouy6aU9tHrX4N.+KLNKIYtcnSLR45u.Wcf7E/Viu4WhTGlI.nGXoqAJY
yY/Zw1BX.AtI4uLMD6gc4IMIw.AojnNAAekkx9okR/.YEE1x/DUT72Fnn21.unLMGcGKwWCu2fpE.ZDUiVuIPvdiDw
Xgz.qiKvzL1pQvYPyMhP.g+nqjsqsTX/UZuxp.qTzzkrQ589ntJPCA.m6Z8xMY6GqHgG97I.sH/Afiib1Ao7VMY2.o
m14M0uNR+/KyPiF.aVqFFWGdBfkSmK2I.Hp0b5csUtyyY5xrl.Q1grqKs33+YtyQZQ.ab1SsXIte+2Ffq+a.IIUGlN
QKZUGlkc57.AUoPi4fl/S90ychm.qsjKcR/KX6HsXUJ3.J/NPkzHVIPIy/YIY.KZ4ojv4bTo+Vwq4M.CzaFQNqqgq6
6RePb.bSNZKt4/f9dv9X8w.TSMjH3kjjar/UEjB.bTBjXD9+Vp8BVKtg.a0A5QjcMLKswTGwI.wGcQFM/zDEZLfmVr
.GU7D6CbcghWp3ms2.CrzSOlRUvZiY/iC0.3ZSUySNII3VM6SvI.2RpCn0e77KjZkje0.bWQ/t/imyFVXBJ7R.dG+Z
Ri4LgBlhMPBw.yhqq3U/N8k+MD2J4.hUmedibeVQDcinTe.nnnjoGFE5BfhzV1O.X3YSfPbJLBo3jOsW.PzlCy/pR0
2FDsU8O.d77d2yUuJljZXCt1.X+U5zy0gFOd5Dfgm.mnPnV384iUh0fY1l.FpggIMEEAejxDLh1.jW4abuuLP1ximo
Bu.NAuGt4QF4DCvbwSF.dVAAif/6iXbMb6nX.jUaoTufB/irzktEC.MEVO1paEnB3FQF3F./+iK+hXqc+XQxd5p.F0
g4MDgWsI4K68xZ.pCvY+Ub+firtB6u1.N1VtY7zxStV2wQGk./ao4hw75iRy8rG6k.FhZKawB/p3VC+oPm.4Ly/gUZ
5bTclFTcK.fDX1umYZBU202TbO.w6o6OuXdLOLclM2s.yHCUSiGZBopKbWIi.+HolD3fOBqTdgfme.nLSOpW4J092K
FtJc.hh3i0HNDCy53gCQ7.eZpcAch+3d1268/v.GuRrHQ/TazmBbRyo.BWzYOdVepHuJiEq+.d0Yof4aZwTjWAhmJ.
E5Rw6ISgWYskYwy1.2z7G4UJDX/fuyOkr.Om6t220aYFJrj7bJ.B8DLCd55iROgjdd4.kAlQo+fPQBarn77a.plfg3
fP0NUYkUkRl.BlJdJaPgqW8H4AgN.lMHVEhiOS7yRCr5c.QuEHgRPqPQycmC+I.jwsBCu3YAIqPvztA.9aGsBimA/o
HBFNQz.dyF2FfzAjbSZN/29.L0QvXDLNzz6jExOj.4spK7FXPr3W+cNat.8jkwurDKVQZSdKzm.8MHVrYj2uf6KAUM
N.IcTU1Ch2rFlVDXgr.B1OuaFOwDGnFKm+C.PcxNZYNGUcWCeDNN.evS+ONQ38jW35X4W.h4AK9C2QjbDFEw8Y.coF
QvIPM/QvEaR4N.0PKqJzXCuFKjeJVd.WFfVCXq7w2oibqyj.6I6eJgkWmw/NRtsr.KwebO1bYmiBeWGXN.XIqadWgB
I24ADWKj.7vL4xXwz29ZkPsWC.YHEmm7Wgay6BMUPd.f2Ygoglrp5T3KbMg.Q0VTHpimRgM3FzY3.WvNjce8eDlwMp
Xhb.Af0bq7EqztXqhyJJ.o+TmbaU2V6NkTRcz.ELmkSu1+KVszfLdI.1Cr4tW9MYbqvpzA9.YClMC5KpGjlNi3OZ.E
jXZ4vylFJ84Y46F.5XTwImN6VXBFYRvN.LCQxhR0XvA+qflMF.xUlSzTGVrN38ntfG.wDw4FWLp1ECuJm4G.ybSGeD
dZvgNSwQC5.1jGNTmf24upm/ZEK.2yawCKh2ZAo0aNWx.mGNX7BdJcKikL5VE.uG9Y19ts7IW8sHby.jVO1Oiu6JJU
hyBx0.qPSQYloy1idvo0A9.scnpxy/j3AGZngpy.ui69ap3qSqbKShAy.PmcSI/FJz/eSKMzq.V+0V76lrNaVC1H9x
.2HGle0MfgVN83i+X.waiI1uG7lWROFngQ.hbMT8ax0bCPp5+ft.Y2o+g/6rm8i+WiOC.SPnAwHgLmgh6J96R.TYv8
kei0saILbl7L.gs2uCbNxpI7Nrcl1.XV0zeBKNSQX1i+R5.Fd+t03SbK1QwFq6U.e76pIiUzREwCb4GG.d7vej+8om
s+B0iam./hG65EvhMo2W9iD0.b9wwGmEZVgX3L9u+.Lr8V+nsoFc3xKH9c.XeH2n9Uo5kf0ifa7.8JaJfy/NYqalAt
3i.NDlm4L2/BzFdnYsy.tblnnYfvr5ckOfde.mxOxUUo5EmOk7qvm.0bvzbkbJOQqTS1Sx.Lxe1P5A8ltRVNmqU.eQ
lnNXpTG0Sr1+68.aQ6aHbySOyDU1jz3.Q341Of665tKUcYdm.9mAqOIOyGnmiZeWN.vetgSkDAw7yi/mzp.0TDJcbK
EZZ368noq.vKKTBoSgecSfJoso.qdY269HwFmXrK28T.QF+FeJ51qTyhcZow.63/ADNHsQn5v9ava.nemiHmXV4J1T
ZCpc.7TIp5RvNaVJqXtcr.oNlVFFLk/TZdNOch.l4uRl1KOVEtmwO++.EImalcYV+F2azASz.9dHBVG0abF7q2/XY.
Fh+eXCY9OlZ02rEU.3s0kMtEma8RhWCN0.RMN0TIXma+6SxhoW.nkTF45F+ig90JKKm.6Hv7ApnkfnUb93AF.AqR9W
FZ9ay3pnrKi.4ve9zYCl1hyBSAJ/.+P3rACsUfYi8l16I.iXpuEKOiKrm+4mNd.XGbVgNnr5K7BqenX.04mtx9dki9
zR3Nv2.Ua5LOp517zCPuQI3.b4xREWYK5emROSHd.HgjeGSL3Fwa7fAah.4nUczd1/wnlpSTUa.pPy6FdpN1ZoPKEh
r.7eR4MlxYo883T8/B.rwbD5kQCCbfnJ36a.TdWxYQShGByrnnyH.0WUH9qvZ3wZxgflv.ZmBrdh3XxGdqV5oY.NDp
rL9gU1TUN/Nb5.YkveAMVwH33zNPsw.Q/5Cg+19ErVcKovD./TCA6pEWPHh753q2.TCaYjtZCSvJ+mZo/.HuwSxdrV
0GUTg+UJ.U84onot5/Uz9+ZU3.C2qF7i1Z9u6chpzM.0VlIcI/cYQ/dOJRX.R0agqtBbFzA7k+Wo.rG8U1HR/F4y8Z
Cbl.pqww8Xc4Y9iH91DH.DEtrBYIUSLAdEGA3.F6N+hD2IyQXgwHtC.YqGM8MhVDFsKBWJ5.QwTaAqlwjNoQMngL.B
9qbtySd+MQbpqjV.EiEnFGW+Qxgn9psL.wZQqoVK50++fav2x.91dB+DFMkjlTUpf7.xyAsaWVQr31ydtQ8.aXa7+E
oM6yPwgd7/.9zq5p9eJ1fJSHFFR.+NZunQBcpel8bgVV.ChKBelc+sgYSfxGM.iLoUXdn9viNhlaGX./P5Q/SaL9f0
sI2Vf.ZIZyvreZxHbT27ea.SeTo15hJSka+Qu36.D94AjfzJGkHEO8PE.UOT/zzXOnM5oWckB.pOedQ9O0va3yUtC/
.24QZ5g5VP6tc/7Nn.I9PT0uCIkdQNEG/s.xTxwi15NhJoPru/4.QeXXZ2vJR6ofndVN.4jFZxBKg8zlTnTvJ.aEq1
lK5DnkoB8A28.hAMTZFD8VoGViXh4.odOB7f5gQXWdgCmJ.MhyrYpA5ATPL0tAT.hHrOAiyXHjoA86rF.kSU/EqkqR
3uVOJWa.3TacQVB8PBHEgN95.wY6hcjLxtHDTPpzg.MJjb2lF8u0jxNFpM.bmv9t806zOwIpIsU.ry0uJ0BDPDTKVS
rY.QO2I+QK99ZJJ5YMO.MwEvjOwE8NWAnLy6.TVF45xOqVm06biTT.cn2+7DlVvNqUJ4fF.1fpMU4g69dqL589q.By
+AhrBsyuryXMqt.1nSjAg90uWTpjf+B.B+OhGMUTZPyBcTnE.lp948XBy+OX5sydQ.FQohLl1qLT2JksMb.xohAx1c
RzSXpfP3k.MKh8chrA64jvd44t.5iMceddwBCHyUxpM.13rqG6s292febCli.jSp8m66O+1AyZhkK.03Qz4edo6rvv
/Stk.c/DKAvc8DgiFl3vq.p5NoRLpn/QFxX+FE.2HS0m9b5kTy4XQB/.CAAAxo5eVrvzB7Nj.vfW9EcAODnnioDeC.
2xzjFcMIEe9LECU7.u7X9vRq9T0ZrFUq+.AlIx7HoAdrzra8AI.NKAf2du1Ou5rBAah.gyl/4fuMVN4OBl10.28EJc
+J2BDBd4fVu.BgtnqSgNfI6N3qhb.kOUy3qqzuXmSsl8q.puahlzQ+YQ0xcULd.nwd/uqjw9zEcDfNn.UzuipIqui/
waMMcx.8uGUyWOnpnEl/ENu.9cvFV5iBXOxuv4Uf.I4YHMHp10Z+IupDE.rlgQW2PIoi28wi20.klAWJnXAy4wa4qz
d.UBo8CcIpDSQnRSbM.tST7W81hwhonBTtT.uPl7LGL6oO4vzuVa.sYtxZ++gOrdekvEs.umI5dBlRfVxzJh6s.7qN
+oEHgI7to8QVa.Q88k2BdyV5jBmyIu.sqJun5GE6QmKnNXH.Hx+maXeMWzX5KBIy.8+YeTcykOaevcUuX.aaQyrura
L2kQV/7r.BoEsJxuTxZhq4bCG.MGVZVEjUUDekF0Jw.XXbZqmq6KxXktRUg.wist2QIWrBo7u7Xo.0af6vUIsoZkYu
r0p.p9zl11NYKL9wMVHH.MkuJtlkd7cDAKxce.psgx82TBobKiT10B.z2LXObsjBBeFCKta.8Vm6MTlb/RZO9Krl.0
i8/Xnggl8g19sSw.8+JikIRbk4u7pGig.q59ZfPQlpjS77A+a.vcFqSKtrI+jqIPjW.rE0/HaG8ylPcoe9I.P+s4sr
YBP46LGriE.dxs00ouAZPq46oAi.9U3KUuYeyu4+e3nw.4vnu6iqYeVXC9Jjf.+8YvXl7TGSt0DCzy.LWZk36VHgn0
Tilxf.I9hrcuPaya2xH9k1.Esb773cYvIDDYKCH.23Jx+EkmarLy71bv.jGD6RmI5Eb7reWBE.Axs3+eRHuYhmMzyv
.ach6fW9Xi1mnOsNO.6+Sy12oe/67s8WV6.S5G6VxI9bEcgXFDd.G3tEvQGOAcuqteZo.xMlxBZqv0ui7OG2m.orYo
WSrxfM6qLsvC.LJpeGeXOUh6VAcsW.CTWnU1uS0RYRPaNG.AfCMVy3pge+OY4kC.L/JfXh02/43+zNmw.8HtE0Gtx8
me99pt2.p3mSyY4qVzAbHJ9b.ccMpQYXNc58BjwfB.b+je+bjOnJpOFQ09.k+XVkuYbo2K3xWP3.E9DYD193AVjJBV
ei.HrKQJbZRDjFyyfJh.EW0cs7YNmG5zEFT5.3T7UL+Ou2PVHh65U.DTZ7Hem+awu/BrIK.nU/U5kQWkxFMHgDN.d7
aR3MLRGi8Ibb5a.wuOj02NC7SjAMdJ/.ZqjegF4ysc60OUpf.2npGRuDS5xl6w4ZD.9YkLoT4B8i2NLnYl.I6kcpfH
s6RHPFsf8.sFQeWU4bisFYSBkO.ctvUcQput1670b/r.Zrdc5fmom37lxl+/.+e0eSf9XKMCNR6+i.dzKZ5NmBCLto
kkPT.xJ94mNCZbeAaeePh.tVRsl0y9BcpS3h8e.501tm0H3vbpjkq6p.1qc302t35zUU+IUr.YcNcre8ow76EA/AV.
3pxOVTBPyLFUa+LG.RGUE08tkVJuV39pN.lubzh+/Ar9DMapri.jangq3qmtQ7TlEiz.Eh1+Nu0Kq3fP/YYL.Rlvzv
wBXBm8bvPXK.wpt6gApofUuB8G5l.tRBb7DLZAIVKglp/.pRrGBJdGwkE+3geZ.OjZxi2NTR5MFfsvZ.K4yJKgW2NF
bQeABE.X8E6KnU3zJ+my0sV.6V6j9+bYzai2puB+.iOGCVfx24wVO8EGW.C66aH58/zFyB/Spb.xft25/K3Vu9e9go
x.gFdrzRaiZG+1IYFP.xmZLEN38veaEA4mu.mglBRzibKYHO2rAm.1Jys3YByQRmzBFAX.qviZI9cIa54sR95E.6Sa
rxZaE0t33I9M/.G6rGvi7Y4i7kerbv.Jzlm1WTYKec2V6nA.sBhaK95Z1RTc7GFo.vri2Y00VQ/ElLhxl.BhNK0ezW
kqIGs1ot.U7W1aihZTZZZU8u1.QHiuBUozKyKc0IhL.LOojq7q6h/6KQ8tQ.XkkAA0xWgdjQXxk6.qNG0UPGk6irVV
abu.SsUVr29oreinvrY0.11ux0iuUV7ySobna.VH0lOtR1V7xD1GCt.6C38HMRRiJfUtr4A.rQGAHB+ddi/fdM8v.X
52dDfqDXrOLQQCa.EkzbYptpwLCCOHoN.HU+xUgxvmCiQjr4b.KavvAi3rBchCJDD4.5nQSxI/fmSlrv+1Z.In34h6
XAafbbsKlO.Wv1mu9Dcl2nFasTk.H8FC3dcUucIYeY/2.lFGUjoTzXxtWltH9.rLImh2waRqXlhCAy.8526pp76NNe
p490W.lYVIRc9RgalNnsI/.z6tbWjK8zlmHlt2y.5ye0+NuuyNC6vd40.Lu2dei4VlruoL6yQ.LBm5O0AzI3GbyzTq
.B3/6eWTrCokBlSo7.pItG2j410lZ6yxAE.PmJ4rFYbm963YJhJ.zY/rkrEmuXLRUwmw.li7eT6D1XB8Z22um.j6E/
JfwNIznbBNVf.1LB57y6kNdfoggpS.Twhjv4gpsGzcRZF1.mHUxgqZilHtQDYYU.VTPxbR47aIieFnuP.uDn73sn7z
I5eoXoO.iQVeYoGZDWMQC/yY.K8gMlSfxpkt5PDQ2.3P/3Iz+WjQf4/7+g.MG6QEyUBAA==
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

try {
    $fwd = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $tmp)
    if ($ProxyInput)       { $fwd += @("-ProxyInput", $ProxyInput) }
    if ($ForceReconfigure) { $fwd += "-ForceReconfigure" }
    if ($NewNode)          { $fwd += "-NewNode" }
    if ($NoKillSwitch)     { $fwd += "-NoKillSwitch" }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
