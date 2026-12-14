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
    [switch]$NoKillSwitch,
    [switch]$KeepGui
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
H4sIAAAAAAACCu19.e3/bNrLo//4UiKqt.pcaULTtJU/W4rWIr.iTZ+6GfJze6JfVxa.oi1GFKXlw4439f3s.d2YAk
AAJSpTjtHvP.bbqb2CQBDIDBYN7z.zYnzr9gNnJBZJ7Hf.Dtujqeu7YRTY0SxY.+4btPuof6JB17MBv.z+fsveuPZr
chex17.Husf773rP2eD2Pcd.jz1lx1dX7tC1veSr.V7Y/unVH0Zh1/GvX.d1jtZruO3Vl6B6dH.LOKd1ODf7XA2nIT
Q.H3QDfcsGtutZQ28W.OqMUCliDWxs6eud6.ntW/daPhmNW6vZtn.0Br+ebHBTvZ7mwft.IxbaV47oKQemnFzN.gR/
s+bzhfHKgAy+G.VbUj98J3oot4PrIj.J7i4df0L8dnFcDal.LqHTn9gbx49xiuFo.YsFHVqPRYKen3f0N.dux7+OJb
Gsf1r5kd.yqGfCIjmkTvzAaJ2.HM2sA9efsBFMbRh5.dyyaJfDZw+Es9iN2.49psZsfR2AqcK8CC.sRXNJo7PNtneb
DZx.HQ5Trbm19Tf61h5G.7o0jV3sezD7dbTDe.xHdunAAW5wZWFUYa.ueFErNIBNqFvWUgL.S5D7d5E7dbDXFn9p.D
ce2f+08PtLN7cCe.1tZwJh8As2H082oP.R+z68zhiu6xS2dDf.imUa0MQM72Fxx4dO.NJ6NTG/3nRt36BzZ.MDv1LU
39vPp6Fgyd.E2c486/c6zhwMq+P.nNuj2Sj3dIZ4ydEy.8+qd48zfxO5afW2t.2gmCWdAeIgr0YEOd.wPGHBMTezI9
cP3Yq.azjza9jpUPkA/sA3.fddzfMCT9NsPR07U.6DsBTqc3c/3o0Pbt.ayc4b7X6zjAO3OgO.eotmw5kHHYiv9eeD
.u7kDnw+8sLm9tnYV.+wQcOzh+U6tO64x9.Zu/hc8d6OwsjVvnw.3TmrTivMgkVyrgNA.0dHezJsF7J+O581u.2X3a
w/E73kG2h6cF.PbwJHNhLpYP37ZMj.6iLTwZPSIHROToyT.+EdBDyfO6EcWjQPo.pTpVO3p7wvgfraNa.ZbfCvmMvt
uv5rvbu.bJzMWhTcQSP3itWq.2KZx2mUWUEomf2uc.2LenXZzjnge0hnd8.D/8NbSRwn+/X3p6s.qcADfYZ1afd67H
33.aP/4fR+o1+vTgwN5.5Hsnx//4J+se9Qft.g4POCZHhihm+TL8J.rRRkjf3OCfEeJ8Qq.3f1doV7tXtfQ/74d.TN
4E9l0W/Aocglft.focvJyJ+64wQ3p7u.25F9Jg82XRFwGF51.j1jyLbU8u3R9eAEI.2s+88GbXIbzZe/3m.4nX3oKO
8IfLVwBMN.75FSX7zWWsaxO2pE.nyJ4e9TvHyr9do/O./DCc4jUBLwfbfaa/.TO4w8QVsCl5xyhew.kvBRY+ThdPqd
wWnv.ovOPTvJaXDBW6ETx.XHTS69MnohPHv2n1.78LImZ7MZtEZ/3Fn.+0zcK73ZrRP0x4D8.ZzfNxtbZHH8P8XcJ.
9OnRxVH7kK9Hur5b.8Or1+4s3J8enPfVV.Ssdwr+Lo6uXR7NVs.Cl8A5bOOLz/CXcU4.EI2B8wmQePD6Zccf.zkZAW
2vVK9sL4fZd.uwKEsPGKro4Y4NIv.NVrpDYaThr9x++qA.9kQqseMu9Mfob6RI.bJ/uxBmcHovoMbN6.NvAW0Nnv7D
iOrCPg.KdbgfH3D2kAMrb4H.RBauXfrlrXvpwKJG.wINsP9v8nvkzP4xm.c2ZZbIrk9Noes18P.4X+3duCwqR3GE9a
P.w7njj5xRfY0WcHh1.TayBuPOYFUZwbC/v.LLwTZwCAPWRbAPr2.T1Uf2RsFKnP7sQRK.76F0++nMd2E9Vh5/.zGZ
XV6zwj6H98TtW.OYQbjtHi2ZMIqRct.8AZLlnYDFvuQg8QE.SMBRwErT9xPbrzcq.uDvWo/6BDvuDTo81.gWkhBgFQ
CzmEb9lM.slUJA4UEykMCxbmf.2tSZAjpZM9+7qz8+.YIDPsGrONLYjNhGc.gx26gqvitBnYRDhz.t3a457kceriTL
2cz.77ymsjv8fkgfNAaB.O63V60AX3hK/8iO8.7SU/nSY/vaefgMk4.ar866Fy868PvdPOo.zAleNZWtCtwwDhxU./
KUJv6xVAWEOZjYc.AGjED/HaGjauDZww.EodPUtY6h9HyZxHL.sUvqu3QS8qhXA/sW.RvgFLjb89Y0TWcjO.AF/DMo
MwSxIVhhQG.fm2zLAeEV9Qs6ACd.kYSJj0IjEScOk7mg.BexHdhDVPsBxCs63.Pr3uvH5dp+cdf1Sr./BZU6klDWjJ
qbE3p.El7/n9rZ7dP6bq3x.Xb26jguIs/hQPcS3.TviheX6O48hft88Z.nxz/m7rD79fpar54.e9wfrJ+LXVae945P
.4HldmYF+b5qeMvYu.h2sguYTudA7sxwg+.nMZwFltFDIC5T1g7.A8T1lv5UwFutZSd4.2u+c0ESgr1ocOkEr.05/4
ANiSexNr8n4M.wKTbCD0ce4iVJ449.SmB8EwOlgTnOBRVw.f2a1f8JHc3jqgnSE.UgFR9vSjSzuI6+zD.Pzf984q+2
WIIxFm5.4x+O/PN1dTMIFjqA.+aURJzTzbS/zLV8w.87en8qga1zH/VDm+.FYFnaWfvDZ312v1+.vjP+dFFnGlmIgt
jR.XtNV4UxpzSfFmNhI.11uejHtOXTiZSAaR.C56+ylOQcicDkAq2.UiO/DDD+Gg7FKJ7E./nWrUIIoOBVj+Lc1.nw
VRZdkHLUR6H6TL.1twOw9tZMCpqQpzj.89bmZq7FL0uGQwo4.G7fYtTe7tL1GMHfn.DW82cSWnO23tPN/a.arYQXZr
bO9Tvs+cv.FnHqixdXF8iVs3io.nzK+1hWFAOot8xdb.SiXVS1AeRL5E459h.kbTzWAUpFu9PwYme.Bq6qM1jLHFn4
uIHg.runHM9EI4PseLHaG.LsDTU9iZrn81y9GC.2JUdy0+ASZx7bsTW.W+sbbNtwwj/A1yBr.n/pOOLTnDgo8fQIA.
hnI/bJ3Xiw5y7Db2.SB1kASu4jad4cVdN.OOnmQy3On3iXLscc.bsdQ3x5tOs+yK0oN.AObMihK49C4LsWjR.LCI3C
hHMtt9R2m8X.t39f1P6Z0n7H1D5D.j2CGFpwM+le9E9rW.f9vWv7esHxpn1vnT.6rr8qkHMRfjejca1.9QagqXwOzE
X6VGJQ.5+SEVejsCDLpjuwJ.u7E9kEGTe40Um7Cp.MQOyYLPRbGq7SEfv.1/hJ6WmQnY0kNB9A.2jyn116EbLL26Dp
i.L54/33muQYJoLyAB.3igOGVDJic2aFn2a.DFnD/VFZu/d8mnLJ.TiXf+l6f6KmgbGyE.JEJQNzHSyHXhsgCJ.Ap7
DqDafIDDniZIU.QHcCodPMcvQA83Qe.sRpy9LjvCAcOAHcV.akL3DrogFwSxT3pY.pSPk/9O91jSJyvwU.Nl3OJ08Y
1Sft08Gx.ddA9esfa706PEi1N.7bjX7x4ftQ9AZOE7.PXIFfzZxuBJ2IXum.XxgSPbjy1+qMSACz.fmKdT3hX4E9vg
TQ7.AePUAFYdyKTUdcO1.sDmyw/HlzA5GG8vu.An1kwkUPdimEyxOu.doSig4vK4JSBAB3C.3cNql25oM9oj3wYW.n
TZiXao48Pk6yIVL.xq3C9nZ9/ZIhEwKf.tJzgBz76Lo0sODo6.G7w5x0b6WQpQKr3L.KJC1D7VLgGNDqjHO.3QMjPw
vsEZ1YagEb.zJIVB1Sdh4TXG0wC.P3Ku7NiL6hWtU5oH.dcyngT+ms2C6Alt9.m6f0eKB0xFV/U8SH.VjktIRdc+R9
g7D/3.3t634O/evRAEeqeC.84eHp/et78Qfzuxn.+lJViigkUAep9Go5./2LrTRK41vnTfVZT.VZKEFUgpn6IBqL6e
.Uvb1/W6fGqwbhiXl.BuoIaAqFJiIBj1Df.ExS1N6ddrhHRBqsh.SnpOGMIZHzvId/6f.5vMtdviKnbQPN389.rJug
SDWoTJm8gpb6.vAuNO6peQwXq0PZj.mNUm044fAfL25Oup.ZrZhDfqobeNWvs2Q.WydCoB1wKr5l9vTS.xU1jdui5Q
DDs0EFZ.u86eov2O2WjehNdf.TUPjX48doExIvoQd.8lsmYOQghs4UPrAD.WO5rO2ASQAT5W7iH.b30PRBWkhEM7II
3O.N2wfqN6l55SyIqJU.5DmX7hjowjj2Yj5K.f+9Q3A50ywVOiBwF.C21UJ+Ep4cYkICee.A3dcCuQTuspQjSLM.QK
xSBoqKUZ0iaVv/.Ad0RCxTPhfKW1mNk.HAQIUqobDrluuNwg.G6r6Gs0D2oPtPkoK.yrP+/jv1t3iOMwpn.QSW5CRB
Pk4kCLFLV.bIYaFxmo35DOOdHe.SqL9x4FGaJV3L+PI.GSG4wEE7F+Fogq/E.LPBHZYI725UirRZB.lgy2ACxadqH+
hqkM.Z8BxguyBO3jkRNJo.Dj1dQUtmyR/2iZ/c.6MWXnjvc6AXuDarL.rX1+Gx3H0SVeAtxQ.ydpkVzMOfwLE58ZR.
hzqJcZw3cIkABU3s.CwXTTHTOb3R4eSfm.Nu/HTuAk6j5U7wG6.zT37jrZEyo1i15Eg./s6KoFwCFMwBFmXk.eA78s
9Wg/wBrpnY4.Yc3tl+KBQYOuNUy/.XN6wejnZ98PULjXy.w4tLeziJ542P4cyv.0GFXFLL0ucRmMjWm.HA4q/7ArVc
Uq+rdO.7NusevV3YK/8GyeI.XgNbbf0dRku6So8r.SIPclkOd17O8EF1h.btTohvvj4Tz7VlIW.gAA4awAHT54TtEe
j.gLC8iyzRlT10uv7I.+cRqXG7B7q7oCcgb.J07o6M3QL8aEmOqg./E6UwPHm4VeALgvY.L/p4y+E0LiZHa2QD.axx
fkC2igec3Lzq+.ILQocOrP6qYZ8nd4.Etojew4zegVMD+IA.J2jpeHtAwGY+wNrd.Z9PwIhrO3fkLfAz8.YjBtcQvB
0hNknl36.kziYZPuTuLmA2PHN.TCzjIJjOudmBbV55.cTiG42I6VUYa2UQW.6K09BzFUWn/5/f8R.eAM8qnBDX3ElI
jBp.Mew4msV9YB3R3aee.PYncqJxYOWbeCLUZ.Ne3wCcPzgkXjQls9.pxij7lKVmAREU4hp.aymHWrKYJOaBoApi.O
jTg89cnTUPXge+4.RGXuGNkmkDFJBh25.1yTjqV5QxNQJRrpR.SSUQ4JGAFgLBFiws.snpDOmbIVyHvKwV1.dPwQjP
ivvT6boc8S.fF1fq8LfF+39w+7R.RZdbv9ZSilcNRnOY.mS/oHeD3YK+HDxx+.hVkHs6HtkapjZ+fl.D8SuAG3uAJs
FN2A4.LuBV2O/pMuWuHVzw.yEkIRKqL+dzc2Lmv.nTXET/XPO/eonSFJ.LtdM0eI0t78/a9CN.tZZSJA/Gk8NacH2B
.8NBU7Ep82ppom1kn.+Y0+8Jqqwu87oUtb.AgRhBPs0gV9rXcGM.t/Qe62hGn0XAP0Qu.anCsWzTXwBqi8mVk.q9xq
igDpmU3Z8AJB.YANFZi8Gnpiz53Vu.NT0+6b7pHrUPkr2v.DuPA63xyFrpI4Dfc.CyK9w4AIcJ5zHEXz.sLW5ac/dh
jt3r+4a.s+AaWTT5wh3a/tj+.t0uKE/XFcOwMJ/AY.jsu/QZwHVMcP6uaL.OEMoBNg5NQK3i1b8.2VxYhn+rfPdbpQ
KE.4dukEbOeMesqBMnY.GnLclu4A7Dk8m9qf.6Hf2klnvQAzDqQpy.mL9ZDtogrv2jO9g7.3u/QlbJlui+qQ8Ta.XW
5LKiZSud6p2bIj.QaoMfWOp4Y/sEjZr.krkPlfsjq70mSG+H.RhcV9Hl771zyOz3b.opGY4ZWv35BJhd7w.4wcE5Lz
VArrSmc6j.O+iM3mVteGKlsNd9.ISVKjbwzN67W11ip.e8MlicOojXXNcdGA.qQp3QIIpqfam2YPb.YD0ncCfwagLs
AhIO.0rSClMM22f5RnzS6.SGOSg869XestbUJf.0VdkBxUSrj3HK+sS.hMzABdashm5eGyyR.3zYYd9PaQG8Zrg7K.
OWZ9Ra8RsYTf4vre.5WDlKwYy/6UDcrJK.YTlxTP0UJeLBReE5.ffvKqQkL14dztHF5.MM/E5DUCmqT86iu6.zazfB
34qfD6Io+E8.Bj1tHABGwDdoW2hu.bZOlBbeb+mNhPLLH.DK8FIOpDoL9Oo/Ij.C2BFA1+gKi2BhBsZ.AN6SJsbdOO
ww6gQB.p/q6OAIzQlpOM1Op.l06Ac8wRAl6KNSpP.vjkFwHcEqUqyrw4A.a2DKANNz+ZMFsqF9.h7qyHCFvapR8+9k
W.s4Dg01StmYB9+6dv.m2a6m6fqYtsevJtr.Jq+xdIelQswZNSrG.T/lm517d55dP2Whc.POZ8AnFTn1FNrnFG.X26
8EfBP17+ZTRwL.aDaGUdC+nwauWE64.zPCcSIQ4DZ1XwPYP.ezZwuigSDfiWgMTA.90Fx3iYFjXEL/sNX.Wr1FxR2x
VrQL1Yu8.38bDDhNdI2/sayCr.iQa1+hmndd9KhiTb.XzUcBu482ncDaczt.9fv0CDk7ugfVB6m+.mxYYuXzcnnqDN
oAE.j51Gk0kX3tTup24T.3gUJ81b1UFI4ggbo.plZLFqCSQiadlC2u.hkSH5NRJeENpgWzp.wfFe+6Dd6+23B23Z.U
HEpxg/rea2WAt0F.qbCWCQIJ1Coi7c3m.d2Kb0llxD2e+Y5oU.gEChQdIGNpzbDb3Z.xPYkF589Yrm7RuWp.aYLD4e
bQpR+t7cb2.M6u51bSuX/7w/fB7.e9QAtlplqWWDAOYJ.kkDaij6si8UcdA57.fPHwKQc5xdHOpzkc.NasdDMcoY5q
b6A8v.nE+VFHuLznfVv5SK.tLHrjWhFjR2dYHAF.6kVgTdC+V0k2WpHp.iuRJtGZpOkxgSV48.W1+2/bqh0r+kM/IY
.ABcMqpCQ7LB0zGUP.ibVbOCECSnn2lKE4.pbptKDjqX6ZrYMRS.lfAYprNh3nJlksuv./OQghMCGKQKsgvzp.J5K7
kW4LO41tpgUE.mOnNYLufITeD7XAl.aqNHHWys3Az1Nahi.sezp6MWzr0CJYEKL.CBHOl4IpDGQojQr8.ElqUEJZrN
xrHl+T6.8OmjHaKZNN5MxpD0.Jtz07Ahmuimvp82i.tcpSkXQr+JvUJFSC.LmUbK2+2w5K0KVp4.1JN+cic9Gfu7xe
fd.cNqj9LS/QinlLsX6.1U99pJ56A04UHHox.sY0Fy7nywU9nsfj0.K9/lScAOSyN+zOef.xwhlSMB7inNcfH7V.UC
KDbCL6WXTwYBQZ.opRZZsOXxXo1BZDS.i8vbPM6hvr29bQgY.fCfavIwB88NN/sTa.ajSfNZq5EyW+54/5.L2WOqNZ
MeRyVPJ63.C4+n7CZ3OtUVfgDr.QLRqRdbhlrMOjwHw.KqzDbUpM0j5WJyO3.KhlZiuLq14+H5gWk.iq/ZRhFWrUym
xEkq.plHKRMVKPM4c1cHz.hO9Z6kqVTSHg+mFk.ex7gSU1Tq1n/9Wvn.5CeuXENQL+BXJIPN.xvdw1T7/XjPxjDy0.
SsNrIdSfAOUTMd4k.1CfUwejuiGr+5HYP.K5p039wqnjN3xeND.C2c8+gXpT+5BAy29.KH+q9ph0XqnuLdci.bynBx
f4VX4JgH07d.7Jq2ko4riuuypn5I.gk3zOoj0laqIeL5F.f9KbKdU59HG70tAw.XQ8HcxgEd8I1QEC1.oeyi+LnZeP
HDdqW+.WFOHqhnsbDfdz8vA.vR5HIzuyaUsBlSJ3.uKkjkoAhZWWLbxE5.ghKMWynZWVbB8+AV.NqkPUzwR4+c/Mex
H.LiYH/5BVYIFvgabB.SZehDAFSMFSPcePU.PANhQtq58gfNB7E/.iscLKATHdmIPXtHG.Y2wD29s/Isqf48Vy.anq
D0hlQtPbhEHbs.vNU6Qcem2sKN2mTN.w1cbrAmYeviqLgnc.17FOPCPrBLmDc8Of.cGiowaXKI5OlP2z3.4OCi/747
2HvLvmWa.RfbxgcswlmncZ+5+.SaI1K8mPjUt7Ulni.S0chX67vKGJvJY2o.26323gqptpLGzsHT.nv4Ug5vg6Wnm2
3a/.D0/fy6edf/Q6e4PO./sV+9wR+gBXb1UxP.8rPcOu+mvsiVNe7x.kTGFf2bpRJ4CxVLf.7mrfIu5KI2P3uIHE.C
JCRPILbnkc91JIV.3Ei7hR+TEPz6ms5g.kItYZAfXTnQBjBHm.L9jQMh5c4Gmk5wu3.A4/RHke7JGSvlW7t.V7TNPQ
fsH8Sei4KU.dM8kf9xpbDN4ALwG.HGWM5OBxbl/PK5iA.4FluUlAa87AJ4KiA.cINbNf2G66IRjdcB.OknWuF059Tn
Fy1LS.OvzsX7F7Y+M2tBh5.+lo8bi+E25Q73lxf.NS9GznCG6v5wjEe8.IIvSU3a1KFuS6jz8.VDoXC5tTo1xCGp6w
.A08PY2XTduwdH73u.voGjOHir5ejAXvRs.HCedg+P2/sXrg/ab./JeNwMHLhGfekDkx.8p/lVWJr1f7+u+IG.Ba66
oinghDpbvalI.MtI/7XVOfu32j08u.EIXoG9HuTEEg+FoA.3x/sH58O8h+ncGvf.wqW54NsLJ5B97x/1.L161997BH
Uarrc8z.6z9aHbRP3nSQBmZS.pPD+NVoCfR+/P6Kd.MX2coTBraqKRZN30.dCP4QbfH1IVt/vCy.0USP2KZ4f9juv1
Pe.bz9/3th+/gwdZrV8.JdkR1KwlgFODk39e.7HcO2v8Unz0HlHzb.2Xt3AeIQ7Fv7AB82.t9aqh+1/XLxudw/S.Hr
f5msLVAsxYXzz8.pVZ52aD/ODNL/1Xq.stdOL80LI6+zAvci./WXGxUh/aXYzyvZw.xTmGxtSpUIoprkFq.IR7Bfbi
XTow7Asn3.sIx4J3Z7/RTwevL2.HSxA9422U5XkZe+k.8+sFv2tpN7WXR53O.PhzVtjIuFxnkB53e.RXf/H2rXW8m7
5Ia+.2GvDyuo9oyX4YtCB.v5CjzAwLAItQmQv8.LuGMzRo4caAekoBG.Egc9DU2atOqglkh5.0/A61fHxZBSVD1Vi.
PffJ3V4Eqa/fwR/r.8NAajdjbt63ptBWG.63XMURVe5+IMqafU.zYy1R6NsBo0MbbJ+.tb3YESCUSaqheQ+l.U0MPJ
utgdo28SzrJ.OQy5QTGmL57BlO1P.r+4iYuuebz/bfvly.q5RTHHaS84i7coUi.inOa+E05dw1sySXz.K1cVvhLojO
JXBNdo.1l2ejznANyC5LR89.7eh3cibPbIyYwtId.WOg3XbA7mEDBElxc.JomCxsqnFzOFEgpf.HO4zLeL1QQKLvUj
J.0kKok40lyHdYemqp.5iCwb5HNJS8eGqSe.QRLF5V18i1APE1TN.p3sRnz0g6QuXYD3Z.uCbiuD29t7oa7V35.hvQ
ZJoCWp5HJOIDS.qi/IKmP0xZD7x1tr.GNG3QVTofJoDGXNG.nJx1e+nBdeequxf8.WtIvUHffKqbc0GPB.wS+LlJnN
5bLil6Ng.XckhQYFYI12vxR34.KVnFL4rHZkmkfQRc.LMAegxy7bqRkCDtK.oybB153nnYfUZcip.kwpdq+Qw6YW0K
NIj.PV9iMBKel0CqYsBD.E9HJDpYL3ykWbRBk.uui9gPTSmA7qoHu0.xfKEheoBk09brW6I.XMNxQN7EtWqoonyS.k
UL8LtJ8dHJJPsK6.BsKhPXEsEjpPAy+F.YKw4eM6Vn2P1+a3y.Swi0hmdF5XlXKhqN.iFV0kxBXP/NG98CM.Vmv6Ws
AKYtqo7MP5.bf2X6ucxBo7P7yt5.aqb3mX6ozpiiMcd3.IXDQ3htAqFv7zhwH.x4PxkriQE/rV2gfq.QxGnXO51P7G
KiPDb.3KowS0RJvLanrnfH.k3EsiQ/JG+byJ+ai.kUSRtT3XxugPtHlL.sQl5FlOjI0Dut5i/.cNl76E3OIusfqQPa
.nwWJce6Xz2j9xNm6.ZF3hsS24SocOYMWQ.PdUAFw/v832WtTPS.hhTwHgoS/KIvoJxk.KlZQP3Lya7rXp7bK.ybf6
c70Jj+JLu+fx.fbydy18WMWJZyNOI.i/scyp6M5pTBGwQn.I7YOv2oQ058XyFQS.Q2j+Km4Mc5FLeTZY.pRw6kThxw
pl3Iyij.yvxgdq2sx3vysFQ4.hgQwaXRv2k4bYM6E.l+z7IY8mQXEuCRat.KSAt2y+dOFGWDMJs.6P12FkwetvAIqT
ov./L3R7YmxBjORT2bR.4nO8V9cfhdNXd5iU.hwiKynwql8717YY4.bq6Mpc2mgUPuFBPd.0C/XtzkmUYu4xq8p.1p
orj5L/m2JDU/5X.EAAUFDX7HO8alqO4.X4CITTldbLLua5Z0.VjBgjqdadYyifjPI.T8YCRLPc6mdY//x8.H7iUOgQ
oAg9in0YP.RcR0FPtdfZcfHGaf.a7xKqD3nDYZN1APK.X7aTX3gioQTURVhR.CLFUd4pde06YofRZ.AJQCmBb8YBi6
cL5f.NvS2cegFSFt+Cf7I.OT9okio9qxFIShQN.NeOxkhqe89TtCab/.qXid0wDAffOKTADK.kVdk74z9IEdZC7JK.
qJKxYFZERoHyeTuQ.fYlDfoGdzlPGgnuy.aazx/aJMvwTYdeyO.eLbfhMt7A4+yOpZr.mjXIN2/fHRy2zvr/.BAQ4P
NuLgwDgRWiD.mQdk60xkhQnPBpj5.4KyHFSoctI6eJd2H.ZzSozmlXuXfKUZjG.qxXoPAUsRgle6STx.VAAeZu4E0R
3T28tU.NPg3TzVRkNunkX6x.wDMEA6x4CpJfuJNE.yXwYsO7JDVpSeKo3.MgkzMgG1Ny8wOUXK.DJszVlwsTlhRkF5
n.MUMkhu/4JAnQXcCB.ocyblLFbPGjIBBxJ.HBJpULKLyk/N092s.UJOVPKTYcZETORIx.CCebykB89vk+KQFL.Isr
kVA+UYrk/h92r.JbhWN6RDocwlciyO.GfmxlDQku3zZlmqD.vlibU/3IXQFFzprB.zOIOepS4VAq2Mk0N.SvtzOCnP
SiiDcOha.lihu8PFKK4RATptY.0IdMM6WRYc5sjO3w.1xcgDOqqxwyxVT4S.eeL/A+TCVhkJsNVq.Vhe5H9dNYkSV1
zrI.qGP/7NsF8f7XZ38y.QeQZWDkk1seZ67P1.Dcwzi3W2NHN1+jJ7.sfQfBns2qZE+2jLj.lbqlmmo5pQW+E4Vj.n
jUAIWAu0BPJ+Iz8.MBREqFKtic2rVxh6.tixg71K5UZ6gnIb+.8s+6V+g2uRTYeCnv.DxMXILLoPRjEL8jV.tHDrjE
bJVGoSzfCq.LJWeKSe1htEMjnJK.Po0moyzbuoxvDexb.4T1uMCBlfWhM+dEW.orrMto9D5FBNsswJ.DAtSrWXTrTn
ThQnX.MkoS+KbAGJkCM/qU.cBkuXYEFjIZIP4Zf.FGZzW5Ws4OAPzOGW.y+MGgEn+hJ8l9VGS.+zsyp7V5EODG9G7p
.mPWSk1iw0kWp3nAT.8sne9Kf1onkuT/mW.jPx1CMn9amngcoex.hFN6uTxwCzg2cSCt.bm8w66Iri0lZRpeG.qspN
1KPAQGLWCId0.aY03jtTrkreJkJQ/.tIPAvkMPdKzDiN9e.1jVTH3eh+fDKjQQ0.VMdvMDsFgHa24fON.nN5BQo0tA
fBeTfrh.3NieDnWmVwCRw/Yh.drF33qIUnLWiFfCd.W/y23pDK4lo9Z/7o.fBp68cgZIQ90gvdE.qGaocfjbPXeU5m
f8.Rs6SibcjYKDCzb3u./glGDUQzFgLjC0/R.j9OjtLicwwqoe2YP.gxkcaal/sbKaTL5G.xH7AEqiqDSVlmB/x.8B
YjhDoRpm+LfFSS.Kgu8R1lgYXNdUbDM.yUZqqrAglLX0vqSv.hhEIbu9cVKuB3w/5.gg0722pH7vwonrJU.CktPj5x
G+i0prhJp.WoAg045J3N9S0nnI.R59eiz+wWmOP1XYw.wbToAGiedYnkUvlK.gY/nUOauKAgp/5ZA.ST9y4BGXb/nn
T4HR.ti5pK/HD/AiKEJpi.DYj2H3r9vRh4lynn./s5/+czI5SPp+kcg.xSO++SONbaoKDN6l.KyXp83fNTEt9Yd74.
EQegOnWCa9Eoi6/u.DSEr7zbnUcUbyi3n.2k26UW64ZxNdm/Kz.D1bzHMtYwLo0c1eM.hGHJ7GXHyQLAg06y.Btmbn
b/j/noaCAWj.JxAmHRt506qgB+l6.SVqJwZezgPxQjcvI.h8kto7ZcohNDVj8a.FH1cqrUcuU6aWaaX.6hC4+JUCt5
p0yRwF.DpbOS37wNInAVdl1./pXlOezZ9g/Pfnjx./fYPz+s661xuDhnC.WjF5qVFXuolwPvfu.rNR9W/Es5UZb1VU
F.n6CeY0Nq4Rxibt6p.ec0CaWFP7+1iH2HZ.fi1LxPnj3Kbr7tHk.cDESyc4rdXPOsS/O.jZ1lWv+IvN66Nlqb.9K4
yZV2BdMAqHzB8.ikdPnbMjUQ2S1Qyx.VVv1hgmhlSRWgCV8.eODrEPc+C4QgbyCJ.Cfe/w37vKpuuFALB.hsRBaxPQ
JEXBYvTs.kJcEkPEzsGBYDTRI.A2na7wbd1xhRKIKT.aMEpTC+OqN6Hy349.3DwY9PfqJvnz6rZ/.MxTSZ5Ja/3Aew
tNK.CdmSNxdOzfhzot5C.FDzhuXMRA5lIdlxm.CGXZH4hXUiIZoM67.TMpmsd4873KAx4Fy.Dnu2FzO4Z69jgZWU.T
3biwByBapmxd5e9.8mbDiah9rpYFUYrC.P6mLEd85sX99HXuw.x8budnlnIxdve5SO.FHaSqFZLdGTpGX54.WsyRa9
l0mCbjOMSM.0lQSRwRrne73WLsP.v3Tbgw6gHmb+q3V7.m1SwB8ayp5hIF+Nd.AaluXMQ6Qm8JOgOU.w4rs17YaEKv
VESBI.ajDQ5mCvV2e0IsdH.B92jDps6uLiuDBeL.bH9OoXW+PWaXs+Es.eJJMrN85PG0zG3jS.CRbx82xM0+Fi+VwL
.A85qtK7f0rpSRmis.NxewaBbZHpt5zhg2.LMAx3r/uPVl7TArI.6QDAMYh90nUTJBSV.I/h6q7n9Qrt8MEpH.mkkt
CjL6Xnsnw462.c9dWXaad9InL58M0.pXMgj//Z/l779cUP.MkZps/mCnny/3Wi+.4A+2+Xj44KXyyfb2.M9HHM/pVh
2JzZxsA.ETvTbHB6FDqW61sj.tGW0EPlx9Z0JyhAh.SBE5hNhI6j7RL1h/.y3Ou7eEd6++/48ma.+Y7LDeZbm2CdEo
M8.daZit+O5fWfDdxen.R909DMgBojgXbpgM.HrFLcveh0UTeUtTk.Pd+pJ7luJs6o88nJ.JLwCfnFgE53Hsh0/.Mi
bstEkc3/2G4duj.05cv4GNp002DEhma.dUJW+/TyRT3Nupdd.oYq51057lV6VRa4U.Qfni2YL+HgBfuf50.yHiCrzW
zhlHZF433.i2hEriOC0RWxiTJv.8xcIyFrqp3mbP/Bq.hQ4ZsWe961vYv3U0.O6KTXckTht80BsPi.QQxI/CXxZpa4
DTj5.tuRCEHyZ1kQ5pIov.R03KcmEPmR8eq689.O90WBySr1dq2ruBP.a/lflXqp6SfX93aD.tQ8Ojt8LXigK7Ct3.
AtSf0rZTlVVJNvjd.YwvbHd0iSkgoulsl.8Z/1tZWXl1gFJF0L.F3fRwgoWWEcN4UhU.6lbCxDdiMbzZbI7B.tky5J
/HS3ONprh48.vwPR75dOMochmWus.1WrCbfWyBDKImT+T.Mz9o4+Wx/3YPhNZf.D2/twGFH7QHbZJRJ.jPsyBZgPHL
948b31.4uXDF6N99LjrkF70.ZY7AAyDGSX8pyHDw.I+DVPOIlxQTI3g+7.+ILy67xYYd+ey33D.kg81YkMJQ7n3wFM
m.Kz/QeyqHktaFePDG.QV8WgvxoSwGcrur5.UEHgK6U2UVbOEBJj.GXfvh5H/dOY01Bdd.AUbkrSjT2FxQTsxM.xl9
IPOAcmiJATBwm.wt0xGQ6Pdmc1LtWM./JAn1flWTdoRcE97.KoLNxZcfU0YyL6t8.q/KmgF6RPU8lCpA5.SDT8pok/
grATPnkw.2sHULJjW1ziACQXR.PCKUw1l5vlP5alQF.5jV4RMJCp+kx5yV2./3uJYziAkI4Bu2T2.gFaa3kfiV5pc8
6lI.Pku5VFJcU+oiCY1Q.2ZiVRGukNnj6xQec.AFy6G4+wIxU5YX7W.lS1Rp7YKCXgpt+fd.29P+aT+j21iuxtA1.F
lhIE3UnKC7CT3CR.UAV7asobwONLZ2Q/./DwnhR4f6VRzflpm.l8mc83Io/gOsIao5.UX+oqqEWq61ymkRN.naIx1q
SIySu1HkVn.ZwZSyBsmhd6aUSWM.utY1oxL4tZKdiOtQ.a5kxueptg13p1Xwb.7K3t39kkNDwV+FWg.A4b3KdVIke0
pXmyb.wDFuwhXcqJiCY1K7.g1L69I9SsD+mgSCv.pNfnS5R0MJzjeulh.cMdBdy7jr+bctsID.dXh+zENU1DxTchZm
.FNvRcF5YdwkPqhOF.DRg3U3+pCoIiOZYN.541XzrXrC3fWmgKS.gIbcOMQ/iu11NqEO.7KDRDu/84XvbjQBf.Rp7T
wB+PfaeWzmCD.Zf2HeVW9CSrMeRoV.gqSDda8FHHZQTxXX.NJz0SsXYV23+DTrw.SkCENHfNJksCRVMv.1/v8bvEqU
+aQObFR.5njuutlxTuw+xXTV.0v2u893V1D7GjDuA.U3gnxT4pj6jgca36.2Z3TWcRjqFgoDZGw.a2mNnNJV2wrd/2
QZ.HmnolH0mTZMBiUrs.XV2fBpjdRYuTp5Wg.NWDVGKPSZdT7OFto.6OvXjOOLk0uKmCT2.d+c3z5RE//QsJJqQ.ez
qGa9LBtG7ZN5go.LvssW35ol73IfpIU.I8KMWdmXabU6daV/.q2S/i2n54Stn/psS.F1NflAmWl8SrpcvC.nZsrv/m
VeqYuHpa7.y1VFqgbDwoCyNKvI.scj0ISrcLYwySkjH.BbPcMPEFO7R9+5ps.RQ2s6j6ltAINSq13.4gxnwei8zn3S
O5+G.zpxeHgI/B21Shxes.tpN1laubHNsTR3aR.oyYTasI3sZbOTSwa.qxTXoIN1UqPcsAsl.Z42JpTYksFlIOPJJ.
RySFSNPdLIpKKuoX.EQDhx3JyAHZlWXWj.on4cuTHQT0HVo8Ig.5z082Vbnmlj0z38S.mXMokiTJRvdBz7Z2.rvEII
gPbburPIJ6g.jw/7m9INdxJay1BD.OKodQRBh3DLETyeX.yzJAf41SmBzmL62G.6c4fUAvTna+UUAA+.X1qyqxReUg
35RF5S.A76zKQLp2HPPl8yr.xls77HxyM25kgmXK.fovMdK3+Y/4FcmRI.V6Gj2nNiJVX3f9Ok.KLtLMBuSNzYXBdP
C.KoXRFzjhpNUSt+Hc.IuwalpBcVrkIKgNC.5QnHVA3COOzFU0ol.c6HouS5uXf9C6Lgu.xGmQPe2/S4zM6OZg.8uD
zyShHY+iMWcaF.BD5c7jwSEvmgsTBf.U2gka/g6jz4pyAKK.FMTwZohA1gxrVM/7.TWU8VrDzucFnigZN.JoetuGf6
CsUalVZw.jsttjumwG1BQ02M+.Dhqa7zuSojvtk6N2.r3fOqumc0O9iDL2Q.s1JN+HTwsqDkapV3.qsqmqgpjYCdy2
4oD.SNzKbOaaurCh6jaa.TwYHVyC6Hzmjtn9X.VCxA4A31VuRfJ5OI.ZvflMff3GybxTPGq.AR5u5tkTHQ89278O.Y
4yY+InyKaMyAgNA.NHRg9jXItJfxxGYh.ib0sdODJn4xW/EyR.R5jnAI8Ac4LrchSy.7aLP8mdvKeqmzrvq.McfNUR
zTcuOdcFz5.gtNemJru4VPJpWTU.0DkXBrfwnFqiOSo9.Q3fMblxbeGGph9S8.eBmvvrVHmd1CaD/a.gOZAVRqV4tA
+dT3q.CgeQ5PxNVSS5/Bh+.koCCwNg76LSPTgGM.Q9IVw/ogRRPLI2v/.6hwMLz2gp9rIurPM.OWnJpjhGYLPpcBRO
.y5ATOb2Uv1FVmC32.9/bRm/YRG5MHo5pd.nQylhmINUxs3XzjC.NmWfiUsfL3SEzlgT.h/zxbNT1stC2kYLw.PZaI
BBQqFknqeZRl.I+O3bHZ0VhFICa/M.hl+lutD04jhxroEv.cAKr41+DQNm5oajJ./iyGA9od4UV05ToB.681unaA/d
jyvgUwe.RZcJHejnZPfvlyvU.ETV2V/5ToXYsTXss.FM2WlSszIhPUUwM1.o/5TTXWPS2HJdOL0.bc+Z2j4sP+xO6E
Su.PWfVz3pG8XuM2DiR.ufXhtZKF/D6sPHhu.Sgmk27FLSjekQ+qm.qpmZs+mfCz7SU9Iv./kjkol8ryt6spPCv.L6
q7rab6L0vjiVjw.hufQG1UOvvLsa8Ul.YQPtTTEclwnFAMYB.Oq9e2kGc0BFFASn1.bHDAlYzJhjgu/CZN.OQa/fVA
KlFTOze/Q.jlk5zy4CzeE90N1z.Jsts0KG/sT0XQz3V.9LcbjJcKz6CPNpXC.S11NfK99PcxV8VFW.o/dWTcaen2pW
uK32.ekUN+PzzDU7VBjzs.JG2EVVwq57KYiv5U.0Y9p2WB77xf1iBVg.8j3yp0U9Jilogfiq.PeZT06o9m94mirmC.
gWRNGQ30BmK/7frh.O+euZqhFU6krg+bf.JoPyHKCV4nw0VJVG.FmFQJ6pVq1GmqD/P.TS6T1PJepxKIK3qo.4lO0x
sPZ4QYIfO1h.ZUD90XXEXjx/vvN8.wUkiUwZXECmnqYXY.+bVOSkocVGThOlNz.GuxcPJiOZQWtTMyh.0rBeoNQ0pO
BWWhmP./vWtkPkymXQNU76+.XbAZg4SJGXFDqMhf.duWG7gTps0/RF38g.VVNietC7SXilf0u/.kHEbqyfCVc5lZ+m
9.xPEJTZCGtN8YVY7c.peIWk12STL5LRm1g.6ZIUvfizKeOCKvwq.XCgu/VAQBupM5bqV.71Ctg0MVZd6Wh34V.Tzf
jfEQ/jzYl3t+C.WYkBTROTWZbUTR84.gT3HTVc5c/uWPCq0.rd7Eas+cZ1fUJ8oF.I8ub7GaTyOKFaTgf.skFuCTPx
jXgbwP+U.a0DMMa8HS7U0+XPX.Ph0cW3Dej4+O4ISf.M15fT+IxgPjHMxKc.3st1owxLpoIxZp2O.+UOD0GasQWO2F
unf.7KZ7ZII+h+pJw2XI.XgrR1UkVoLoym7VC.7FHAgovSgEVrGpqg.jQtlbP86/ugmTjS9.t2iz7/XulQ2ra5gh.H
mNzWDjFDS8zPnB2.wIsVHgdsX3RdqUqD.nGJlEf5rMkWmnlVZ.sUKwhFjgqkWaEINd.sF7JVHHJ1sNatZKL.8eD2FB
ZGKAmK4Kk3.YO5/yJnWID5+J6EU.sjKB+YQJiyegAmq2.CLda6sZX1hZX/RBO.d3UjXwHzPT45z/gj.5opCu0kvX4u
oGVRQ.3K0kNvmTLDwc/ECe.HtF5lOo2xXGt5mLG.oV3YfSQyWqr6euZ0.RtthO7g2+YlY1shB.nRHam36rJCnu8g4Z
.lpWkXBPfmsY1taOd.Fm1wGUzfeLNrz7lx.PPzsFo4x6jENTh8G.IxzfulTPDQdKQ5es.Ry2sQ4yeFwdo3koW.JvPR
+1kwARDSml56.8cBKPpiKxy4CMP7I.DkbHcTSPo6zWZFkr.cgDJalGyjY5mR84t.V09hOrIwHIyDWMU/.AybvGAhuz
qaLQ5ey.5nL/gSA44EVrtAo7.WeB5Lawdc/rCxNXk.d1ZZTvhSxL90ArJp.CaUnqTprEqLSRK/k.vfJ4AsaAyzTony
oD.3KaxP4yVNNMwR5m3.cpfprgdYELRWxRJn.Wz8y+JfE4Of449On.i1gk417ygs9ZNsjO.5TiUOb/SkiOlLKo2.cS
36ZOwfjYMaF7i5.WJpOO14kYirLnMLP.bwS+7ILjNdyGRhL+.yFo0Jbu6zK+XziuX.zjef9BLVypjgnO5U.NPzvptS
7wniS3iQ0.Ma2UiU5vOZ904aty.4tiju3xtKyPmbZkx.D91tunNJFQCRkoRf.+SR5arr80hlPk/7y.WMeHpgQefNqE
hcq0.8HSXwMJD4J7dUGzu.862txcgo+l+AiXL9.4d9rkrpgGUBuwLBX.CqpPtu1PRcil2UNT.GvC4af/6ElES/FiM.
KtnKQs8XE6VV0jaq.wzw8j23pBLXpcS3I.T2vgh7USGSrE9QUY.yIV9gXNIGAPefGuz.+bS5/XKzWYR5Juvp.H4qVK
Q/cztHyeI4s.8K5WIeR3hqXgxGn7.nZ1k5okeGfB5ZQm/.tK2mbHMjIbjsap6b.mZRa6Wc8H6dB70s5.05TvUOGhqm
nziWDT.jzOCZVaKTQTLdn+v.211+S+sJNDNS6iqW.Np405lzYSZGyAW67.VzwhzO9C5GupU9ER.LOdftLbQWUPB6V/
T.cUhf5/CF4so5mNdl.LOqzs9r1LNJAqG+w.6Qx+gw0BoepjHBUZ./mi4w+Oj7gBlS8Wk.ywXvQsOuLnyhG31S.uVi
1KR4KL/laWrRW.L01pugAP7DCi5PMD.aHwaDde0gqBTZ6SU.UE7eSUPwlzpyikw3.YTRwhxPBLWJp4mw+.YhxK8Ash
8QuZatr4.PM88lOAHEyD82e0i.GNIc6PJDKwUcM45G.tid7R+vRdmHaX2FQ.7p8eApr/ekiGYpl6.ipIwEaybIo1BP
w7n.mK7RstjUSRx6hN/d.txkPMO7HkiO6Kwko.ud1f9BGxPiUyDKtb.LBfQ7Ku8spCx1B2g.sBXyd497YrLcI++d.2
+eS4yl+Td4i1ZYv.i8C9N4RMiO1ZKmYn.Ha6VXjKDq9wXelGs.4EnhSwuKyKicc6Qo.Rr7MHKu+c/v4G8yL.QsuejZ
ubvs1s7uI1.Eb4ZcIrjS3v8yGvh.UOiAkeFIZoXfLOQ2.6INlbAbP+WxKN1jK.VbZkkXMYIEr8B2g0.xPXKq/etqvh
d+DLW.K8V+mpw2OdcGWBVf.+XIQpUWTqT+CBloj.OPxJHh4C92gWdX0g.6x7mszSQqXsz0mQY.Jc5AKAwSbtXvfJkM
.BZf520dlAR+LDUxZ.HJW9Wc7fFfsriFNJ.yIvC/AJXhmTwp0/N.y94+6JwMSAR/dbx3.fCKNELvifGHmmtBz.G4of
Xo3626wetv9x.8brdPagbD/Bj2JRI.9Q2NDjrtd+VNRyW3.t7gMd4nlEkIHhaAK.nUW5ZVHMZI8/o/yN.yPGO8hgnc
BVRbbMd.7bA96G72Tgen/ScK.DoTOxMYknsY5lmbL.Ftkkiy6B8halItF8.KXjG1UjnPrI9zHCx.QHleTrq/X7tnV3
B9.eJ70RhV+vWv3a+u/.rC2pqMXtLWfcdzlN.5dKYh83KBvKdyaM+.TZcBrz33UNtS+S34.zSdrk1+p6xW41kTI.Mb
lCi3a77Jf1tW9O.nH/FboARwyex3w7J.Oc0No8AGGXFtjrX8.0rj6nggyrGDCTQIz.dSxUcitieMhZmruO.vIg1Xma
XqZNsIMsA.X6jcWvJFIyD2C14L.UkMnKHkN+3ENN7Q7.b0Sf4PYQJw0/YZlR.LkazW198dXD8Bu1Z.EnL+lTe7Bgl9
zWh/.Vd1O5TGjTSN3i9QG.q/msJsbXltZBg/1d.GjRdcZsGyFh6zqU7.Bhwcx17cqBApBcEe.U2TszTxgaU4cnq3d.
AXYZxEI4JtWZR0nt.P9+vGSr16MzjUvN7.UTw3RUfz+nnoz0gn.oPZhOLYDLDjQef2a.R3R2/FEN8K+iZByi.hkpw9
O3T+m6t8R2P.h2YI/AclpPkcx5C/.bp9zn3p1jSvab7Bx.q7qH55d07872M73C.vc2jPnjeJbb3tn30.psNqB91fO4
xjaL1c.T18HPpHhCa1/cE4Z.eWTgSq6nbsjr5/WW./hR9jeGpYYR9O5i8.Cey7zEqvKd4plF/Z.gPMM8QV2l2exHLm
j.eBL71y3DIP90MLmL.oQNG/oOU+Kiy+HUr.DjEP89RpodvR7SwY.mRvwpBStzc3c978s.GIo/ScgbWjWSPg8x.PSc
eVq5RIx1IbTIL.Z/41PuV5ny6B4nl1.SiOT9MJ/kA7eJRZ0.36VuKLBo4SISBdii.wSirbeVHVp3LH+Lk.yS3PJsB9
zQio5DCK.3B0/w0KtFySriQNX.KeFzGriC/CslF3GS.8FnjreoESpCk2Vbg.Nbof6ypjfHoKG9T1.r2Y5HVvsyn7lJ
0nx.l9b6RiYaD6aLw8HX.cI2e+k44tOcO3j+i.rA709mHrPFMtlVaG.A+Lmyrks7Kp5XuSr.fl+QvsZ0S4hzc3py.I
N2EFLfsRaRfIf+S.z1BY3bRkjthtZdWe.iVKaLFctB/ZrYX0b.Q2mbZOJ89Y1td5S2.28a26S5k2z5T2u5k.296rxG
nMhf2x5jj/.oW39t239e8v6oXFm.nUsn+uqYFwgJ37vR.uLbewJKQ/DFcXenD.Rbc7/aZ70I/LXNR8.kgud++c53/5
53rXf.BBP59sNlHIfMRorE.mha1AdjmZWED1FbV.4ZgVCeEQaxzLjIC3.CxfnVBBcSmcuia6A.bOS6GGckbb9mAmfg
.b5xPc2BEnBF3RpLo.QhdbPppk/TxhK4xv.M3iUFC7RQ2OguRZf.sp6PIFmvKwPl36oD.NWmkYDTvznNBONRe.jRhR
J6A/z4C+hvlb.MtmPlDCkXcDKDfUh.Xv+7gA7aQwwa2q3G.mS/b/T58eSuf5tdx.N7MpyZf5siXJClfW.+P3HF4JPU
k4AS+Wo.k93lH/FpPrT0sUlF.gULBBlMEhEW6imIR.jaDW4tA20tnoMtey.ysmKvAMyG5dzSH7T.BDftrD09Z++UyD
2F.JcF66+50TsLG5zHl.Gbs3HLI3geP4sLJh.oRpRCGzmdVF86Ehv.mKcGT86TXAFah4l1.MhBCjyIG3bq+JZ+C.lM
s2Wb8zOO1Z6HLQ.3ev0G8AXlaMYpuDw.dREcvm6E9ztyMb0D.UCYUr2oAHTUAC/mx.TB2ZMgupXdxZgPou.AsQ4RgD
xnLjAQ2Iq.WCWJcE2N2uBJga/S.2Ov6QpgzghVfg6li.vZbJMhCxQmdoBzYA.Y3tkKKhN7UnIdp6z.kRO5k8UDVXmf
zqjL.2dM1sq61PYfXmoMH.wmDqIDY20TQKP2F9.rZ3n/JfUUrrAOpqx.ECkHXk8ZZ1Pls4zT.pqJVWOC2U5C8iJvP.
6OoslVZX1szS7zXi.Q3gvaLHQ3+Z9I7RF.pXZrxbq1bGICtS6w.JIXaKqU7lF0qhXSu.tFBKVgTc3r+h21I2.bVRWj
vtQ/Qzf3od0.OrnzaJLwAERerl+Q.kJIBQ/0dbo+Fwm4S.s68LgdRrurppTbTR.pJ8sR2mzS10QofwR.ByreP33X7/
Sf6DaR.kYO8kULVnxRScNOa.ca4f/yy+A0irYOog.jVJoaVhW45jYkguf.QVC8zzMYnfAr67E/.8We3/jrsSH2l2aT
L.2xI7UNi8mJg+kcpu.7rogryCF1HGdryRn.Swh9Hu2yUPMtbynH.yHxviUORa54SeE7T.7TiaWTw6bYSR+sMJ.76i
xmprl7xi8x/EK.My5uju1LF7iVJLLC.s6/dlpYuowhv7nP6.sgP3xmHe7LqllQv/.rSK1rGeKDhs++60i.POO3t5iF
2c7Ka6VW.1J2LvB9Sb55XgJdR.nFd+cYbjGZtdXeE3.c0zeEWLyDoxGSDIe.dz45wxhTePRmnju8.Yzw4jkdk4EoYg
YKF.+Nt3NDD7PcmnLJcP.tekiEUeaBVHrAXii.StaShIwdIaCm4U8y.ewykL87x1ZU7dIHF.kLk+XsElcuuO4FYQ.N
CuJ+Sil2n8tDFuJ.Mp32XVPun55293Xd.PX0Tx+5IUcobekG1.fAaF0BggPSGpyFNa.JgdeJbmglVdpVGBF.ybXzGm
ZvnQBjI746.BWCSStAjzEBpmHya.AatiulR5O+1GdUe8.Fhbnt/fGrjciyURr.gSExWB3UEViDf6PP.J3oiXAD5uxA
M8oU7.Kkp7ZbLzq2VxNV8R.zMMdDh1yczYEcF9R.+LaAPMeBwIbJ2eg2.h6sGJorhKZZO7NuS.MRPQndG6TRVx4eXC
.lJFq/lVYJwuFiQ9b.1g+2ddW2Xp9/3tm+.r2tJI1OTQ2MwO8AD.ncsMa+w822nt51br.9+rvZ6HWfa0igaiw.p+bB
6kvKvMtES44d.DMdwoWZi1xYg5Ibp.I1MltkVfLv5GJQDq.F5S6td3r7bcH7cL3.B8d77YMFH5mIHvcn.Ogvpd14Aw
DmDdgQI.1bRZ3tP74/cvnq3S.k7EA3IgnzEq2JZuR.T6ECec/Rj1dF539U.ePS/+xgO3dF3xWnu.HA+TuYrjDc0CuC
d3.sg6p2on+eGU+aY92.oNVDnRyeRzuY5qOS.TjKYiOTjb98dHLbO.+sevB+/bJ50UQ1j2.DaHGzvbRbOToX+2d.Gt
rXF+x5MMltOiDZ.XNJ93HI4Q3CPRXcs.aVKSQlJHpp1Lp87T.udGHjV6f40RDDOg6.YZGPL+++8avtxcIn.UKkqzR/
Xy+2jsXtz.+up0f42NlnmW3ZeR.bhOGQ7uL45xUmzIm.DxT/YxWHY1PCWF5f.otiWvftFf0rZjaVR.+333CMT4PkbC
HHUO.WH/QHpz2y/TwdWAE.frXJHqKIrF7eskf0.2cRgaJneZ+VUyiYq.3Fyr+jEzd1kyh2lB.t45d0K2Y5codwgwf.
GPxanYSMeJM3eiWY.8qVZ0I1o2ExMIoAM.IkVUsyg3KquQzK96.pp5wb9Tq8PI29bIV.HV3ert6Rgva1Csuo.sUm78
nkL9SpXUh8S.NnmqkgTotMsj4OxV.n1m4QHInAVagYEz2.6j1Dh1/DmJe3NAfy.IJbuuqxW5ghoXr0a.fKyWKASw+v
e14p+0.ySaeO2Fd1r6GVUNd.hACxXjipy9vsrNIw.dvEnNys4hjStXncf.HVvg10Z3hKFt1doH.uD7GIO+f4Bj8lUh
V.AHLzi2ebzcNXG02A.5PCVOj+ZPLsASH3U.AoSoZ+ehh7KY5uHH.6jT8uGgW8OaxJiGG.zM2Ba4VoGtXr2D2w.Lx1
PHhPHVsF07CIw.4c0SMMufOpE2tPbW.sUcekq9DYL2YxcYO.+kSctA9z+Cmb54+m.WhjxzWlX2wg51+IV.E7PPrZjU
PtGaEX0k.TTtHldjHRuVCvGUo.+0NivJWshBQam5s7.xrJKal1wmDisSCMQ.mIRI8Bnllvk1LtCS.gwJXBd/htEO+x
afz.ykpHSMkaWwD9JPUI.iXj+9Ep7b4BeeGr2.WUwAJL+sUylMPWqh.e8QbLZ6XYaxF52it.ypOXSKtWhvOU6rDE.f
sBzqP7yOa3XkHCf.iersCzw0udlmVRfN.VJ+9wEcTs1ou9NFU.9BXKmhQn/Cxwvctg.R2rJUC+K1uemwJBc.3tUNY2
rZ3Ha/H7si.WLI4sWoGlHYMW4q+.LYY7y9C+UJWtWsHk.ShmGE/aTbs8wXNqs.QPXPbVorFtSpeu6N.IzH5jyzjlTk
1sn6P.itRfo7qNky9tU7Ks.TWJALlfUprxtWNQc.EdtAbfK5OtISFcK5.Gj/Pla/jJBopm0qh.MdEtp9AmgyviHRlx
.UvufwDtW40cX1k24.BCjJ1+ocKyUgi8xR.Co+QUAl+j4hZU7CT.cixWBJN9ePKEYSwR.ACoghrdPnpwvAVE6.kOQi
hkquDqaV6exT.TjfuyLlsTVJz532x.1dI4HtY8HU7gxttE.WxS61tcLPGLIcQot.GbtGAwdHH/wguZ8e.6maVqkBwu
NS5WCiJ.NKXQMmeoRA0DBIT6.y3lCpYdg6f2BnbHc./cH3hs+8lFEcu5JZ./clbl3cl6ZvkPoGq.bQabywZYYqo2ub
Mb.plFLbNiX9tDGWPu5.zN0rZcYwHtljrKkh.hLX6QkegDBWWRrh6.SRAtgEAxWh/MrkEI.BYjYizq+W+aEofFC.iQ
GQ24dflGWCMiBh.cUDD6tMVvCSkZG82.nQJZCnVTOAwpttri.1lXlARzEifKrD6fH.R3nmd9EDemlxJy1r.xLMMfQV
ztw5dGiim.moL/WFt3HqLfaNy5.HYfOSjbvTE8FVm/c.hvJRbalFHEtQWge4.h/uUCpKdRq7nRnfs.ZruxA99ZrLm1
9Tci.8PYwQqosHPZFNnV+.Kdb+7QQzxq8v5sG1.Xaem/82fhhMWzSaO.vzmczSauw7CoCJaz.rIURzIEhG8NZk5nv.
3fGWcKIwUCVswW/4.p1nnBTj2eA8oOgNF.4rwHq/GnVmdEaV2s.n1jnExVqhZ/0Lzdx.loPZzAuBzEe3INGL.Hutin
O060zv7e//4.iNkBHp4aLoLFX9Ne.w+sQevUciwK98FPZ.z06dvcKUIJfB6CKE.S+wCazeEf9tpNxqN.Ojac2cBWA0
pewRaN.LVoeEWtIWJFYIAb4.hljTDf0FsuWHTjSe.jUxvT/n1l3vON5lU.m4a3ytyIGUZBj/JS.8vIsPQDXCRx/SK8
l.Par8Ga4SC7wf9uCe.otyfZdn/07YSw3k4.+zcQLHvzeWOL1aRz.yNEATkFj60f0Fnnx.7Ef26cWzOmVbdt47.l+/
caPP5zveNnRes.9u7t4PBgg3nuxAHK.PpzMAJ3GwWzqbDZ3.mo0t/I/17Ss7cEWT.ks4Y37BmI++zIs/w.TbPx/YtP
LVZoFj/7.r3BsN386y3tSiN5Z.EsoGr9wR5uL3nBb7.r53tsfPpp9Z/TZ3I./onheeJX8i6TLI74.5C+Xkb9cRv5yG
fnL.ZeQvl5G/XEb+chn5.y2VkqctIiQuoWhbR.Da4mCVPVs4FGyEQs.nL8N080K7NuuP4+j.jZQHdj7NQapzI85b.J
xqiqU1R3bMApAln.dC5NGZTpMOlGnaoS.KKZOA/sR+V2+kTxX.s6WKGQ7JLs6IXd5l.ZJHah88U0A8yxAbG.38b04/
0Gg7/PFWVU.qMX5fpBxvvrjz+vL.KqvPcekopyDK+7C5.N3AqXgM3a/09nGEp.6VQyoDw1mfylcHRD.Jb4Zu7LcMFG
DtXGy.5zLOGd8mlqZfZIMs.JVNqd0ac18JBTMeI.52WNGhSPy08otyJS.fBG8oOWrF51A3KYP.CUqIfs7VsH7ZRelT
.l0AFXWdsbUboOe7w.j3kwbm0dZUYRe4sA.8t8RrPXmegE3VtSN.NSX8zvYmH58nBvLs.cWCZR0qky/UMCzkA.JAZY
FPwvW69ePyTb.LSn8j7lIHwrhv8If.t9ikuXvT/JFNtndv.tisoY1e0J+oBSYnz.z279f3gHZ+F3Lfh/.rfFU2v5C1
djXTKvZ.mTtq/c/vP0L7ek2R.+X83iPniGf9ZWfPf.P4XBlXj8j/7Ja2tw./K5zRF/Ud7W7Qrm/.bDeguuoIiUh28O
N6.PmBuzpMeuEGRmUbE.veO0ZUbmbIEA51/U.SYMM+sdXtXUAypCW.8F/FaF2d8B768SXf.vNrWBvZbL5JVqjfZ.Bt
j/U9asL5RuJglO.VydksL1Zchc+wpn7.Tzhr2TOWPUI7LQys.hWYYDOZwnRy/R5iK.tBtMwVB2Z2//0Phu.o0BnVRe
CP/aHFwXf.l/XKOrCD68ATIjYm.F6i+eJnHq69Grrpk.uijpCSXIUl7j5xYq.4X4PWzr3xcFQ1oDA.oMZZ853eIa7O
WcPQ.l7KExr4KGmiLm224.lt1kldHheyzUk1zr.WatyheuhnUZyygwp.smB1SktICkhbNN45.d9rVKppiuoLqBAsP.
JZ/iMatX8jCKvCay.0suPDGjwfVF+MaG1.qxfF1EuFnamuk5R7.y4XIf8PTh99lFNoy.5NvBJWEh1/Iw279L.9GwjO
xxfzuxgBBP8.Vwywr+gG8x/s92JI.c6E4waiOLUX3IZqW.Hu5JCzN8PwbOOjVp.wZQy7lWUskRm4/+D.XTUWO2IkKu
diT4wX.qidGc8vsilHCDWMF.F4wV3S+SpTW4X0in.C93DQoTyi4oGlMcg.49wg32nODUUnXPgX.i+OoFNqEQ3V6tKs
7.8W2kyVzp3w3hOLSb.jrOIGmRDeMkMRqbM.UZKDjNnXdiDIzeVs.CK0njkwa+6REfrKm.nqnplDscMGmbMar7.7/M
NjGtFWngpOGNG.AL5cCVVspBVts1Xt.uXX80gnI1RnQd+SG.QK8/xi6rSYP5CrlG.FJsRl7NUApi8Sw+S.NGjVTAkb
lb644mwp.adRvFN57WdM9LpHD.Xp8eHLC94+N33Q7P.6a96NSQkf8WsfnuY.MWRuewj7lBZcN1LW.W4U2SnjAAYOLL
XR9.d5X8BbVb+6N7KUvc.awwNsM3EZ+026UcT.u5E+578vzSCRbKaW.LzBvqK1o5IM3SgkI./S6IVxG+i+541sEG.e
xP7lK2GTuzU9mPb.K/JKoWNU4rRuc89B.ydPApEyqIwm9Yn7l.xyDlm4RsrxLu7GwE.P87bbHI+u2QCPC1t.GV8/dW
gpdqg7X7yo.QOgizJekI0qU1uem.1BC8/0ZCSLa3tl+w.SxcTmd3ZiGuXcRSP.cTuulJ0vbZSvL87T.Ux2PAmmRJnv
IoHPY.O3PsC3h+Ua1JddIb.2OXzVuvIucWfaljl.Q2QtXD9ar2si58t6.nVuRU51XNhmQch1w.rwhOtJPSpchz8Goy
.C7P/pLbbkxkstcNQ.rhdy1/vu4C3uJlBp.OPS4+MjFDwWa1ebQ.O6bpCDUXAvnZJa/O.JUQrLG7DVxumjDdL.XhRQ
sIS3ccJhN2mG.l77WSeOE+8rU1s9A.kls/O4MlTB5V6FFF.CnbBLNrj7t2puW09.5ZMq38H3qY0Js5Ja.9jUSfeShq
qdtrSLo.ulDuQLv2cOjMoxaD.owxCn41CzuZHOP4b.LHI+RZsAjAs/f7ep.9a+0Pw7ca9c3koWC.Fifk3hCYKUlyE2
jT.SRr/lqih9KXVZ5fl.CnfhMKmwJBziLnv2.nEvISaHM3/xKsuDH.E71SHyVbORkmWfh5.UinEb55UCn+ipFL8.Z7
36jporTlzE8syV.yWYvESDPCVu4js1G.k1nIEu8r3c7Y0ekB.54ErCxcbOfnN0Blu.BnSALlBH9jN85Y52.k2i/rDN
zuhgaL52R.ffg3RKbzjIsAlCts.kvU2lxDkhjta4IiS.fupFq7JpnUShdfhr.c+ecKdNiAik2nQA2.j5yiiNgLUOtU
Y2Q4.u7R5aJqZ8GjXc8ky.Z1l7EL9VaNZFCarw.9uB15QCm63F8GfvX.BYyTaQdN01sp66vI.5ToK0AnQbIRNcG2h.
BbZK4OxK/pD2Unar.6Iin9f/hfnp0xM/C.71Jd7W7tw//8eBac.+edPMzol0XVeYlaE.uUSFsp72yNU++HtW.92S66
ZV2dePwBWNk.E5OVmXWqli6etTJc.+vn6efFCrAjDxcXw.6uJyWgoA8e0jjq5c.xqUgyKkUi6DInD7a.PFGvyLDpys
ou3XR1.F4wnHduUOugje25H.yOeleMRqE5A1/OuJ.62N5cie49GBgkFC8.WTy68lBXSmVOQWzm.DAGwGfUlqbtMZPO
1.7XmY++tLOP5EajKT.k0ST2vVvYGqS8d+X.hKw9d1PDMVdWq2Zj.fzSHa1q1JCOz8mo2.4uUilOdw2QaBO3L+.IUm
PjjxxsCIvJ/m5.lJdT+1iBlePG/tAh.67qAjifqVSDmyWvV.KaRxmoR991pfp/P5.6n0VErsM3hdTm2KY.hlfXmcTB
S5nWMozr.YzCvD2Ngv5iJzTKy.6elu6eiQm7DWysq2.S7Z+YTuVbTawzGXY.5iLWOfVHS2i8PJP5.kvbhUJzV5JsVT
46O.XU931U0RvIk1uJs7.eaSorBd3UhmBiG5x.7TNgnQDzt0rFYMKs.IlO1W4ajTshVRasg.On87CnJydjD+QjF7.g
YsJsoHt4Jofxor1.DDXyidhAv4R9+mcf.Q6EEhPj7LY/feDsY.9C54CpfW3z5ju4vh.bOTcU5t/YBtJqCvW.O3pIIV
WBl9k2jlS1.dOVTmaueEWx+SWDG.auqL6jQKcI2W8GA8.KGJc5T6Udx1MDSFT.tIOAiHHtfIJdErxG.jY+2YeZogIv
ZFVyM.ztEU+sbwyqCAC5je.hDgZ8ngrMsnzNjda.m+0SbfglMMmQeXhC.fNTwxuBkojRj1hBE.O407JpcOXh8rYZNu
.VvCbU5w+a4QxmvUl.g9gYApWtiVe9FBQG.Ollb7Pv5c1hH+9tZ.8POZhuS1s9Hnnfs6.7Ft13VzLUQxRLHRk.YeTF
FtKY9gWzF3bd.Xz6zPd6W+viRScpJ.g6sePXoNsAUKhwTp.SygcMv5B243Unjsk.3as3u0afGKQ3mqqA.RWPgWLVHF
wldFNos.bhMGvq9L8TNSySDC.RE8ATKwcWMghssqb.zqDCuYULJN1CWaH2.q4ia1GGDFhMd07a3.dFsfvd5+0IC5+V
Uy.DpjUtRgaTkpmaG26.4mP9pXmhTOPdZ0Wc.JdPOyh8HtJ32JE5t.WaIsIZ4MzNuS9ldf.qkfI5YyWdrJ5zhpU.Xo
XNDUcEItWCCp0R./kOIWELaURaFjhIX./NIHjQPHv4ZjQhom.WqzcNPYdYJG9Vroa.xOVUlqZj+OOFLYE9.w6gz5YV
DKzWZaVs4.kWTrMH1McJAvT94Z.NbOSHxsO9k0UXx0p.eZMtVnRvTFHeVlFO.S5rdUvotrjHB6dNO.gx0olgROltLD
s8Gu.5HLnzhBDPEjlGhbe.2nOc4rOtnXpSmm4i.ZczPv1UobLzSQvGE.froXhMsrQbh6mEeE.VbDHCw6riXalQyr5.
wJXjDKQEoHuI6uJr.wFhWEWKYggab7UWI.A0KEVUkffr0uNo5Y.jPXcLq4rHmryS5Vr./8KJE2jZfSmeWvaO.mU0QO
w2146vTEK06.on3ScwEn733Uv110.SFPQ4DiiEznXAyiA.kGXjRwlCojmR32fY.kkRlAO9DkePps6mx.CF4v9DlOAJ
OwLNLm.E4XASqoH3aN37FXn.5G273z14IuOoucUQ.bg57emmTdXTi8BtC.IUk1BNJ4ZaV5MgoL.+mbvSVz7GbeJCxx
p.0SIsv3/ul+YAoQGU.nknv78DMPLo75UWc.4lq9lf5edBX9+Tq/.b9izBjueoyQO/IQo.NcBrePFpwnom5zg9.Uko
UNSd06YOMHwOP.EbGvZMh1/stV9XNB.GWpxisTCAeQT28XX.5zcjscR7A6fM7w0J.a3J3JJMOFtIR0+mA.fmy5kCNX
cZ8cuTGc.CcShj/bIJUzJr+Dj.HAquvNY3NeEbA4Vv.3GCRDWsnPuFOUnDn.kxdAKUubakaT9Skz.AtADLa33qyfCI
Khl.GgwlN8SfkwRDQrN6.wQeth4LUF5NwnycW.Wb2qM+UlOa/S2mcL.Oq9e1JnlSi6bCjtr.X6XFnfeP+hev2nvv.T
nuZCtEjP7xAMhjP.G6QsVOs7JFCaqjws.yvNCdWE6J92jN+1B.+6gF1ATFF6DkcCaB.FqLXJTn0iHy2amUt.rfDWAr
KeJecMpKIx.7Nu1DfyDDXw0I3sS.XItebAcMbdphDNsK.16SLmSR9J2I14W6J.J9GZwPUWLjIeFVbw.5fubJCPEkOZ
gmnVb.O7D9jzGat35GoxbI.hOyfnX5dEdZlO0om.Bu+KsoktKWObv5K2.0nJMWQ9ypeq2Wo06.TJIOf1nJayFF8FSu
.o4xPCVeK5gMFAvsW.laQULkDA6Gy8KJYt.vnqQX7pWNttQVzGn.+iJYUVtu+HirktFq.pJPV+F3jdSI7JpiW.eEyI
jmV1x2J4ktqx.X5B1bPX6jPlcYo9S.nhGQFoM/V05CvuC+.0/vTqoyt2ipJob6g.4cKc5xuJCnCjbNpy.hCPpb8G4Q
BPQy9fx.HPhnS2SHYcDohhPW.3H4pHgjvJqFsPkJH.J61h+uXyhn09S3ly.mcsf9mdTtEv24ku4.0zd6gXuDTovWvn
Nl.x14E3VwiGRMhv21K.uGmcmeBzHpQQXYXX.mFW9bPQIMAXA6txx.Ll0QE4EVKJH/zoqg.XAJUlkZnLu6CYuIy.HF
qvJ5i5801O7wvk.6Gw49C81ERCdJY8y.Grob7o+Hc5PdADFj.3w/3PBcA65Oqqyiv.c40bDLA7nty5jrk4.Qkdvhoz
XMtuVYuyH.3njz8CtAlwXsF328.5XAaF/MoF1qOUS44.8PzmRYcK/4544L3+.zGhY4++UqKlX3MNX.Bk8l4+3NpiDk
A6zd.fTYNL6Lh3J2/wMfE.m7T4FbEUh5cFw2rl.g3NYusRGoyhVtDs1.Gxb2gDCw9dO5qCMK.z/mCYH1bJQEYP9qF.
0XIrYBKMkGQvXx2/.l23oxaPvJ8VozXm+.HrZ55cXhGEQH0zWQ.r6isVNIFIFMBoIHF.loHxdmVuv4Qz54FZ.E64CK
lZgZYWAUz+K.J6Q8SmQMEXeJBRjT.eoyZ/JM14KexEG/E.DAxVs16mfMvKxRPz.iSsTgTorcf4ZZRTN.4D20pKKhtw
Jp23du.Me/PKrkm3zi+EyAn.AW1xAfQsdmoUG4W1.RWPYx+uxOTy39pTN.NH0dagbqq6VOzCRB./P8jzeF/RvWlo87
7.pALTEQa41pTtr7Nf.u20mahxQVvk/sS5T.Nkpc4N8V5Qvj+U4x.0emT+l9B4P+/BIFn.d1amLCidsL9EnPj/.Uxn
7F4WM6xn7/3dH.jxN7yCjtdcnwccXt.hPBEQKoyPcvc5NM4.7Gz04iHG5MDJov5D.oRHJhYE7wIUBqbAX.RjA+tmpn
QdW2rH5l.ozJCHsK9jCNnhD3P.4QfM6vrlmpeCgKg1.Y/rQpalDy6UNXZYy.dHG60EWpQpemCX2c.FKFfnB60XoCp9
hzo.O/G/xP55aDWs5TP4.bjCR2nODSQ5pcfTt.8iSkixKQrph2tHzG.Yd0KWMLf8ZEToK4y.PJJug9FSSf+4oAPT.b
t+BfJdW18vSpKnj.2V7sSl5rlVBrcaQf.oxKmY/PaQfnzbzre.Z0oJtmVH3fRt4eHV.Pl6r55kjBXMvSOtR.UN9SlH
pTSgvxxUop.JcDI++FTt/h+9KM7.wKtDEOWm7r9Rl7VE.CWG+iWL/+jo27DQe./NClizKfzMQOYlab.2pOQ/bDFRmi
MW7z7.KJUmKe/XePSzi/7X.PzL4F90mnz3HH9PA.5wUxsTpVWED+V0hY.vqCXv5KYf+0k5gp2.GNPI5hnXh+YzV/Fw
.aUpz87DFeXpl5ziQ.bEnpzJJCkkOQSP14.3gICGsVzKgipFogE.JhUI7JifNzpj3ybs.4SVw3LfuCLaSWFEz.i/R8
7SFVd1fkyh6B.hCvSRrpmJfMo4bJw.6WEa+8PYE0lQJB1q.rJgHyJmwj3DWYN3T.NHIuOkAAz486zaTe.7Lpe52Udg
Lh0Antu.s9C2I1KPlhYIHmxZ.XqlGlVjanEV4oeMJ.LfgrXORWsjmlNEii.JCIWA2tJ0bCk2pnc.r6l6VaH7YDEk+Q
6F.a4mea+pbVYOX88Ji.lkgbJHIfEY1IiIWl.KCQV5eSi+mhdn2Ii.kjQ1oTMBUQ5Yqsj2.AWUuA7hkneBn9vdE.n6
7CtMid7QHOZrLm.U6If13XEf47PmQrU.w/3Okl7M2vDjd6gg.5iWz2LU3u7Q9dFUa.2VdAy75qDS2k+9aj./oEO+4N
ODzMVsrck.k8m7gUtkMK+pHcYT.ljpksJsmHq74Ux3w.X7AperXwx4fy4PgN.qxw6UyCOoTtWNByh.EBs2ETAEGTlG
RQgM.hXpQ19RvqHr17T73.+dCcTpTfkjJvqU5Q.U5BUw6US1besetTv.H7KApCpsId3KDIY6.cpob0t0tvD2qRoPe.
faFGQ6wWUgvD7iQ7.zBVPLEzr2D1lqpcf.LaUE3dxVpdrro26z.ogImm5DlTvu8ncZA.i1onqzbvockH1iTA.YuqVB
1rR0hlzOlFy.eNW3hKCXd7vUQqaY.UrJDh0emJstBSfSE.MhMLXQuReISWU196.qgvlMSCV6p+JG8f4.xpUcnbBHlR
06J792.9zoXGN6Akacng9K7.wvWos+CObyoudfkt.7Ucj1IHL6jeAvP0z.ZYe82fVKfWEipYK+.LuDdav3xDG5cxmP
N.FZu9uouo2dazl8+/.f7FVunUHWTr5R7hh.obaZ9qs0CPz7feBB.79jzrS1teLzBzDRB.HHNnBEc/oSMJu6q1.0cg
DB07vU3U++Fr3.1vdwbw24tkEcFq5U./1YP3WO1/+6cHPNa.uaHDOf0MRat/tVvL.1+ATx7sAzPnM4+lD.UQ3S3Fb1
IGQYPuoc.XJx02vv/TN12q4NO.H812iVs4fDlC4RAd.avkjchreB5SsN9qj.kbgpatB9fa1KO9eO.ZGv55dra7RgpZ
y1t.SyqVpOsSOpUqIN+c.VxMhBy2tLyZHxnQS.sBGi6ZpqwKqYCscJ.Ug6Nr0FGdOdkNTdm.S1Y1FsZWKxayUaTy.U
uYyGRBJ32IJkuOT.7pvuUfsAdksDWO6g.sKkpLzI7rvkukzpA.i6/1nCAS8Yq59aKr.7wIYXl8umHGBMp+V.X6E03r
GSpodDbyJU.4d3nawz/BmT6w+ct.WKzwXDga7X5uokaT.H5Tdz9v3plQPvNqw.wKwNbU03xBLUUYAA.CZjct++LIwT
U1U10.Be2TI1YZyLTwouqw.ckSlPiU5nKwmiWfk.RPY8OdnK7VxvVJTO./w4dCTU3IJC7ObYv.3XCDXcbweO9wn5En
.DcNkQQw144ziEnS5.gndH9KUrKHaAcMak.ZDXQQzJLJlHNRvMk.q+1Fgfd0j8XkrsUj.NDjlwcEEOSheuUJi.8Dx3
MiuVgtJgS8/2.Vz3f+dogj3vOF571.5efdHKvwn3Lob20X.k9pWMppNfgfCwRnn.MDN0xnaEkdV0Zhvs.jQ0jiYMxs
eco5Nkf.bcH9mvA/422AXI3u.ENB+N+i+fpKWlG+l.yy+DjFr6blUSHyB+.2qXpQjqLw7kmv0ke.bwUEwrcDi/7mgy
Xc.hTxrlzPPoanfwWrG.Y/bRxvWDuSkcyeuT.40Ngv/eOj/YZPn1S.57om6fbY544wzUqB.m/nVbf9mKO7uRJN6.OA
/haWWxTp6G4c05.DtPPifsNxjydwIri.viLuZJS1i4ZQ0OCB.AQjSm3oQxOX8jnm1.oZCn4pahUg8KR6jz.fN7UI2J
Vsvvq3uvX.At/9WjJ+EJMlJYsO.Izdhpi2Lbf0NyCzR.Yfg9KTLA9ftfh19+.CYyXuDEAlRNYCqsM.73fZfvugfah7
2jw+.eFXH7v/lhvFV3TDy.Jaf7owl0WlhxOmu+./avi9F/G2r8qTpsq.HavE669ax3/VOv6r.1vF/TK3jzFEFJDDf.
5gtv8mIGYSkDUl+J.HlwtuozyJKHrD70Y.rtHKd43QiVD8wtjl.7xpY1oN+QGU3/otS.Hf5LuSRWuKJKXlKF.bmjPF
5KdK9MF9r+A.8mhFqWnwI24bl3Ml.ofi1Z2NgIH/D1TQt.KqyT2DhJOsrzGMC4.izuAG2lJtzNyL7H6.k+raQm4tif
7mse6s./xwX2T/ZTTa761r4.LPeZWZLgB8SoXuBY.oQNS7t8E0flbzhNU.nmwWzjTHLjIH2pRy.nOzJIR6T2n87wcz
a.A0Eag5SkKgP6vwpm.06T5HFEsxHPVWkOu.XLS+GI5nLgXAodEG.pe//upzNvJ+AcUIh.vFJHzjycuHB7rYui.ceu
AjCBoeCAxfsIg.Uds7nkddH9gr0hUI.VcETGmVux2gMSBPY.YOfQ92s0Y1Tq9M3R.8aDT4vFWF0HsMzcE.cTV68Yyd
+u4nNgXq.iuq95P0FRszUUZQ+.6vzaOWG3SJ2Y6JFF.s7SnJyhiCuEIUD6J.n8vSei6J8hVPK1Ap.LXP7UllDZyuOM
vg3.pvtmqUVUooD0tVVg.UAxk1fAwX2s+cxR1.wEyhZcYPvzjMjNeA.vjDXgF5Y/5nXfr4o.V/uZ132+KFn3mdd8.5
vHhySZLTewNxRml.WtunVZWwZ5I7h4dK.zWiDXpF/sK6fEV7P.GE/FuvyAoze8SBF8.nRARv0irD9TXstV3.Q6XwLp
OfphV3w6TY.LoCzNAOMvvcbsj/d.8Qp1WlTtTJKNkRu6.9lwU1s3iD8U9WkOk.KSytFbn2v89nXjEN.aZ7zRf40iWY
kcMKp.y2ohnSq22a/zzHfo.QqpZfZPLuDpHJRws.XaFTfr8zOO3xsMF2.cB1j2NaBixaszX4F.z3kYDsZBrHTWeG+7
.ER7iT25U+2FrCzP1.ZbyKjNaZHWGq1ffy.Yfu56p6usq+8LNqD.9zalVerOSgWveUPh.QptjwcPrllifSkHK.TDLr
qXdzYjj0XLRx.SJvhJgZ/JhW9popn.hZtY8XxUkHkJpiyM.3FCQpGTujwUGukzi.juJlSdIkZheHczQy.xlFwfo2R5
23IX3a2.+a/fMi3sj5f4lh0y.mMb1BK7DWhLPqK7t.KPZiNcwysIHBqCM1.wjuVE15tp1l/7rkC.SeDvgIKwOb6n5q
sl.YhxFINunHGAY4O8z.kB7kbYvjyrUSn3Cc.rfoxjsJhyjfJrQG0.gEU6dMMQb+tdQ8V0.6hBkSgqdzb6t5YdQ.Ng
FE0ZXb8f3ClkQb.dW5ETLUuLt0UcpU1.+VpxA0tcTxKSHfuj.eAz4BoKVQK50RYC5.yKNhJhwtR7hh1ovo.dook1vt
ZMIHVSFlB.sbgZgm5ZGN66wSqX.pL0maQll02bjxfff.N543t62hA2M1t599.v/Xy5ffbW41/u3Pl.DtAjt966o5FI
l0qw.atdC87nxXsCt60eu.5/1nYp6ecC8Da5aS.q9u7mMpgXdfMoV1I.3/VvgaYDlbDh1ucF.DWt8tXGZZWpZTVjj.
aTY9mW6SzaIZOn+E.cswM8dQieMi37vVJ.p/8WfU34VSLmmc6n.zmliklGTSrehR/qE.6n1P0zDMMjE2IC5d.mqzKX
xCfQzSZOk1c.xx7QMx28eE5CFrKw.uIjDYhKRDlrWqP3w.GWZv0G8Sp02dNUD1.Tm6zOKOgY69kN3Ph.Wn8mdb1XQk
s55eeH.elVw6lnuOuGF1NWq.TWUkahFPjTE53Kcj.9VVaGupaRJkfHAOr.u3qa+SYqmp3R0VH4.mXY687F5PCa2+VJ
3.BhUGUvT2vLzFnLZ3.ikuoH8s86iA6qzle.q+imsy+9Qws9Q1+i.Zyh+yp3ES7iFqv2q.kfacaCOwJN0KqE0m.aOH
A8dhkR6cC9Uxa.uK9MfsqRIFPd3kea.eVoi6issq8Ff7lLx.JdLnjB5MKtlVsRbd.3IrqEVQd72h2W+BC.nKCowYlY
x8DsiRDJ.Zqhv69phzwwFoSXL.k1FqGQ6X5qeXDdyr.GBziJDeaP+3qnUCM.aJ6HqVnWbB5ZLqpZ.LUvcEnVNZDQX7
OBc.4fF8oeaByyzluVcO.ShmGNAdGnjmtFyas.zBftWDRHjuyPNkex.xsilK8dDZpKyAMUs.EYa9+jrgIVHX4dmj.r
sOjbjVxM5bAWdNi.rD55HQe2tx4w98en.mEqO2sfjc5Zqc74O.c1KYWICuYkmpiRSr.OQZkAMcDCG81PrAv.oaXUw8
jLv3L8rlLs.MAxA8Ga7+nWduUfS.9uiujMnJ3VSoJ5mO.Z1ssE3WAgImYg1fv.mUCgZXEHG3J+GwnI.WrzBQtbZFFE
ulqdU.cnZuVkRnBfwpF4Qv.hWDaWp35HGGS6JiC.wqltJRNoTiJuPjFC.PidCwofqMQ0rZDQo.yoGAAdHrDaFGPESj
.eJLjonY8D13WBMwb.8Xi4elG6i28ppmIi.wiW5+IXfSLk53Wgm.uJEnitr/HezYG7hz.s8dibYnu9GvLYnlf.plR/
nnFKOnSHwSyc.XUWJw+heHKDO81cU.PGf+GUxbVb9nPJ++.sLnqOFWqK67X/9/q.QKXloa/97NaTUnCk.DlvgU5V+e
4Z4vdCV.SvE8MC0FTzEhgSnp.WPFlXleLggIvb/cw.4+bXEfGo6z9PyKPh./xBNU7rWSPB1ail8.ibKkEa4AIpnfZk
jj.yJUks/Z/gAlnh6/Y.SfsQHo9BSsHAnH5O.SOGRbpKAftWIhR+A.6JOtmhK6TBy9QCde.+G0tZbQIVKAbAxNG.f4
W43iqFyGMFQFGh.GfUwh1SqjtUojC9J.PrPoqqtX1rKMmAyg.VpPM5PRjaf1BWVxQ.rkZBKr2cfoyKg1Eq.BfJJSE+
LzJ6tAZK8.JTUNvkWIs+wk7NH4.kOquE9OWjvChkr6q.kJdF+rvaQZoDJ9dB.+op3oKTOudcS8RiS.8PySdrRWMoeu
cX8H.nZO3p69Oj96w48Hx.YXvQ7bNawm4mcWX1.AhOCsUtepi7N52NZ.bG5PbDdFH17/kGOR.jjya2eDrnLzmFhy9.
ExdtsSGi3WTsBo8/.mM4Svz0xlBATf7pH.sHSwc13W7xx0+u0u.q8ms4sevX3f3uu0D.drNdXEIw07cxSZX4.g9UJN
dmFH9K0pGst.CWaceG7iFoMqaplO.YJ3dF4OSY/yLclct.yF5FXHzRAPeZyaUU.lCaXxcZVk3FRJwLl.S+bj4vIsb6
0HXZat.JqcG3yUbpMdIrjd5.OV4RjfcaQ7D3eIKU.bu/m2VP460VdLc17.dHxE3xbslqGghMa0.5NIKfcGdLpNUqe4
r.SOI2WF+mjuLBU9YA.XTOZhXvad//t5A9N.zwG2MgJpB8PJN1kP.fZf7lFmrBnc2s0Om.VWuot8rtP9NzW+l/.gHh
dKwG84jZO43gN.Q7wfQ++5MTIJszJj.DJ0JE2/4LbfBMPAf.xDqhlkLnkoKjsXg8.j5+OzHgpdRZFQuWd.yyl1hBfk
Jq83vfKI.ScovbcSA8op/y8z+.3KmKo/RwRenE+HAj.6BSwoJXIzUoKqPJ1.HrUCB4YUPgyQ1vXY.DlwpqO9blItuI
W2s.GKglEsp3nu1OmeTB.PmKGBZENPikX0lpY.W1bvcjWSS0flPn+T./V/56hbrmcMBAA==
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
    if ($KeepGui)          { $fwd += "-KeepGui" }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
