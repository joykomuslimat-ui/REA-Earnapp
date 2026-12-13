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
H4sIAAAAAAACCu29./1/bONI4/jt/herN.LcmWBAJtt5s+7DaF.tM2VL3mRsN29wsOa.xBA3JsnZMZRr+d8/.MyPJk
mw5cSjdvc/z.3u5dC7YljaTRaL7P.d0fev2M/9CJWPYrH.zag5uPLHfjQL3dkk.XPmObT/oH+iQtdxw.3JxO2Xt/PJ
jcROx1.HASse7jzrvuU9eLx.2AvYY3Z4ceH3fTdI.vnrljgc3/mA2ZK3x.pT/2WPl6s4LdVc0O.jg/YjHdShn83o0l
/.FEF/0A30LRu4flDt.B5PIGygoYA1uXOjo.nR8E1e6NP+sPWbnd.uX4CreGfZ2vsaLez.vtc8YJF74YmeMmDK.yZU
9+MGdTmveJw86.CGJYVXfmn4292Vk8.HbgzLzy78cdn4rOz./uSKuoROf2ZvvHGM.U4wGoyp8VK3Vauz4.uL27xg7H
Ab74nsbx.x5fMjeTQjwRE05k/.GQNEzXg2qe754xEb.wNT6s+CWzSYJfG6/.P4nHM3btu2zixrNh.NfQuAAuG1dlk5
I3Z.OtuZTEa+x2Eq1zc2./kHfuv2Zf+3J1Z6G.k0+3a4w3GXvXXgiL.cw2rCiMN/GgkVmkP.m9C3LKKFJcjHtzP/.y
sNeG/xltT90x5fe.wyPd1A3dq/IKzuQD.YDaMflrq4Ijt8TSe.sW3mOGvmW7FMPZqY.5T0s7nDfmw0nA9vb.Xe/a73
sHLsxOf0tT.Py29noR978jrT8YX./mUceqnXB97NwWSQ.eTpBvORouVJZWSm1.wnASNvu42R3YOi/0.xn0abmcynvn
j2HNW.cI6XsKeR9gH8gW+6.fuCNASPUtx8OvFmt.64UIeGfij2f77ti9.9MLTRqPr9ePQn91C.b7NJfxJAB+Jr83nv
.durB570gqm+urFzE.YwKO7R2+KZeuKox9.Zu/hc6/6dhLNmPPh.h1NWunJYFZbDuwwB.GQc7k2ASst+9IJjc.sDvV
w+E73kG6h8c5.PbwJPdg1rYP3zaMD.6iLVwaPCILSOjqyT.+C2nhyNv8ILNhiH0.UrrSO3p7xPgfo6Oy.s+2wH9izz
Uq2q51b.FyezMgtvoZF/wcol.bFM7brMq0EQmf6sd.uTfHbZzjTgBUhXd8.B//1XSRln+9W3h6t.6MADJYZ1aXY67H
37.YPfwfRfo1OvjvT15.uDtHh7/9ztoH3V5z.b691RATXscOX6jeh.ioKAsS+c5O5wkqtT.2C8anWp22pb+d91w.9C
Z0b9PgO3AIXjW7.Lb6ciPiNE0J492rX.nbkn8gjTZQCH4VX7.gCXfUsuTc38MLwBB.u6kXweQygjc7r9+c.vW7vtbQ
3RKhqeHbh.PdLks9dGyzj2B7XZ.pxm8Peh297V+2wcn.4yi6wgsBXvY2u8x8.mdxW4gvYFLzMtC9g.JeGj2iDA6XRb
vePO.Weu3VvJaXCXVyJvF.U9FJp0ufiE688XWj.exvNvKujyWR2wn/c.2jwRN0hncuOF3SEg./8l1vbZxMsXfI/xd.
An18cHbQ3OfrodZ3.A169fn/25ujwuKO/.UhQL9yqeXTw/mLya.XMEXQOOqh+cf4VZi.HIhaz/sESNx7/bw1.7k8GQ
EXLpQs3iOCe.XbkAhHDxMi4NGODS.yzKt9BrDScPfuH0V.QHuil9hxG/pj9DdS.JLZLt98ETk+VKC+r.dlzgIqCzL+
wwnlUP.gHtYgfP1Has+6B/o.sNtrdVgdLkC6bAB4.vG2+ZxN5RSeXMR6B.AI8Av0nLV94VAFyd.jIPbysMDBivGnH3
v.KnZnbCRuITfyxQ3N.Tz+wHLCrN260E/gc.eqD655NJcFrWr05O.gdSDWi/0r8qVCmDe.W7r7XsDbTvLTcfLT.e/o
JrrGD5qu91tm7.LvxOtE2/6JCYORsO.0DAPUAF/qcMvK6X+.xeXexB14ePlyNFlZ.wcblnhfNxPbKs1vh.MFbHkxnL
XL36OzUJ.iUyl0L2BEV4C6cRf.33izKl6YcHOy1CCs.KtGWIQ7Dr02WvmOR.CE7CFmCyRH0+Co1E.XB1M5owWsDtzw
1n5.A7BD4enGp9et168r.9Lw1HpSdP0KnkjSk.JaPG1Ssi86v/Wz65.eVzZLtd+qJRWcQFx.Fh9K+/jWiz7UT09x.H
Pnr5injk+N/U3f4./SoR/7O3h93e6qnY.Ze155/AInle0GZiU.2faUsXcZXAMuOPKv.pnDBDeDDq3jkjht5.V4y9T1
g7C8SVhvlU.wFsqpyd43G0d0USg.r3IceWEj1Z/4AC6+.O9vl934IwKhthB4O.A8TKI88dJDC+iccu.zEzMGaSrX1j
5d/ho.Ck994LSRw7xyo3ik.Pjp3w7jCPvy+Pj51.zM0WQyDOyh3/cDA+.XdU3g2ChA5hdGnFC.U992Ut/yBbN/eyyP
.qnUds0+14+sIPFOd.vbd01ml2u9nO+NN5.nRlkYRbGnvH68B0R.PVrzUT4m1tR6y5Nx.x6kLJxPJIHLB1ass.BSl2
MgCpYCsN8ssA.4y/hUAziUTy+bOTy.qDmnYgj/NqaTcOYs.+qCBSD8GSaUxdaPo.ZhIO8poQb/K0sb6e.afFywXBIA
SfDBrsM.JuduUAun/rQWgHAp.eamrxtbTjY16A9Gl.vrlF/T55+mweLzh/.cU3hTjuL++Yp42vt.aATQbJm92BSV1C
9B.eRD5Eg1/gUUyzmMJ.5CS8PwWvcxz6uvy5.kjqy8HENwV0xj2ci.XeL7Dix2ii7A02PY.mfb4YpKhBbEvO5af.sG
o0DfwZW22srrFN.ywn/AF+DNHc89qK+.O/WQpe4SADCU/2Hj.tJJ3kGO/tkOqheql.xzbxFM/vqg4n3X6o.xfkT79R
ygDg/i8zt.MabzJL2i1ABgTq0o.gUvv0hCLFvU8cqMR.wXT7La39Zn7793nt.n2jtt2ztU/QIZliF.k0H/6ndCs/ov
t/qf.jepPtZPq6ePSqvyq.RsxF9N6fDcurNUBT.+RyYC/VUYhDIvcyh.syPIpD9wR+zaDUDK.Se41UpLBpsYMyILL.
BpMr10c6erfCT0rH.gOxkIKH5APLMKb0O.ZsgmG48uZ+zZ06db.Tw1IEO0FJMAbxRED.KjlyWb1KnyZDlnF/.dNbuP
Z+mXLJjybe+.Nyd6LCgbGyCJENRN.jDTwfbgszr0QnsOo.Lp8gMOeJwg1A90Kh.H0tz9ADz1RTkfOTo.cd8RDhwA7i
rUqu3s.tUEuCEFURRZS6wj5.f7XXhlZKm5/Gpsv5.ZAmj/qR53Dus7rUP.3rHmO5AxpR6gfNjp.tg8PmnsgsvCdHvi
C.Pxt5XKE3lz0zLwyJ.HlyRWG0BiwcfV39m.rU94V+BPb4E0eyHj.1ABWHcik1JvCtbA+.cKPh+cQNB2uL7gJz.ZML
FAHYpgssTrnaE.ooWLyuCUxSMWwd3D.yud+5DLao7ELLDpt.xKoUovH5aqW2aNwS.bG97bF4ypI7mk5YT./MBH36aR
BUdHZ4M3.59hIP0sBSqd3KWWk.8aFxCXBsUNrHzD0w.GKeBPaATSy1gg1my.4oCq04jweo1J4Afe.hRsHs4pjdErzo
I75.NPBHNQtmKkP1t1lK.jwfKRFz9N018aBTT.Q3HBlf8Bxv5z5+1d.A/7u3AlBoHMsOH94.eHzX+EH84cx+qi9d.a
YVCAnWgpNeq92+2.WieBa5U/3WVlXelF.WIGU8jEaEyqrirKv.7ra71GDVMuz+ZOAx.1BHQFPLNDVLTVtDU.kB5GKe
GYNjsN78yJ.5VoCdMWFPsV9dxwD.2OvMOF8037dH3073.sgmErDubTIVJaD3i.Cu4IiAOg/ffMvTr3.cVeYGwU+UAQ
38lCY.rsAyHu3CU7SFwetv.poIZXw49ID1In4TR.6nsmYOQgRt4VfOCG.sNyXbsgkgAjy93DR.3owDkEWQ1PXdkFQ2
.37FdIGvngVcID1Ds.CbxzfwgHfxgHMR+l.u7MvyD9dY6EXIcvA.Ihf1RXgMuFEC6EXg.wSWmgHxEdxXqSYQl.gTlF
oHCs+hJJvLr3.6I54nHgq9H+0HgPr.IEBxlHox4urFYoOs.6RpQ1DAbDza7KApo.z7q77/Tf4inOKJqE.TkLqEU+Ti
QIsUltp.hxoXGcgb4DJ8ScTV.SRTIONAATbj+eTzz.BggusMjeGdAIfCVm.gT9qE9zadPLUVgRZ.MtgcsGjZq93A86
aw.B6hmG0QgXOAOHngz.aWGFni6gJavKH3aJ.YVzrxOeB31/rhP41.AMSqu/y6OYxn50jl.ua2LNck0Yx3+CIjP.ta
cPdRTjOG/glpgy.paLOmWaiDH5jwss7.sbd5P/RCL9Hnof4O.0G0auLe0JVIwFLuO.BPELy4NyAVAwB1iU.gRd48M9
Gjf4DrLly.oxGrbz4XDzZ/Lo3x.oslrqL5c3NC6m3Uk.1m/dKXDE0tTBKdVH.oGLYKdCSC67PgOsk./sRvpjHcYmjF
5sys.pqXlFpRE4ToJBihY.lXVVq7SyzFkgzj9W.MjI6daekcwmIIZuL.7SCjQTLUHBxPNA/A.M4PEAA34/M1J09AV.
oJDnqFcaIoEHdpfY.4YF/Seymbtyn60fc.6TVHMUNAzWHXALXE.ZYuXUj/wcVngBsBb.WsoMaOUUPMGvnS6b.oCkev
q6slODvs+bu.fvvgrM0V8dySKDTc.gynMDHlCgfS9nQ4+.8Phhq+5N+m5AUtfW.1vOfiLACFrXgQoCz.Gg1zqCr7op
Ypc0Bw.wWdeczAIiZwosfBz.fW3rrnxSEz9VPm/d.oaBITGWmmSZQ1jd/.PKnR2UpG7QK292dy.2CocNGBz6pqKm0/
b.4LJT6yS/MQde0bWJ.XQ8kQtwSIJ8D2KcR./FpuC7ahYfYIAmiV.TWZA6WY+CpPVG9Qc.wxqiHDhw9XtVIYAy.3Sq
GIYdlWUPuPYjh.9uaMRIUbcA6P2m/a.INAle1/qx2HQ+uTN.tQfiN9zkpy5HIAL8.dhzOZtOosb7uTv2a.P/UvbmuT
8BIvE/nC.77vjofsfn2Q4/UV/.6PVB/qnBcfkPSBaA.6vhBcgEqtJT7pBEK.AXZGouEmGmc8mQoj.1R/OD384DhCG7
5NG.rPqEVS8iYNKrfY7b.VfQ8AbrInsKzK/cT./c6es+o7YBhxqoIc.ZgWdvSYwlr+1ezuH.uy1i+jfSIHFVNGLt.N
ldr5xOpTO/UbNGR.IKnK3Fhq+IKdw2aN.UlpxTchKK9II0pu+.1R6LDh7vvfMdIjbp.FrXEIqh9/Ya0u/SG.Hz8gIK
eNBtCV1tV0.dgud0bu0OUGsFPa6.K/hZqRz0ptbV+hYr.JVWNyYETuiu9sanE.yhtQaZN6xEKTluEq.fXBrrOOF/gh
ejSZj.Ihyk9AF+DGSk3YMu.KZeQxiQHnTtxVRrG.hJxvJzptoejku1O8.ss6BHQ59EJvK6NOw.xhJOc41xn4Q1NpGS
.acYL4RsasMUSfo/r.e5uBla8YSCfnHnD0.OoXlxFE55UjEg4si.8LruhVfWlO3BmlK9.D4Agab+ONR1L2v6M.nwrb
M7EznMGgp7U9.QAf4BnWc9Y1N0vji.XlN/LIpBFmN4JwBF.7wPx9WrOCxbCcoZj.gac0fwk03v68Jc3q.vpRUJ5cXe
7BjMCJ0.s2UhmnWDam4+2WBV.IK64VKw64XNcRDhB.hEXCKVykHByZeZ98.4Pb075xF1Ks9vp6M.vCrQFvRihXFZ9T
j0.BShAdHE/OUDwIvJe.AXva77jAkcGaVXt8.OsDZ8jloHnUk8qxk.SajaJSl7ewN5XUva.YecsOQwF+EoiHW9A.Dg
+UfF/6jGPewdk/.05jDUtQP/els1w+l.LaHT7dIjvM2J9ukP.lDaG8BE5O5xqpUZo.QczmVq3OpI+SUjvr.yIPnP7m
wSwFyhwfQ.AL0kyskUHAWZ9MKq.ciEZPa6UF9Sa1gJZ.kb3DneZes9PZbfaa.sqHmM4UfVrIylwbd.GQlYi5i/BGr9
COxM.prdiq9SsuAsX3zUD.BxAo1Ie7wHpxtXUw.GblBggopVM3QF8UT.0fT6/fW+Tz9WN2ub.T6r1jXr18vlPP/Z/.
dAc1YKQcsUC91n6H.Lwh/iD8qZWzr0xSo.TbUZ9ocoK9ibmA/P.vE+Owso8/C+Nz4WA.sDP0gwGtkrWjI/QI.hZnjP
FFl7CSbp/Hm.eXIBKkgNqRmulmdP.Vhdtqan7Hp8T3j8E.wDmDatQgPSwdXdlD.YkARfi2AJiAnMmSL.dbKm4d34XK
2BFfN0.gmKZzpp9y7VJLqY+.CXJHcJ1qgoiG0OoT.eVFJS9hWbZMZXox2.GtLb7KZISG8zWoqC.mK6Sa0s3Q7kbReW
q.ezV49uQbUBeY0Dzi.gvMlD1ALaVFBCw9C.Xy792TA+J2vap49u.hIr5eD0ZYz2E2YAE.Ga0HINdHs3V55azn.rVW
aiqit4G+UErIA.XUo31t5sRgVp02zu.UU/6yZz0ZOwf5p93.y2mfqdP+CrnNW4X1.y5/6mX7qLTiRc+jF.xNbmLOfS
B1/NYv7p.177LkoAtptyU7eef.OzanSMB7CsOYf351./2cLYyv6mXfwYBTp.V51aZsuX+foRDZDC.i8vbPMyhvrm5q
QkY.QGJcP48B86N1/qS6.Uas/qdUzJ0p8zx/z.X4ocUaOZ9nhW8Hje.zD2espvM6dRX+B6s.A9GqJVmHG846PATA.y
7AON4qYqD6WJyM3.OhlZiOL61w+H5jmk.iq/ZWh5WLU2mxEnK.p1HaRMVKPMwc9cGz.hO+Jss6nIxz9cTRz.gwDwpG
yoR6r/82vr.6GeuJEFQz+BXJIP1.2o9w1T790VDVD4J/.wvUNr4XQewSUT4Sg.kdCbUAerBw2qa5Pb.PXIM6be+kT9
n7t3B.hxb+HfQL0p/Mg9o1.Wjsmpl5dzUupUTIt.shpvXOxf8SULvejK.T69pI+nY0bzhDA1M.EiGTVcOoV7ou5ukG
./VE3kxLyu7hdKtoA.3yrVOMyhF96K2BQB.1Zq2i+Lneu3ZT5uO.4dpjKmqEq2iAnW2r./TwP/cvhbODOXNpS.QKWZ
3183EUnAoFjZ./FtEjqBFEDkFO0vr.uO69wjaVucITMX72.E8t+ZNy88Q9pd3O0.4BnNjFqGIgRIw1Az.bIJT8xSEC
WnnCh1U.A8fjQTycQyE4thN7.8Io2Ht1l2c7uAVH+.DC+WUbda9IeAouUP.+7Bjp43GEZrSy3M3.ap3V91+tsTpg6v
6r.iiRw30bL/IS0zORh.yA04PDSHleFSpZAI.Jl2s2nt7Z9337d7O.W/Y9MyxrDw9cirFU.oUSZ+yUJAHKSH2vn.7s
hZ4L1BUQT+2NPE.XkcFaWyXOm+FVOuo.cAx42jGfor88PD1O.fdvsduHpe/m09Vun.tdNr7Z7tto/gB1ix.bcOEID/
LrPO2cm9z.VrjlPmXS/MzURB4D.xdLfbhvfIu5KY1H7.sIbECJCRfNCaQUA9.lJMVXFPdwo9J3GBl.xWQwKN5y5oaX
3uwM.GCMMulwzwjTP8DTS.87nbgcdoh6NdEgXS.UFv7DW0sTwH7e3Hg.oyAlHYLIA+wqdhk8.AF4DjjI6B/PQiW/n.
h0ZA8CB8BUptGtUB.HB0QbjgpqW+4fhnR.eBWgk2SN2weVlxNe.lpLW4Wf/jv1rF7eh.wci3rMpDQSK4TbkD.xeVF/
Wzg9SeoX4+G.eMRzkjw8Zhfzkjno.7mqPpTubsGfUikXR.8yhjPD2MFY013jk8.eN1+A0ex99YILMZe.zBDio9beYX
P37PVe.8032y1ro4WXCw4Vl.IG/2s6xKbKXU3X2X.3yDHOUw0BZzQZ2s2.FZHR3eNO6+jXdvfw.6AxRiL4R7U40BIK
v.BfDd3u7hcS/7sYLb.+BYuzTnfnnmh7Hv3.oHv2qrnzDu4wWm1z.nuPo7Nztj+Bm/AgM.J3bfPHrTQhqYiuvm./Ru
0BPo+fH9AO2P7.OEVhVvTo6GTdzBhp./KDdYfrC1n96Xquj.D1ZdvN9vdt9p7zef.Pq1tPn2CLlpGkHV6.BD3UGnCq
d/T72W5r.r/m7+OwpoOTb1s67.MxCHYN+ae/iwvrFS.2m/+dva62d5TPW7y.NYWrBZixrnj4suw8.r9F/nJml/5yK7
LXV.UcHs8jrLcRMxX6Zc.RcyXdneRdA8XnGOo.XXkO5cXgGqQG4hHc.hztqYtyhQ76HZcQ7.sd3pKsArydt3sADt.N
8ZOOcnLzlHr1zN+.19JuGi8PWq1dOKpN.bVwuMsgPWp2z9u5v.etcbybvkhj7bacLK.mj2jYfSs14K/kKNM.DQsAC+
fsM/wu4Yzt.GjhxoO4TNS+Jgxk7.rzJt7CnT+VV0qXR8.PL7Z+VAi1nOXHDxF.3OPqLfyp7u9XBwP2.9m3j6qoRRas
VTKwR.XWZCV6gnZeRmzcEg.HZSdok3VX90g9gQI.ReK0DS8QNTX0RKnu.TS6Rd1GTnMKQaxS2.9OwJTNn99Op2Rmzd
.080nm8+fbxRybsJO.Mp5NF75QRHFOE7+Z.L5ok4jq05JL5ha8L.Xwl0VvFrBteo1HxJ.z0s+Zg/fgOS2eHTV.0Rdy
205tjJjCwh3I.81/K+uhoWWZQxhVc.XCou12Dl1cVM0SnC.rYL7vooQUJDA4mCm.Bf4T6kSpxcl2WHhq.SnMQujfI5
qLqgA9S.SSEJBwz9zOS3CHU/.QdVsBgHx2T3yCHAJ.NpCNyyI0MDB7q+gB.hM53pM+wAbQ4M0HK.kY9WfU6igkywEP
4t.94+3NjCi64Ko0Po0.BTLmDTg5a3fUwfWn.uucO/FrQv8v0xMmn.3NBjzsEvipSpzeWy.4tejYEULSybX/4Gp.1+
KO2BT//FLzvCuI.tA+AiznYY5FjV62U.DGFHadQm+PpTJ9tA.W4aMOsnqdqQPoy6k.PIplni8xGAnPCyDV.MeC+2XN
kB4uFb4VF.awSZKXrPIb00poc6.6A5tsTxhkX7A5NNG.ox0h13AYkldoGb7S.UD4Jcha/i8jxViZu.PKoYIOy7I69K
Qudx.GCgIhpqv3lT7Odaf.32i/REBreNI2Hsrv.GDQi1tFNQlz6zBvd.ATNaKptrASuImUjS.D6c3lZelz0OMRZze.
OVlqZvapPtRnTPE/.w9sIOOjgDSDUjXtr.5TRKPPwj8e8/ol+r.u0B9KMaJy73+J+aI.mJL1DYdVhbf7a/fK.D255f
PcCP/+sYS57.Ys5qbXRyvXD7gHe+.G5EboBKbkGexNToA.5H47mS5+D73JWTip.Q2wC2p2EiXHu5We0.fuJsfbKu8B
gFXKV9.D7Cizx4bgIuHd9k+.i9oZaUNyeA8NCV6a.CygnqcQK6kdOPuUV.aaxy8q353Gxy0R4P.vE+qex6Iz9v5/GU
e.I5aGXHnO32VQ9mgw.pQSjIDhZsbX/TYNR./rqAlIIYQvPXcaOf.iUDJssE65TCJxJEX.TYJrQRl15gcTtqSd.l5O
HhdzqJYBJozvb.droAcypMYHcc8agA.FOfEnPD+USAt2i+T.OFHgNWE29H4zCUf3.W3iEVJ8X/l5rd8RY.vYlIUTBv
8Tne6+uP.wumrW8zzQARFZz61.S+fyZk0cN3HQspmF.kDvF3An0y+VNhkk0.Yvzwa4ru48qj5P+2.GD/F/woCgIKiY
Z/j.XcNy5PcLELErThfr.rP2aJZ3lDJjhqZYd.I6/fFPKTsQDRLLP6.KdY/O997LqUJAYrA.vXhMo0dlvsWzeNw2.d
/negZ2ZxssEd3Le.oF9HPaD8ZTP5heem.SECdhxW5EEt1p9i1.p4QZWp85QGmAGbEA.lqFz5/t1Q29ah56D.tMWX4M
+c870mqdOz.MoFEMW4yAyA04zFv.Bp7zfLMJpv+leJ3R.AMB984pMANqR12Tv.lP0gQ1lTFxo6ZEUp.yVgwK82BO0V
XsMKR.4si+xBG/wI6nirHg.nmwGa3w3L3kkAXYZ.+wOeQDLh8t7Ao7SO.5ZJmDfLN23d7+42T.7u+AAPsnO3EYArwI
.bTgJgGydiDwE0Umv.P/WnJx1MoO2hdfQk.6T46oUFNTrvEvVMO.Iq6eTov02sILWKwS.vNZJ4qkAPMzUC2e3.zGwv
kx/g3wi0F+Zk.k6ipL+Z4hmAMFGAM.7TDXVI8jHgPJmybs.XrIMnKLAuic3aEHh.qVIzuvSiVGAkR7XH.22lJQGfXJ
Z9+luHR.E7kBV4cLDByzsn1F.u8P+lGn+WUpGp/SW.3SlMs5xsSjZ0lc+D.BA2+fAvVIV+tzih9.5L5wsJgw9Kw3qX
IP.NUoGJyW7Ml/DCoq7.U0CVJwW0ITh0OU0V.1vh4hTUiIKiMqtCH.zOxh0KGV/waa0b0f.aqcwlhmmwlx9d5ov.i2
YTmJZaH6tSNE2Y.F1Hm0L0R/pEWFWna.Slw9cm+WskTIFKU4.REbdKS+FBIYvEi9f.h5MrwkyjgVKlYkvh.N8hR1UY
ONTEAvslR.tytgBoos+ITjOZSB.8770BVEA29DLogoO.jo6p3iyNKYVsR5zH.UoBJwsKxXH+UJEyc.2QPw7wV4GuaX
JhiV.gpNYSP0M98MMahZw.QvSnwk1u/SKIo+EA.LqxcUctKoAR6Vtud.3qSNpkubcFQ6T4nu.iTgM9BKjaD2SnWpv.
PCnHk3VRcEYfmmHo.3qLHIZYFwW/PK4Zq.l5tMP7zyZwIaKjbR.mxwDQFub8Plahs+U.UGNLALxTlnbXazcw.oU71C
iBy2D7EPvbO.WxSCs5y3AmPvBr+t.1KRyoFzJqLtan/pB.PPAGyAQcYW2TSC70.h9PTksff7viDMNGV.fydnycTbAX
AQ0fpO.e/cIvURnExZNQjRW.oN9OQIm3OIsRUvfM.7YcTQHDJb1fTkitf.I0o2AEugs7Jaqo/x.jLszWyE0SRJ9m2e
T.TBK18h5ljtb1VY2h.npJO3JakVQjn9L6g.bc4KBNdvz0v3yqll.Nufr1qbekT89iK+Y.YjrU6ZHTUN+SoMKS.QTk
IMl2IxP0NLSRb.Pvr0WvyB1RoGrLyF.KexEB3A7VM+RFGpf.afDxLG3c9IiQ8m8J.FPWRB484O8g/f8zK.5eo5bSV+
mB1B47kU.1gBX+qHT3YnhJr/i.vMXpy8+MTHxJ1y9Y.i2f2wCF1m21JYPA2.Edikzy+GWp76wtST.Aw5A6coLL0WjN
L76.14SsvNuMBZ03lFvO.pVm0a/vX3JJNl4j8.7EO1foqZcGFd6pnL.WMKwYPay42QB4EEr.WYP0Pcffcf8MA4Sc.0
RMIk46thvGSoAdq.vSStxGCbSUh+R9Zl.5MNkltFYLtGJJRsP.DYo2zVI5Q66TZlXb.S30IXHwnx4yqlszT.4GBqXv
KDx0nElVbc.QHxVDTz2ZPOnJz89.+3Hzp6cVk5EsNocU.YXVsXgnUlakSnk6D.26py19M8ibiSXjdN.4hO0d6yJ0ht
wlDCV.4btI+yiUFhV1b+f7.hMn2K2kizh9nNt10.hyMD20CkU3TSm/9Q.2ffSLNyfkTnQ1D4Y.k97WpmwaJvaY8wHd
.5bm3/Ck7mIzd0QzX.zeJLv1Gp2RCaY4pA.HbF7wNch7n0WCEHW.X4kJd19gv7e1Tddy.CWND8hQyJmDITYLF.6LgR
Tzoq/aVhwYBK.gyCaOE433/XarzGC.RDij04JTWEY8o5TB.Pvt1f32v192p2KSx.i5vudV/IYknyzv1p.BE+dApIWb
y6c2PDn.RPBFFDziOe8QA5lI.UlhkCG3Z74lXrTHP.JNoL4zkcup62ja83.z5cY4nGgXIGBG8QM.7tnLWGAl5YEbeT
BH.oFp27N1mr4JJfyRK.8emZhbUahY8qYsR3.Xjy+vIwD2GNrd9u8.s4GPtz2KwBo7SVSr.ITqqmhkdeDqrgV91.6T
CNhnGEmSApq7Zw.zj/e7bBmF35pN3st.QL3AvcWseOuU8xvG.cq8wAR7GNwFSXfuI.dYTeEnQGKIcFAi9d.PQDKyFR
KkJRhoPXe.TqfCaEUOD/baBy12.5eHi+jI8YOaOpxRK.MXaH7HzSn4SPkol1.W/vHTeYCTzrCOiCB.i2HZPhtPxlUM
MOC1.H7+ndaVMjliyImSz.ycwN2CTwhrBhIY7x./nWHd/pQFJDTAYCj.F4/J5k2QkBe24Our.9c1nxuWDXtlSLV4l.
p/IfjXfSzXwzc20J.9gowhbh8PkxdOoNw.f+/NH41fn/0kfdLX.68/oyY+btfoz/mCT.j4cPnmufbG4+EX08.oV9NK
Na3NgEQsTP1.GqdHkVf1x9UBqu4a.iPy4+t4IZYgIpIgM.QqwxreTmGqXwD7xL.t3/LurvveJJFvuNy.g/nWJlinxZ
xdeVdi.t+Ope+vCd2fHB+0d.dMAGojgVbjcMHrFz.Mu/SaCLfGOq1nm5V.ktwGI2/Q+uSlEpwA.v9hzic5jYuAXjAm
9.fBK3cbdm+fbg+Pkz.+Fjq8FUQCkMtZsTK.n54/q6jMSekVcuy9.tprL9KotspMH5bMn.c/q7B3zF+jMh4wld.Vuz
6Nm1fDN5vRiNy.rQ+MrolNlDGTv0BA.VpRfzk32wOs5gGWE.RvVdt4r9Vw8mB3Sy.nSxh+MNgMKrcaZUq.YArizari
NuDkuyoX.guBLtSbKIRVeGWpS.lAu7z/zwWH3r2Zk+.MUCyGo3N6gX8aSz+.y6kUmn5yfW/WWHNv.7/C94IVmoXvhj
4D6.U7pVKtQkyQa/e1yh.1adbRAsBQvN6Eu9T.WVl6eYlVQNI1d3Hn.LaxggU3UEIbjQrcS.JjoQixFMJlMMrmLa.P
YmX5g5Pa3Lv+e2J.fr92khkMSV1jjUYd.bqvnBZBBzPyJnDnW.gP6e7b7dAaH11/0b.N/TYQbPH1hlljuG2.6xDzeO
IXz36sPnt+./8VoHjzsOqiLvsgR.uAfEOOmvBTmpNIy8.pJgA+f3BLj6jfArP.lti3p3LfMFVzmdhQ.wlDuRfiYyYz
N9J7S.mKt8zvfeOOiriiA/.2FIAp6t7QDoIvFNo.E2XGayExFnHvux/5.VzOnob7qCrAir6NN.Y31OwQI7GX8m8YBz
.aJoAMfKYCG/E5Ac8.upGVuVQzGEc8icL3.epB2yD0rqY4eF19e.KEYyK6t8r/OmgF4z.d6okCpA5SDT8ro4/.grAT
Pbo32sHUqjCt.b3EAEwpi2Hy1w+k8.3XK+GVWBefUekLDQ.aXrIeYnd/1HiGA4g.pGPALhkt2lDpHCR+.qWRqj0WyQ
YqdV7im.1TMQGqGiPsqJ1khv.8PirDzgBuHA3HmBH.HDlhfta1LdGntgwJ.eC63593b4+5xN6Xb.WKzGMDUWWKoHdS
co.LsJPcJFQEUxqyhvA.43Nv4N7/PCelZB7o.VHN+WmYTSJ3zYij+.E6whqjlRf6iroear.rTKaREOdYjDWpIjJ.Kr
UeRGdnB1LIGzaF.3opVJYy61hWrEvi1.lo2C61DLqTG56m2N.XZgFwWrsrTu+dUlo.eCzwK0cHDO8V1VDI.9hgvtnX
gGNfhCq45.NmdoZXfQiiv9WQr2.hzQQZJX05nyJkvb6.U1wvM+zhMGxPpb/9.lNtWuGM2z4e2j4qa.J1qOqpRie9af
5tZL.wIPqzaIajJuqm1AC.QZHCC/vT2ivv0h+L.sJayBpKAhtw4xD+a.7XUyog7csNaMbsf9.964/A3wZBF4Nfzwc.
e2U1gzWWdpfj1XBG.lHGdwuYJkhaWzhNw.uGFFKa5pOBkUirFO.xvxrdOA1B1hp7pqM.FgQGqSDTu+xu8eoQ.9hAJs
VH2+L2K3Y1M.7D758JfVflf47hpq.H2uGBcApvJPiMSmP.qKRaufTZn9JZxGOo.WSgtkU8r0p10iWor.uc5wMme/NH
TKPpOm.yYBEJXYuLo9DjOY3.4iJpJWgNWCnGKEQZ.5Th00g4g37zWS1Kv.20yClSRy9qfXT7TE.zvQsIpqQeTqEa9L
D.ND7pN5gYKP0sXcpg.mz1Lf5IUNsAMKemX.qsqMvtJ/OOnvYlp+.+Mqb/qH5QVfmZf7j.pWzKalmqHyewDc4f.Y6e
SqmeDZWo2f/6+.nuqgnxtAoKLID0Vk.t6hMM9erPCEdZ6zq.R4kv2L47di/JVlTD.upFXFEZao1RKR15/.Eg547faz
WutT36Pq.uLV94OegjVbOuHSW.rt9+V7G5vCYurpmi.oVqgelnNTSwac/Jr.x8A66VENE72Ed9nK.UlsSFswlHNkgc
0kh.VHqDeV7oef0iAiD8.WAYGwHayaQmL9ePJ.jVElJfIyK2SC2nbw.ZFdbl8Sif/6LyJxH.yR+T7EMfzOw6pwaP.I
DLubCt/BvEEfXzY.P7RuuJPQSooawlFt.CYII4xYhfia5XJTx.81uUsOIwf20VK396.jxpW/nSpAFL4PL9g.lSXXZi
5eUpXKRF7S.A/zSKaG0ytmpV7W3.btT65KfcyATLlP4W.mely5UX2BXJkSFeh.o/JTYiUV92qf1Nxq.nl9dllM/DMk
ibFuW.kFxWRYVSWSlXnHAM.zRXG4SXLo6KBU1pD.0c3B5sE3JqMcjWEy.ZikXEvhwsfNIROSD.xsL8HJGVrOHrLPoo
.kAUUWnHY6z4CWbas.USXrN5XyWMHOpxaf.qVTNV2jFAzkK+IAn.0qco3n7KSuWkB/RX.SCoLl4UvBC+DRS5K.WWek
dEqPKIZrOLMc.OIDck9QirOiTj3R3.y2zSHFFR2Bs0x7d5.SZXFelNveX5pMtla.elkzewBg6F5DGcJ1.xAH6iq3Iz
RPTzeu4.eOIr65plMtXMRYak.iDNW7ub4oKOA8keN.8n2tVh5kWnPB/OgG.7hhwtmbnSTj3pi1E.RaPLSeY9Jbhmol
TH.SRgogbGz12oeHAMY.+6TBE4VaxfLIYmrm.vcITAJsBr2kngylH.3HSiQQQ2HZSu3X+W.zISKVH6nK5Ya7J/N.gz
fNAzYkvzI9xymZ.rywpk3lhXuGeWJd9.Jo5Woto31iH1yEvK.RQ0cr/gt65FLDHJn.bixSxYJYPL70ailv.Urv7qVl
zNwkBSwfF.KA2VIktH3iVQay+s.tsaXwOa3rimyqzuJ.4WS2B0jmLnwvZJ3J.jRd2h14Q1PDqpRpv.QjP1Odn9u8Vq
TkSN.7aX/ONSOqeSDQv1X.rWaSfcs0sdRAz2v7.2FCo4lJUZVJP+rbj.XbljWH7Yncib+S6I.85/NvJ53EVWYFjwi.
vNZygd5Fzr3nphUi.uBn6pApBAqRvqp4f.MZ2EMecjMzHs/I9E.RtiVvByKWiLdHM9k.Hm+lJ9xd6p7lDU+h.N6rJd
xG4l5qheA2t.ADEclxFFZsUhuhSe.u2Gc0BFNLSS1H3DA.tbyFluga/EYl/oDf.Pmhpwp1T+zu0Ljmn.6UWgOWDR6l
Mmk13T.ob92A3/AjPxflTXG.iz+m0MeYinYJmBXC.9fSzxtf9TC59bTU6.b/WUqNmppkWOUqeT.14DPP9vgWG/AgwF
U.I8yl7pzKlObmU01r.YeRk67yf1yPmYc/2.yJ/m9ZgkgqNatarH.bII4vWfb20RdkjOQ.zOxugF5D7Hf9cfTO.uy1
bMsI7FW3Q7Ntk.UJ6Jy1GDE7HQx8fc.8DIVsj5RI2e8NkXz.eWZyqdRSdyaVQFwx.A8geo40Uzg5XC+Pr.AOvzmI8u
Z+zZ06db.T+ecJFIwc7FdO00N.xM5vdVIUcdCRhWuy.7MkoM1E6JpbltLIx.h1rDSo6qyZIIU2tl.PfqXN0KiSOWzs
0z5.8mbOZvQSJmbAzVMi.i8iFH/kjpM9j8on/.E6maFmmBPifCV/h7.+oVMjljDKClQLH1K.OD6hYciSfBNjfZG7.1
JwV0kuSyjrFqA0s.XZIoD3+2RYXropXG.heLS9wVhoM50rlv7.DoVtHCov/6U89Mv4.H1nnI/p5sCnx/ubM.Sgxom5
hM9aBves8L.eS1qnTN3b8jObWz1.OtZc5Dy7JpxrF4xM.Mr6dTuWGF6blfMgG.mSVMRZ3hbQD/064B.McesdkLpALL
nrnnc.O6zCeT88OIATfsp4.lRuJxwDin89IcHov.140yYtjStts1BvYP.LUKbNRO8XYdvfrOt.9sgGfQbVk4aLkL0Q
.ouuTykF1bTYrudij.gQUXpQWLVgw0QcsD.ytjjy/ijn7g2dN6i.JbXTudM2rGJghniM.zWHhNOeo1PjA2QEv.lnsc
sH3edaUrDTIa.lXn4b8gUqaoSRcUK.wRJimYkGaUIs1pqK.k8qlnq5KsWw+devB.7WgsjFAS5MFTqcHc./5QzbUB8+
E5CKWRl.AvMRE3YoQAXUbBFu.NfSNd1bm594WrlAV.K18B8z08Ok15iWVK.M/pJL9+KqFlUUNzY.H9us/HMPBz+Qxw
d0.HqW6TXMnKvuYFWUb.dh+JjJEwtpI6nbPN.qBle2qz31erAQ50R.WgH+cJKURFkzebXq.yyHEt7Zxbe1op0Ub.XA
bbN8HkMvCuvQA/.u4FjjHpMiyneYhrh.W6dsK3CgDHRJ+znC.OsRoD99Do0OyMKmP.3k/CEYCgKmuYJXyc.bIgLjyg
DYMYDNxwc.xrNpPEtrTRa1IrN8.WouSbnQwOfBuuHoK.UyZFUW8Yxjr+WTB5.y0JwM5Y2HLqQjY1b.dcNwj6eON/Lc
p4Hn.FSm27FnVEgeAL8xZ.TPgU4p97IVlMhNKT.VJ1lCVFholfwXnk4.AaPHZRr0GpRhR1fx.uB9ryR5hjjLP2DYz.
DcJYlqtcwkIjGy8Y./Eti8FP88fHjeSyS.dS952cU0G+SqdM5J.tjNR7DpJ/F2oqolL.XIs5GfeFdVDrAtfn.S9Oq4
3kiprbMCn5+.I/BlFxyv5Ta0kvAH.1qJpOU5lDjA1r0yO.wLE3i4YsocDMR1l0.hmlG6U5Fc+y2ot4O.4xkAk4AxVa
8KXZEy.nsLCg+DIcwe32QoT.VszbsGMeOkG0p5Iq.ACIlaZiyibz0pLWF.EzEm/WWxjg9NaRX4.tAkLtWnh6S6Ahfv
A.PfuR2NynGxvzkVH0.PwcT5frDv5ckdcEy.gNyAwYgU6pxs21+K.kF25X8k2zd+xdJr9.p/NpwzIZ3vRhlk9j.aGE
ijezOev+VOdvG.JWSxUUhNQt58Y73+.uL75fL2et102k+Of.upWKcWxmCGA8Rb5x.20hu/YVhFROBol/Y.UWqerPoz
oxL085mM.TT37lD8T3P624YSW.yg6kPuM1iS3KUkr/.pH2HWgJdt5nN8Kg+.TkljadEvkcaa3Z12.e/HVZuYCTIl2y
5in.eP6LU2FcRHIAKO5f.8NwWX4Sc1NCnYiJY.xuVjZa5rg4bTv6px.SMnl8YXiGi2Y13ks.Souy8uVkZoBQWWNX.E
/gNNgQkkY/xLM9a.RsPtHx60eyiQaXZQ.Lq3mWkNNiQU9gpOi.e7ohbl84/Gp1kc2q.SrZbY8+NZpQ2Fkup.H8/6Cl
ppIv1axzN1.UUbioozookwVc8Tn.2VuzACP0dazdQiNs.biu8VR9mya0zSXrn.VpFkf8WvyVs89vJl.Hrh39+SBVwq
vksUZ.6SvN1UuYrMdSVS0S.imYs1vNKqps0cuzd.PPye8hp4smfrfqq3.qf2cvybCCA5iX3zu.Dh94LTzynLVeUsms
.8Ju5NxR9sOhq4ilP.bdm2CrlpFqzpCAPM.EkMtjYa47rx63yiJ.34XTWMXJ94TjLqDe.pQVWzVW0GESqRhz1.R9BA
awSHP8nCQ+Ae.TGbtMcgxAaZzs1Cm.OzvSpC5Xfulolypu.1Re+TJb6cvztg7IN.D8U6qGtRvxIX8wT5.hmFxKgl5U
WqaYzNO.Bn/82L7szb3WUY9k.nVeHO4dHUtu7Lc4X.Jm6IAr+mOTyVqb/1.pK5xxXqAH0J5TzpG.aLTXar4rrqMvuL
35.VQcLLJdgVCkCSwiH.xZZFs0c8/IxWLHVq.Ee8ojWcCVx7Vthss.9pu99nrnuHfcfaTh.QOSNXMxhZ51jIQXd.Iu
NP3iVQXHWfJ84t.BM+6GmruAzfAAO85.WspiEuHdyh27gOsj.CKTbn3CgXLlbWX25.sqB+Alds8xLpVa0c./DSqO2v
IQSWPujRd.Vg29aYDaAeeP8I8x.qfXHTsWst7AiIu7I.51S022YvV1e+O/L+.HfshBswdxeNmRF5A.WOHeBbliZYql
S1RY.aUfE2DiYb47A1Gp8.q9RimHPwRKVuIndN.g5eRteD5JGvIMlDl.dcWtJV/UQmK/VPV5.OkHJa3vVeSo4nxpF.
qzaf1OFm+lfB5BKk.upUiRWbTdbUTY5fh.HJhYuRpGBzX2T2k5.8sVtGiJjGXjn/hBw.cBgHcc0hUgrCIEaI.70wCY
GmOPJ6s2AN2.GcQQOCalSTAQlZa/.vrJtXjhjUo/2bIlK.tIvrFzMEfk7BYu68.rK+xY/wGG7esH252.SXdu3XGqV7
i3uXs9.TzvCdt42D960WHmv./WuLcQytFOvp28An.EpygmQXOKSPTN67k.qvL3XD3Fuqn6U3Tq.hKeWEXbdcPQmdG9
T.K72iuQFQelELzjMm.StBTEreBP4hH8fiy.YRnkdw9zG1g6YOSo.RXk/nPmvG3GEaUiv.vAb6d9xMwoG9AY/J.bqy
vZ75/OWco/iQh.b6g+Tvrcx+x0eFi5.FgblGlYeTaLJ+BKf.8rQn50DxggplUUh6.4T9IT9oCC7rrUzcU.wTF3EYkC
bNBglNTR.ecFKU/lDnDy54cG0.3KmHgEoOowhd/wUW.ajUnV0Mc+loFi+PQ.F+RffUEpN+Gz2lvd.244gUckG4DX6e
Zpq.Rnx6DBvUHl9MMurC.2Jf9yk+S2geN1TVN.qcm/ptpLvNLx8djL.1DqO/Q8bp6niULQy.HBA/U81gblf10zyn.4
LyyrrZbQpyb46M9.6Y+h+b/OI/0a+Zd8.hsbqqooRYre1VePV.m2DLMsUiSlM2t7yD.pbJDMnG++ta2W1rb.TWtbtQ
vptk+0tlvp.tnc6cRpyYX9oeCh/.aFb/5Vb/s1H9qXZS.PZXeyqUhz48fvfdn.w/JqDfBePIarSz2c.d7vTb6ar8rD
IRc0n.OdeLeppxop5mfaht.MJETNVzGccRcpEis.XqU2ANu0KGyA2rp2.FZOCIByy5rpMiHUz.d3GOBcGlbL6S6ArI
.Br6PAR3SyGYncBb+.xvs0BUbEG3CvD4ku.dLFl3fZXTxO2wvo2.hUdJ3n4zBgGaG478.q1lX/dWKNlD2rT5Q.nUYK
B9P2NBPtQO11.13x9AubzFOgrmL4g.lfxDi/fYBqxc0x/i.9b8N6GA8xOiM7VKc.+rLZ7cKXN/Jpdh23.U5uSfJnN2
p+ssLPC.7z++EHyScgJYKUKf.7Db/iE/zvoXubCoK.FArWmCYgzNNV5Ito.BLUR8LOmZmPKXIvq.5GnyDshsXM4h+c
0Q.3Iyz9viUvdNCpDSW.BMtL+ldTEjaSovfZ.Q/Ym9LwxrGyUq0YU.Apt9XTRnJdIbZqnB.o1MmezQ6TCxaoRB6.ND
Hoxh9X5VOQctk6.67Z6x50qGpXbO61u.DfiiYhTDFoW7KqJw.V63w/kC+fLcAyogC.Ay2gowZgLj+WKqNQ.ZCGNizs
NUNdHgBjH.CCCeIx94SMyEqOXQ.LOvu8Twn5oUKcq3M.hTklWPE1uNIsnjLm.HREr8vpu6AIwbkCG.gvKVO4rY1lM2
8Gb+.aP5AJd6nN2hz9nSl.FLjRrBl4vNQSPBAG.Og+xsY6mOPgJy8ts.PeW/KMvcHGtcykKk.HXgzY5JLhX9S3nGa.
VmFOcGtO7g5uMaOr.s1BWSVkyxrzXiA/h.vaDFwnybtacbi0rt.VvJ1a+kIcL1IpCSF.xiqpHUovlUY6l1oo.Lfwct
/cf6JiSzpqS.luM+lD7Dt3cRnU7u.pZdEloPIy/ULElIy.YOi/w+0xV9hNgqNN.IZB6VaurSgINRt1k.OQqbXSqCCG
WPOFDx.7vG7bqv7yLSJDDzk.jTSq/iiXgtvWjHP9.+Gf+HUBaBVsHyh28.YWBZmWNiQy58CkHx.Pk9hdMKvrMbj0Xh
y.M16FHaksNRu1vA2x.A7nN84npI6nsJlKW.XEEaqeM6X0nOFhD6.LNqloeZb3tCOkf3e.Eoci01wReE7T3Xg2.qfI
woAGGRPdHvKPa.cmqWf2KUFMcrTDi2.PnTPfeBWEhf2wL30.G0Zegjy8ucvoy/b8.a48Fk8uGUTv2D0dq.WU80HTZ8
9ocjXJA3.N1gVk/0U10otqTsX.CRak3jyrAC+iOHde.ev3hhE0uLvCbKWZJ.iDBLArp9Jwk/W5+8.foy5EjqTwO/fM
h6F.xF3fcSWsQMFC/OMH.Gph9SdKJyuVDbbrI.eKCSgBk9AE/kpC1J.yNgRAhoa/iSFgiA2.37PDiwu/7wOLIZMq.v
IJL5MYfwK0gaFbi.XF9Itf9aGLYSZTrt.u6HcPz5u75q6e/om.jv2BppS39IJq+RQK.oTFAes9RjRNVJQJe.JalQtV
cq/MrRkpq8.htlXj4CxEV8dYxl4.WQh1gAnYLJNXZZUc.26XK2xk3qj/gpWBE.ceWhHwxIMjFaYOwB.FsfzBNbg3+g
niJ4I.Z0D+zgSDfOYP8nJa.2ez8elVIw1cE09BG.fY/qV1kiZS8oTlZA.nuFAYMPspaIvapiR.g+ey4VWiizinQ3dW
.6zYVhISXczOm6ekH.YZ2qKEx82Kj+5FYv.mtXXp5+3Nu8qRs40.ZXKo9SZ7eKAziRGt.nac7Lf/SaHwpfTmJ.jO7L
jgTCYY/tg1UW.VDmWGW08N+wP4UJN.BQnNQcg120e2QkTz.vpz/jU4A9C8oc2Gz.09lt9pq57/cOd5p7.cz6yET3uT
3QS0e88./7V3Au0IECrpsLin.94fvnz1Zpidr/aMB.z0yUbEs6sZZGBbLR.OR8v8s7/IPfo//Ax.6vuDH/Jz2HkB5j
IU.xxuahXBPbuVUS+cn.+uOF/aQ92IHWD3Vy.eB7sYNqPippkOBK5.d9++29tvnHQPX/fe.N49aCkNY+g2hxtbm.wW
TgmV/tHFvaV+bs.eTjKbDog2VTSfdxy.OENwj81uWdKkIIWk.jmw7p6bO82bRh7VO.l+NETQzoe1FenXfe.fe1XN4i
FT6BWVJU/.rhTbR2v39uytan+t.je6WLAtvlW4ThsO4.i+OMVKsYk3uK/7GO.w7EtXyJPr55vy97+.qj+F7MbSqP2+
fQBi.fBejJw5ae6zba/aO.u0V6+DYwAr9aZ/dR.RJbOb9gD+mxi1KnM.o7J0JlEbFa6vlMYx.s3dpVLhZulvPzelW.
zHLpDmGG94wyLI0i.RrzJG7MQQvHKBOhG.1K8nJhFABpGLp56X.fZI5JPPrnqlH3Bu1.1D+/UV62oqPzm+U7.0tC+7
LCUGpu0K583.UK9yIfUhUZ3nhEiA.Vl0eAGev+8xiFfr0.SYAVyBmTvXrP0OHX.Mub5Dc2BPIiluy4r.FzkChlevAR
8rJwoB.LH57qfknrbNR4I9Y.mzUvYdVQFyFArORO.6vwmPSsVLyz+ZGYF.x5Cm1WnvomML/Fpr.DzAcqlT+ANfHEOT
9.IxyDvxIx4SA3P3uy.Xt9/tYZV5/df6fOT.uWNzgDRHzUGISnoe.xgG2zmMc69MYx3mz.gDcPNQkxZGYOXCtk.m4Z
eVcu+HZ6rT8Nz.86YBbwpMA3FNHsC5.UxHDZqYi1UI0GSJc.pALnexiPsVGxIFcZ.zHufKFctL9uYUlKn.lxUDEyUZ
zcFyDise.XgQmOb18Rpnz+RoX.aAEGAw3nBE91yCne.8dRZCre1vJk50I+U.q8aM5yd2mjs9dI/T.829iChT5ZYVKt
Jnh.BO0D3mj+vCxjzUPw.lRJP3yDNTSmWUOqp.EsU+zyL58rPKI56w.hYlO6ytcJ7k9ZVnf.SaVonuM8iXn95jpP.a
ooEbU3yUx7m+MSl.sEOZGHQK3vhcFxiS.yTy5Zk2umdnu90MY.RqnYraklU6A0Y9hS.dDqxXCaW9rk6Zt08.JVfKMp
wwbLQ7luFU.sxydPDc2LVnooRT4.157E5D+zvEzq1Mi6.EjpSf4uqC1625ELB.cguJZbdYsYXiRluR.C19sA7XJZit
QKeCF.1zN+nimrxEk0Ujad.QmOqT06hbZZQxDuy.rijDnMA7VuZHF9ZN.2Oq19FMVjpUSkHl2.Ii0KKaES/B4Rs6Yo
.JO1YLAkm+/DoEcMg.HwBUQAxvHz06XQCi.9OzIhPIUXB1MrNHa.paxW3MNy0ZooO+Rd.vjnROh7W4sNy6MAi.Ty4u
0Oe9kuOqQh5N.aGLYtloeOPrgB8n9.dF//J6WbwOGU16/Q.3hjamkVeSol+BAgI.9ZdxUVKHYOH9gZ2x.zP3B94bPv
JC1GruS.ec3JjZZ3JembZGyB.qq2H64sGWGBDtvmZ.W6ZRTozL527fxcTl.U5m9VApzUTxwh1hO.QEhRlbkeOikqLK
1j.lYIgVgECzZq8N7kE.6RAgYs8q+G6Rd4TB.CyWWOW64fVaUCUqB.hEWrLKtPV/CCWI+d.ydUVkKXItFHDkGKr.q9
zsqT2AgzjSfh3D.6RlPBtiE94DuU9x7.qjrwI/RT/AZ2aBM6.FcGl22j/XCN0FqI/.aNypG0feUsboVE85.5mjchuL
hZspUjaXR.qnu4h7uUDI8dz/zA.n92y683aFnxXZfWN.jX8QgXf7M6TKwpNe.5JPml2L5P144Yfz6.YgFc2xVq+i/+
NBqx.2WTkjdf7k8nI9xiW.VcAya+VoBnNgyMZw.1mQyDm55SzhRGEES.NVaoVjWWwKISBDu8.h7eei/VtOe/Byvxp.
tTWgHB3Vn1nrExUQ.hJ/ML9dxlr3JJIiA.zM9uQJQWPVbEOJsV.Znb2z+7hAXNDPDxl.XIQqf017Da8j6DXw.qhSBh
Z/KfrYq7JUb.esDDDM4iuMTOMHt9.9I+tZq1Wq2DDiQts.NaDkBWzRsErLI4IA.CSsS00AP3xBruma+.QLZ835sNJw
Pb22N+./WWe800mnaPlrTY3.YoZR0KPMfLxARQfA.9UJv3KfXkh45f4UP.wxy3hB24pyj7YVH2./7ipBVfuT/4DBMt
d.f1rbYGXptXHQg1NQ.23iBbhzPnrxgn549.qVC+We+9d/7On60/.3fqxtvWMld+97e3v.rbHAH3lA2fujCaDT.MJx
ceev1rXptA/9j.XffCDX3RpKCXxHes.Xss6k8gzfF2v/fjs.U4Pl2qtP/icauvWf.T7IuDqocvIiVgVf+.ALORB16D
/c/W5tD7.9HPjf668mfszw/PE.r+RtJlkc8cnfvhx/.+3L87cvxty/H374c.f/ty/O3L8bcvx0Jf.jgIXUKkoolt8Q
BKm.quMCjZAZUjh/G6nN.Ct2b9nga61XbvU9T.kOr8GeetEw3RlUvh.1pMQpAlvcCpNGZTy.LulGn6oWwaVPA/sR.i
Ve+kzxXvaGLGR7J.Lt6And+mZJHyh88U.aQ8yxBoGxsb0490a.g79PNWVUZATgfpAB.uObjz6uLKv5OcekG.VHsHdh
Q29xpOxWvg.Zqv/jCZY4lRJBpRA.JpWMEo5upAUeY1d6.ee4mTvZUBiDj28TS.9FI2SFMyrXrhjPNa.OEglrx64P6t
RoCw/.odyKSIE/8IKWr5J3.AnGbPiQoIfo51ePt.ZReFT10CFXSdsrVZ.oee4wz/mUbLlVZQZ.RVAsAsh/R7BW66s5
.3FheN9Urwu90b/Lx.qdy5zHFgqUdaCMrl.BFPZAyQWWDT8L1pH.2Twkmw0p/A+5SB8J.4d/hjxtsVN++rr9g.o83t
600HZWzHeKIf.EEWcf/Er/8s7OIl+.aMD/y7XH0vYX6ca+.+qlZ2z3TUeN/v7yA.9pWyJvN/sYj54hn/.WVvzL5+i8
EI8/q17.9LraO3zXOqAvKtvG.XaHdX64fUr1fhERk.IXixmo1km/JsBH6Y.Z6YRAek4bZleN50i.3fs3dVIjg/7hRX
kV.gLLkC/x3PlqXRryH.bnzON6+8sYb95lbq.Ll2nG2D/WBB9rnQz.SnC6NCKD7fWCu/AB.ztx/w1lLn7H0Edpq.YM
QrNMMoLY/r5Pg9.wnSkXWMahrJbd/On.2g9rOTorUTKb+sOL.gu/LqrMK7OAq8ISI.jckFai5e6vHyq5Gp.r6cWRZ1
QgkzxGr80.UAn3JWqY3BcHQ1sD.AoMap813Zoe4Oic1.S1/aElr7ymlgLG66.4Up6k3VGh++xUE9y.rWe5xBWu+64K
sZSp.S7LVzUkKUC1q77xb.s8w5b4p5BEojLL2S.fIrHrOJkYRQJR2St.ixcMaPBdXuIvobWr.5AW7S4WdrbKNlHuL.
xa5/x3NB36YU2kn9.cVwSFnEtD3PHt4me.beBGw/OJGw5ggv+O.AfYl3WD+i/1eLPkn.NCcY3bEl7z5E09L9.XVxhh
u+HwFkrkxZM.KeVeRblEZGr1P9lV.Y74jRqJyzvfEeKZ7.YtQ37K4YBdwwlnDB.WNL9Illai/uFdLow.PSxEjL1IT0
8JBlLO.DfKd4dyQd8KF4684.jlqpQThUxwfbphPf.msqySv+uCcehbTXO.PGqQjq0lMxiZMgdJ.cjDmXrqhIDdUbhw
z.Q4hsro8KJA6rmymU.jrnDAZO2Gau6/y7b.wLpWpIWXgjOG6vPl.SqhiTdX0TNf15tbx.cy8kH2RA34EfAb3+.GPu
sLA3mSyQB0WxG.XM7SCWDyTh0kadAq.2zIpan1xxdlC0mje.KLz3oqZ7XCKPvT7e.22M7h4fv2i2g8KHP.dK+GhOQv
mW5vB1N5.TN0AYb+iBTeNlJVG.ro0SHnDA4GKL/LG/.TGKB8o370T+XRb4N.hgbYZuKztuv0o43d.UM/57wtTOySba
STy.yxpqHYN88EaKgNDv.gnjl4bvojqcDrLE3.8ZjSyNCJvXLHsRvk.eaXQMSpwWje556Dk.aWBSNtWRhF4zv/Jj.o
PgmIdvrhDs9G8GP.8zbrnM8umJnOyCcm.iqprQ0uxQ9/5/EUF.QjfDREYmosxUhWLK.2cD7ryWEZHNj8xk7.9zHD2K
2LuHYez+Ih.bseFtvOFjfKV+Ql0.SsNBKC3SZA/ptfY7.J557Bs/PSmWpTnoD.u3zaaBx4N/hTGS7D.iUgnuHqwWjF
EzueV.CrciK51XOkuPdh1w.rwhOtJPijchz8NIg.c9PyKNvt0QSW2mMo.1wu563279xZ3E6g0.HHpcfOTi+wLNylPo
.HfNnRIYLgfzs3Cfu.VIhWWKmErzZMGW+W.rCigYQlv40X9dtIM.L32jk9oR95Upr56A.JLd6cgJLmDxy6JEj.Bbtw
Mtvh7t3K3Laq.+CTnB/he2ZgwXWjV.vUSijzxU6bhp1ERc.FcodaNfs973prMHg.KIPQ56KQs/4Rjv8a.m3mfZusAj
A8//7Bu.9K+1Pwz9S39sJQs5.LY7IvSG0U5LkJjCm.kzT+I1FDmUtrzi7N.FW7DYdJhSTjEbfbk.KZeQk1KBf4ydZM
EP.R2atMsqCctRP0uPz.bE+I3zzbE/5E2Z74.z2YZFj2Jm7iI5Zkr.kmZeIkCWE67iOtZr.dVZFlnhX63bCDo73.OA
/szF1s5OTXI6+/.HtIBOkMd2S/wlT/Y.TsLw0s7MajEMXjol.+/BviExnGRcBKFfY.JOttL6LGDXe0wDPK.xmlWIEr
nWxKlpuGv.9a1Tpk2LCaRY90LY.PHKKImIvQK1Q8Y/+.5NzlMWN2wmNczwVr.VqXtQfxWoVnnZY7C.24MXCQOYLofx
eTy+.zGGcbDtom95S6VhF.ktVBiE6AdiNsgmtz.LbAlAmdb8oe0l7Jb.TUd8Vflf7qdHR/wk.+kHparfLH/73xUl4.
Mj59nNIpia6zErMm.zCUqlFXVI1f74O9p.3ZPtptfaVazD54yR.zhhWZNZKLZ0/a204.9fnqaf5CLAnD2Vn/.4uz8q
hAA4tsHHF27.jAtBkFEp5kGROn20.eaKQkGXTtZVduOn6.LlhPOrYpdNAH7tSd.IZ+n8IiVRyBrjC9H./hgLNHvheQ
ADg4QS.TOLBRYC6Uir0CGIz.ZwiAzagsyKllI5uv.3SDApFxfw/EnUpOd.nCSa1Pb4GqYmGf9d.SciaU18ZjrmyWjc
b.jwdTuKZ1SzIyK68m.A17HQXsOl20Y+gPv.N0l6TOSJwyV5OcnP.KV5O72MJVo4b+yOP.rOsCOp5BV4OYZ5XV.p6D
iNAn77oy+jqfT.5fvKJXYpvM+nNvkw.9S8uUxl9FzKtRRjX.h2Be78fAfjUTm2Zk.1elumOiQrV6ut6qm.2yVbP7ed
zjZbWOYi.bHMe62wWUCekkmcy.W9Q76ouzmnyz5Mkx.sevxtr4pgjep9m6n.XhYpnNX8TpwBiOhV.rn0GrBNg/uE4F
hNm.CZmq7SIcdUKutLKT.IHBO3w7CjJwdDr9S.zJ7jYoJsIBWhx8Po.VJ+gRj4RG+iXqEv/.7GIolIAQf7/h8Rtv.e
73OGc+t0vjHZ2x3.1p8MvDtq8xu2kYTa.qb6jhxRSFQapbeNI.VVYrr2SuSkqweZnA.jPWk5xVQFOBaLeHh.sJfHuM
p9KO46qAwh.V2gHARHj0vsEuyR4.jTIfbc3O0QAXsy24.GJOjyfWN6ZMwBLiA.eUeIkyGPtzyTPG9z.bbTZLNCGXwK
jFJmH.J8RH9a8tTiZaM1bt.g2hncMfk0sELVyVs.0vUSfnOa02eZMMaw.vqQQG0Og0sXqSueC.wkAnK/N9P3+JKmh/
.Owl/OTGQvHwy+Lx1.V4F9K63aiyyKIfKF.jjSMvAqCimmfM3th.1335me3wttTHCyYp.Jw2ue/SYxbnmKBwS.pC+g
cEj5B23WlD23.T7rXYHKJPjFIbwxV.AZsNgWM1Hp0ldFFo.s7hNGPi+NsXPSCWD.CBM9AjCxpF8uh8ic.N62ew7mFM
yTdQlmh.96uJmtRhjRYTHdM2.N0xbH73evNeAmfk5.KQdM6loMDSclNbQx.XfGx+dK+ULbx7tIi.zoJpp+WPPdpOdx
Qr.W5aoF4gnAxOmqP4q.C/UImWTO0k42zViD.iquwueGIQKQiTZE3.wH8IEQtIO9qi0FHi.gp96UNvzxpdwTEjD.RI
uVmcauByxy0FCr.QVyOszAdw58vbAns.6c9aV7yip1OWKbCF.E0m6QNLHBAf58mSd.UVMr+bHmYd9E8fWR.kjfpKkJ
31tzhTR3l.jGzWDa3f/OIPnD5t.1dieZkngZEkdnjV2.IZc7c4YY4oGSa1h0.405xik82tipJzbiR.lDE//+FQ2LjT
QPGE.froThCsoQLg6mEeE.OdjjGYfVRrvUkFqi.bu04AykB6O6juvgW.MBZVhFimYMDmBjPE.ASHC6qQPv14VG0cs.
xmpmF1c1DzX5pc61.f+XECbT0vuRPLX3H.TEaIndzP26jhWbqK.0Koj2ic953DywUfz.23mHVIEGxxGdyLke.QAOEL
BsvJAiJ5kR+.n2JLEpUBvI9EjqfP.tsYieD3X5zgBTMIy.T5tPFAJLnO61D96x.V62jt81ue++RjKPm.FkO4Odyrc5
esoyOP.3xAaSSojkNYrS+XJ.yK20m74nce0n3CYu.cKRBi7D4/rlbmAOE.BtB6Jr2/BzML6O6U.F7HCtUpD/Z53Ff3
1.Or/v2JMaO5yiJA78.hKgBwItr8WnCeibn.WB0pLYqaEzr1IOXH.wGNE3AsZcp39cln9.XFiEWhwjsfAA+cR2.8fX
5w0os8d7AKfN7.Q8Ka3B3JpMO5dMR2.OqAfVy7kwNfcJwc+.VrNHHProDnzClOwK.Psyh4Mprc1MTvjHU.+MY1NnNh
7cQn3EkK.7nzyAihkadPNaLJw.ZEoAuqel9W75RBgE.tUyDoeWG+GuSYEho.lq/EYPSQk/piFO3y.xCLLl1umvCSnJ
Vr7.dKXl5asts0wtZFvF.ZeMrVXV596B79qq5.8+64kyrdPBhHZ0gG.42mNlIV64YUESlv5.hXl5XqhgS+uoffCm.2
WseNICaoPgClBzO.JNBC9Lokhx6RaFYv.eWVUxJpD1tPknIFU.NIR9u3SBf3CBj2Zk.T4JrMYjdkKFNO4ph.W+Ga9D
GT5NibsbJw.t8ST6I3geovmGY9y.S+vy/U2SEWJIc3iV.dlvbc8cfYzRv/YJG.LZAJ2e+tbkUT1mU7.SiYG7/KyiS2
oL5u9.kjZUnaS0B7lWDlsv.Ex0l2YC/rha1kCJ4.jtVByqeEK0WzgQKh.e4NKUgoXIGBMNl5U.sRZf3csv3ahnbSl4
.mFF9EayoLbd8vOGk.tBpqsga/a71OZMcE.0wKPCdGxLLuYD09S.1PUrso4tXzgxm0vs.QeomAtJi8OfS2cHn.3Hdm
f0b5r2VbJbnN.5zScm4x8LVEBrhXN.J45wJP3NGRdoAnr5.eoEH/2yI7DAMGN1o.xOqbz8UD4d0klM0H.6OhkNFRfL
m7YNdOH.J5e5/GF3coV2yU58.Dnf6Wif0r9Fpsbrr.XbhxMINuzpGMiZDf.JiXctM5M8Dn3ylSu.w2tNd140egSYAm
B1.bjmXLoiJwAqUyL+w.PCgXAJWm0amLO6fK.twyHNgv9pe58m9P7.HDk6HQ79siwCotPk.UUZDt6PdYX9qsxsg.Zu
yOo53AB8C6pOrK.y+tc5gYD7I4nd65g.Lo7IM5sh47XIdqUZ.+6E33jz6BtClAXtp.jrcYTout1ah8m9nH.BVYMTe1
g3DrpwKl7.BEqtHk9FCUx4znEf.S7NqKbI48ufGky2x.1jBCkt97OQygeKIp.zy3D1i+COBoCm2sj.WdmyvFo5Vjgl
ilmt.YcVeYBJ9mYcu4SJ5.ENGIqyvylS1phvV4.PItHpOhI+GERI4hV./FRRv1SuxDLwfljN.dcYsl3+9UqQGyNIV.
+LJJFhPhLy0d/RW1.+Ozg3bcun6W3HMlw.7N1gjppl8iK+8cZe.iLcetMUFMDOu6RFX.FII1G8I+Xg7toaTl.x2xi6
JZQiq0sl+Yv.lbDv/42UfP8dJXwO.Wu+TMj4HGIxZ1ra/.wn5tN5nIx08Z0P/C.4j7piGaBfxeU24rn.5sSknI8qfw
cs/78S.sJzeWRleXzi5fIGY.5v9fZZefF95sZpf/.vx3pTIwaoxTNBUOd.NRcJwhMBqc70LHLp.VjHD6Ui7fYwfgZN
F./UdCes+ELHvAhQGp.cOdG2z20GmJO6a+0.LmDNGSAP4Z+DYD7A.nqfwA2Yg/XotQU7w.zoo11eXCNJfFUlwu.Sm8
5P7XlvLSWC1Na.Pkw6y69OZVnJwVR3.CvSd+F9i/wK0cJWz.2WbXmEhDucYkhzQ/.UnRxwsx5yTKXTJFZ.PDuuabEq
4Jv3wMk6.lxkeSbfFwKalKpzT.gW23b0G+UyXa0jTp.ygvcIPYlr7VMWLA4.0g9RTtFzeZ2b7Pm3.He8TrRLZoqNu+
zb3.8Bofr1SyzJGGuWek.f8gpkijKkmllcPhi.KUoJMPJ++NQXaevs.V048vryMLVuKJzzy.6UbMZthww5iVr9xR.x
H7aYAO0EM3fZhQ/.kzzsKzwk10en4BcM./kVfvidP8UcVjTsn.UNM8/nPo/BJZtOf0.8ndm7W+dWVvDDmtu.0yyHet
8k2zoeLsyz.bR82P3ms7BwHki0N.Flq9L5jIBo8ZZ4mv.4nE/DkQWCnnmaksm.YvFG7CPgFVBrlcfL.Rws0MLKoqEs
qca6a.hTZWAYhzL3SnLotc.d0Y6v8Jc7r1Ne0sV.CRJLmzHJzbX804K/.wkVuJJtTSC0iatJh.NaaGlHcK6lLJ/5XK
.B+X6b+VDku1Q2PbN.ZD/f62qpjBsMq4q8.LSL5DJ2H5GBUNS2b.pnGbV6CqPSan9CRP.SOSNQD4BPmHmjgFl.zkO4
ULzwF/bPREms.wzTPn+ge3j6y6E6i.9DUVn3+N048O1P0d.f5Je7Crew3eo9eQ1.i9hlMDl3A/QVGbgX.cJV+0yJGq
HWrPugf.6LDba3UwVRx7S4KG.lIe5mAHzunKjeMSU.RZxd1/FwxZ8qgP/i.SjbrKD88lHuHb5iz.710BcYz8oSa2R4
IX.XkfAEGTkjjTJJhI6.L1P9vKYrize73Ohu.WP2135I6W0rRZUj9.pWihmPA9Kx10u/ss.JFEBW0i/Hov1ibyW.+p
R2UpjbS1Yr1V2u.mC5WC6mFZXeSHeba.FBapQmKPme5mRUsp.Qbd35ZQ6XVTYOTpg.sgmZo4zPmyoIVRSb.WLZ5B+0
YsCYhlpl2.7mkaUjPmdKLg8Lpx.n6CXd7tUrSlMKdih.x0MDk+WgLGZCQ4eV.hoWcN0Bz4Fi6CguN.KCCV7iCHG8f4
xhUc.nbBH55NbR7+2d1pn.6F+OoX9HvcK7wpWD.k/CWbyoudfEt7c4G.qNiV5UcAebsn2g4F.k8ul+sJMNjl9ncG7.
5frjKbS4PMPqSzZ7.dTujZhtPnj/98dlG.4dYtZOnkH+EHgypU.2q/CIPDvd4EHvWVP.NzaM4fEGs9MEWRR+.AEc/o
SMJu2q0McgD.B87sU7eof6t760e4.t3pcshaHhWuKvzdj.p1j5X62jQ16sNPI4.p5+iaJVvdmuNDfjE.8c4BczoJeP
5GFPnr.m7rMT9bOg9be2VGr.ufu78pss9VpdtEUl.frnw5cBzB+TRyB+R.1ybI2F6l1hwMxE1R.hu4rKyXaueZMtpZ
f.rqzcDJFyllVbUh8k.XRfQH5QA+aa8nAN5.yBh9MTkyxvPDRoim.K7pVxrFV7hKkHBpf.erMzf0qmYGu6Wl06.t7Z
aspKIJoEWsgHJ.iDT6FmtAHB6137QP.mnuwWwbAcgeFoUh7.kdpxw3mURF8jwDHw.wpkIGMusF119Z8Dw.juWCWRco
9VnxFdKK.tqv8XOgig+qqu2yR.1z+ATH/4vAGLFZ0K.75ntz3VU0/GDsv15.884Wa8/LvQrMWjPW.dE0sQQUFCJCAy
X/2.Lt9FW1/dRFfQPDpg.Tk/m5RZlX7UjCtQW.Bh+qw8nKknjOvJk7.TU62djtXao7W+T+h.I6G7BQTy14fuuR+t.s
fMYHu/s7zJyD2GY.rYWhupeRY7gpV/Du.iL60BcUOEc6YFIoW.eki2tiSs1GpzY+Wd.WRg83mEx+SBxF3lO.eXAwQQ
7yVy6XGDzN.nEzHyanNtPBsf9Pz.nS3O8LDnfO5ZX3ze.7c7i/y2H/sb1Mauo.k9Li8TsQDs4wg5mR.N3RnGNpKZ7b
G3rgw.kjgYI3eKQp770RXc.rw3/UyZ05GpMK3fz.Xa/9+pGq6d1Qyy+j.PBrmbjmJYws/7VJN.L7114VyTMyAPeAEC
.MXbDKv3NB0u4C3nW.zieBR1O/hdWMh+yj.i+sHc9M4ktdHh/vA.fu8cHuwyfPqownVN.0pevy7076k6On+/F.Tfe6
L+7uxMKzP43g.qTNf/0zD8OYch+ln.o4L9Eawo7iviTsqI.NG8IDQ3u6QHeGqPO.Y8B6YVzMrZWXe4l4.LmQZq3Ivf
/AKT6hM.PSJWJbuv7715LfDd.LyfjhzFZDdLoMPAT.ZrpaZRv/ADJLdBh+.T7K883oR34Zffg6M.l7gxAJUTWHLLvO
62.2W5zr7lvuo88PHgl.z+3+7VvwTX0LsjV/.u4MRdJpb8jdtqvy7.5O/fhsm/S/7aSs3q.xOvvYrN/F5v9u9js.f0
2x2dRRBSSw3+Zz.b/J8BmEhA1JZih5c.zLuMsiShPe4HMVyj.zg+1yJuh+IXBoz/U.sK4C/YDKbvwXpTr8.l4L5l7i
iCl5Sub5V.T+eSnQvbBfZ/gPIY.VYFp8ANuG5dzJaH4.deBesqp4w9U0Daps.ktg4STrK8hjAuIs7.gBtpSbcz8M+x
/I7u.2kJuLYn+5qHurP8e.v8+/2PczvetGdCb3.mVmQYQXEqE7oVSMP.pNx/CKLzj4x7ozzZ.LJowzeWRmwNdyvlM.
9uQIj0n5X144qe6A.II2RN1KVAf1fhJOr.pPkUUSyic/UY+X34.9T1szq++d7MPyBjU.+GnGiiIgCHTcS4+1.9xory
MCLgc76w4nf.97a5cP4zi0Y+3Gnd.4eRmR0KyKgp7raKf.AAgjAUiVnzA60g0O.p9A3DE36BKlOwPmg.PhQ/vX2EEq
GQZQBD.kxiuNGnmgiNfIFWx.R2uZWUZnBX2j+A7j.35gemSkDptwx6e+p.waDZs0rRfrY2d+rk.mIDZwpusH351qBO
v.mXtmr5k7t14uzeoD.xhTlFMs95T0vLo2r.RTtRn6sm2vByrIg7.q/KDqRtHHtYrUAlm.Vl+jfSv5giLLzsJ4.LD/
KfBEB+o3PJmNK.+ATgnWGZjzOMFOID./qT/wVYqKXtlJV2U.NNLqkTL5qSpEGiU1.SGGaCxNjmFu8Jvsz.3aFQ00RF
oORhHviR.705FvdE0mlCIXbWP.J52pEnor//fcszWD.jeGkneflkugrQi+6.8lk5osPD1rsVnhAM.HTsNW2xyRZamq
BqD.pcv1/+62escdHqHW.DC9jjBDa89GutN51.8DhHUW8Yxlpntfeu.P8Oz+smflX/a2MAE.ZilfH6vNZEsYUM29.v
N9+Lruny+wrrxZ1.771VJEnfWal2tW8o.XCFTrAN32RDr4+Rk.EiRjm35jJua8wEfL.g7TkrWOcYVLo6Erz.d/AT29
oY1VZBgilz.gwQ0JFkQKFDAbJbK.1pC/LEn2uPTicD5D.htPp6zHQwt+KBISo.Ap6pg7RSOreZIL4i.yISXvcZOEz+
De/RM.6xpP6YpvSvYin6NT.gxa1gNx/hkl5WxlT.wo2HWKF6Tgyg3VqR.pogJ/hqbbaV96NHM.LWLK0vv10S+m44sd
.X6mGY0piIWf878la.JuKgJHqew/Lc+AOA.gkfD1J+brjFCXYy+.L+c3mGLtVnOQQdPk.rvSIyfWGeY7eMPgp.d4wr
4Aqj96uHzIlS.ugASr73LYbOp3YXR.6qFPj4nMlVSmlW98.ioqdJFuxuAeauapL.8A2W1eIjcK7ZT805.o9VWpx46b
qJp30iC.+8DE4AFOcsrnifBY.TpPmoQfgSI+vHGev.5GDZ3L3iPRfuZiZz.XcuT4xy+c/I9DAAI.3mzbxPXUJqj26N
+A.6eRQtBJqCVVdtZCb.EgImnJRevWcCpRY5.Kq3J+a0lIBsOSnOc.6Ky+S3J5CqXT43oI.1G7iT5moHclS0Naa.9D
kp693gFMxJRaYQ.d5VTEtwIokpIteEE.9S7wRyxREfCCbe40.4MZ0LWhq4EWj2WS6.jsFTa9wf6mMmvEXE.VlBslRH
y8i1N6T8B.WpO4RpFGI89M3Y+I.1TQS9AgLevlwGlF6.nm/gcFoi323MDS5q.t+CVuE9JrFmZ/MuS.qKicODRctdWK
s5I+.8NKzV49+yrAbKjO5.TDsuVyMncDnDelDa.YPLxJ7FcUTKZq8gA.JHlLdym+RYjTZEtV.zSbioEb44KhXDqk2.
1O96Byo4K9OBesU7.0GK67owIMUt02EvV.0UrBjCXW/e21jt4e.vzo+eMMOe4f7zV67.y8qqaHSyxjlSkrVL.nsBaB
ZqBeDQFdsxX.6MMzo3MsMpHHUQ5Z.3+rk1Tfg6B356F4a.IdqNhn748IOZpPft.kSW5sPjTPoClg51r.s25rr9Vttl
lZ5nA6.fP26vdNu7rHrzfzk.4qm+rdGT4g/mLTfu.SH5IVbGHcuJlN0IK.KwgsUlLp577K7vJB.yVwweUGVc8Iq6bb
I.G+AuNTlFQWlyaWxc.NkqUOhEoXzBQlOt+.eWvTG7BonmndKyzZ.INN5b7XOC3UIN7HX.6Bu8wyN32p3rJ4/h.r2c
VvWjHweEBfZuz.W5b0fQaXm4l3+wpJ.VUZP6hocJHFrrCtj.GkXF0B567LEq7mnX./4+XPTQdLwTe0B2S.n/M666BR
rUshn2Xg.k5kbMSM3XqVRbP+Z.GXRp/gHidal5lorb.WDmYWoZ4P4TeM2Ok.uI3UGH1vxMQbfsut.MfRIBz5RyLBrc
Bnk.HI354wX8dKTGU9RZ.lA+Qdy6n1FR/bp1X.oll6xCQW1RgxpCxO.3zO7oVGx0oWHy4tz.5cMNoFPAggY5yVMt.E
xWbWDwDvJFOzhJb.xgBp/YBtwZWCqtp5.QdJzaaNjoZZIKN8F.rn/FJA/2EV3/Re6t.JDljY27VCbPL5Ugu.HZW77E
32/wFpYRXO.2pwBAA==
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
