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
/3YD4c+dncUhSlg.iO+UcBxjWIFEKwAf.KNMPELlmt6rsh46f.1vp+/DkY+t0oCNNT.L/TGfnzRaPT94TIO.0ltoLY
2G0Qwa4KXN.54PbhQ/FB7Okvlcq.XS9DOjhycvamUp5X.CflK3kNx330bJSlx.Pvx0Qcpzh7gADn8c.R8twdBTNYFP
87s9m.0Q25Uy2cvWMNZFt4.WtDCm9j3Q72B981e.hzaRaeCHjYfQ6vWs.k/hXQQs9f/QLSScx.tFKe6w297RH2MRqq
.OIcO+Yk836vmmzq6.9XAypTS+hUrBNamU.sU7tvE1cLxwR8avW.827O2zjHo5nvxazh.O/hv6OF+/npXetsr.6YMH
WgVwaXa7sMtf.n5+cSILVO/vX76Td.6Q+aJyetHnl91iPv.253js/d9xz68TLN0.Y1MED/1hSv5iROeI.ER2dxvwli
nIaAPve.0sOxF0/fxN5tdvwO.7IJXzX6LcKQ+anyk.CO/Nj73U+8iJCSO8.sBletTtEFKX1Pl4F.ITwH/Oybz2fROI
EX./ePmoCle+OHnxsnZ.UfME4IXPRfMfR9AX.FD56/ebydfukpVqh.ZKeGuxxen5+3jy9f.650sl8Goln5J4WWn.3z
9VI2h3PoZJMq/5.X3ALD/b6xHgnKTsv.ACuDhF8VuIHNuwxr.o9mMzuFdZtIjPP2C.q2Xqjy6H0RxolH+Z.jKa8tW7
/svWvljbn./i2szLwXRelH9nV/.7yOn593oxo/7E9gr.Hz/Xa7sfF/g7wd9i.7Oedy07zlMJErcYu.vHn9/vINUPau
9kaR.N1zXZXr9shO9iuZQ.Agiie3b1B6ISG0Jt.4H8BjB+8ftkK4VgE.klspX3uzBE6mEhyr.vofHV3lEgpD8WqGz.
3iYIGvgXFxv+0KWt.wl6hRBY7aEO7hP6L.ZIwcw5E4BBbhlqIj.0E2366UTAo3+Rc6W.qduBc7cEm/JH4j7q.BxrsD
1pdUoeTjTEO.AT1Gdgg9ZRPvM2wh.dnI8ft8AHOKc+vOl.l5IpP528JOCnK6MO.tVoN0eQtPdh+IeVu.V347l9/e02
9wRnWa.r05al+/68JsSLv0U.Q0rl7DpAoHxYOvxR.hx+l8vB6fAJzhXke.EraspRJWrgz8JOXL.IHZblZFAN4xSkjt
X.9XfqRBaLXo69G+jh.V6CL+PONn7p4GiLP.lemEuALNCOIc/GyS.7AGKRC6KW4B5AlVZ.L7SnWRDiyVy+rA3i.YN5
PvTitfAB+JL7Y./fK69fp1lT5vhaOK.8yl2qrIiBRmt7M4p.Dd/6f5WPN0+rh5Xa.T9XyFgIQZ/GhfIpv./eRD/eIC
+xE/9y4I.mxz7lzaH5bcohb98.e9YfbF3wQ0R73j3r.wfOqNgOT6tqeEvIu.hzBA0ZNgvoDTawQF.58upFzaKDhB7m
wA7.y4irDfMpH2+5kp3g.eb/VoxOBtirLxI8b.mfZ4gSrgXdUysvcT.GIxaRmjhbIZY2fO9.kRzjm2Xowcz4nEG4.+
Aep/A6FFvA0gH0b.wve5lyynqtCVFy+r.5MPvO+GFYy427wJx.Vqz4h054saUvBh0L.3YB50FBEqlQzZbuZ.sgxg9r
LnYqta4Zh/.qm1fh+OZauy9pbFu.s9/PN8aermrMIAtp.vPSN12fvKOWiMJ8W.Y2JNwVvsjDtGXRiZ.kJ0IgKtXeQq
y2c4A.pIKlNGgoAYwfw6YY.LafLcNwoZEALdsUE./jYWUZw66wo0EOlD.b+43Fl6SgFQ2KqpC.OYqDxs5Orsava7pD
.ChhNGmQ8i668WS1e.BIvaLJoGgv2ZN/YP.dnfrDUSX+t4+bffZ.wfNVfN5q4JrSlbYX.T81dxmDtaATQrKn9.0rcC
xVetoCS9DEST.fwCQjP1YBiEIRSLO.m5zHgS4AljJbFgrX.cLglc3tK0RHfdwHY.GboAT89hZdrhdZSj.BctANCyKE
DdZzIKU.bDW2tsmeZYd/gNIg.qp2HfjL0Fj7yy306.AOgq+LB7US3ayMug.dgQrBmAZ+2QPd/Hq.puqw0+2bmu8//k
6B.A+TpNDGXx5jOsyxE.aQUYcwaidLj0XXbE.vEa9iNxoRDBbf1+r.v1dc/31R/Wda/X1b./Qw9ghm6sDPoX/1M.aL
r/9tw/d92fax/d.i6flLVGqRpmL5H2Q.TipbNUBT8RyYC/VU.YBAItcShe4eTyWDk.TclnbwaSiTzXqBoI.FnVJgCx
4ZBTNvQDp.6F2J7ZSuMbKPIzGa.DyCGXNDXsxTZWePR.OCXPDw72D4yRINrz.kQBvtEwIUMmpR+ou.LSq7rOD66Kzd
ezZN.ATL+Ep8bzZ9zykZG.SCI4deM9jYIADosr.P4bn0KvHJpiRNvVf.OW6nsZloTP/yTwNX.xskUoEDQCnQdDufz.
rPaCytkTrezX7vld.4yf+QYTKMGia4I2M.EG1Wceiu/z9kq06Z.yi329JhUdMGdqhoR.G56iSrC6pbB367jd.pxW2k
I9CMf27yUV7.IBf102ghFJ0zxMkn.xJtfBTg44iWzgFSu.vMRHvrlKnqLmknio.9YXX301kCscTEAcC.3C/6wBJ/Do
+92CPe.2IuJGBYO9AmRqtOZ.Fw69mApWSnpNmPTq.mFqMbV2Q3uvjiaQ9.Q/WJ9mu5QHVeEoFI.ITYCgs7lWj4CfQj
h.1iLRAP6jTARUeOgn.ULKDW8eR2gfsqECV.4BRJSLR32eCKrnv+.PPrsux0/Farp3nIG.Zd/A5loQpT0o6EcK.6Di
BXCP2Ou8nfuxL.2Q1lteMATh3vls5b.MAEctIj7f5GiUa4Z.FMwhBSLkz3z4s1uj./8HSgIwwJfW9l/zB.3n+XQ9xw
RRVVyfUV.6aHg9me+vyCw+iAg.jxJgC2A3HENTMF9v.mKIWHbfKcBagCAwY.igQiBrRDuRd1qFyJ./1u3T2DaMZaul
srw.72Xz+LTduWwzTQDT.U3IRe7QACKAExFdi.cNQ9YlpB1IW6J9HQ.m1GKt7//8mcYW+rB.1FpJ6l3NgmQCRMcO.T
MUh5lYNFyX1m6NR.TJFMnUtf69v7d5WP.Nf6t+nX/Dk8qelTk.qmknWn3vxccaXXDZ.ax+WYJiKbl1YfaCw.dU3GZt
M2mMQMnEQZ.s+OSLs70fThbcElA.ehnBOk3hZ6XNiVnD.bBFOQJdEKZzNaYCn.mXuDoivAEA5Ub+SR.KdJ+ZkqoCY5
YUwwr.MlZASLehTTJbAg1j.5K3K1EBnvfabdqd5.Ite+PFzGs9YXf6X6.EMswDaEid4CZjN5N.0nSRAIvtLYJasAiu
.b2tRPEZiI14EQy+c.eH+ClAEkR38xnPhD.EDtqQHj/jELvJqEF.JOlTaCnWSdMn8WHn.WGumI3LCiLElh+ST.89Mn
YNb+Avot5+o+.I+51AieoyzXeLtqe.YLOSA3g2977Q3+Ql.cd/B6YVT5XvU6Iti.zkkTTrl/tQdHZ8ct.eiLvZofEZ
GHE2kMm.V/ONznjuqk2ol63T.auu2BOVQzYWlFX8h.V7BY04xYrvHzWU6e.jvRmaFXgovnovX91.RIlNtkaty4H9QS
v9.hoqX9A3bfkBAQOwA.utKaL9JbaIy+y+oz.OKSw1WN+3grpxF9Y.ofU9ICVkHbnhOPOs.Vza56KIOFTs7oMz6.VZ
B4ZJ7duDXS9eNg.Cq+mUUgJB3DewP36.qEg+7vQpd4s0Rm70.EdV3VxvGhJzvx8ft.Ix8XeAvkmK6C0IsD.PyEVNIR
sE8ljbBNm.y9jWDcPV76f35jB7.ggC9zQ2OgQh4uit/.tpzrJJVRQ2XjE5gG.J8PM73vXfkUT72fb.StgfAQXSfqJ0
oiue.NAKFJRHfcNFoOZIs.R96EIHEH0jwEKurX.nF9I7KfLOOQIR+cl.BoPHOKtJR/tQkqjT.vesTWAnoEZrZt1C/.
ukH+9p7tghzfR0XF.DOQ1NqV1FBB4ZaSA.3JLqYM/E/xKAmKeX.c9aRoXb4OZr6LhAJ.dAeBfol7Hgd8KEA9.cZ3Yg
OBF4r8CqW7Y.9eIEYeYO2HSAb2Jz.0AzvlKMt5WmhWiXB.5Psjce4KIiALczaS.GqD4GFawxqIWpQFv.QKyYKUGi/B
X7vINN.fOkobUI5GcbBIj0O.YqGV6Pb79BEey5SI.6Q+UWFdBpg1ZNJxq.tUbRgpq89mt1IkyU.SlmhIw9uZHnylmf
I.5nWgAtpbKnIKjhqZ.sKa6TM5By6wygm5r.NQrNsMpkigWreY5e.G90lZd/XcXFy1PoW.OIoWt3yp1KyYAZet.moE
DOCjYnokHPBQZ.AR0hs2jqzSQqZFA1.RzcUc0OnNxzuDAP6.1d2r7T1z67t1d/zy.5xfDF96oBhyRwwE0.aJ12GUDY
Q/yq9Ket.Lws4pNxmPJwg02+v.Yj689L84CiuL8L8c.XnFO/2gSzEYUStaG.eug4AjPHeaLZ35GL.pzHZRQw+qiEMm
QzO.iOfPttYtqanMD68o.3j/GgAs61ahBtlu6.dUULXOkmLWSAJjNv.TpC/1cmahnfhlYKB.FfN0gmKZzrZ9ybVJ.r
qc+ErkTOCY1iUJD.aFVEHFRMp4bkY48Y.Xgx2GjLY62dIyGAv.uRcFMV0ltu9dzb1h.Mq/rzUfPn30H6gIT.WkVccL
7UAcRCWpSD.36PQl3GQTpZXKDHt.fPnDS6JwdrvckX3s.xDAbEAWTnRkI6Em6.I46cnSJYZamIWgr2.RumRNqBL2cr
am71k.Q9qUrtzqsp3cTpd9./7R6v1t2e6p2+yvk.Im8V1t9/16f6rrfg.RMGm5xPbXgHOe298.NYvVu18rlycB+0T5
.Kdn3P3NsypCA99Sj.cvX+1R2gLIwtb2fV.xoNehF9VBsyWksWK.Dm0gGwOX1XmcTX1z.c1PjYwDRb+dqCZif.7LAn
7m6t/qxWz+0o.Xp49Zj822aJGNe1x.uuH2vFm5PUUzud2p.Q/gBrAOlVfdkHW4Y.6/AYA74P63CjiIlq.4/5k5EYnI
2tRXC/9.eGheQKoYzLaLsOre.ZIrvpGIapU2UQ+Jx.5qh3nid8z6jSHXUy.n9ErRao2hH4d0AT9.g0hlCS1MCfOPp3
bG.ZreNpi7D7Z4qRHD4.l7+1ekga67UXcPwe.vDD08KPZP+FIh9dc.EO4BNTz100k0YoKw.pBg+DMZbUNXqzshL.Jl
eRF49QFytP/MQx.JOL6bjEcKJ/Du2Z6.dvYDaVLuQY1CIzKV.5mpeSmWSq5FXZ+MC./GYDbkM26bDFODDj.FpjPFiW
35I9g6uHK.bTPjtwn2p8T/AosC.m5YS6KPjDixUMg/I.qzgYT1J0goBlSUbT.I5gm7NHUV4yrfnrx.VvzRSrfc7VIR
18pN.eZvU9ql3NBKaj71W.022xlb7XCNCbuPQN.zC9TehpQYWhgPgp9.2lM1v02NctS3WaNd.1GYCj/JHJ1q7P5zC.
+C4ajR6a5ytUtcHa.xJ5qJ344huHvkPrp.q21SB6bj9JXDqUWG.fdBGJnqUu/zbOuKt.Uq0dNpsl7gwvXZfq.e6Hx5
SRHPAIZXsTQ.sSLwvSqVfuXET5cL.3UZDSS3f+S5964pq.SuYpK01WH4so51x8.qww5sCkH8S13veat.bGtkiX+v15
7/vKeM.M3ltJPesmmFjh4pA.XdH9hT73lEbBbNNg.uJMZPBuDGnsxqyR6.UEBxNmwr65EsGuAe.ydq6yzdi8dH75WC
X.fqzWHUX1eO/5IpbF.yLlE4ocaIgoMNjnd.o4TBJiesRm5ND2PG.rmQGKHkXprHMI3AW.cenmVcQUKSxlaWg3.P5I
jfP3iT6pAYduC.EumEK+1f/EnQYdG7.mvmoHUcEJ+w4FWS7.02/3xXb47If/zugV.VCgJQVxJPr5w/x0s.PrIedU1C
tiCpfHn5.vGoW/1adARsnLNHi.xZ9Mi2vs28sXf16K.2TqZZWCT07FMWHqF.fYOOVEGLQQnXB1gU.ABXSn8JjQdKUe
wZR.qKloTgoSt9mY2TRl.SYBlbG5CXq47HedK.7u3v1t0vusZmA0Hp.hYtscxSPd7wd0Zka.jJPr/17NGSPSh+4U.j
faJ6vuLUcGN1Fwd.sQfgD4oD7i3Z++8n.9RVgzcFK9ZrZwiZx.o2gkdzHvlR1Q6Fzt.jwJP7DCGN8B8wRmm.9mzZ/2
LDXcCkS74n.2SgMisTqbMz53wMF.WcsZOEkviA1wn1Eo.SbbkVpDrxpZNnCqw.arRLZ2WbBetXlkxa.fzTNiZ15KHF
ZcxVD.t15DyQiI3rNc/lVT.yEmkARdKFaiEaKox.dno3moCa4fDyuLGt.YLyt05WNUUawcFd+.PAEZawbj5Yv/YF7u
.+xnNn1GjOY2oYf4o.LNSJVGC5aYgJEe6c.7ZOTy/779uDoLSCk.4Sj0+IPL8McqNCvH.vsuAKkd+rV15U2eN.GyKN
yghCX1P+Oyro.5RCdaLf1pxjecoie.s8ZTjD+Ap+eZss1+.H56+F09b/+q2jgat.48vjdg++AMQODY8I.USwH50PlS
uuUqkzS.MT20vhI1kadAB/W3.h0ZZ3CDC96V9VsMD.BpCQevM2ZzPaQkVC.cFs1C19l3GS1ZKpZ.aOxn6sVjP72Egw
kD.T7eNSNVLZNno85XL.gRvmiKGdjKppqKX9.ji4jB4D9g+UsQHWy.8GwF7E4wXpHAgyBM.QQo7OmnzUJTv5+xL.B8
GyCqih1BZJHYaj.D4S5hZRVGWZlRzTe.gtEJ3pe5Oyl33Uxq.iJZMBtEgCfXkZKE1.MhVEJkEEbvGCtBBP.yfWq9A+
aSwsU9Vh6.Bu7VUdss5QCLyMbd.IxiP9YHZR2ed1+03.sBUHb41QZWzFjKLu.tU7OmseXr0+ab/Il.a7GP/BiLmeZR
zCRf.LG8YpFHSxRVWB0wD.TuizNauKQPLzbqv3.W7t/1rtEFKJleL2P.GgJBaT74/uD47HyQ.L6zGbZSFQ3lF2Us/.
Fm0fd/qXr5pH7867.DNrmPMPk8sobTpeL.2h9JhJHxg2bvTQtp.IKPaZnGTlkDbZ+87.dGVshTMUpqTFhiu4.mSHiW
KDdJTpg6z+/.rNXRz7nO3582+++0.93sHB7W9g2foBq3H.mOd60EPNAacGvd8v.j1snzd95sQNAybet.o3eX7c4A1q
15gg/r.u6XyafNfl6+b7RPV.4h6DKRwtILCLLAK/.VpyXNfof03bQ/5yq.aLXV7cv64jgr8Ho1.X2Y8X82Xdu/XbAv
X.jGOozX2HJhFhGsUG.4hGch0dqYsw/VbwH.MOKZ2O721cCr8u07.AED7jbFSjnzZ7bV+.u2RnLV1N42Wn1TqG.rdr
U+mU6JVGg1b1s.H/9Lb3pXvpMn9OVR.EyBrtozuYZeDFvyD.HGumWxgwj3C5xHJS.e2K3Q/IN9ZBsAYI4.mDkDVFqS
E+UYOE/G.ytLJ4sWdD2XKch5T.rSiPI926hY97euqO.RuTt28Z83kiSrSpm.IUnGTALRon5oS8rV.jzRHo2yQe4Y2u
b95.s6XPh7BJ3Lvh1Kqm.ho617kk0Rt5FTXIB.XW7TMLDnz2DK3pdX.tyll6w72nu29fLm7.ka82NpJz1L4OuFzE.O
E0ss1p/JQ0UUJMp.oa8DXUEnR2dV0aVw.jApBjMOT9znANwe7.u+t7Vw2hLJbLPsCn.sHYFityx8y7HWkoe.1FtwLu
5rsdivHcxU.9ufOpSy+hIfUxn6y.nKVaIgWKOkkGOPkG.N56aUi3H3g2yuahb.Zp1UM0jCBoZu86Is.jnooUTWfkYE
Xe0Be.BiYez0TlCg+1nJmt.VfWATOdHqvC2DWh9.podMXAKF+orED7kw.d/xXrB+rbWBE3wNR.ofVl4aMQzshZu6s2
.brDQ/ZLh54bu6qY/.cjHlhhYLNv6mSJlZ.XCYrfjsKVrUw7wWa.nUam4YO+iWg8+a9a.IMGGSPsIuFiAPRY5.dstK
yXDsKI3aBN9g.4eQraGDImRysztd6.N+pAKqJY5v7inVHh.ec1IdQx4aPYg0cB6.4Vth0TYdmSl6ryC9.tE8fre5du
sRihyX6.BhNPG412glzDWUyD.XCpQSkN5GTTOf/NI./FYuDj+pGkM49aa+.S4XO83imRjDRIhEW.2vel/vxG+5EArZ
lT.RoWlRnAMGrHU0U2M.uPyVVboDZrRcMWEB.EMTMLtmHi5vqr+Wv.k7tG+evizslTM7NN.VVCfMQ1kndwmwEHP.3g
BC3Xi3Vk6jzEIs.Zbhij/50j4H6BKEn.5N7gC3F43ObOrkNc.Hrz32psHs1sWL78m.bDHvnpTfMZe1Nsbs.XHtDwLv
AS5hdXIpN.yLPYKnUAud9Gi/Xv.oTUxCyezic2B9qNY.aol//Yo+YDjbgPqT.sJBLhNKpD1gxJE+N.gfOHd/k2N/W2
ogtS.wHtoSPCrCUAxSSVW.0HbE5DOxIQaUZVnz.uVnluh2O/C+qeZbY.gNUL2MsiRiw7chUI.eJdD2d5oQfOVguBk.
xdbhd42t/fviazfE.EDp/HTeGuYDaPBus.Uw6TSPT8JJp95pRR.Z34wAU42NEs+3ChK.UAxQVrqzLacHY85E.PR6HC
QtyRHGOzwnP.HzWkdetlEiea5IFi.NrSOWVofBngcqT4v./F1rd3lfg4gdPCuB.z/Behz8Kp69uMTEH.JSg686kdOu
Obbb7d.+EbLZ2pC7hR4cfZj.fJNjEo04eixNI+iZ.8kj+3xZHr/hfTgBQ.UDR8OFjTAI7idmFE.ZM7oYp20XxPZWEG
H.OZ7qvn0UtZtBfmos.QDTLQT/D+ufn+0BQ.miNAEXiwDGnvSYUt.cboM2+YqPzh5Qq7y.fRIoMN5gWEc9oPix.J39
QuKihrsKKwhEL.dSdftQOKGVqbBYPS.BmZERFq6Lpzvt3W9.Z+16BdJuDoL/5Jwf.NEmdnlXokGjIvsio.CNVYCL+B
5yw5r8T0.vxWvcxoAOG9eUROA.PQo5Yz/IUdbMgYZO.AElGMubMSnPkLdBJ.YeNsLMi+LBN2gJ0v.FGPB/PkN1vhuV
TJO.OrDxMhixhJySy3sD.j7I6ljGdNcg3b9+d.nDY+9n8HBDj9eLSM.YxgvjjaOZkC2PnIv.3OTjYLgIFh+7mBHc.R
+voR9l88pF2anLa.Zea+2EmYejor0muA.52OxSvBaI9JDAXiY.hR+nt8SsL7L44L84.aD+25+qp1lSJFd6D.GAkOGE
NXmGmqw4Sl.dGBVJbsnwcAoCsBd.nqAbCk/VmtGkn2Ty.PDBUe3qYlQR0dl3w.6Zc5Hl3KDQgdJjAw.zMq3lRxPhgu
ieaQr.GZ2mC+0vYJoVuSj5.TBxsHlTQYOBbqw75.ZnVG+Q/m/Q/AhK7T.QeQyn3yaXE9IdhUG.wyqKuwtAlWcbaEOw
.60qWKmyz/jbWiICg.MnWhDZGiyqBDpf8L.NKP/MNTOYCwxTIWF.+u4sX5akEUxLwceq.FM0S5nWUOfZueESI.RUWa
tRK7Pe/mXpYI.kfIVu8ipO8WhIMfw.l8DL13E0p5hpVFCq.VKzJHcsZqtrIoSYG.QJkCdbsazEiRhYDi.eAFlYLwvL
UEpgK3r.+6IKdo6hOH6axZSN.bEcqOoENTBAWhuX6.I5mAMrXnE3rQwLNj./tUcRnXDSaylfobT.Xw41N/BUDxbcTW
7n.erZMJiM4sApFLSuB.4ujptruDqI2mS5tw.VL7KiO5SHAZ6iblE.fCo71d74Qo6n1kXO.GX1oxrF3i56GPgIP.yl
5VDdUuM5l+eBWk.fDT0Zo5BdA4D2t+D.4ts5PlOMGmvCwLsV.YXf97M3MUWdahSGy.sX1YBtg6q7HROCtF.EAj9Gyx
brQnlQKWa.U3e1vgxny5E/Qiag.h5e1JALQHy4uyj57.exSMYqkr/1HMkvC3.I+Agkp2j9nEPY2HS.iCRRnNKM+fPF
jCZj.ZCxGTJsn3jCOAMEF.v+1mJVcGI5o7CUCg.s7Ja5rIwZfEu1hFm.vGmxbJFNUia+ZS2K.nLc7WxpDvaA6cVvS.
Wy6c0/cb2uasg2D6.7VXpcxm1zOfQ3d/T.GwoWneWcKKZD7R4x.DVWWCipEdsqGILKf.Cdzf1RLTiEdfXvMP.QGsyI
5V9TA/KG4DT.wb1CUqiV0sZHPekI.Mz3iSFlZOhRVyIdH.jB1kxZ+SSsW9okuJ.BfM9aDyXwhrgSj90.+0dLOMnnjL
e4+PUr.oSY+2fQvpMUSlWGX.us22zDH4kBJY2eZf.hlqetrWNTbABlOd+.POaVsvgafKbIyprN.WdBZRbHkTJpFu3b
w.mVmy6SEiin1w6xeY.WRjgUs8dxmIMa2Yv.GpYAgActCYPsOcfe.Mf8MYwgFvcsRyoat.hvEypwcKXoJWohd5.FFO
/IysYWTc5MBrg.4o1YkgvSTtGmWa7k.yLWs5tpe6l0g8J0C.M6oCma+Ng6h5iQJP.Zdy5dlkEL+XOfPJs.7+dnPz9/
sffzQdVk.JDebQ4awOjavBNqU.qRJeLGa3rnLX0zyJ.mJJeN03iE7R3wLOr.KJrBiRFiSNO7RCsU.C4uKOreLfcJE/
WxI.BH+cW3TTHY4a2DAW.FQqPnOziP1aGW1MT.YAzgUOveNBKcEOcD.uq4zz/UL0olCb5ri.HCx+7bvVmg252Krx.Z
eSQDFgo1le+ONQS.K1bl7i+A/aG2ACpU.jVakXjvGBAwZpvSY.QOO8Q+ds0GqQdphz.hN4mr2YglJJ4iRF9.zZP3zd
9Zzts4GPmk.Se8Go+9qvKX3PlnC.yeR/wdBCg9fYwcg6.xp1QkynfL0nU4FVd.Moi96+tgSKI4GFMr.M8hY1yAKEc0
fllSU.72uV4Jkzi6IFeuvC.m70X3Bj9skqChHRa.GDx6hTPwR7legCei.iUsI3uZX6b0+qv9c.f7kzC8KpS59Xt8nx
.2yMgMM9fuM9f4i+Q.PCvcn3WHO7M2Dvar.27xpQnPUVlijC2lv.3DESb0M7OGjhB9pQ.gRrFI26enJAoBaGe.8MyL
LBM9NINvmI8/.vZ2QRMv0CiN0QMpl.k4Q2X52cHb1rHesO.7z8wNA0jvA6Rmkdp.i9Rhl7OAbn3vuUGn.0IFXaFBdu
gYvjHdi.VfZyFI6fxGycdJjK.PbjR2HOv/RfXjWv4.rP4He7n2h7uNhru+.MKtRlfMEgY6ZQ1nP.dibb0EtwFz4vbI
aj.dngde2rQdeHzwNya.FdbRn89/Fq7XO/Xn.9MmLvVr9OXuwx2CF.D15qRfb2nvE2ntGf.JgR39vecqpFUmVOO.zR
Kz6nOgx5NqAFtW.scT1GkGRBNmo43dw.1H3G7O24/SsYx4ep.r2Gr7CA2I3bDaYLx.YpggC/d8YuxSvMQE.tgvsDuk
pnCNWelpx.4ZDuvuu72PngqOvk.ydknSXRd5plH70QU.OO/yfDqMZLkiGlnG.NLjy2kZoXW+L7gAh.4+d2xUY09N4T
PD/+.nhOE1vW2GOpTFwhE.X/eAouHBM3afBBzJ.fz8wDvb/FnA4tF/T.U8KkF38zaJBePjpk.crAQkxIUeVP6uimD.
sVdjgVgJ1Ym4N8g9.6AFYeryVft0uJ+BQ.bTBcIMFm0p9B0Qyq.rZFJznttRiO1HiiJ.5JVN+sjAifFhsPYu.RpPJ8
xYpCvA2/iJF.Gsl4hXYXSCQLaUP+.nPEqyBsgBU0kg/AA.vPi9/0gE8iHkULlT.UVoCU6Dn3v7+z7s2.emIiWKXo5F
ULsDFS.oUWAnlYc2HhA4VSA.saPAPdinh9PD4AsE.AMaD00z+HjgXgtA0.nqwl7fcFpkBYDZoa.jyoBeq8txjXxUgT
S.Kzw1nfrLC2mGkMW1.lxHTDOp2dDYSql+o.V/mFwrwgbuW6W6av.4aWTVQks6JVM4v4l.vRatg8ocDsdczUjX.B1q
sCfdGuK6Y7Wp8.+3a8uzf+FeGhXH0N.BzkINxXW73SxWRDY.HHHF47viobCZcK4S.sTIjiXFpjQprjNgC.Ia4+bPM/
DnNm5T3W.ENfi7UzlhOc/fwOJ.1U7NDclCeRQmUOXE.Czc7dx8C6Edh/L4R.1JQLvD9AJXQ2prIm.grePTnEkeF4tr
2Yo.rfO7KR4GTGzu0WDJ.x/btx9UjoqPOgTFt.wg46fNF0Tab6o/Kn.H0fs2cz3pg/Ezkfg.vYtPcU0dstlezOo0.U
VlYsmoxX2ucdfPd.oP2aVK7NK+tq5K0X.3no0I8JTnkKlQFsJ.72Gf76CSjF/WGvwZ.hFNxMWDWb1apqPmB.+Jj63b
xe1xwD9QPh.bJvptX4WtxfCXXrB.VOPMr5Yl8DxFpuKZ.loYu4yWSDheFt/fg.3XM+MAPQb+YWn7IX.U5MZ1K698sd
ByKMS.KtqQ+GioFZ7/0Uxn.0ZQ24MW1ZnIbDt97.QQoLN5r5Nfx6FvoV.NYNtkvV2opxKRLMV.sahnOpIWXsrIx+HF
.VWXrp92JmD4MVTHm.X6OXH2p8l7BWRNM1.cR0qRvAuv1rsriK7.hztfKHv4VdXuBcRX.n7pgV9R6V9nqGpym.NUAe
cArZpWVIzVuU.tFTKX4MF3RS4HzQD.kyVwpSS8Ae9x91eh.L5O4eEbYqUSbsqrs.kG7Xo+vxeYwSshHW.RiFBYUDKS
wwiE0Fq.Eydrv//uN4/J66vN.HEYyh2Cw+PxMyylI.nyWUJuSeTqIb18cs.LNk3qFbIPsvex3NI.nmeLyNt5MMFF9q
W6.80yH9CcnW25JwQ+l./MUnzY21uiqzJ7tY.raLA4v4RwTI4n0Kn.mrldDS9Nw6xomQaG.hf7fKgj4jAfm8nvS.Vj
oFS9JxSdwgka48.p17ojak1p9Zcsgv2.orBGM+H0/GEUj9hV.5pe1FtWD4MtTOOmg.jna7b/kye535XdXm.sSg9FHl
Iecbdli1i.Rc2NA404xTeZAZx0.p/RIv9G6YhVcLfHm.KwlHPkZYUAgVnb7K.ibioXUQAHD9eSgbD.dvKpRzdrxxcL
o+5F.KgqMz8UkHeHOdltj.yrx8/ZvInE/zu8rk.MR/M5CgXBo/AE6Yc.KnM0f4JSPfkvrRkm.xpcy1BC2aosTROh3.
E+Jnkst1GX2/x4WK.bMzfeqdisHjAjYrB.4l7xf1C8+PpESz7d.QrykN+nKK4D1+Kxs.Rh/touzMq9pbL2l9.CTJeQ
JxlypZFBrdS./SX/AjkypKvQUOWA.spKKe7VPauWtwt98.dbC+GSQQDotAqC5O.lu4gn4fcUiquSdZv.V16T7B4r84
zmn4fS./RwdQbC3RcYPxLiM.2exlA7dWKv+0mr1O.s9u9INpERoG8i7rC.876xGwupj0e15liY.0laYLOEoelxwcKz
7.PMx5o+uYKnJA5d1p.NBDCrnV67C5iiysN.y4r3YEhas1b0V7S5.srEcpy2TXOUSh6xY.QjdmsyKfA49n7zMu.gMl
BCJHMBqGHzmPF.2P7wZh4XhfOYhOFt.oYwfo60cnbSanXNo.5dSfX2HOyIm6J13m.zTUpGsscakbKZR3w.FsyPMZuh
DJEtG82q.UV5LSjOlWP9RVyI0.yD+bnTfNDpl4C4Cw.bqyjd0NYcq3OPZgc.4b5UddFm4k9gVcYe.z41L72P2ryJgH
j30.jSGJ5+G1omyFxLrT.fOYsxyQIZOHYr2X3.ldVvrWpcLCljR7Le.9EpfoZawR28a8WO3.FYLQ7rc+05CQfrSE.D
dQeIUm5DvyYdKMb.P+5P/NmshkSfXpHJ.lT9f5erfrdfuIGoc.3vvj0HpEZS3jqh7X.zd2FIPJL0gp6Qsyn.bJWPmK
oIQeGKbIC0.bNefeyGAH1Yn8dPA.A0Hyq5kQ8C6h179z.7gRea0kE7xLnwXPT.7my5mQRUCMccO/qi.6onVstnbCgq
ZGSVX.F+KpJEtFyde0DJwF.Lo0sUEPP1LkJDZbE.glW8gNboRSvXM2+s.XYC+TeaY7jXFe42v.g/GS3ouD1+UYqejv
.SobcDRtcS3hmccvH.MipjAPz6oOUXdi7s.79Aw6FxkgUDn8B7I.5gURWXLppv/szYIR.MRIHVbcJuzs3gz7G.VDQS
PvNBEABKDlg3.Soiet9IoPcyfSAoa.3bd6LsX8VLPMbrnb.LarA5p+vcK5XYF7E.qhImYXYuRC5k86km.LxvJnLrvV
7WICZzz.LbKnRS3KDFL0zm7V.Yj6zlN6y7a0U1As6.EimhjaHXEPu9IEze.+bcVSyppp6p1mn8r.O2UpfBzVOSUWev
+Y.VFrkUNUnaiSb1qZo.Ps9NLpOT5s6kEogr.ZuTJU7SBw95hCkl8.PcPrzcxHY2WKLtpJ.VLXJBEZtNzUQO7/X.Tl
HEQUcWzttbs9jl.3PtNLCuoZYty0CpW.C5Qclgx6Wi3r1h/f.cEY+kwjLMuXxzYrF.GEgmZuRfe5j7kaUf.uA6SYIr
0OVwCs7P8.D1K1H0nXS5jAg3by.K5pDhjyhP6g5Cq+F.kfe2xyzND8cnNElY.svZhkCByl7qtNwOS.TLoaahdF0MkM
W/jd.Fk6qCz8aF4qgH3LC.QBuranK4Vg6z6GFX.RYnzxKbfQC+xej68.nUebEmtvxax4h7aJ.iRhxfdEHfsyusNE5.
c+/Gm2WXegevrGU8.uyYIaweMyE58mM0B.hQemZX+ICjkQZsJV.8DSA/2nHAJ9jZiMY.ioj8vmueD85c2O9n.nQ7s8
AvC7lASeAxD./M8zEozeC7jRUHpb.vucsgHQ8yRa0CG3W.FNJ27bFZ5lCtkW30.OVSXFdch+0aIrk+q.ANW12ZQKsU
cbFhyU.FiwyhXXUeaOMHY6X.fwTSut19iza8bvdO.W7CqgRn8MVYHwCnz.ZLZ/4OyAFyvcDli/.6LjSVSC5pKGr8N+
Q.KTLp6DcVKzhLiPnp.8U4Xq52g6mSSMGfT.2d83EbN143Y1FoYr.CYrGU63B3P8je9oY.8dk7MUouK9Nh/kC4.BQR
QAfVRFLca+sI7.pdVJe/mNDFUrXwHz.PetdmFfC2+4REq18.L6JmUUExM/PSZl9e.uTnYhjzv0P0o9GXa.9d+VANMp
HMLqI5Ex.Mk1WM7sz3Uua8dhm.N3bdkY86I7TGfHJk.LpO8gdZ1A9EFL2vr.11aPrjSvg2CwlZlF.Yxo0g8VuYBujB
tJi.BLYo5dnSKa0+bCgD.XTLemC7AYYmW2JMA.c9sLwGQKvY/iKQxB.peQ37/5wsuV7Pgsv.g8GEIy8enS3TxTLN.a
k3W1aIG4awWJVup.E3X8G6aewlwrSTKY.xMtSaSUm71sIbs7G.g11vZN1h9sQ4PmE5.p40E2dnBs1T2+/Z0.TNL0/B
dx1hM+hfh4.zxaqErnSk6o6K2JE.GxO9Dc+VxxMwBkym.Qccxj2chmi/D4VLL.EgdzFAmKDolpisT7.fCplvKFg9xc
Cf6kY.fIBfnz5dxSJZ15Ld.6ZllgzyVB1amSWJ3.qKmMwRtdh+BRrsWc.jPeLtVMrgOurpWnV.8CoRUwOzGj87ERjY
.OcdrOQ2tJPyRtWha.ckThta/mlUsuFvpp.MiGSApMAZdEU8xPS.MxXTuB4q6u0QljpM.pihUF91krwbUk230.fG90
m7cwWTFv1455.aH5vLwRVAESS+Vvy.GYD0bJcbZ3CT7eWx.jnVNY8DZtCkWatPC.3b0BFp4C9xwkfHEP.dndXIyNvf
wUmCvjD.3zGVugAMIDegR+gC.VSBy2f5WhOyL9ZLL.tHrFsvm5D1bThvuk.htK7uX/+MwsTaaSF.1duvrlg2JiHzhU
Jq.ErPquzv1p/W9lzv1.ouWymRz/o0upGMdm.jgAuF8g3HhpZcf8i.eP0BR9G/SC8zT+L+.Nx6+zhomY09PWxOk.nN
s/NNyfMmlFVDF2.37VFWUrzxmjlUEug.6zbzqeFU4Yw0lhX9.pDTW7B+12+uPNjOJ.WEa0u4956qxz0u60.LrhxEck
BoHhwHUzR.EPUXl5Ma+lRMBMs5.Wqz2QtBw+jfVD1Vy.+QxQTKMF87pa8jsJ.SWUcpcYQqttkHsEv.WBCQRP5YpkXW
Mtrd.6VmnPUCBTLODMmm1.0BpqSizoiypv69IN.cafc1VS7SNW8jsV2.apx4SUrzTQ6g8nk6.VKMVJtJvdXlSB2XC.
D8qEHpSZW+Dwef7U.3IAR+jbWbq0RtrAW.nqqPA3LrTGTrzCoi.15f/lG9x24uXRcO9.eyAPXNoYSrk5fLO5.+h4m6
1CoqnkmwpzF.WnzovDKQMWlk6N88./pqyy7NEy9b1VG8z.67kaJtwIDmLf8sqb.PDIsfOqzaT2k5Kyw.zMoTihZYdz
QxoXM0.7acC7ht7VFW5i5Yd.TpnzhNFZ7RzB0f2F.GUcavH/LjUy8zGOe.l491ZqrzQD8L1h+G.xRZRjo501VBcWGE
s.lZ0/fWoHfvOk1RtQ.Jv/V2dFZT6g5Dzli.wXMvmQU1zdOnQtvb.kTeBVq2Y+xhaa6pc.g0onrea7zZXTGy5v.8T1
dG4CLc2g06IVL.RZuBRVPEP/6MSpab.HRHvaOI7Oa4icmXX.1J82B+2d7vngvP+D.hgOJP/UwjZd1jhtp.ptZZPYqo
3+Y66yI5.Zu3wrNBQcx95M8yo.skI9t5kodFe6I9dB.6M1mwt+New6W7kpb.v5ZKa1KO6/eWZ67g.draRd8jeuO3G/
mKG.crHzKf4UUoV26FTN.FOUlHuVEvS2Nm7p7./v8sgxiDlHrLsJlQ./xe8FNoDjrq0wGz/.KpSvy+MaHKfKL8N+.2
EXYh8bl7LYLsGUJ.7eJrRmvoFjq0X/ou.LmqmdzRnetEuaDbu.tZal2H3WpU3uZcxe.RSvNPIZbnLTvNIwG.auSfwm
YShEkKaAKC.MLBUM/8qmAASTpaz.ZY05d4MYhAHIR9EM.DvMeTx/nA6MIDDjs.k3I0G/HLSb/9Msii.EDJ5hePlPS5
vXH/l.J8HBr7jjk7nt6jB2.jF+wcPf1QM2D9OjW.CzOtwsHN/MJZihRy.9LbZedMilZP2by3C.MLS6WUvfZ3xsC1ID
.A+xTQo2+CMkt5em4.dYFXDepP0Z0Rnlp6.OPbi6ZvYu81AuqQZ.wLFDG84Twm9t5jHk.o+V0GY4blk5+9zHR.h6UB
Ql2UGhjJ6qx+.3Vgmfoza5AZ6NtxE.8chegcXBNnZ2cuV/.XdEVeyLJGypOZZun.XrKc4mZl+gfk6Ell.GiVROMany
zBdTuEp.7OMqjVyXrbAvwod0.A4AeB7QZGnywEoiU.AuzSzugNLs4vLMcO./bKUT25YACNzZ6GD.kpuRhwv/AwC1VR
Af.v4wDLen7eRxw8q9K.YN9YrPZW9zNj2X5k.gDe8NvL9sOsz4ek5.LFA7vI5yirJlINoV.RWS68MbWtqbOY6Xp.dS
XsctDz0M9dD7oM.PuxeZO5ToZBhAwly.CcBXNlW/KHKHLboJ.0XZK8H1z3jsRngia.5+cq0q+Rf8FoaLyu.SrLOV1u
DGrvwBJYs.l1+9vCArM6JbkqHL.iTPoW+vua3X3rHXV.KmTrPtPq7mfr3unE.acLE3Inhm/uh6f7b.c//cdX+ufXQv
hJ9u.eaJfV71V26qKx3B0.qYerTnf6y3TSnWxy.UIvEVCv8hxc59+FF.3nvYNibqPgyH8TIh.HlIkUmfphGBsi03H.
Bqit6xUxEQOOQ1xT.LFJ93awEzjknuMDB.hEQQXT6yURBgKIMw.L9kJnIW/8Y07uwW6.0IMt77C+dSHZCuvb.DB7JV
Nem9z1UN1zY.t/JO6ltVraP8W72j.Ou0pHi3ai5yfP62v.O6XrEzCfZ4ZewpDx.TMIFLdLhELByW3+I.x/8hoIPxEO
MSDsvL.TMlmvw8lb8RT23XU.5qLIkvnk2hLCTomd.fwwQ4r5rNgHMzKZP.9pAVYtN86N1QNh0F.CgXbRBMQVikr7n9
H.Nn1uylzrrpbS5B2Q.2ZicQ+U3Q3Az9trT.C/JOCw7SWBK8kS2Y.L6iwIe+Jzm+yN7Hv.hwDZ4tBXLrDZ4ZKN.fM1
Tgx8uiGjRaFDa.cmIu9Ghi0E0QuuIp.SLlkh/Rbg/Oui+bU.9lGrXwO+aDOKYYsc.3eKRo1vW8f5Evdhu.YShTGhJn
GTqqAFby.Y/Yw1JWANA7u7ID6.AQ6IMIwA4jkNgIck.U58o0R9YUM0xPPVT.b6FnX62uHHNGsGIw.mGu2PhFZjYiV+
EMv.9mAw3oyqyCtzb5qQ./QMy8tNgurqjMmvT.H7UZe1oqz7wkbc58.djsJPOCmKR+xsY5G.KPiGNzLsH7Afyia1.w
g6VsY1oG97MUuPR.uzIyfmGaVmFFWGdB.vgRmK6JH50b5MsUt.C+a5RvkQ1grq6s23.eUuyAVRar1SsXMte.e6Hfqy
ZIoQEltUJZ.UGmk816A0sPiYXn/.C10yspkqsnLch/JX.KHuX0N3J/NNkTDWI.vEy/IEaKJ4qj/4bT.Y6WwK8OCTSG
Qtqqg.q27R+HbbSJaK98/f.9Vv9H0zTyMhH3kij.6j8UUnAbzBjXj5/V.ZwDVKtgaUI7QDQPL.KgwTGwLwGQTF8zyD
.0ZJf2VqG0zC6Cbdg.Rar3mo0Cr7QOFVUv.JqY/CG03JWXyCNJI.HVP6CnK2htDn0S47.arbkDW0b2c8tvily.1RWB
ZzTdW6aRywJg.RhgMPJyyhmr3U7P8.E+ODGF5hkqediXcV.ALcinbdn3jhoGBH5.RXhzl9OXnQSffTKL.xg3jusVPj
tCyftR0.2FDsk8Odb/d2iYsJ.VjbXSt1Xec5zCwjF.eV4Dvonm3PnVH04i.El1fY5kFJghIMEEA.ejwDbl2jm4bb+u
IP.l5gmoBvNguEtYQE4.zOsbQWEdFEDiv36i.HfNb6nWjEarTebC/.yrxktABMkZO1JSFn.RzFQV/E/uqJ+hfpc.OX
Sxd9oFEg4MjgWs.o8I6cxbpCna+kb+f.SvvBau1NVdsYb7xS.tV1wAGm/Ks6hQ34i.By+rG6mFhdIawN9p.nZD+oDk
472+gUV7b.TUnFjQJfTb2uWUZB.E222jfOwqo5OeTeL.ODdlMysyHKVSSKaB.olKbmAi+XsnDnbMB.aXdgvicnrWOp
W8J0.t6KFNJdhhzj03NCC.yx0gyU6eJlcAsl93.t93687sG+VrHw/Ra.TmAbB2oBG3ZOtRfp.XiKiku+dEcqfYWYw.
jrVARuIEJRw6IWjW.IskYQ+22j3G40NDX.vTty+oqOW+t2mwaY.1NqjbfIB8HKCd17i.BGjjNR5kAtTo+TOQ.xeqnr
7bpFXj3PH2N.EYkUUZmBVFfJKHjq.2wE4QgNlcLUEhuMS.b6SCL5dQ+EHghHoP.AyfmC+LjQoBCOzaA.4uPvDlB9KK
tBCqB/.YDAF9cxdiF0FP3Aj.beZNf+8L0QuXTPOz.z+jExKi4shJ71fNr.nS+cdat8DowurHKV.gRQdqzl8cHUron2
u.v2LAUEMIMTU1ih1r.VlUD3srBlCvaFCxD.WrHKm2APc1PZoFFU.sSDeTJMevS8O9Y18.zW25n8UhoAJ9C2Qj.bPH
EA4ZcIBTvIHP/.AnGaRwO0vOpJjTCu.1CheZRfWVXWC3u6w.mogb6yi6o6dJgsXm.Q7PR9srKweaOFbYm.iBdWWTOX
omYdWsCI.G0CD2Ki7PH4x38y2.NZlPsSBYnMlmLeia.S2DMUPefGYhowtop.5X3KLMhQ0ZQHpqnR.wM2FzY3W/Fjcu
4cD.F0Mp3lZA/8ZqrIpz.tfqhSNIouXlbqc3V.KFnTxQxELqlSu1/K.1gzfLRK1Cn7tG1OY.7uspTA9YCtOCZKpG.T
tPiXKZETbY4fynF.J86YY2E5HbzImF4V.XFHYRjMLSUxhxwXv.g6rfVEFxklRzTCVr.N7/ntTEwD06FWDo1.kKuJm0
EyrSHeTZbv.gFQwQK51TKPTmb24.ull/pMK2CSwCqh2Z.Ag1adSzm2BX7RRIc.KulLJRHuG9b1Nht7.IS+snXzjVK3
Oii5J.ZQgyBx0qPaSYloz1.ydsoUE9scvrxyzh3.QKangpyuS69ap7qS.qbIShIzPmcRIfNLz.vSQKs/pVe8V76lpN
.qRD1Xxx2XOne0Efg.FJ/3y2UwKqJ1+G4l.mZMFHkTh7EQ8Kx3b.SPr5efuYms+g/+om.sq/WiCBSPjAw3oIm.gt6J
d2TTIn8kOm2s.6IKb17Jgs2vCbByp.Y3Nrcl1X1wyeRGNS.Qf0ieV7Fd+s03eYK.FYyFK+Web6pIyQwR.k8BboOHdr
vfjO4rm.c6C0ial/hC75UrhM.o6U9CP0bN4xGWIZV.wf3Ltq/Lb4X+HkpF.czzKH1dXuP1nNYr5.EX2i/S68ZeLfS7
OY.aalAtzhNjhl47+9B.TFfnokxt7lnn4fvr.JUnOvdfmRGyUUo7E.GKn7qnn07rybUXKO.wuQSVezLRe0PJI8l.dZ
WNGmVewlmN3tQG.0eq1O2+ag2YHr+QO.CLU1z/2QX02Ov665.NGXcoZk9mArOoKxG.nmhZeWPvOpgSEPAw.r6g/W3o
0THKcLGFZ.p768ngqv6KQBIWge.8afJIkqqtc16NLxF.2frK2wTQVyGeZ10q.T2icJsz6HzBDNLuQ.31v9qnZnuqhH
WTV4.5xSZCle7TEr5RnOa.lJrX9QpodhWFFHm/.TRfNecjlYuSllCPV.khnwuy9EomalcQV+.lyYzwWx9dDBVmwab.
l/p2PbbFhyeXSY+O.FZ12LIV3M4lMtMka.cRjWCB3RMB1Tofma.u6SxhoUnUfF4pJ/i.Ax2JqCn63r5AJrlf.3cY9X
IEAaR+WVd9a.S7qnrKj4fW8zYKk1.RyCSwB9+/zrACkUf.Iu+lF2KinhvEqKhK.rq/4WBeXWTVg9jq5.a3Bq+vV0Yu
vxNdki.dzT3tn2U65KOZ907.zGOuwM0bY1SEmUJ5.emROSLcHgneGyP2F.wS6fQah4HUdz959w.XlpSjQYpv26FdlO
1.5gMK0lo7OZ4MF9bo.883Tc/CrwbA5kUDC.7fmJn2ZTdWwYQSgG.x6on32F02YH9ava3.QVxg/psZ2JpdxzXx.mdq
VJgaNztoLNkV1.TQO/db7YkjdAMdxH.3zzNPsyQv9Bge59E.LZfK4nA/DKB6pAUP.3t65ni2TCaajtZCS.vF+m5o8H
u0SxdjV0.2cRgecKUM4rnYl4/.U39+5c2CWqF7S5a9.O6chJ3N0FhLcI3fY.QzcO5dWREagq9NYF.zM5kOSrrGwU13
d8F.Iy+ZSbkpK0z8Hc4Y.9uE91DHD0lqBIAUS.bAcE2M3FqB9hD2Jy.ATjwnpBYKCM8chXD.lkKBWN4QgbZAKhyj.N
oQM3sKB9uYtSSc+.8YYparVEyAlFme8Q.xon95kIwpUqoVO70.+6daf+z9VRB+DJNk.zpTU5f4xCEtaGdRr.n5wdNU
+a3S6+EsP6.CHyg9/+9Tu7pdWK1.vBRHVBS+tVsnAFdp.Op9bQZWCRKDelY+s.gcRfBCOiLkVXdr/v.SFhl6CW/P1S
/yWJ9.P8tI2ReZoZzvbSax.3fT2rWYSOfo1ZpKS.ka9Qu/6DN0Ajf7JG.EPHOMDEU+f9zjTOn.M1pWcgDpeefQNG1v
.q7wU9O82YYa5Q9XP.Ktf/7NnI9LQ0OGIk.dQPEG3sxD9yiVxOh.5oPrO35Q+fXZWvKR.6kdndZN4TBaxBOh8.zlTn
TjKaUi2l65Cn.UgB8Ay/hwAQZFL9V.YGUiHl7odGC7P1hQ.XSdgSqIMx6oYZE7A.zLI09AShnrMAy6WH.DsC8anFky
Y9EqsrR.XiVOpWa3DWcQFB9P.BDHgd16wY6icTDwt.3LQPJzgM5rZ2FN8u.UjyNFpPbWv9tsw4z.OwLpIsVri8sJ0B
AP.jXKVCjZQO2K+QG+9.ZFL5oMNMwAsjOwF8.NSAnr25TFN75hKpV.m44bybRcny97ThWv.NuXJYXG1PtMUok69.9u
L5s9rBC6AhLJuy.ujyXcqs13ajAA10u.WXrjf+DBeChG8QQZ.f2BcDrHlJ148nBx+.ef7sCVSFQohLl1pL.T6Lk8IY
xItDxVURz.STpfPzkMKp+cBvA6.4vudY4v5CEfeNRxB.iPyUBtO1nvrGqs39.mTdbilijCt+mq+M+.lIxZhsI03Uz4
OZr6.7nv/CtkcvLLAPY8D.QuHlnvrpJBqR7ll/.QNxXOBE2He2mdX4k.D24XwB8CAICxo5fV.7vzB7FhvfW8EsIND.
njjojeA2x3jFMELE.+xJEyc5ubX+vRu+T.0VqFkq+AVAy7HoAd.7/oaMAIN6Ef2dq2O.+xqBQehgyl/4PiOV.t4NBF
912cMKcuB0B.TFd4vZvBwlkqSgOf.Y6M36hZkuYy36mxu.nqTsl4qpeegljU9Y.Q0ycUPfnwZ8uKvx9.DEfD/NnUji
ipousi.vwbMcYx8OGXy2Klp.XAn/kFv9cvEVZiAX.u9tv4ceI4QGMXl30.J6IuJLErFsTWGLJo.C69wC60klIVJHfA
y.o4Y4azeUBk+CcEoD.yUmRCXMtyf5Wc5iw.xknBzhRu/h6LmD6o.+4tzuVbsYtzZO6jO.rZdkPIuuWA5dRlQf.15y
JB6v7qB9oEPjI.Llp8gdbQMwn2hdwV.ZvCmiIusqNtnJGF6.giJn9fHHh2naHeNW.TT6KhMy8uUcTM2nO.6Wvc0mUa
qYyruvZL.GsSV/7pBIMvJxmQx.plo4rCFMWRYVEjXU.DemFEFyXXbaqmu5K.BXltBYjwSku2gAWr.xs5uLXr0qX6vE
Eto.JoZub8opd/n1FBbK.L1xM1LHMUqJtVkc7.MPDKhYcpcsw8WXCo.rOhTV8Cz2HXO7gjB.RSHCqlZ8lm5Mzla/.h
RO9arn0y48XHsgl.co09Mey8uBgk4dbk.4i4pGujqZxYffYkp.zS77g2ZvsBrS6toI.ujoIvjVr009HKK/y.FHfoO9
LPOo6sbcCP.46IGLuHdBo30IiCZ.Pq46oEh9k7KUuYey.u89eHrx4vru6CmZe.lTA95ve+8YuX13TG.Ch0Di3yLGdl
36ZFg.34Qi19cI9prcuHZy.a+xHdo2E8f77HQYv.4DAY6OG2XBx+koma.rPy71TsjmL6RWE6E.73oeGNHAxk0++VEu
.otkMz2sasl7f29Vi.1qnOsNM6uey1mse/.K3t8md5SpO6VRA/b.EQgXVPfGHlFvgGPA.smqtORpxclyB5qs0.+i5O
m6moLUqWSjyf.s6rLsjCLpldGubOU.R2XAskVCzenUlmS0.RUTPqFEAPONVS3rg.u+NYosCL/JdXh81/.oz9zNiz8H
hH0Wpz8.Wa/9pt1pnmSyo8oV.zAbH51bccEpQYfPc.Z8DjQfAbunc+rjOn.plNFQ89kebWk+cao.2G3x2P0ENPbD11
0A.VnLBlaiHLGSJbZRD.jFyyfFhEG8esbQOm.2xwEVX63D/XLuCt2./dGhK1WDzV5Huu/a.wq+BrELnE7U5kcVk.BJ
MHQPOdbSS3cLTG.C0Kbr5bw+Oj0mFA7.CnCM9J8Zqjegl0ys.M22O0pe2npERuPR5.ht6w4VB94kKoT4B8.S6OLXcl
IKkdpPHt6.xLPFMT8slUeW04Zi.MBZShoPcNnWcgtut.127077rZLVd5Puqm.X7nx129+u0fS/xUK.cOPRq+idTCZ5
diDC.Lprk0DTxJx4mdGYb.uEbeeHgtFdslU2+B.spT3h8d5U9tm0H2v.7pika6r16c302t15.DQV+4UrYMFfrO8qw.
L+EAfIU3p1MVzBNy.LNWauDFRGcH0MhnV.ZuW3dpOl+fzhO/Ar.NLOapnhjKviqnmmt.wzQl0qxEh59Nu8Lq.3XO/4
YLR1vwvwJXB.2wZvvbLwph6gAlrf.UiC8W1ktxBa7TDZA.oZKg1l+phjHBpZFw.kI/3QaaOTdzi2NTR.ZIHfcvYKY6
JKgS2N.FTQeANFXsI5K3Q3z.p+nyUkW61+i9OXYz.qq0puB9iuGAVv914.gRN8kOWCq+bH5w8z.V2C/ylbxvt25/K3
V.u5e9Qgzg1VqzhSjZ.W21I4JOx2RJEN3+v.OQHvocJ7FJtDqjJA.zZJEYM2ooKOgzbhA.4WDYF2pO1pJA+aKM.oQL
oDVUFzZGPBCxI.liNvorSV1WLbQunu.+xHunw3lY18XdXFf.cs3b95Mls4oz7JTz.n6uUYlgM7RfvrIoL.bggxdGFc
/7GmiqEK.E1eQMhMKpXF2+0lR.g1k9l6nsWjWUrG7L.rKllXyA8+wKlohUR.YGhEKhb1kVVm3UOj.xaFlqLMkgAEmq
0Bs.aLQMrdRoWqiKUnWV.MitTd6Uqi9c39Fj0.U19bmmuyWOkV6ixe.ydBlbarQEh3q2ize.Ieq0VvQWfg7iKMRr.a
1tfgNYAQI6PTruX.b7rnl6/Ozgb9Qa/Z.xbAATS2mbbHNdGJY.QRzGhtanWE2Gd04U.yEvfjZTVd4GW9QJk.KhIYfH
M6CeLH78yU.vt/2LLE//MOS4jT7.bdhUJ61+s11oAMy0.YjVr8o9gqu5rnFxh.nrxHe8pMSkfCObIN.K8t4f1ZZk0w
2DazS.skQQmQtPXVxPvZzr.1BVvi0pHpKJnrcBk.J0/hn+fVLS09Xues.Q8tu2TMWWjxwV+Rs.3V5vLJcWUD27Cstm
.1Bd2SZae3B2g4ZG4.zWUa9YM//TyydYUM.gWqWHdJFs22fmm0r.vWUIIiAxfFirjU1v.YDAMp+bHdclYk2W5.MKpE
WksX7yfQeq6P.jDU208fQnxL+hpGc.bYIKMWrqvHcX0r5r.dEFFqyeEsV/EFGE2.7qLIXsy6GEFTMUpC.qBhDiqoZ/
TaPJjSE.UYsFSNylfe90fmZH.r1Bhh8QCr7XAXIcx.CAp+zFVmhhKUeNOl.PB4aG+7/+5Efy8YD./P9fSKX1snElAQ
A=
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
    if ($ForceReconfigure) { $fwd += "-ForceReconfigure" }
    if ($NewNode)          { $fwd += "-NewNode" }
    if ($NoKillSwitch)     { $fwd += "-NoKillSwitch" }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
