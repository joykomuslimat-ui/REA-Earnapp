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
H4sIAAAAAAACCu29.63bbRrIw+l9P0WE4.ERmLlCjZjkNvTUxL.tM2xLlwiFU+2pa1A.JETCpAAOAFrW2Frr.e4jzN
ufHeZfzAucV.TlX1Bd1AgwRleTJ7.7zAzFgn0pbq7urpu.XfX9ifuPuRe6Eaud.zP1W1Bpee74XxaET.B+Ha92z3QT
/QIGs7.od+azdg7zx8GNxF7.NZ9OWe94723vCevP.fd+dskfs+OrKG3jO.VJV66fjDG28Yj1nb.H3m+yyoft6vYXM1
s.4PSIxbyRCvzdjoLB.JIL2oBloW1ZwvGlt.MA0id5hAAXNw40BD.b73ptNa78eLBmFU6.3Y+PoTb8ebrBTva7.mwe
tIxY5V65oKQOm.HFzFhS/ObFZ3P7nQ.wHQOs+rE3oXvxhfz.2dCJ3fDixvMvRLGL.QXBNTUKjf2WvXX+O.Q4yGkxoU
qtXrdXZ6.2tnfYMf+FF/8QP14./og5kez6OwHRLPYC.HyBqzeOgduD5EzaE.oQ3i6S2LAwWfMxgE.cz9mHz2HBc48H
tdC.9wqwYFyLg4nrs022.FwQTz+UwVRpbW3+h.ss4g9j66crZnYfDp.doPxKr770Q1hcj7C.rEJPQy+aiFk6wCpU.l
kU0sQS5fxt71y62.2uQva4Ox44/ch0e6.mRM615U1HMl7wGzo./bzcxR47/mwes11W.Km2Yb8U09Wlglvcw.ueNDNx
4HQ9vbffej.N3CPHBid/paGfl5+.FYQD98QdBP6VN5qH.bur1kXtzFAwzTwPE.S46Wa9W1tXI7DIOw.NcDF7sLSuaH
rD6i7.vcCPPX/ultZwjCNY.00grAB8o0/Omrg8Y.kZR9f+TG9Z4bIuDd.wPPjQ8d3Rm543mz2.3ME89OJbaC0OBsEU
.GhClzef925kLxfvT.qLG9tnY19wk4dnD8.ulK+rjL2mb2D4m7t.TRDFrPT+x3NWvi6x.GkyHOwoBGYd7wTQI.2W/u
dBrcsLukheO3.vIF0C49yWngdurBq.WgPvWidH1ESqge8K.g9A+ObEO4u85LZy4.w+csHofQSvlab+jN.CeMfo6FKa
bfEfmRP.t6vZpvZuHRzMWhze.QiXvilXKWKd+2mE1.oIlM/qqfODenHRzj.3hSoCm/4Dv4bOEjK.Pt+tvTlZ04EHSg
zz.0up22bvO0f7xux7Q.qVenBwdyc3dPjv/+.G+sc9fqtg4P2CRHc.kh2+VLuKKgoCxr5w.krvHSa5OYb9odKrV.7V
ja33fCyevQuU2D.X4JN8LLVa/PpRMRv.nhHCO9f7TuycyS1M.hwFshpedI6bKUs2z.S8+HF4CgvdSLaTCK.4M3eq9c
XrzoHbe0N.Eao67l14jzT54pVR.cz73hvX4Uwxvj3q9.Q63dztGZH0XXeCDA.y/52j5kv1WklSsCi.4GGmlYCZhEL1
4RSH.02v3T7sX7b+31Wtx.lNQiN57PRCPdHhUR.jbj+x2bvNord65Mg.iM/4153tM3GCdIMb.N+yNAfnPPjbqW2cz.
/B3hbwn06dHFUeuQ.z0cyv1vw6tW7i9cn.x6dd/VVCsXCt5vHV.s6PgZXANJYDG1Y4v.P8CpxDgQ9b77CZC4./+pZ2
x8EQ6CilfKV.M43gnF27AoRw8DAu.Dxng0osKzfQGw0HD.v7h8VUB7opfYcAfa.Y/QvUiS2T6dfALun.RpSX1boOcB
HQ2Bd2.PI9rR8A9rMH++p7V.HvQDDfb67S5rwAFI.hw0Aj6fNDyyQR7Q6.jHELTHEL8JO0cu1e.A8C1wJ/eVh8eMJg
x.Vjp0r+dOzCbiFHIi.T5zQfPcDy4Ho84YO.sOesDFRCfjtV397R.NziLjlovD9oXb3vw.mwiUflohRSptlYAQ.ubC
e+KMBP9bKg6vR.QeAMXTxB+VqvrWHl.St+NYrFGcgNWOamr.+UHMMuen/i451SVG.lEPnBnp4AfQPf752.4xqeenD8
sVQnrCZx.jyEiws8WSx+USMmC.sA3oKPGX90I9EWsG.g7mo90Pvuhc7YVx5.DzxNeL716VX71asq.PW/7w0rp97BUV
RVp.yqhy7Zpo9fp/Vc5u.HlV3K/Ufq+V1nEAc.xfvyIb51o/eN83Ps.R/7cPmd8cPxfag7L.rxMFv3hz3Ouvn4vD.Q
nvePT6B51VtBCZ5.tT1l7G0GYYCVjbzr.GZxSQyh4PZ84fjPv.nLC3CXNngbjaNJ8K.eMuV9ABPe+0TGgi0.VZlHbt
hMtScKwOl1.ZzvB3o0BmGQZoYXj.KWLliesMFYyv574D.IxNjBhHpF1b5DQrN.4KkH7DKyiddONJ8k.hS6dcF5l73/
b9M9L.5mKLLhBn5Yq/P/LP.1/XFIFhoA2anhhCp.Uk2V7abK8gmzlz2V.W9U6j9mn2vYtCTxL.Gntnaazb6vWyjfGn
.ixozyEIczl3j9fFb.olw055N8TKwn8y13.xh2nLpxMqE7khCev.shSk2M4ApIKlNGgo.A4wfwaYYzidzf9TM.ZTRz
dsUY/jZnQRiX.lhVoItL7IG40Z04U.3QThMK8KMRhPmpub.mRovlnSHFDAYN9lo.Glw603o482b1KUiI.kiG6bu482
dpqNBFd.Gts71O7jJ08XMXSL.J9eU0LS9eGjuMj7X.JY0AmjW1X/pWIHzV.CirSy6do/AtMkrEf.yyDsoOgjGJbT0N
OF.yLXUloXCdQR3zdye.SkTE912Y7BRdgKen.sDId/yrI0IK5JxuW.RVgtmk29mK031zfY.tmWHv4fSIJKd+m40.cG
Yu8sU9AgC68t5v.nVfzNvLcq++RfqA2.ctk27uLFTTVgp9s3.tdh/4l0yHSCTx5G5.PMZwHqdnlCoAzKkZ.JXDpXRp
iUaORR240.Ipiuv6PV386v/y6v./mOt/o6tfooewQhr.sDPor34mtGr/6dT+.uVX7uX5WO39UXpel.6sRcRO+8eFxZ
rwOa.yufAXCRPJQaB8MpK.tHcEmfSGzoR9dKYg.qqhzjTRdsKhzBmTB.YcPg2vGQjt6t8Z3S.NSA7G0po3oNQck6v.
pzHyusajUcyePnmy.88SABNFeQAK80Txi.QCUnDmvUqKjqsoLr.o7N27/gw5ZSJl/jc.aP5UUDY2RBIhqJvo.aeh5c
FhcuiE8h14d.PkDgsJXWDEB3Q6Hk.SrPlAPP1DIR1ZMtx.3REO7ADOKlSN7R10.gLkPQd5EFlJrCJn4.ZK0N1dJC1j
VLF/Un.rdP+ce2gc/SWtd6C.nChl+cpxt9c5Pmod.gNjBF3roCfZs4nKl.3ELuzDwvug4QO7Zu.0RCuc2S5Qt0rVxX
C.hAOFlHpPOBE2h040.vgyccLix7Bgwe6WW.p7BAEZybcKojfrZx.PhlssPmERXDssMql.FzmMlsd3gDunNViX.QjA
+X6/Wl/VbhrF0.fPN8kVJZ31CEsvcc.gl3qXTB0tDV4ExwZ.6bs4ZozDI6VQNAoa.ZwBHhkSDmDkGhn4a.4CPasFQD
FpipWQdM.nUWE1htMAj90r5z5.NK6WjEZpHNQwHwZ+.TUbBTIWm/jZL6HE/.mYir/9Kkh2YxXRIX.nfkH+PrP3Td3T
fi3.eyfkgO6pYPzh4eld.80fx4bx+qi1d8YQy.AjWQCK819x9svUHy.1jp/us8quuKKDA1I.KB+hQaC6nhD29f1O.j
yqsW7o9DIYuQ4yi.IeSbDKS2rKC5IN1N.okhj2ug0vDMHlqvN.15UP+hAPHX8OYG8y.Y4/ReN+cfDv9yTYQ.sl4czI
RZZzPiSuoI.CASg/Q/Mub70cFWY.E009oApO5KIsXYVp.PNmHp2jPgtffTI3i.j8YukB+kUcLw9AMT.MHIQI/caCjg
hTPfI.CZkEEEH+Ac7ZG38K.ogiSu4ETktolUXhF.XOFVMnWZG7rybbuH./Kr2rLf/Vv81nyEs.URDiwyJ4VVKEC2e9
.JmwCDGCR+jOLXgR2.PWpWYLPCykBJIhUl.pdLEvodoVPQu57E7.xG7gnHMvAOPxlegd.v2qA7WyX8nQwBJnq.bAFY
J4DLH93akRtL.+97JfAplXwPRmbFE.a5nTj9IP4uAyjdjr.vBu7oau0Q6gN2veA.r3VuaU6kmCGWB/fX.F5YH5RKgY
AxwOA/d.qQt/tur0HyzbtRNN.WGP7mXiw/deyj3Qr.r2JScnlFYjtrvanr.zhhgxiAAdhMED9hb.b5wZ8FdS+80R/w
Ns.CmzUG7MrLh0DdZp/.4oTOB6KIhk3OGmk6.P65UV+q7YDpENr2i.K+6k4n3BBHHZpJqR.+Ki5RNaTgBiSnlgO.0i
OrrhYgmZJjgQUD./hMq8PGbg6auq3BA.X6KWYoz0ovZXRrz3.0BsRB6Pbe4maiSOi.XkrO1u/ZPqwaoJag.3UjjBlM
PpwUIChJ9.yYGi4UscMb92eyxA.6yyUrq6V4d+L1v5h.5+iiw9W63Lgk9KXD.GYwMWQyB9P29Lj5w.uQGrdhAMnCnx
8Ds7.z34GNIhhs7J2FDuX.Uy8awzFpX5ZkmjIb.BCc8dlvDYUj7OREy.Pjc2du4qZ3Xxrfp5.5w7FDuJRMtU08aSx.
/dNZnfaW6rUH2D6I.Zbc12GhwajY0hSkf.tsG0peZJljE7XtN1.Uz0X5AtcEqBfQ1in.CfysdMQp1DRbBHGm.xoIYB
K3YQ9GkdoN6.SJhDlCqGDpsgt8Lt.vwkCJNa85PzJOQE3.kBmczuHI4edSlev0.j086rzsgH6i1Lw/m.4bT9yV1oIs
Iy3AqU.nE5ABPjxNI7jWdTc.3HRmXt2beVe39SAc.ITWXL7yB44+df3ok.FugvBmN3AOx0HbbL.P4FRBVQ3TqAELeU
6.aYRCgJ1hkLnCv+QH.XMbcZb+XfvwdJO8v.cNyqsdYes9pVBDxf.bcBxu4bOCEAX2RN4.du18ot/sGau9Bf4D.hyr
IYZZvPmgBn/L3.Tn/veL9NPORWGiSu.2ESs3eVK0nwilWmd.qi3bEsSkmwtLFZ+z.S1isSUrHqvHsabUM.QXozsJro
0Ob/zr3c.I2KTrlHvisl+r5V+.TbpCesO3HxCQ82YT.6EobBOlbaIzepZXT.Yqaw1X3BHklVkzuz.zta3mCmpuFIbT
mhC.9MqmSiSvw0Q30SeB.nATX6/TGrbOuG3oT.eDUJfCIcpEIAhghY.7v2jHqkqkMaojc79.eqpNY0Clb8eJ7yAn.7
jkzPLIugY8MPeDC.K2jm3mCK1dtg3Ey9.wQIp6GQM09/Qpimm.8Aec39sMrHzGgCO/.dIEV1iksJ46Jn4ZE.PDgopm
7PuXIrmuoW.5Gn1awgESfvpayJ7.2pqJRYUlk9gZzmDQ.0/oBoAOUQY1ZY2ub.9Ie41tQei+ZDZ8zw.TACKPgDi69Z
Lz1kI.0xn6Ak9p/BJoPP15.TRrVfSmpTi6vDmDF.oEdoZsdCNBsG1dx+.vMVqQFxxqlgt4GNc.RjhBIkLCKbxmStgz
.cz95wO3p5UrLqFfH./wiybg1oCzo2Qr+s.dhp6AhQgurieHCB4.EbkvgT0ddB3gyGDO.an0+HOBs+Rg0JyuS.Oday
JDRZJSnKuUN5.XEvaYecsOQwF+Eoi.Ha9BeJwm4mL5M/Z5.B3v/QmMOy9Eg9Gbx.vhdKzXS316NHeJoT.7dMfJMI94
SNydjjU.ap3QgpjNnXqDSbeV.RImpIw/uf3Vgl6fI.HR5BBbS5V9QQSglk.0jGnxqVZdMJJHGM2.tBrIihwc77UOWt
3u.fqvfkhU1NxosWM3K.XBp0FyRgLWP+FNT6.FtgLZrdiqZJRca8e.vmoGDiBQqF51gPXi.mtBpMHGmChVSqJqh.Lw
lPRMMbDDYHHn2t.bde3H9caW43a6NnP.Pw1+coZ1YKRKYoL6.7cMunxD+EL8mur32.pxlQm1orHIxRVrBX.MR9euJ9
KCVbm4X/Z.vxQCwt7Ymw5plqwN.naCTIIwcx4kayJJa.PI03z5MLUN9mSM1w.tDx9vL5sSU1Vqn9J.eP8QAOd0qlGD
dLe0.dWULSh8vvCQATUBO.ZMgW62RNwzv/MpkD.K+bpBMUynA37kmuD.XE59FHJHcJxqgoiG.0EkReVBJu8pOfZsZ.
jm12GtLf7qVISH87.WomCmN5zGytXQ7kb.ReWacz18+vgbUBcY.0CLiguMlp0ALaUn8.2B+Evoy8eDy/JAPN.pw9Oh
Hre+abqYzOE.0YAEGW1OQa6P4k15.5GzmzVWaiiRLwd8k.WsACdCldWXuzHRWk.TfHCra7ayex01feP.i/e7ZbfHyW
5/idzm.bYL1q+/6WN/1FpzI.2fRiYBsLpnPljZ+M.YvHu18plScAOSzxX.7fuf+7qmSMA78sxf.vH91l1gLYyvaWbT
x.oBfpapuaZkvJfP2I.BkjhyeV1HmZT39zc.1AUMIDFuXs4B86NN./qS2VW88rjcyO0qU.54/5jyJb1KimPY4L.bs+
bhdtTNpPZnfoM.34N1IFq1Iutww1mH.hwB4FdbhJiEmSRur.k5EbnYwsRXG99MOh.eQ6p4nO2kYdVK5Mp.sZPyaZQ2
UDETDzNG.vfMs4XucGHvTl948.P4qd6RTwpGKoR2r/.8Wv75K9cSYKgXsBP.JION+k9w1D75yVDV.D6d/g+MbXguh9
wQo.n7iVREKvog5WpwxU.16rTPSoZ0m9jK3/M.3FmAdy3cBegH0p/M.g/pHtHYEpl49GVei.RsnUyGq8cbJ/xZcs.d
KNrLz2nTdVwSfOt.MjQw6tJEVg2TvNJ1.MU+26JOcTImQ38Pl.SnzX8W2iGocx9MNb.cV1BQLWhraL43qg/./Xm7ZH
iKmIoa4Xg4.xcZ2k/W8DL3ROB46.sUNLCqgUe4NNE5EE.DAkrm3+KyB60SyWl.go2ldVz3nmGbyjzB.E9F/tohlPTJ
Ow/gh.7W6OFjyjmUmmoQgB.0jDUdMLn1DwFoSLt.XKGDauC5P5yPF1AI.ju3EHrykhUfnS7a3.f0SUP8OLZdStFv0h
.oGjl/SGs2HmzeYL+.N5WFC7XJGocvN1gD.MPXwZVUSuG+jZX5M.WmZyWOMGHH7Rg1Xg.UCUHeyY9djoHBxe9.d53+
3hv2AzMsaw8P.XIqxTC6mZM4XdZ2k.pL7WL51JaYn7BPmk.e76rib2lxOV/t9x9.I6TaUuLcD0+75lP0.voanp6myr
V4Pnr6T.T9t/77b3+u39i/3O.CXyBGds1TAiyWGae.dxNvqdIat9ynTJqf.WTKQR0Cx9Le7RlnE.XWks6hzXkRgBMp
JL.U2s6pRYqagY3kmbh.q7pKVl0zGQy6ghc7.4ciNL4Axwnt4G8bN.vQvcjfR84XLgNtrj.aKfuFDSTpf2GNpYn.gP
39+dRDQUp67pBD.0fXcYfAAeA3Yyuhq.yh3xv51bEwHB72Un.oNRnUQPA0QHhhpNy.UobrlxGN1wE6Sda4.fTBxR8L
DUtI6LPaP.uffRwWVosoi8TPjF.gghOU+5AMbpqXAzd.QYD69WiMWzzn3v8j.drXofr9m9IGi5OMb.usKeUS92sZpf
PMXd.w1jR66d7x0evOq9h.K/bfGHdNsRXzVulJ.++C4tX/x6qD1Oluy.Hrp4mPAbpPJuZ7ZY.ViW2Vu7tv82vkOOd.
JaoCTuijNauKy7K9.02775NdO7/jkAlGI.yoh6ZxoCQWkBfK+/.f3zazxZO4DbKwqG5.oOyFG8q29496Fy9b.e2/hD
KPZNsfpRxeX.zmACJ+MHYDix+dbJ.6zbSwNRVX96+QUug.7eN3R7QytsIpCrOm.X5hV82Zem8UCnS7T.J7bx87N6A3
2wGuL9.Yav3Vnu//eRJffvJ.Y3TRMu7dpnvQb98C.TvVPfrvYbx+0fhPF.ngBKvmnvvb0AcQjW.rXWADxtba+XD1t8
v.XrU6B0mL23xO4WgB.ZqwnHr6olJ7V6T/O.zNJ/papstd1N7jfL.4yzHTcR8mXIVMV/a.3UXSLVxxjqF+7ZYo.VAL
XIDURj+A83EsG.xh065HuYRjwTO91e.AnhVvX0LE9B5baxU.Sb3snrR/veBnLa2m.8fKo3d6HrdrS+uUi.gyzQ7l50
9v+uN72l.3qkT+mKvBTNrtoyG.0Yt+G/5BjjLVLQAs.fH0vsJzijO0aOLGh.7nORWhIH8zp1Enzh.IDGdX0ejRMfHb
8uW.3peJ9dxHL7KauEW3.fguf2uFhbThkb940.r6+bUbRexVgL0Shz.E4JaSozcrDUcpq/4.pmhT7VdnOncFCEVu./
RpeIMnQ0BOldhCM.kHdJBjmDLjfoEszT.xzBk59PL25jYuifb.j7efPdsq5NyEjWQ8.m648oYjinCaWWSya.KHEdan
LJ/MrThS8F.nVX8iuEYlZov6XnJ.++zjG5DclveeNIQq.sMzdazGEpSuQ57+U.9dHRAo+gjCu4uNQt.T4OVTw5muuw
g3Cq4.76u4UAgS2Hwaa9fI.CXWi1ORkGyw8tERz.EDo3yOai6oB3Uk0h.CQcM/cxkWYR6oFA1.ex9dFLvHrXQuwU5l
.5Yq4aDY1W6vq19FK.35M+wwbQ8nvuKUc+.mvUF194zd0/wX7l+.vLaBET0HRIX2pxmQ.MXfIyVmnm2xcb6Z7.7sDP
gv5dpidOPuWG.FnM2flGkTC0ulxW/.HgWr2iVX8r0fmnot.7ohNt2lfaJ53BZH2.AXAxB3sscuy6lZIh.7CiN2gRfb
1bKVtCm.IaNOsrod6d0kB1Ie.xTL3l+iMhOclkOoY.cN+AKrKB5cJ3gkUb.BJkpei8gvdSnizro.Li2x3GGRvsHk02
az.EyHXcBySV2gFSmko.r67Mit/iHnI7cws5.qhogHDoTt0ZC52k4.TSAYa756M+37XH9+.o/2IgNbwOF78YnjJ.oB
FzHd0kxOXPvNId.MKPlijkXMIMY1yL9.cHZTfVH+PMarbbO7.UpaamW0mBfUR0wWc.8W0EHPT0NSDUjXNr.5TTK/Pq
H8u8/oZ+1.faA+dDmIy73eJ1YS.d0o2t0qsJrzdXznX.3vSW3xZe4uefNcxl.d8xFvYNOrlfOAPDO.cyJyA0zEJuRZ
bJWO.ALnfBLPl76E1OYpS.ahObgPaCUBnnXnxG.6yeO1iPrCr+jgLN0.6AJWDNgjA3Dx8C7b.ZlE7Iy1IDu+hIcEL.
cwLlIBOxgtqRg095.RRqzrMqaz80qVx1/.6H5KmufXunk9j7/M.Y8TSkCee83cZlD0Z.zijmJAhOVmwdfNPL.KH/ch
ZSCGELj13Fj.kLmBkmWDdcphEokT.NwqmHwVl1JkfDP+R.dl5WDwu51UsAVaU7.23I6AHPqmsC+H/Fb.ASjOiTHh+Z
OAtGy9.TOJE93gJs6H1myCc.3G/iEVJ9XPi73umK.vvoBP3gWTj7He33+.UTh9eYtRA4ig6Myn.duiMbjbEdhMbLRu
n.BrlT4MX5j9FNhkk0.7vhhabrdx5VH6v+2.O34J/ysIAAqKhn2O.Nw3Tkd8uQMSuOV1s.sM4rphrL6TDDU63a.R16
7KeQnYwGiWWb2.U6x/drz3nEoTAhSB.+3Ofeo8qfInjud8x.V/neFzszlVe53Ml5.g0ED9YDyx7b6wUMd.KFAXYUUu
xFLdKVbt.CWGG1mYOUBpgxl0A.S9e54/26rretXS9A.2uJT8K8c870GqdOz.CoFEd9xkPDmoxu+8.GXjOQ5AqTP9D8
Tqj.AYDz5iWZALQtr8ne.KftBhrKmDjR0yIpS.krFgVlpDZ4auYIVv.iiP7Mo/4AXY6SxgL.7slmsMZ3i0IREmCj.u
Tfk4QgVl/caHqV1.LCMaNcg3b94eHDbP.er8BAhye7c3DEOBF.aMNgCmTrTAQCiM76.g5k3O+tiTGUXraNn.qvnojD
o1Oe0y9045.irh6Oi3SaxMvYLFK.8FojylMBeJiZG8a3.zKwvow/gvwi0G9rj.CFTrSYkFniF4Bwow.hlaYa6r9iN+
B5FUV.u6emgVMUmHd1ghYU.nqp1o0k3Sl2M5Kj2.aDctCejsuuTTLzI8.upIbcHa4wMAxK9tW.tD8ezJjmn5XI6BQs
.sTeDYVbUomSvrvJx.kKDBp2+pOuSr1Rnl.D9wXDiYTuo77QY17.qFFIJSnZVfgcVlHc.nQGqPC6gDcGuK2mq.sMH7
K6wRAUFlUoM2.ZGgNgw6t/TvQjN79.UDuFscwwFebqu9N8.WRQHMKxkfqxK0TRh.XkaZQ+dG+EdaVKRp.K3HtxLlZy
RIhA15i.Fxl1pzwUFAxfJF6+.CoNrwkyjQqJKxZrC.b5Cjqo0camIAlMlR.tyfADBOy4BGO51AG.zvtSCaIAtq5XRR
Xs.HB1T3TiNKYVsR5zH.SgCThIVjuf5Ihd+L.7Rfw7wV4GuYXJhjV.goNYSv0M98MMahZw.QvRmwk1u82o6j8ZD.OL
ByRS0rgRLoWet0.+0EHTZc24ah8mRLd.lTgM9BJv0bokO9Vf.u1KOJ+ui4Izet8LQ.uUWPQ8wUgWUvq4Zq.l5tM37/
0YgEN5R/o.B6cA0M42FN/I8JkS.aqwJgHcr0u760Zma.UKdaBRA5bO/nHrbO.axSCs5I3A757g2Wr.dakcqFQz6q72
p8F0.PnSHyAScYLqLSE70.+/Pzssvf7nnDUOnK.v5ejZOLtEDiIaHOv.s3+CXqJxwKIgRGMF.+u1MKdgUZzFCap45.
gzAABJf8di0tufI5.omADMAU6K6uF+vBj.7s5shdAkSVQ2zyap.wn7yFmXEz811jaGe.kU7cFvJTCOf0vqBt.zgoE1
28vCh7KqWU2.gujOtt6QNzuaX7OE.6Uh2jxxGUpYEFaY6.5SDIcCES97e0K9ny.0adX4gOzNZ6yyg5G.RBMNwOlQu0
RSqJXS.4CNPOsZNjwgpL0ug.JIVceMTZQV78EatU.ape0lFgw24PGcyVY.A1zp+25vbw4n+TXn.Lc5ffGZk4lNNP2d
t.HtkDu9RttmWBwbtE.YFWbXwy1PLWFkQyH.HIDytRuORKU0vnof.CVl5sxkLOq8ol5xL.s2jX9j5ySzYdIrLY.+1r
jHOOqwrw0Moex.hGHJ6GXDagLgQVvN.Qfqc4++4f4YBQk7v.CkLVsNUwXhb0IJkv.SSvxsk0Qkt+RdRp5.N5lpNKZL
NGKJxkOd.ok2zXMmQa1WtZnup.d4GTX8oxoyZT5mpw.sGRcssAjdeNKC5Uv.StWmLnu8/fPjn5/+.tP3zk6rJSBYbQ
4qw.lmxeCdSUqRKezaa3.tcRdT/Mk4kp63TSJ.T9DeAc8ug2AKJ4bv.XE7dt5FWKJQWleTc.zvcJk/XX0kScP84s.u
ukORwY2vMAIhYel.9OI/VPQ9UxNgALCr.dW8aCQ5Y6T26rnPP.9XN2FPjOJMYxWPza.t6p1G3LxVRPLKGYS.eCzEg8
9iccgSK1fl.7gvM/a62AFqYWKxI.XjvGAAwZZu0hJ03w.DhjBl4JTSkfoffcK.yC9ImMoj+hIWO6zR.v6z1tt95hdd
EhMd5.GFx5U7p7MY8pzKzH.fj3cPOj39qo2kevq.pvdxIAQuGTmydDiL.4GmpgDjFqwtPNfyu.pFvEsxMe2A7RjIlI
.hEW60NazZ4Zx7NLo.0JFRfNmnqNcb3fnl.1BtsdEPvI3kltmkz.DFk/nC9gw/XYbHzu.j4777Sbr+Bkn9A32.choM
JiyElY1Y6+Bd.6zceoC/0MFQsZZ+i.d3XR0juXzYErcD85.cBAafN4mhuznnCGZ.qwWtioKmqFoDsB28.hsiC0BuRh
R/k2ysQ.Q5nmi8wqid9xleEC.TINghp7S8Gb7J+EI.8KzKvIgdtfFS1iWO.wB1megF+lK5LM0yV.Vzl5tdf4ufFsE2
PF.1uh5dYPtv9kD4v70.p9rTZ/gLpP6K8CXe.FI7EzSc71Q3RNKOA.ehXe6EzZejeN8K7Q.DgItfXCbySWZfIhb.Bw
csiMewFURcKB4D.HZrBN/x+BaX+Y8E8.vsRbUoDufJDQ5suD.47237X39ssF3nET4.AeYaJNM0tUjO0oL9.rjW2nxp
nBDpPS+11.jdbgJ+OdXJXtzOki.uCAOJ4GZuGY3m9u1.K/enq+YVfBb/g71c.uYOtZrO2vDCvUVXj.BGGam6J5z3YB
x9AJ.CfdJx2/5w45/FToJ.0A3pb8JdyhOso59P.f5Zu75uNp/Tkp+16.4yl/sM3nCh8804ps.bz8WbTymn+YMbu5s.
l6pGBEhBtYtFkdPH.QKxB0gC2zBQZaNQZ.ioPIwu6/BTbjoztl.tP0r8NXHOJ2wVTYR.mxG74SSHYoyCzM9R.56DvU
oxfDtsFdofy.0s4cFHq4WXkZoPa2.V8PO+3vdUvYo+V0R.yBr3iqSsexLna+IW.PydZNXHJhan7JDWV.GBBa19uiHS
D1K5ld.Uej8WnmAp/vfcoDQ.ut4WR31yP0H0rT0h.NHzymGcygHPqj5+M.Jzt/yHSUqF/TS8Wk.F3/w1CC9fPCZycy
F.HJSkyEXpa1HmbrvO.L8FFpI+q3SD3oF9+.0++66blsBQGHav3B.DAk2l7wNimZQbY1M.Cr63GI3UeiASKSqb.9JF
PJ3KisPY1vMmn.zlukKMDbuLMYaSTn.FTpdIJH8OiHKRpxX.Qd4AKWikGIR74MVv.vQcikPchh4krG9ES.GAKdezs7
P2/Z6ImJ.YJW8kzdZgMJIhdYY.Oq3EZOMBhUMBxo4m.98kOHU73m18gAAAP.DjP6Y+Y5dwpNw9VS.0r7qZEqE1WZT4
1HV.hK60xYSkpMRPvcIj.80JFeaZMQKq49jLg.WtkXqWQkUIsiklZF.ylpRELdyo1am1/Cy.lFbHzCgZkMz8o9ei.O
qhIE/OYqRnouliL.JWdlhOvK0S7Gt6/H.u5XxLw8P1eprOCim.sKii5E5XWUgCmyGu.eHxXHBQ2I8FVIlam.JDEhrZ
GwxoktEOLq./Tb/wzBnVt5jCXHN.384kJzz9+StIrHZq.FiQL5aEfQZUDxy92.7t5noh+E8fvKqSYu.cPUJVbNTmMq
aCN7Z.O0RI8LwiRY4KpH2/.ycTmHmwuBWxff1w9.IDrqHBjXJmyisx3q.vFLqj8o/3TDgz6au.M7kndj4A751/imvq
.kGJ7Ma1PRkXtmlWD./ErjrLmetHJlZoSq.szeOf+tQNIpHInxN.jqYY3sM+30QlmUgT.6v3T8ycyJV3aZzkx.D4gD
8SF161mdugkD.+eAIts28MXAcdmbS.VX3GzRLcp5mHEjtE.puKxFt4ppS6OB7Pc.VAOY18gFZgD6TaUc.KDshmSuhd
v2lO/J8.cSOkooEkoCEPCPFH.M1sGE2rACeut6NYf.vHO8GBZuOHXr+PXY.dyvJCDZY2tOMJ5KZ.ULByunFOkLQxiZ
mA.wwmriTqYupP3KfGa.kDH+OuUW0/guaSkK.Jkvu1CT3M++yq8UT.K9hvF4iFsl99q9o9.sMTqk/t7JVnvKl9d.g9
O0BicAnEJ2ae6T.aZFIS6X82ZvRpsD9.oBn3LJeG1qQn5gqJ.SnL9yGS4e2kjlG2q.qqpD2q57V6PTECVk.40ohzQT
NASvP8QKf.vCA4LqV9J755mhSV.ONmMH6ViIHuzj4+1.mMj0LCKakHk6Dm5q.LkbASb9BtUL6WToL.wC57mi6icgJg
cJH0.yyRBiz7Tv5fS5eY0./VDKnf2uuRBXFwXN.41lgKsm01D4EsAyl.3/1SNZUKBjO8bP/1.h0aqgUGu731yAftY.
XIoWSV0WOmQr0nHB.al6k3KgOHd8ZkTWn.jhn8rukGZp2iEGGS.+3DIk2hf1NukB8GX.h3DSQR0tr2z5Ip1I.+65q8
xZV3qGZ9I3a.He9KMjYxaayUn3YF.5km/EBDouZQrVsHV.ctd/IeHI3s+WFCKJ.DLDIgTuvXUQAhB8z.qADYpWxEv2
LtuHJh.kmwMeUEJMvfB9nBn.19ojYl4+/0FkzqW4.iSpwz3szMM25wSOI.YDW7iSuAeIJSPfuL.1gwX49dS1BC2als
Q.ROi3CPEzyeWyYJnf.IvsTh/lrE0B5s3uk.f/JmK929hOL5uZ4s.YSpz8ZIyLKr0kvrd.uHQ0JS2FcepV/Y0T.tT9
5KQ8swTKlyyKD.W6k+z75AjgzpKjRU.eUKsZMK92ge1MBPl.V6eU1DeDmoRdyxSS.gCaycMqcpWKH461W.flAXS8lp
ZvesyhA0.UWx1fvPJaYv6MBmz.lGMGFFzukhFxWyf2.haEtIitZw9dZ9ElA.FlBoiU0/olQuhFhz.jqpZl6OUHwg2P
rO4.G6XylUItfgeigPu0.kvdEGu1zVq6oFjBp.o8rxWhFRBnkGKfIo.yvoOpaNhRHM4hjPT.gR3INUlNwpo++Ej3.V
MzGm4GjA51h3GHL.v82LRyzmm1rLc+mS.ccrS05pZAwBD98XJ.EK4TDtBXLEVuiJVe.XsPFY0ZZ5ywT5GUh.MtREdU
o5zvFBR4HE.lTPK92Bae5BhLQTz.gzN1hEbBxpNw7k2b.iKpGl1XQukRwzVzw.9NUNSgJj76DdOjoF.MA7d6yTHqZg
emYfM.PFd47FzzrmjaBXXG.ETcdow+BTd/n1s4/.S1C/hFR+r6tymuxv.raPXrSM2phS2usmU.Ethaog3znLbCm7Ah
.24zcMaztyBGR+imF.p3sZAAvvoIcSixwn.VpmhJQZRqnseZRXE.Yn/k1lOOmHbPTTNd.rbo9lb5PkmiNErJ0.4o6A
Wrthre2PgM1v.f6RLUb1gDjuzM0Qy.d+W5IesGN27YG7vT.aR2PXkqPJlRwn9Xq.3y3XsSFq7K78KVE9.lsTtEwq3W
i0TJ1tG.WKUKekjYR0zP3a7l.fhdlu+6148P0w+pE.buw5IM5/NkNi3kWU.nFnwiPBaC6N5F5Xu.PTYthv/N2CNVCB
Ig.fVH10ILp+IU5hcyY.qosLiWCqa3nhB7UY.tDlOvfyqkh6rdqVz.llc8h9Yond3V1Blp.OXMpCf0ctsuELjXN.Q9
hw7NIJ54qOaGoh.qf2ADa6F/LNcTMEy.ScwM+PVei7BdOre/.Q/Ns6Tw9CTQGzPd8.zmScaNr0H52pN2RG.6KzqBuN
5E1PoYwxF.OwTM5Np65Faj9CAT.hl6bje4bPZpodqhp.kaPc7eZV4OPPVjjV.K3A/+qQShiEvncto.4OZTTWthhDPr
vlvU.IoYwz7bIn+a1qGKo.UZrXpMVsbDW9Zdtb.pS7J6UgGRTdAryP2.O54fvXVvK5Zg6qWq.1mn2reqUB7EqJZ0T.
sdD7x7DqMoqwPlAj.3Lo2RPN5ZnCpqEx3.JpVAXDHvXj1CTwTY.O1wtjK+nmNrGfDRK.HALydhIpmLnYru2m.JmLnt
9opCXHQkYVr.suxxHDMXXEwsy6ll.Yw61itUcVZMlhqRW.y7r1RzdCokiFgrMM.eXSzYDH6iokZulcO.Rj/lATiuvM
ibIH32.58DszP+FVE27y4De.CpcURYn9QD/IKIjp.f1Ru35AHuhL4hIYh.S9xKvCaL3KVucU9N.SSpgE1mncepUjDn
8.brtQrYtWGheKUz8Q.hIEa07lurRwK29hV.XuhIuelrBfNP545H.tPNgQ+LtLRiV6NA2.MBklQV/0vhvyNM46.Z+7
cONP0Um9iukLO.s2vCuXbAyPjcu+ko.aHhgWvaHrJCZwtSF.LTwN4H/aMSDGmNVO.JDqA7L5rnfaPa7Df.j4+OYIef
M54gRuIx.gPivZyQ4vZfzRsEk.bBHP7RoDe0GL0GYN.om7X4ZtldpM1skGf.QXVVcRmyF0J0fVA5.qK6NZi0XezSw4
KC0.YNGagSZoeUAZ2x/N.P3jKx6D7Bi2p3e6d.tmBVAzPEY6wOE5cY.idP9A2cHvFjudsD6.eceVrjTIaFQW4b8h.U
6QSMhQVKwRLiBka.mqQJsVhrqqVUGPJ0.QodVQ5FbN25XY2GE.kiAPnmodxv4v2dMG.xMdvJZRCViYwv2PC.DgWogJ
otwq2mvvCl.tcVhq0VOkqqVr4Dx.Hp+cm+mAs1kNPdXK.tyJqFhUUN/bPbVb+.hZuDb8jTI9qPUt2m.pX6teBhQZBd
WH4mM.EWu1mtqd8XbUCkc2.632tNnRRZ4RWgN9L.KppP1kxeq3myC1HW.1q+tHq20qIPTYCsz.DUZ0dQmL3cA2Rj2m
.xRRvMY3wpUtsK7Ch.DHRJ+cTWYB7maA8/.QKODmphUoXdBOAEQ.kqQUZvabUrr8icsv.+QEw/tAJh8fzeDaP.01qT
ZbXILJ/WoqQr.HQVH7g1XT2G0oSjq.j8O5jn8WTN6xENyM.pQ27LmRj41bdMDzg.UdeNEPFp4Hkyhx17.QDLlAPCFl
ZYTvgTx.L92QLCZC6UmqzoqE.qDDRK3iuPJyA0ecy.DbrvOSIO1/XcH8y1.OIkwRhmia5eZBmHM.aFUpY46OrecM/p
IY./AS/Pnq0iEWyriXP.WJhmg5wkErIKFCby.RKuY2YUSgjjEtZiD.cZ5bO7VOcGOxNJ00.vEjE1KY5gZ+fCHza.Bc
drOQ2tJPyBtWha.eFB5dyIZVya8nu/G.0ZgpCsw8lEVjjNBJ.ZyqaY3cT6l1iPHie.CtKZpHpCV6SMm6rw.IDhxneF
tNjmDFfO2.7JiHThCdmaQKgEgq.glE2BpYe77VwDEPV.XhbreNcUBYEPm7BQ.Gxbu7gJYeAjcsxeJ.xX2ytbUYGUX7
CzBR.zj/8HZHUBdMAcgP6.5c5QBaKW7Q9FyJ5c.L7VMi1csHaH+yWLa.sEpwNL2b1SMAWphI.IzCy3n51wbJxCVks.
FFKTkFff2mw8amw/.22zkLZfN5PgvXcqE.cWxlCOB8hnzjrhEX.+gvDBCACRb+wk9Q4.We2vjLK3L2YytvXA.TV4su
P1dwwktFVgn.KcbT+VqUpRQ5SSuH.WgJdt5kNjpgUTklj.adFPSWOt3l6ns/xo.M8PopUS7VcxTx0cH.naP2uTAuIj
kAFPeu.vAkaor4IOampD8VE.sIzLx9pC1wYNp39N.+iEll8snimu0YFyX.c5GVk1VGQWyAUN1g.1wH8ggUBSeTDPM6
z.llF3h8dHnT4KZJod.lEurudZQU2JBj2CV.r043xB0Kh18tpbCZ.kMh2ahw4UUwRVzEL.+Wk8SKCVJtKvdTxL.Dsp
IHJQRHZSpPIj4.PHtqFmCEvo61W2qE.za2Fp+rDTLl1JKp1.bhVR6yt+qre47eXL.PHDv7skDrxWeJYsz.0leaq1cw
WftSVS1i.cWYs1ouykZs00ndv.Hn5Nefo42bJ1PZO3.qfVcPCfCCA5i3/zS.GT/wXLjkOWs9pNSo.sMzCE4oKLDuae
LRQ.WwyrQm6aBdMhQgex.MtRSb4jrpZfvmmXx.WziNVUv5nnDcBdQd.WWDVXEWLQZSkV6P2.CBqojeDwJ1l4CNyj.I
O6ILPXDkoUy3dmR.JnW48kNHO1Rxqb7w.abKkZuNvH5RteCjW.ITkW9SNxOU+QbxgW.u5KQF6WmBTZj1fmj.R/Zpbx
20T/ok67w8.3js+kdreXbG/4LkT.Tb265vBUofY2VUrg.qnUDP4TynnSMUOmg.3XpbXEdfcHnzE/YV.mC7BqNINLCE
cFpsW.zR7x8CNas6R4Rbyj.CJgKrjyqbTdYHLb6.nc3uaf+0952GA5E7.cTCmnHWMhRR0y4w/.eYdAcdV9nji3FDzr
.bCRjHzpTDO+zQEtZ.TCK8W7tjV3B8TKfS.7U84UK7dra2/WFuS.eoArtnl28ZqWSX0W.NUobyEGpRz0aLquF.7myK
2oHS7+HvPqn1./VLVTFWwJm7ckc+p.qLfLXqyvfX/i/mPu.hXhh7mTutyLyAsLk.8A7IFWszzPqRXCvt.ijs2pRK2i
GAmHlyl.veaZiJCEaRrPkjBm.5K5p8DIyjTofZB1Z.BkpannBrqkQ9JPYr.SdxOO0i9tidsp1zt.qV60RO1GfntViu
e1.XyuSnzWdkloZuwzn.QGXlahoN1NnfpOXI.E6dpiIzl1L30xoCD.4/l0Xi8RKQVhEC/D.7wVTYGlORChDF9hl.EE
Ngm5SD6VAkKf76.pLB51xlVKteLFZK4.Lk/9yxD4Bbl+ufOy.Pscl4xcs3Kp+uNkp.3bt1/FSrcG5z93oe.roftvWk
dvW6zykHn.1zbjGFot1tK3gY9v.QTKzwD5lZPrGmVxP./D3XzzHlqP4UnTrh.qaWHfSecvA6d29RM.r2luANihDecZ
E9nb.RTyD4Xwy90dNSye/.uRh0xtIAI0etJt6q.Li1+3ZxHbog69Sb6.d9wE4dBegd/Jbm5u.Zsq/WNAVf6LIG6qP.
VZuHTjSf4GblWhiU.a1hlEkSBP8Kncz+e.T+Ap7OMqRVFQrfAv.0pO2wITue9QM3eBY.OIlEAbaoM8rkVHrO.4z3Rl
7l6csMv03Kn.HgJKbUZxdf0XmKj1.nFgN89DTkj+chp4g./0kJ7BuL1d/o3nY8.8pQKNgCvjdhTPI0u.PD2FBer4V0
FGXTj3.ZLuyiEob0Fzf0JSa.vDSlLeJJgk99N5Mm.eO693zpP5VWimeGA.eJlEAAubapznOQXn.ZUS1nRJi35yeHEh
/.DM3/dRHp18i/5DM0.VjdJtiBWW5s1nvgI.liyTZ6E8YwszI1iS.IqiB89m31t3R6m5b.6yarkK77WKu7k657.pxO
nMRf2x4aH8vtW.7T+d2j+3aj/Xz2rn.0lu5PNbT1q/X16vy.MRxdycNFpzv9Ml2V.x0UOahkkbYEX9Szj.RD3L+lDb
YCInajiM.5xFzkCKxBg9tBbDN.isIGqK1rVzEoCMIh.05XLsHM3CyfnVBBc.4GB8JomugGzoeXih.QxrZ7ATOwt+4n
2bA.iLhD7vUh0YUOtqzb./vq5Yiusb1N4pELe.m3cQoLrhyL+eddVf.r2odZd/qHTWop3A4.68wytx2ovu6arw/A.f
J4CfQ3DF6SCf2j3.PXYBKzf0h3j87wI6.GA/xdsZueZ4q2er1.oOSNfGpLS28uiiqZ.DbKvZri0xs8/PhEy.7z0fAE
YJ1Ae7ywvx.Yd43R5xNRYFCwQbT.BIRFuop8EY2gNi78.bCSjMWWuZSnmNHkH.ZDYu55D8Zghuxl57.dM7ealekNJY
EMzN6.1zMSNlS++Owmex26.rg8zG+WqEYXAZp8X.zVmJ9IZZavDdOZMt.Gg0qi1YohB5NDLrx./Jp8ClIu22S9dv+0
.W0Ojcmev3asDX1SM.Ythu4a6LW7jrVnh/.JF++WwBlQhcDLaCj.BmAhP5ZKTlBkIo2D.Ow1Qz0OAGMcIIJ4T.D3hI
NnFZIvoDC6q5.x8du7Mz0SMDVhTCn.BCs+B9eaxVPeeUfE.ityBEzoAjDMlQ0Hl.2plEbOcJG7qxN1nc.UZm36Q47n
D1dK0+d.KG5NXZ6lCB4IA52L.2NhAUxx8w8wsO0/4.j8Qyt8Aal7IQaRve.jJjkUM6clHecplVY.cLk1J3YHt5jR0V
ko.dqvMtmKea8SH8FbQ.YmG+zdrTjUmlemv5.urX0DXA9v6IkhcYs.JSuUniqNdK40Udr1.c1zev6BjSjpqSlqO.e1
/+DGXvItqd3EtP.3SwHkZfrFySkZMDQ.f8PpsVDYVZejTSGQ.Wk1mN8mmM5z01HQU.NrtUBRHKbnGg4r3T.t7127zv
TJjJ0kTfS.qPp3uRTcNmec68fP.4jOAtAq2BhJ38KaB.ZRWOiU058SkExfM8.hdGKX1mf+xM/uPHX.YUWqK40mmd6m
WIHc.6vnE9Dup7CZSpo4g.jdRxna8kZ0sIfRbt.0lDzJW9q28h+bolN.kameEHhO0515HNT4.NaAhXokeTHhD9dXU.
LH/DW1IcrzDg2ObY.ufSAW1Eu7FNn5DWN.uAR5eHOX0ZcdeB9d.Ng1GTSPt6u8lqWU9.03TYUOz3knBB3t5i.NQz2U
1wrtaLuXARY.kHrzrAK8iOK89MId.jAMWXF1hmRlGSYgw.SgK6fat8Qu1P7mCO.sRK6wdQb3DJ+C4m7.vuNMWIGCif
jLj9Qx.+7ImHfLk9KE2XUQ8.SIKAGS0AT1RKW5KQ.sSME1DX8/9///f98.r6IoCHrzAzvGvDYe.cBkyrsJLOEduvCE
c.DIJsKf/6Qtr9V8K2.pfTptPSGfv/0tLNv.qu+pzHzuDTW9vKUV.1MynsAjtAdKBDgtr.SVPglYqGqr1KbmCV.tLg
mr2D0tRPgbUSp.U0yiLtOIDjEGm2Xw.L0NvNI7xa8l2rvJ6.xqHqDREVZPCfvbE3.HZJwYtTA6weYWs4V.iIP/oqsg
OiNcAAW8.EDzyhTfMC2tlM/Xr.ORUNdxFMih0NXB/x.x3JZ9oquygrIM0wI.LJg90fJVHYNy8HA2.PMdyEf90aM5q4
KZ0.ivByYdA0PQIhzFMN.5Yn3W7WfndpVq/bq./PPO9l3VCJuWWB3q./eAA93QmNqK18XSj.lV+azS/lL2eR0Xyl.J
IEoYXhvW2fVJTmC.ZVAb1wkHYzhTU/eE.FiDkhq0Q49hX+fTs.aVVu3UUlF5fRCYBe.goIXtrrd/Va/lfv+.4Hivdb
CgkI3ucZei.M571hKeoc8+gHgFC.sbOXt/Tu+N3Tx6u0.tJbcc9IukPPgRGpZ.0rG1NCqQvaDz4Spv./w9zt/6PH6K
BN/wx.P4ydO8VwhmJ7Q7UQ.jsqdnFzjfEd/uLLv.tAfb0PqmVpvnwTam.faskgwwnIvzum7cH.h82z3vGr/rvWSTvB
.EJZ+Q6ixs30UDF2z.1N6ppX51wZqHk8yi.A5LNJN3HJYc9BOdY.fMtUlYIUkhqyrVwy.dB46iwrWuz2OE3XR.oedG
eVnSefP1X53p.XLgFailJ+eNqsXW0.Nm8P4Jqsr7XS3YpJ.1a0CrmI4jLN4nhFs.E8bknhqAuY7Dc1vI.RB5hPd+cv
ftVn0Km.Y2nXftc5Akm+hxco.jtoHrNdv9U97RVr4.NjACy9pg99FFli9v.2AO6beLFUxlKZeVg.ojYq3Fgr+3Nmb1
ID.D1Njrdis6+Q0K0a5.coMwwnteNCxPIp7N.8bWZarV4cgL0JBo0.lFUEkEGE42nkBaBk.JRL7defUE+6QWh5c.3i
SOtqKhy5vVG9LQ.vlJiKU02KVg+b6Fq.5UqqRKIGDwuhgE6a.PALOXnebxRzu6Z0A.M5DTJ3v5jqHPr6XP.yxsaAzk
RS49dVimy.BQzHXgM+VlE6gfkU./ToSF6VNNpl6E9Zh.rRHMGqojBIjV3EFd.3qRHlVwZFp/MqGAb.0rC6nX30bYGf
9c4Q.b0SVK+/h+BiDyH+C.ffBX4lo4iM5PH282.Dl9uYM72w5f6+GT4.2BwgzV5zEKKaHoex.ga3j8Of6MPx53ijg.
zUMNQnSZGQNXDNmG.IXCCQjPYl8N19GG4.Tt4w4E2BYSCuyQ24.cCii28xQpGaIBkOE.i7TgfA3nPlYqds9V.3ue9z
0VXLTSbT1Gp.09OKdxMlGc3Bcg4r.bl4ERu1ePqLM/nyF.E7QEg4GGc4KXNMgp.3umstBJua6Ezc6Cf.pHO2sVJrr4
8ecnoI.ToyCIktWeX5rY2Cd.I15p8bgsfS1C8LUy.j+AgLU4pllDqqZRu.nweSfPE5CSWu2EKl.0/oK70luUlnVfTL
R.NS/wn8TQfgv9JzVF.gjYn+VEPc9ziUtiR.WBl0Ct783BAYkgk+.uWGNr5lZ7ndj6CbR.slujS6ZAac1hSdHv.xHK
YWOrnqpl1C5Wc.KUt3+zJruKW7pFqO.Wp7bm1bM9VCeeh9d.icn/ygwzqV0jU0vo.SP0tEi+42awLBTMu.KONusXwL
xe22Ihy+.WAaqkw1YkESBF47P.WDyTWYmTaKRsOoXG.aJ+cQtuMoYh3ZGBJ.bHMC71iFb12YN2Gu.1yJQVTlWSkAWm
Yq0.i0iKSvBzRIyaLiJp.22JFMNn7775jeM8H.ABUQw9vvvjtfAqJ0.7sjc5ik4Oxhbo71P.ga24k+WyOUlMkXf5.F
kVrf5VLjEcJJ94m.2onQ7b2a461CTk1o.Yti1Wh44+mABdT7d.1wUq0U1gd4njr9De.GNqaZY5KSj8CBITa.y3gpJZ
tg6fmBjbHM.+cHXho+8kMEam5Kh.zcmTljcl6ZtkbIGq.bYabyzpYYka2uZpb.hlFR9uVLZ+Cw//f/./F/oB8kjmEp
pLpoP.nTGmFBBiVHWhl06K.DEvzWLUgjLVaTbco.HwQjEA8BIva0iu+W.eUgYzJAyzXHj7dOi.XFAKJExcZZl+OoOX
.3PfYC66vgS5Fpp0a.uhRrXeOmT+0B7MSJ.9tOH7eMHQ6zCW0AX.Ku5BVRt6EfoqfgNb.tAldcotLt9P+aw3R.WYh+
p35nzjxyVzJI.p1rKMUnjMhS/cpbY.qjE9Wu0A13CfAuKx.09ibevEtqzS2tv5C.lN0ZxEiOhRe9iCVN.p+EGo9yls
K4TFgcT.12eYNcEZAWnkl9po.hErP3aciyGdtmC+Q.xzx043EwtL095bQ8.85wDTAo04t1QLqFY.cjylQjd0r9zQ9Q
f0.Wu6e0h9hcl9gRd8D.skrx+opyq6ct7Trg.YfBP2F7O5pP6FqtI.J4OjPmts1beeo9fB.08fP2aenj6sUIdV9.51
6+9eLNJzs/1Xee.ssrbN/3Dgw029SYu.0KHBJKiyvXEYXLub.jZ1GfQv/Yz3nygk9.UaWgUf971qhnfR8k.xn1s1H9
6+gmodjxu.slwb69l/RGOn8dez.rFledMHU1Sh45Q0x.iPbUbbL/2Nkeu5/+.2vyPazd2/sowiA8/.RnaZPJZFkT/9
Dwr6.H1Tuaa+s/umB8KcH.wn8jD4Tv2XadvYK9.hx6ALAIplEIbuZ9m.cMx7cZp+4M4hxwGQ.SCI3xmw+EXxFP6o/.
HRr+ezg0fM926kLA.CW//dHH408VB4cXj.OjLmy/Y0YIedGi6k.gvlEdikxr65EOq4W.sSNZ6tHxB9M5MFKl.H+uSn
pU24AcGw6Mv.6BKKf5Gpxb8fosBf.hUkpyKbk2tCfLKRQ.VzYW5n8EkXpSZ3sw.UnfIpEzBKoE/vQXJ.DJMkq4Ppx+
of66BT.gD8rF50Ti2OPEj26.DmCtjHyDsmNCZ0Ln.puPP5vFGIibK85sL.mMl9E2Q5ZXF9PNzV.IFndX7zqf+0FwcR
z.z6Ifm/D/Sv2RNA9F.uj2ocW5mAC+DAAoC.+DhJt12+5kKuNKZm.QGOpR/YcWXYwm//1.5TlAVw0cmJGa6LtG.Yvl
u5f1/wbvzRyZ1.1QDMDsIS81dAL1xH.LF1Tz7xUTpf6LCzs.9c6ul9ZBjnid9dI6.EM51oJ7rz9fTl6F0.wGl+Vd+l
UYDB90sm.pr3AXCrUg1RWyB6f.M0NLIRsy78obVlAh.2VfzrnBKod6Wr0Ey.xcVuZH7PI5zeplQ1.KqsukkrgUTl1d
fxb.JYsPnWh8GTjhEMb/.jznAvqJl99/YlGu5.Va3ZdXVbbd7+xaW9.v9cWjPDd2A3dREkL.Q0p5DNANeRkw+F9s.f
VxsW1RqqXzj4lPd.uNjYslsXC1gWV7Aq.rmhRVFNrsShKO6Jp.NBQ3R0XQZbo2m7LX.yXeGvS5vhwtfNrEd.tQRasK
lOj3ZNv5SN.JHYg/d0QtvDdpJ9F.1CB9Y4wUu6ScH6qQ.N8wZOaEgN5REF+87.ixiF3xUIh9MwA4Oc.chsakxpaq0r
wLlvB.OlekpJNsA15A5dOl.qGI9yVSXzlbL7T2X.bkhudYC+Qw8Y2PmH.uccq0gRU/Go7B5XI.f1EbkApfZDl7GfD+
.p+wKXZg4FwFEN/SY.bjtTVHiluE6Vffdj.PwimEXvV2EY9J6p4.gRoQiwQ/eW8RfrUY.7PCxBdqlN3qVEt+I.38Qf
boo+S8be4u+S.3UW/xc7O3ThUhweA.qrPXc58CBxA2Xzv+.3JnmGSEJxQpg8jZZ.iXH8MJQMPymB1gwT.2oCwVl3nE
vJGIfTT.NLGbA774BYMQafFZ.xsOQ5DNpH+i3D7tn.rnMBzy/KFWkfew3j.Pm82j9wb/FYB0hmI.kErrR+vVem9+yf
nh.ytbGs2qV2yWSYFTp.SAUa8eBWIb7FVQIr.PKF4ePSFoQkSa8BJ.AETOZX/vnbwSlqJH.bOTGbG8azIdXUwf4.k4
uLwdXF5TXjEyXO.qCDe475jiVZ0PTmx.Sj8C75eoAjEcWc0Z.ITOCp1n5tPV7iWm6.wvUx4CylZSm1SHJq.MifZM5s
ozm6w2P0U.b86mjgfff9w0OtDq.H4feyPOtWJhT44Ss.UaEdcRUFMCqnT9xd.OGb19+r03WXbW+tc.kymTC/3ul4wp
zJ7q.eKjvM4VetYAdnR7w.U7y0EEbkRTYjd7AZ.0qJefIrCq1+glDfc.Vb7xS3gA32VbCUnQ.OUwBTjUvbgHuK56i.
4tr1R+P55dwf5VBT.G5ysglw3314GTNWV.QoKJQF/DEI3Qdt2C.mteFioUyAZUIiIOr.l9fJT5o52YsmkF5X./4ubj
XGnoEiKreii.XnjmC8lL9ZDL5hbu.RGzQVA/w+azgtnaS.EsYQnkKrC8y2EyPd.T0bHKhPgBvzRxPMx.J5wbXk4Bul
AnI5Rb.BngaTiM836suucZv.Y56UFeArjhzlUJOD.PZzOAZHG9dYWkCbo.OdNlaWAU6dBJjqPq.c9vprQoap1NJd/h
8.ec39WvXOk1/PJRXe.paJK2aBULx3/I7Qp.z8p9udVaMy/RwXCg.dQ2MP5wBUdKVMkhr.XwZDEedWlwbcaCD4.pF0
NTBgROW9U1s9A.2l8/O4MzTT0q0aPS.etXImJGK3bX0+Mg9.QlJp+772FLnfSfLV.pwkNTzXwu4ZxTb4n.s/kJtdKC
CmjLk52X.JcdV5sh6sm5JdUho.KrEj64Aql/XRrj4b.gvTW+rczN7sapXVL.ys4yT0xZ4KRT6Kul.aXFkVslS7THK3
HCY.0p8b7lb0pt/vXvA7.f82/fMYuLgbB0L2j.Mn9Htz65R0q1t/Sw.lD8DordHvLvaEGS5.GkjK2EpS6i4F2yOK.7
qml2OMLUklmMOET.qinm4AW1gBnT1tKe.ANSMIaJrWw69voy0.NZeBSED2KRWa1NCe./xJVUTFzFv5yZkxc.BQR6EO
fh4Mkm3FZN.5ysQdZh4sMfEb9+C.D4n+b4/XobrPmSBS.vMM7nYCTuVjp3QZ0.fWIawF4WPqUnbkQp.AHIpJiu9bvd
LnOZc.4LKmmCjNvRTbqhNg.yDptb20tOkAPEAjm.TOaJpCxi7OP04g2j.pD1Mlqvkapv0eun6.TgjowaVx99PMC92l
.4VM1oGn+uOokeVA/.AN4NmCQMx7lDg8mc.wPtu7HjTZgIt4Xlp.6f2Cf/1pzjfdYBC3.r3mWilJFhnUSR286.6O8H
ir2bTM8XDGkO.deJXYXBd+xts6tRM.fqi72DYnBlpP6k06.Mu6dNR5WS0cJI0JT.U2s3P6ChMpkfJJKh.Cl8+kcf55
99L5L5c.auL5Sd/uBHc7LbAn.unifhZWwxQveRVq2.UL1p4aK0DeL+I71B.ysEEIXaHmVwF5esI.pUtRX7WZXTQO/g
ez.7KKFS0CDJUKnRB6R.UwOEfMifSxAUZyTL.p2yD6v4AvI/ERbbP.tsrCQVezJZpIoQCT.sGRyAaaxBlM5HHSO.3r
KX7ZM3rV7n4Dvp.K8q1AkMvdq4vnTGS.kInLCY+GphUE0sqE.J5cB8pO4pWgbzn3A.NUECO5o0CctZ/Lul.Fx2oA61
lkjBdGNmU.qKMkngmuVZvJ7zzy.9McLGuTMcDxDdgjO.ABHrjAcR5sOE+VQc.T7KlNO9aTr6TBynl.HTenOlfSFTdb
clXu.PSxCJ06RTLiAfGK5.+Pz8nqYWSI9wtJwe.STAVTVLjDReSENvG.gHYcOYdDT7OlDT1M.2IXo88EZeoQk2cl7.
mP3AhWVzPdUxH2rH.PIgkwMzKIlxjDkcA.Kfnqy5S+aZcEGRs/.lYBFjwic1oIsiAN8.t7qfP0Etvfw11/c/.xsdfQ
rN6sDmjhRzP./km0z+9NrJ5Rhq5d.nJdp7tPJZFZPKMMy.6V5sSWWMUkliGcxf.+7K19/a0m8pOM/Sj.C6SA8xn3J9
IDyyko.beHlFl1joZiU7ZPO.0etWv3XUBELiMTIh.wJ4EMogmOPx1JQJp.6FF9jaC/Cyh6mpIz.FrljWLeRA6yDA2w
V.I/0VnIjTuUPJQ0fR.HJYVTkjKZ+27MasI.2xvuRHcCJ1u0SFmV.mz2Er6+6bI3Or+F1.2kRzQNlLYdS/oBIN.GH7
2W7tn6IZEPbos.Ce/ybksuSaGRPY22.klCwaXcCLeOPngkn.UtFOvi7dTlWIYhRD.Ymim+BYS8YtKOvwY.yNYoIZNP
GQFjRu4V.iXpEqXs5KRgpeywx.3bPiLsKKQdwthbdK.qVwdyWANVtd6nMiG.CabcaE8iRQFvWEaW.z4dH5a34iluVq
8eG.z96VfJDQ8IC0lCBt.1ehHC847sz0jwvGq.tVTspgUVFwZb2lDh.jDaKxktCOFR7C/ql.vOHAcExd+LMlrhMx.4
HGjCWtsPxMPhKFI.KJWO0GZkVExKLq8o.+I97RUjS27GGWSrq.4gOHNbAgt5xxFptc.rNY6bMIvLA/KJUCl.aWfqQM
1JMITeE1HK.QJU5i4WJyiCnC0Tb.hFR6MfdS4t1kgqjz.bOdxvRPtjwcza/Zn.AGvfj/amHgBm5LzP.xJOpcCUeNic
TuNeA.v3XNasgQFUtdKYHj.1aNvAF0asBdmfwUS.Uma/mRlV0+u4JDGo.pgkwToO0d9s9vNnW.T2ci+j4857iPWSG0
.u44c+XOd/laYa+hB.xRVaDQPI6Wsmkidv.Xk3n0RjYTxspyWYE.0TJBwC5JmMg6JgvB.ZNWMu2kl3B339Jpw.DUK+
/iPNSJ5SsjPU.PSg+VThyYgDxJJ54.6op2BXgyTCQRM8uh.3CiUTm/l4N/Zu91K.KEtLLX9EGHA7ePcN.CW5pLUdi8
90bvAS0.ynXs15TbG847qIsT.YF6d1d3iyE8uHsM6.jsZ2f9/KIxYY6h6U.Lle8kf2/8m71v0fo.0KP2OxU+9Ai9ZS
ra.8lfZr50WE3HAKPLS.HxhUNO12LvDvim7r.VCg0wNR1Jt9V//Qq./9/iVZ5eWXkHonBQ.qwKO5/+tolot8kE3.o1
r9z3ZHJ0aNUWSY.gv7oiV2a44mAVGd6.qvWiTuuWdGSjMews.z5KQLDl2XeDCgFQ4.C51cH1o9sCDkcFpG.3ygNkYf
wLkFgHmLL.M/iCUSS+Xnq3ZgLb.xkDSlmAFSwMVFAtS.sCxAweLgBIsCEywN.SvAwAQm+OhhBNQdT.nRnQd+J/if2b
ouWp.ko0YssHEzf8NdVN0.sYP28hgFiy4ZrxiV.oHiEE9OStESqvQck.y+IjrNI9km6L4Uu7.TbuggbUFaRJ5aOg0.
Tbp2p850rrIHruKN.n8qg+DVh3F2Hx9fM.7n/b9j7TIiAv2+q2.srmb1yi8Vs0yRxrm.XpD+ISc4uwiHrIXf.5JOVU
EqAkbfDh75M.W2c/cniOveyS4g6P.PDoRs9egKBc65YP8.eatQPkgQIVXILJH7.EbN9bz1n8Bddrh5j.3kdvSdbHbc
v2X0Dn.V4iEtKCVP7MzfevY.SBp2WK/fZznU+4ZJ.0vFwaaQke7f5CUhk.49iRrGmw0Mn7grcN.k9yF13N/MJ+KpIV
y.z62YC3DPnbAPgFdA.rZPL1h5ahoGRRUWd.ygCwbsb3WwcgLt3Q.mTkscpyYdH6Fudx7.m9xWCk4qpnZxFuW0.RZ4
m/CVOclMtTiG1.iIiFjVFgm1LeKahL.JTdFClua61KVD0m2.QWFzN6+G/qCrpTLu.KawmLhKKS5C0H9TG.qGlaNk3j
tigwbscn.3151PS9yJyCfAJ8Q.Oz6gzGUIB4ob/qLS.PjeNOJ2L/Hzu4YUj.Y30qpa+p+PxjnHF0.oO7vkKNasat4j
9+i.1pOHSmWjaXDpTNGH.Y+hcwVH6TWOnotat.9qAfaLDXb3fxPj97.Q4KGlIe5mAHjusb7.zVqyWPaxgZtr/qkK.+
C+OZDN/y8NDeXD8.mpUO3etLzME+1sT2.SPDCmwgYgozckSbZ.RELnZaqfN3Rl8XaP.G8MNa7z2S4X3TRRd.htRfjp
aKCT+w8lGv.d8hCEhWwhvS3sVif.yJtoQLFBhBm8bLVS.3eWK6WK2kFpYVket.MNem6CnPHzHd/Ymm.UoJub6pU7vZ
QYVfS.AZNVyBxlFNcvqXPm.ftXqXbRjwJyEmN6m.dE/TkJbolOhEwe51.4z5Bn0r5qmFKwQaB./URiqaYDOUepocMM
.J0LOE1mrhfeu0IgC.UumOa7hwjC9cwd4J.e3Q+uX3ya2evfYEu.33gN56RfeFW4cjAI.b/mi4lQXX9JePETF.rgwg
CcjbS6eiXaUt.Nwzz2rqAd6u1x2+u.c3mGNVas9vI2pmpb.j589+enpVuHabWTp.5GffvXLmILadgByG.61UYBF5+H
3jQW/Zk.a8voHk8wO02QyaiG.sPUVHVHsqlHHIA8c.OLNN3aL+rc6tn+Dc.6uvZ64Wm+IdUEvLK.f7ZPjnmShMjlnH
6K.olW/2anlG/CJ7Z0D.5iyYTpHVIJG/sa3L./GTtPGofXJy0W/u/.Jf6M5X67h7Yo5S8L.JYeuMyRPQ/6IvClB.xn
ar9dZwKE6KCjRf.pXTWYdyKZW1Zcm3t.ZoyUs5LUJfWBarqA./qAMyDeLyB2RPGSM.tpjsGaNVwEKIqmu6.VaZki74
sSDlUHrnx.hTcjU7A1ppAunVtr.rRjsTpNAC9mAhJmG.l4XFKB+fdF53jloH.sFoGwHIFhaFIe5Fa.ccOpk0Rf4x7a
1A1j.EV4uM1909F0Aw+vL.CbNOUKpY8RnSwtQl.wRnQRQbVVXfZ5BK/.A5l+/3kLJis6F94z.u58bqKbjG2X38/ad.
LYokTzMhMGvDmNMN.MQVVFCBAAia/1rt8.12l9dpWuoHVyxEp9.GTxNpJvQtihQW+h8.nGxOVpHEM3ZjZ6Z2.tnY6V
+slrfG/QUNC.dwsI5G2OnUsv2mCX.c3i8d7jPyD2E4fVx.hupeRg7bplzBmyP6.0lHpAwHOOSkULfSQ.bG3q9p/V5s
Yqe3E4.fbTH5uSDxF3XOeXB.zgQ5yJ+5XGLwJLMz.S6WcOKZL9/Y33d+m.1unh9/nCvb58v9ud.uP9dNv2N48U86aA
B.Hz8DYeOMM5gZuWMH.KIHYs3X22oGexMaY.ODMU8pwPjuB+bfif.MqEjV2NauVtv+51X.3yW5hJrJ9MvbF01z.tb6
hiP0MzjyxWYE6.KJ4qN1XCfofttw5a.h6bl/uHBK7tO70+z.7jc162bzZvSGE2g0.N21G2krE02b8mTHj.T5vQ//Z8
GWmnBZ14./Zla4d8kavmfiRT+.TKTwZ76EP/Ml/Osp.j5EzgDo/4mZJOVaS.R15NnRGriTdcQm6C.eKKZl8imkOUxg
HEX.ZwC3j5FYPfQu58BX.6V4F5FGgROeHOrP+.fVzu/mC3u/SqGxfj.uLvCkqAT//O82DS9.luHLlmcMVLIFyMbX.H
qtENElss1fl8UzQ./8VQWSt0Ls9QjIWp.y3WT67X7p13uyN8K.R3N0pD7wUP222Ssh.pkRRfxzOtcbq7xwv.xtsbn7
y48vPWFsZf.SZlEraqlHaFnNtfy.fuu56pqusq48Ou+9.11ZRUmNl8aNZclIL.Cptu5kSOP2qK+Snl.xEAinaQGbaL
1nHqo.oJEKz028joFKnEFw.6fD4NkKF4SkVpI8i.5lRhykJfSg1JlvhT.FtAupi615k+LCn6T.nhzKpKFuHejzMdRu
.CRTxm02C0ac20lr5.8qb3cSCO14fwxSWk.4I1yHSR9NzKfn0DX.qJdL2WseoPM7zXOW.d88DOi+4w2AP1JEm.VQqx
jFWwEiX0yOIa.vURT/fXeu6bhzo5I.ix13uc9u45lpwBOa.FbTQjT0/7o2DG18z.5KEKdV9a7nKtds/Q.aodFuQG/g
MlOb1eF.WhGwWDRSQtPzwKiq.aNhq6PqwKJuy4uEc.6E6k0mqZY7BUk24x.WSanb7Ky4pbWlNVG.mCQlL6ROKUWLyT
4k./FAtbqRT5xaYzk3G.lY/kVbrBJlNvwtZF.vot1VmmwiTP1SIFe.TbdPTKskaJcA4403.hO0h+IAis1tVRi5k.mt
PMb82g/yamK4PG.ncSyA+eSJjzBDfIf.NjDDMC3yTSmGCvOA.ZguM3iLZ9eXWRrWz.9R37hb18xwSONRla.IhcYHzc
U5IatcYE9.3GqGlAhYKGIN52tR.WsZvGQdceezRSpik.SqVRafJtX0o5mRJW.5KRgMfyhFT0z7Jlv.TdyjGOzObMrN
pRri.Dt1oEgezTY6xZNr8.kPFUFW6S5CZteK/y.A/rbmGZ+ht2d5EKf.uGawVEx80TLu2guL.TOV4FtFN+2/gO1Im.
NyyMvClCIlPGbwoR.ySpkKlYOzjku5Thr.69VSgmiCHkknHd2R.OXPyJnE/ZVBPORs5.d5AypzBF5mslobKp.P8RZv
X+Mfk0u2Bsc.M7UkfFq4e6QHqjUR.Cjt5jXX1wne2MJbW.NpLX2IZe+M5w77a4.dr+QbRVOdGVbz377.5M3py9Oj1+
y4f3zY.6nd6rJKkWVFzmsO5.W5vkMSETH3Fg2WfO.xPESdOFxRjnWmMhS.Smyp32qnYaowduKh.Z0iEaDYZe+HDd2a
S.2jcnlnh94tM5gqmD.leuwXvug3Wt1WEWG.Xzh+9aqz12kdsI/b.+fE6U21bLz6ID4YC.NbgOvinV2bZeUYcb.neb
yhBsqIlpdZ3f5.oGQOlLz7EAtuRNDp.kNfBXWpwCcWkwaWx.cdULHtSIQPmCdzy4.3ymvbRryi4ZupMg+.PKpkskAy
hk6PRzdq.kGpynZwJWOUVuvXs.cafbTvfj40fwz1Nc.GbWOR8dHVDZntSyR.dwweO+Oqfn9+V118.0LUKSOE2WE9eR
+BW.4VofLxgwJKtBz/un.m900XTcERg5kZ3RR.2mRdVMr26LZGBXh2.5kTMCGtTbRZbf2be.lzA/QLxGmlOIOH0T.3
xBLF+/G0HqmjxR3.kepj4E6YeMNPtQ2G.zmTADwoueQOOgpyt.sbi/Kd8dqf6cdIIt.ecZySq2nDFu5R3WN.xOgxpA
AMPzC7ojpJ.7VW4u7wrKry7ITQK.WNAk/zaKDJ5cKyge.VNWIBGNxC2eAtN6U.7cCRgurDRfebFtJG.W1I/JJRvp45
3zSTP.9QGlMhE2Q8VVai4M.5Gw2uRrJpa1ylz3J./n/k9S0UXn4BAA==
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
