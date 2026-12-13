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
H4sIAAAAAAACCu29.+3/axtI4/Lv/ii2l.NTQGGztJU/q4DbFJ.wokvfAxu2hP7cWWQ.QQFLHAnF8Un8v78z.sxftS
isQjnN63udb.p7VB2vvOzs59vj1x./xV7oRux2knst6LW.8NrzvWgeOvMgXPuW.7T7oDzTI2k7ot2Yz.9tbzh8FNxF
7G0ynr.He+96T1h/dj33Sl7.xI6vrryB50xVqReO.P7zxhvMxa/sjz3dZ.5cN2FZurmQ2cHrE5.b6QCf7ejYDCJoD1
o.BtqWFRxvWhtMg8gd.JqOANbhxoKE33nRa.691488GYVTrdD4+h.Nvx5usFO9rubB60j.FjlXrmgpM0w5uYoL.H5z
ZrO5+dKGBaQyr.6sy9C9+dX8SzoTN3.w4sbz78QxS4GwTU1.CY3+wl65foxTjIaT.GhSq1et1dnra2d9g.x/4UX3xP
/Xj+iDmR.7PobMaLZ3At8GFEr.nge1A8+fsCFMbTCf.3rJ5oMbnDAZB7M/Z.B89hgRPPx7XQvQIo.GNfmwcT12SbbC
4KJ.5/IxVRpbW99RWWcw.9z64crVnYfDxdoPx.Kr77wQ1hcT7AqkJP.Qy+aiFU6wCpUlkW0.sDRy/3buXbvYapO/.r
A3Gjj9yHx7oZk7o.XFfWcCbvALKh9/Ny.F3vs+LN4znZZqbRh.vhXL1KeJWd7D4o4P.3fk4GNre7rsfvIF7.5MDs9L
c09fPyyyAc.uCfuIPCvvFEcuqnX.R+7NUTDMPA0QLjlY.rlXX1srtMAzC1gA3.uwtb54auP6Du9gJ/.7vmxW1rDOY5
gTyOt.APxAmZ43dX2AiKTs.uyN3Xu+5IQ68G3j+./NDxnZEbnjebPXcQ.h978FlqbB4NgCg2I.0ubz/u3MheL9adTY
.Xlu7in0aHDs4flUp.X1cZ+8TeQnG39jqI.5qz07odzVr4usRos.hzsKARiHe8E0CNkf.7nQa3LC7pIXjN7yB.dAuP
clp4Fbqwa1oD.b1snR9REqoFvCg+h.fXJincTvOS2cuMOf.2XwcQivla72h1yeM./xgNVUq7JfYDe7pd.zTa1d+vgZ
Nbm4S1U.8q5YpYx16qcdVgOc.yOS3+olzc9rBOe5N.Aavwhu/g38BBVPbp.bu31yZo+eMDEsC6t.bpe97RztH7/tAZ
56.eXpwIA939+T49z9Y.56jXbx0ctE8I4Zbs.40u1q7CiQGDsM0e5.exzl6hj2s4anWt2O.pf19J5y8Cp3b9PBL.cA
hetHptvpwI+M0z.Anjnet+ZO2fyCNNl.AIfhReeIqbJU8+zS.8+EFAGgv9WIajCJ4.s/fy1cXLzkFbe0OI.qo5nF94
jTr54adSM.Y29Yn3+cw9ujXu9Q.a7dzdOZH0TVeCPCy.v91j5kt1W4kSsCl4.mWklYCWhUH04xen0.2v3T7kX797Z6
La6S.WuTO45lopNujIqIR.1//Q7N1Gc/f6JAjm.Z/zjzvaZuEG6wY0b.9sYA/GcfGvWtsxl+.j/C7HPTp0cVR65Cv.
R7K+W/Dq5duLVyfH.p139VYKxcK/i+dWz.o+BFcA0lAMfVji/f.w63E+CDqffcjAHH/.5bO2PwiGgEUr5Stn.GsE9u
3YFAOHgZVwe.MoCl5xVa6Q2Gk4bf.uH1VAHvCl9hwB9pj.9BsxEtun2y+A01Mj.zMtqXQeoCGjsMzuO.57UjoB7W4H
x9y2oP.+gMN9vrtLmvABUiX.DQweb5vvWSCvaHUZ.4xGY4hHgN2nl2r2G.AdcCf3pbffiBwYqx.0qF7HTtzNhG3kBN
5.4obmpx9IDgSf13SB./czKgCXkp1P16S19.grvoqPXioH3xpgff.CUHptxVipNJWCRCR.C/uJXxrwZa08uBod.BM7
QxRuU7/XaGlau.9N1oLvZIHsAqR3U1.P5izzP2pv0tudQkR.5dC5gR6eA/7Dr6/c.eQ1vPbj+WKoTVpOw.xxAQ4WuL
pS9KxGRB.2AZwlPDLe6GeiDSD.yVzU+6F33Zs74bzy.Dmia8Hzr48v2y5dV.et72h5XSn2GpqirS.klHl2jXh6vX/r
Zzd.PKruVuo/VMvruIA4.i3flQ3zrRu8a5+fY.j/y6fc745Phvag7L.rxMGv3h93Ouvn4vL.QnvePT6B51VtBiZ6.t
T1l7E0GYICUjbzr.GdxSQyh4HU8cv5l3.T9jbhLWzjLjaNJ+K.8ZYr6Qme9tonNBFo.qxJHbthMtScKwO11.Z7vB3o
5hMMk2QgvH.U4TKE9cZqjG+in0H.ZibmDCzSr6zyBxSa.wVMPyGUkE6+dKJ4k.hS6dMK6yd39s+ucl.c7NFFwizcsf
fHfnn.6/pm0FjoAGaXhgCp.Uk2V7abK8gWzlz2V.R9W6jtmn2vEtCThL.Gntraazb6vWyjfGn.ixoz0MI8jF3j9fEb
.wly05pN8SKwn6y1P.xh3HLhxNqE7kgiev.shik2MkAoIKtNHAo.A4gfwaEYxpPYHzVz.Cc2cUzGGv81ZEM5L.ywo0
Eeh9YDeaMyeK.boJwmFeFCIwnzc3N.TI3nS7pDDBiMm2w0.DS6daT2cebP6FDhE.SRBdN3eebG01mggu.je0davfxk
6eLCLrF.i2tyaNpZPDRPGV/r.koYAzZraN/0oELxq.BRXq5Us0/hUWyTiP.ZWB2kPURBMtp6OlM.5FrqyELhOg53zT
ye.ikXE911Y7BRegKen.sDMd/yrI4ILYkw3L.IqwWzabenK031zfY.tuWEv4PSwJKd+m40.cGYu0sU9GgB05b3b.Oq
/mHeTYq++RfKA2.ctk2nuLFTTXgpNsP.tTh/4l2yHMCTzyNz.e4zpPE6vKFWAMadW.lIZL79IjFjUaeehG.Q4Lp+jt
a/e38+m/z.6j/W6u/Y6qfwEcyw.BieD/up3Qqv2T6f2.763aT/Wz2vmj8ros.VSfiInrrzceV9TqA.qXwOxEXyVEIQ
MK+s.RGdHoElv6EzYB2cK.rIq610jSBZsaM0AL.DhsG146HePRujZ+U.rjGys6EczTtgSs7p.9XSOtK7xaDRnT588.
2XlijATBXowEaKM4.YoAlJw5r1Kio6rKC.+6OTdm/5NOWSiZf4.3Gj+VGA2NkQUIbCb.6GnoeXBZXLohPIde.HT5Bo
LCV1AyG7oZC.yJUmy2HM1zNg1pEs.x33HcWAHcFehaGzv.oAPEfQj8JpKQWkNI.xCd7bYiWFpKuWbyo.P2md9o9rB5
2jN6z1.BvhEyctXjru9zvFR.6wDYDr7RQ0+QZxOX.C+UWUmfmfSGhgwsD.a22g8KBw7RfW/ohX.BX56DZjZDRlHBrD
o.gCWl7BNuhc2hE40v.Ayccbiy7CsyeCRSn.sEkR3J1ws+Mo2rim.DA5ZPGERXD2sculF.DqMt8h2g0Gkf1iUj.jM/
Xq/Vl/ZZhdzu+.eceQSJlPWk7wHe99.l3oWBB0dDV6dAyN9.FteMcXmkBIpGQeMO.4MCQSBAz18DQTw/2.iA4s1YAN
ZmrFAVJn.EYH1BpODH7pXTjyd.V0tGozQPaphPAz8m.s2CmQFN/m0X0eJ5M.wNW/adxDs5gsibPO./Afo+k/d13dN+
N29.E3xA91QQ/vDw9K75.g/jhtH6qLV3whDwC.NZAwrzX3X2y9QfzW.On+6zyq64IqgAhHl.I1QIVNcTxL6+3+lR.h
XVLt4fB0GXI59MU.8lUGUlpWUF2Q7iYR.pDFtdhrcmRPLlebr.wgd9ioeOH8OwN5lx.vmi+r0++nvxkGxBZ.bx7MhF
pnM+JC6giQ.A4D998y5vvRwV5gT.TT3ACE7kIi9dhWU8.2YenqM+C119NjOKP.xi6gHsRPQvH0PRNj.5EOM3Gso4IS
w3CMn.ZHKAOOTv4Z698afA.iiCqGzghiV2+ZfuA.1i6nbiE4QK5n6l56.Yzj443ga8156e4cC./dMtFroRUgwsclDm
.g8eAKxYAX0xduMOS.QX5DVxWKSYQ2gJWK.jKJkFZdI5NW7R3NE.4sQzIcOj9RhaOwGM.k4gIIy4iLNbJhi7F.RCmx
8WC7h5yA9qy3./0b/Fs9wRlEQlhSq.RzhVE4WxSImjfdS4.yIDeAJahJCHXkhIC.Y0dDVMN6l/HcHeJw.gTJwLwBH4
CsxC/yo.TXBnu5QntaKRqc4W.DIuWvdabuu4M9gCl.bMMIeIsTQAof3NqR.O5eK0pMYALT2CrD3.jCXi35zulaAV55
xp.xF7n7dgNXSVmQ7Ea.gMFs6tzSUkl+TewG.IqrPLG+USwYFc5jD.1elOXfizVad/sJvX.TjRhje1n4sH2L2Uf.L4
C8iknJ5RWtq9xA.JPramQGhKtUIHIO8.B+yCjcIZv+JiBkDz.8Ud+Y/hwu6CGmNOY.mvCUayeUHDSYDpHf.qegSUKn
BWLBAnK6r.Zlhnai5hmuVADJZZ.bAcJ5FVXC2BPCQSA.lgVCHirw+ZuTpq6r.gLkuUdwzRsQLZCiR.qUNvRGSgrjin
a0Hc.tfVSQqQAloVdA9AS.lyBeFoOph8sCmBlv.T0nKowZR3NW/dXss.QDU3lK6uleH3RWv/.sHN00eHyca6lE4Ln.
4QxmhrSaAPr+Xhcf.uFwTWDsIBs6UmKGd.nWc/EcIDKGoDor6c.etE4B9uxz8kyZQ4I.LvjcbQ2HIR3zhFv7.1NjYu
auc1cWn6qed.O+TfiNjLVNP4vMb2.j2d1Oluq1x5A+2Au.u63BQQPyo6FJnvm0.Deo3tU6yjNnxmi7k.67nAqOGWAF
obwj5N.4GulI67zptki8IU1.FsyBY517yOPVblCg.C2uI7NnQ0e+7BAAS.tWhykeeQEhtIVU9j.uFX5BV/lypHjk86
r.DjBaau/Lgzictj+6.C3VtWIar05JLC5AA.v7XG8/ksam5uOjOv.7s28q9t6EI4QycsX.3sDxx86/PeKt9BeD.sTs
AvqQOx+XfQPED.qGMBdTElYCn3SUMU.YtgZToNrTkp+wJn1.XfZn6Yc/SyVADN+r.Sqz2mNWuIiCeawMO.2zW06gC8
yJ7As2vn.I31nz1jtDRByOFWB.DrMMyEELCL7fO/29.4/02EeNb6SFxCTFC.7S6XNucjqUzrVG3Z.kSBux9xYqvgzu
4TN.mqSE1Rrzk5Zv0Uhv.BlZdJxpPvHUv9wjZ.pGvUu2Kx32mlX5HQ.ld7w4wcI5LzZBLzS.vp7Nb6ExepeW8ouV.w
lb3BZ0pZXbuzLpa.X2OlpARQHTghUtIr.m7KlvA4TIU+fSFvi./q/TB7fOum7oTeDV.JPAJcZAsBugk4F32.j3ok80
Ecow46N5Cq.No0Jlb4eS7ODLI3n.zPDKugQyNfSAnamg.vcAGUxTgBuP6/g0W.SI4xo+H/isphsYTf.4/reZsbKVwy
4hksX.KG0dw3LkmBi8SMCD.i2Lq9pwrt6LJwKcb.iUR8CAhJ++prso+0.WhiLCpUwkTOcwKCn.9QMAByiDosfG1jYJ
.YnGvqT0WxcAjMbwT.AKMPAPm69dLPLITl.DH0BpzR/OWi8/XlN.mtV9MamOLq8OYMeg.R2hmx4I0GwbW3H68.xWqA
XHGpWC3gc1yG.OIG1RMQpzI9K2DNz.P3pA7enlSsuwV8f/.EEzcGuAWtBCFflnt.NPTEUADp4n7yAcGL.yH0B5Omg6
wBFBmtW.6/PpAGXL56BZqxEr.spZFockuSZ7YHcrr.WuIOO2XJx1CAriTU.8Qr442nCd5c/YZ93.cPYvNOKwHA1Cbz
bf.90Ip4u/2evQIb3PC.ffqDREpC8IiUHU61.WiewIGJzp95g0v4n.kQbrwIPnX13Y5SlS.h0dQAY0XKmoKpWRk.0s
KpxplXtGZKLIw2.tBpIihwc77UOWt3u.fqvfkhU1eyQsWM3y.XNroLojBWkb8qVHr.R2AvmN2KrUpmxc2j.+K4ZMIC
DQjm1A6QX.FydPg4kzVaCQAtUM.fkloIpreYLA58Ohj.bbu+/bjW2GrURs9+.+nHwozOsAyFVEgvU.bx92+YLwh/gx
EZK2.P84A29Ra4WCMvIK9.ivnwwv1YSqAyD/7L./qVgEPbG3nRIq2Rt.6AStLWHmOE8U5ZbU.5mm0eR5fgIJLg2uG.
q+Xp4/VlW2rKpP1L.gvuHGHBOpxo2SHdL.R1e2oBQbwtwEwAT4.RIZksY7WNLjzL5M1.sEKejlAs09mwb7k2.yeXYR
wF3BNepxoho.AJ0UkReVVFDt1LeZ.YSFoxyH97V4KhfS3.o5UwiGmGuLFyNeS7.kVWuOdfDp4+/AnaB.CS1CLjhfsq
60oJbE.IeBB8MvIm4/jS9Jy.fXzvRCgwjzdVH5sh.zAY4yGhzCnx9NN+U.V85m3lqlsUiyFfxN.IhwsgJfSlbU321F
B.3DRfeNRVO5mTrvr+.YfF5t5z2eXLaXyC1.eZtA/eqnfq6fegtM.5Bx6MbGNBcu58sFP.ZrH49GvlsihghyUm.wPb
zz42GUyjgLbk4.LD6/um2xhbAV7Sw6.eNCLtFlOLbOlZL58.RBtI4cXldR7mUN/c.3NTFGIBj3LyMAfKj.Tf6ktlVv
PK43MidK.lOeP+ZciR9Sopj2e.FzyeNwuPp2wmczr1.Fb4H6UC4akXS4YaT.Dg8x4FVIh5sEmSRt.rI5GbnQ0shTE9
dIP.B+Y5qIqv2UYeVK2M.psRJysdR2kTFSjzM.HPXOs4jvcaI1T3sP.en40d6ZTgJOKIR6p./c9v7ZNfuJAEh3oB.X
xENNuo/wlX75EdD.VD+c/gOub3gtmN4T.wHzCvYuYXoUdrJYt.KK5Vt3tUMrjfxlb+.nLnVBe9a2F3QF8Q/.mQf1D6
jtCEy5ejKv.RIySqZGVeONi/4Yv.WehG1156TZuq4ZJm.pGZIYJT3SVYMk7zS.ZTFPtugnuZkSJr+H.25U4AeDbRDQ
Oc+iH.t8LvQ4xqQ9tF8blR.f/rTdskwuTEFNcKC.c4qN7Sb7eRl6o/F8.6Mwd2lIApbk32DQB.SYwhIWXzbxHZg+ad
.UyrYWFrGde8VtonM.EzgR/WeLWPYjY32N.PyTdzZGCZyQzyTIU.QUAahJreDBybp0ao.UDsX6KAYOPaH8XgB.huDQ
TuTBC9p4tGJl.e/tHhPkztFhG3GqR.HwKIVt4dwo6dN5sn.aMhUWbhRm6xx+GKD.NQBSD19UJYL7OlLm.xyRlJss/r
sDhHjOs.ApcqeSowafrUOTi4.6L3t9Pdes++ZoVl7.+MGlCMvEwydzvyi/.nJL6WL90JqUlVhVk.3O/5rsb2lhLfid
1y.97XgakuJlwQ87ZpP.0Ywdnp6myrZ6PXj6.Vj5t/95t7/Xb+xf7.nRP4ACu2a6gQZLHM.Ou8mZmelNa65T6k0.P7
FkIo8AY+lvd42y.CLtSWdQ5riMyAmAk.27DWdEotVNQKbiTN.wkflk1ddMwkM8mWc.O+HInV8AYYQOjRuG.C+QFnkZ
6vnA78Bjt.cbBTzhnNZGu/oo7l.CUB/P556yEhJQx2y.zLqOHQYPgNaAo4w2.u9yj4evZh9EguIN7.MpT6LGrAcPSB
cMVJ.OSnD5csIxuswOonW.uH4wsT7Cy1LiOiz2.r9j74OA2NBnZfNW4.h0YEtyk3oBhdNS6G.7iBA+Xo0xiOeE0Dh.
EbtaFChBNyN7JM3M.hD6jXsxDnXvw4ulh.rKgf797x0cvOKziK./deG0y62YrrnnrQP.jlv7Fy8PWq+yJeuh.i5cJd
8WVTrLZYlmR.2Fq5t/8mv0KO0Zao.CjChz9asKryOe6fd.9slvnd7xyQWCEJUR.9c40AILSYvC9/v7x.aT9bOBm3UR
YuzQVl.L9xQtr1/1Lt40dp7.A3cYrbY5Tz+6uHQG.E7gZ3wPBic23Tl61.EQemfKZ5+wYugbaP.3x7RztgKpzDMmu5
5.rNbN9D/GAp0u0xe2.8dOzegNtsBri/WGr.90Z7v/3kSX37yWM0.0TIcmNM96G7MAFP9.kz8u9tsHrT9EsScA.kq/
be28ugB2CfWsd.4MPG1lr5sPX7xctW.5yBpcZuvKVwtQIz1.xMPnldKzOv3jxCz9.K1Vlq+1u4igur7Mc.MxHzZcpU
xHxpNxdJ.t3DFKYb6tVuimBNc.gtREOIL7cC+ZGDfo.kO9hGfFO7HR7ycCr.6u0bWIDOK2OnSupl.96T92wW/a2k3j
ZdH.7fY+HNWW1i9nGWSB.dveis/+73vSWeqdu.6Iu9Fqys2TIqRi/6.bfiFFGWqWxiwMJq+.wHKKMrZL4MSBuo9H.u
kQOpl96EsXiIFGd.X0ejRMbH3Y5L78pE.eu6jFVlNuCOu38JP.7fCwNhyy16+b19fN.KFqvYtCKaJRxKaGW.EiU3aw
2HaV/pFG6q./eZMY1cMoYj7tGEF.kkwNLVFqB8EIaZdk.kjPocoO8iZ4+hik7.H1/czomse7L9ePvZ.s61Cxk3YSMa
y6coT.gihOaWKZxayJYteh.JufMrzyd+VKjs7Jf.c7hGpeRLWl7yPvv4.Bji35b0nDX0mc+rU.xogpLN2BPPulrI2O
.FsEFeVxBxaXcZQ1S.PrmYyWtEmFVw21fh.mQkcWDyda/74BDpR.anGyDRaeWiI5CJ0b.JHNRdMA7qaaAhA8M.7cxk
WRz1QIFq1rFf.FLuHez/nYKeyckV4.7E3N1qq6X1/pW5Jn.2Aa0PGBAypCPVn1B./ICMEw/+lvvHaxsQ.0XOAVWh/n
AEac4cc.nXW6ycH1ZrrlDnwt.aN9lWuLkY25oMefg.FwXK1OZyXvHLQbCq.eQuTSf7QlGtxQ2xy.S36uWd4VBNoHgM
Uc.6LHwsetWTIZjR27U.xvh6s1K2grYMGXGS.1exI7ya5kPIwlnm+.RGfEPC8ZqQ4B941M.IxtYznwnULRBIzNZ.7w
Wol/p0UQbdpS2W.JyzSD5h82mx2IqQa.jkOyCq1AKQ3kle+x.+C4cutsZd+6oagzh.0Jm4NWI6T8NpMoKx.Zqs30z7
H+vMb7UsE.uIYHROMe9iUDR8Q6.uMkRlz/xSndAjJYr.5lrACmKAkPTD2U31.efnTGH0EZ3elLDYz.20wK6jMmv5zx
bQQU.9PQVANSNc2ulNMrc./UPZ95/Q19o+YB/y.PeJ8r/eRlYRPyeZW.idWEtftL59qb3nK3.6yV2/lnFXPbEXNQ7.
aOR65QwA7jwnIjPA.hG1CmsVW6QiA+3Uw.W/4eWpOzKKUOsTnQ.XhAq5dzzT6j9xNl6.pF3hPgq4SocuQMWA.PTIGL
h7eZdssqmek.DcmhPTQgeG4uoJxk.wlZQO3LyKatIY5VV.WfO5WeWq4w/dj0nz.3D+e1/P4yzxCLD3y.xHL+LgOyJ8
MZBe8E.xskKrYOv6ozy1zmk.FIQQmr8OG4OMB0qW.DNYxh4kkTtwomH4Q.mFEnfjCOStp4WT0s.ZFYvB6gq3dm204E
x.p9wE9v2IewUgOyfm.hPdPMqRl+2UiJ3KI.JsiG1m+CcHK/hceR.6vPC7/VOV/TVD0To.gEWLz+FeX39kTl/c.Yvg
FQig68aldOqOb.DXHcxEHLBvxB6hRj.GtCX0U2GSDR8/LA0.efdx4ZH63+bjl9C/.AgEgo2jo53jTsBz5.7cKI2DXH
iw3WeclU.YzkdZmiqVfvIazcF./KQsQDDLrH6K9M/O.955LaY4AWeB+7FPv.UYVv8Tz2O+Yu39ux.M1N5FedOThsMG
igH.lF+21RceM0INdRFU.5I5YijvFrj0hyNDa.zBmUNjDDF8DSde58.v6zrbWvXC4C2+BL8.J+d8r0nq+KxCQyIf.N
xmYD6pxnzcDznks.VwXpfylcZyQAcN+8.IBWAduQ13julP8hg.1tSFhgZZUYozFsRK.a+jM0BSssKc4ki9x.xC+w01
lCWHBLNoM0.vlsU05EGNoq9IY/r.qKi8V/AoLWMZ0ayB.v3n95uCwedb7AwDg.8GwvDkMYL442DKaA.ts5EfIDorD+
YebOz.LgandlE7eqaaj86o.U5PSLnPrlKOIi6fT.LL228GIsVg5ea0RZ.KgANM3PD+S0z68ug.BPgbB+2GOVEe6kmJ
.BZYh6AMFEEM7zCXV.fsR9IHlVRe6pZeAY.BdZd3aAFmadq3WjS.jVKOkRzUHu2mOQGd.XJd0+kWGRld8A64O.Zxg4
ZGXbivbHgxnT.7LMSHp2iTvZmMM2K.2pSs6yqfBzEafPmW.ikO+WJxRfs9t4WAx.oet5P6hxCzWKTSU5.uwpfwyqyu
zMAlccF.pCHYdSWNFTZ4f4Ul.IsCoTGrQhoy4YeCh.tf8GnNG7H2inIJYZ.qsJceXeaLovmAUwr.WR+rUDSNmJdh5t
C5.EfaRFhFpWktcO3Fu.VtJEyMih2EVG3Ckv.BTWGzxIuX4bBNUGm.USERpWJNYTfIQdWG.DjU2AMrkiNuTwQwT.tO
ARjOdgBk77UgnC.ALauVwUV7BwNU915.GlIK6Y44jZUMTCIW.DuX6IxXHcG53wL/X.wNNjfm4Oo1pwEkux.n2F+mAH
NAkaI3kyY.yW1eTeNoPIQLK5fV.siIoAZ61TrcfdFB1.aWOOypcp1l2xw4Av.0YvWJd6p/sqVfDxp.FwVl9K4Vhs4t
Whxi.yg0se1k1RLtcZfru.hTcXo6FEDv3gFAa0.sw3FNzJ0phw11oSB.dytS7/rBmZqjTrUK.Q+Rjexd72DqvUWic.
lbwV8N0bLFutS+FA.pZoRd7U/Dqbx0B0i.EXCCeUMiudDvzs/L.Ln+75w1DJSv/Vs6S.ibdDoCCizb3O/gla.ic4DF
gUhKivQbmdK.AbE4iRFS88wZhAEA.uKS3a2nOla8RBRuA.JdBJWS3Uhz/n5szW.EZooicrm6SRV/FTe.ogydurmuEd
Qzkonb.YqcK5pzeF9TNWQfB.5duLorBybJkNxbqz.rTfkzY7ia5YQHcnp.kdNIyhKjwlSnfAgy.XIiE/S3NJVs++vh
S./MBqjaessoOh5UQD.cDvULhEVaqW08fHo.aVz1iCPlZWkoSSEX.HnFykBd/xCqV2iVt.JRbM9qDRXAnUAFX6.rtv
bi+Emv+a0xfnz.T4xUfKrpn1mbR/bA.LnWdbVlA8C4hWNXm.Z0MsT21hSMghH0D5.2g1HolIaXr0PBKy8.2YwGnVeU
W865WdRr.ex+4JpsuEVnsXa1x.jgFqYV0amctYjmHJ.7GXDagHgQVutQfqe.4++4fYYxhJze1QhV.w1bFeFngg2S9J
K5E.Z5sgJLsj6zLybjLL.aCyXaMQSjYc6RZ1m.uZJB16pazfZS7wIX.v5SjRk2WzNXGwZJ5.yQKPlMeVlnNAlKpN.X
fZ4+6fHPz39cfun.J1WTkCw2hxRiLdms.EqgpUyQ8m01va4m5.nmZJxIX0umoSn6C+.A55dBsEUbgwfQwy+.ibRCod
SoJPd2vk2Y.rL+WRuL8cWbTTXM4.UrANRZjDUnrzHyr6.nikJMAawq3VvKgkO.WOkdmq5zy/VzdhT4.zmSOc7DYtW9
V6zbg.4rsmtlGsJNBYCAef.xOaQJlbuyt1nWPtd.bQO0eLtYkax2jAkY.PMzaQy6aoB26TsSj.fEpD6H33CtAvcJjK
.IvoSNjus0W/WetPv.vEQ3EWFxHgZX3pR8.L+I5xev12G+Hmwf9.3l7VxnJd3fQ+DATD.pSJnHs4ieFoqwE7x.6sJS
DT8r7hbh7IQH.tkMwYyISYZEutP3s.mWEcuzQ7NGQUH/Yp.fPhGN76ceoONbuh9.IKvEts/DePbDeAEZ.rsdm42t/d
NxvN1nH.zxihb7AX02AwYSHs.bMRaB29bf/AAfaGH.MXcpjRe9q4uW3ros.BqrA/ejARWjQeZsU.0JqoMlJXC1wVBU
1R.tQbDdtANkQWhNyIN.P/C3V8CGMs0WmVUS.u+Mqww2YBsEMLaXh.zfaPwhDgWZV5ETtq.o1PWJc7AHWZ6AXqU.3K
UZ5hysnLzca/zU.eLaJQXdr9Ly6wfZf.7wFyf/pj7ekz/AZc.f0XYEm8KQ+Lmk53q.hmiaUUC9Cm90pnS9.m0acXGg
HBy1tcJuJ.k0z+iFsHByyYj+Eo.iLhQPJg8NINvuH8F.5VBkQTy/RC8pAHc+.SWjzxcHx3pv2vu5s.8A1HEX6ASRtJ
NU0t.krG0IL9rje2nxh2B.xtNSel2jPfjReCd3.ZTtzuwgqiI+ThpmY.Zjeb27Ur98er5hX8.LP6FvVy5g61ms7a8.
MK9RVfMEZpqronnP.dgbHkAkJ80nHb/nD.jn8VOsmgG9LehJuU.J1BHX5/+JM3eNxtP.6cmP2/XGU/5gm68V.PnimF
dnefizaeExf.zRXc3NkuVY0IkAJr.F4sip8+BSIOkAWyZ.KTTQqFOYeQAwGcFg.CozllBEKqBBURsyI.h4tuFxtMy8
XJoXvq.jpzBLevtv8Hgngik.sAU1dH3xlAg+OTXw.EHcCT3une3F61NlD.c3HA7jNhJMTgEbsk.ZTRz5sDQzuYR9SO
O.Ax5MOIcqJAOcnfZH.NxWXBcjcvkNXIsYZ./pkxoU5Q7iZ3G5ay.R6fPnkJhqXpIfGcY.Cl8jVvn47Gk1CfiU.Xpu
SvdV2a5VWteUt.5Y3y6eMF7d1jfMXa.M0fG49Cs2cWE2r4Y.JOuceuTCKuhd4/Yo.0Cd/gQNZS8yJbrJE.hx66WDqW
1N70ath+.rb/XLWXpkj8NMqzG.zWwpH6ZEojURFoLf.gTW5BjS0mkrXCa2n.2yKUKgV2GTRbiCC6.30xP97/mTKH1/
5qZ.4j3y4FNN1TaNl+Rt.VfTuKcQtKNy7Xedu.ghFJ7Go3SF/p7oG6.N6CeNllgPajWH8zw.SuOyCQPnG/eadpEI.z
qDYLaL1QJeIqGze.IHxRkVaXCF9RJHhM.gPpzZ3MkuDg11ekC.O8gdLpF75NQcInyk.mCJFQq2tDCK9P3pL.T30x4L
Cd8WVQnxj7.IbFQgykQZbCz89MW.T8IDwKG1ZoJZJY82.STagWpSnQn0V3edi.sfE2xqkA6UuL+2SH.YVSt+60vkFQ
wHpxm.9Nesc+4Smqo9/i7Z.jidEgz15rLZi1cWU.AKutpkbFqwVd6YgJ.XlIx6HqFR6bLSXmm.lGSquPYy4HLr56m8
.N1CLYrZWRXZkURCP.cqNWptfwspQWWM0o.75RMMqXXojooahTr.mKkZ6NJqi65rZYDr.ytlGSxH/l8HdyvCX.B4dq
9zUYFEtYVJR0.Z14TfOAZ5Io3c8VB.djwS1DBCZYpXFfws.sbMc2QIirt7v8C8j.NFZZfJOsWIZc848z.cVJPf/oCF
KvdmgXR.QnnoR1DlwPGL3bv3.WegnO3/9UpdwEKsv.qFqdwljWBPDO3iGO.BO8rEnWpUOP3W0xs.7sHWUozty6+rBw
RH.nQLj8pZNNEekZEem.gKjybzcM+LOp60zu.CZ1LqfDlC5p/i2sC.o2JnMS1xR1H2mlXG./lKjrLkkuXJlJh+r.s9
eOf+tQvI5HIsBP.jiwd3sM530QxoshI.6/3b8ycy+2HaqjtR.oIgL8SG1D1mtgzkG.slISZJvpU3EcdmbS.mH/GFTf
c6psHWztE.ouKxFgArJVCfD2a5.yRgw0ZMLxAD0m0rK.UHZCUuhC7foLd+T5.wmemog1JjIZsRMQf.TbEbTKgBJ6y3
olt/.8Nbx5rBxw6lbx4/H.vltJZrDB0rZ4PNXO.hMK5k08+jaSN+fLE.OJywmgjMqTvpcYqO.VMb865TGTqO7pC4t.
mCzxOko8WO+yu8VT.T9j9L8RG2Z0Dq3Yb.NbH75CBQSfa7ynfX.oDSt4RsAppBcin0S.8RBqqZQ/eTM6FHge.NPWnx
a1qTdqqrpDK.JdfSTiYEkFpU2aaq.qjqk47p3NToNkUM2.nC5pJWgNWDlGF0fp.Qjkupa1LvnoiGZWj.24ywpaJEe7
MPj7Wo.0fQsIpyQeToObmou.xghKv0GxQvpZOk/C.LnuaLqKyJmD4lfTL.JIWNvtJ/ltLlYlp+.KOXO/tSMrKuLwgr
y.PDmVZFlq7wPYhtKf.fqmaSpaDOXC2f/m+.kWpgkOudkLioHwu3.cZH2ZqHJukIdF6zm.RcrQ7NDxnRHpu+qY.LPK
afFTrFKfpxB0E.4ZDna7+ot0kOgi8P.4aaDOloK4/JFOmf7.XdVmT6vsZzOZQjUv.+EoyN7ForJSfmAbW.SXeZCPS0
3RUr42qJ.hrAQcWQ92CWGSGIn.LDJxz2sXAQDHjzlm.YNilbMzDYu24cmOS.fBV5YRsyHnN7eLJr.7RERL5/+IjTnU
mRJ.FdronRm659ygEUQ4.n93EWEI8Qa6efac1.w9n4tRQ2hKPaFggR.+i2C/Ex0uSyc6NfI.j8XH/KUpsrzZPRJk.e
bOVvFOheH42LEsg.z1y4pNSUKt+m7j2Y.jjelZctOvaq/dqL2.Ry9loyZIpnRZJHAr.1Z+zL5AiQ7wKDVWe.ECmZUK
/2SS1M4fnF.uTj1w6AWYdeyhMSg.ibSkMj2uOOHo98sv.6lVzoqIaUuosMZee.zTzQJ9UZ9WESZinT.FSi43Ggl4tp
g7AuD.f0RWtIavs+CTDFmM.QssI+wG5csHEmmtU.zRplpSxlsPGZxSAr.legVanEvkQIG5orf.Exnbz1m5olrAtJYq
.nXBFxGHkObbI5ipr.XZWOFxLFcA1nlgM7.kHuSWoQ1ffKRbsuZ.jcgj0gi7w5Z/mxex.Waw3tZZn9CYjuaWX.NbMH
MAzdWimDuE74.gL5gK3KD0PTyGi4e.Vcu6ZpkwOAuBQWVu.xnTdHB50EEiMXaN8.G6+1B5nWwmG+d6aO.kCjYaBJOv
WkLUdXw.sgrrlzCuGRdYX/mY.0jD2Dtqto1MYxqF7.nWSBFcsjM7WZ9wqP.Lmx606ZNAWYccNNR.DHGwaY937f6zhD
1M.UOW3uiinyf7ROnrV.OmJjSvKrq0wpxa8l.HjPP+ivsLRuyzcgd.w96OHJniG5OcupcB.kPAO2nDxNN8yCbmE.IG
fuxCIOLbDF/sit.p0xV7batZkJf5V+W.9rhJpEYJWjpxR4Ct.3bDW9kdA5rc/kNtY.L4jhZHaGiOauPDdk.3eDGDXt
jdzqt49VL.CeSECO6T2v275TI2.BI3dlX9KVI8lkQ2F.wK1Wy0QSlzFoqYIe.NPcR3+U9LrDDpajJ.iKFUtuteOz4s
P+xO.5M49B9j5T2bQ0LuI.0lcLGhFea4FG76LS.veemZTm4GXskCkEE.pG+qHnwxHeExp5AZ.dXZxIRFudi0vQKMW.
pTfH7Jk7c+nRfFe6.Z3nFc2iNEv5dTZ2R.llV4g12jge4ck4Ve.eaM4hAPHLp0wVnhE.EwtJ6QcccC0oosV1.B8skU
UXg2zstBnnp.3P4O1bOl8/Qi0Bww.I/Y5k5G06dB/cKbe.kBnBxaobjGeWTIGP.MRXtEjDTj+uxbY3S.g0ygfm01uq
/1eKvZ.qaZZjnK3m1eBzz9b.4VSvwD0NkkoYqL10.LuOlm081qYUR8K37.dlGLGOQ92yJ/mtei.ijJHiXCTFrPR5/S
W.bW+VuCSnIxk23hh6.HaHf8fzojXtbsYSb.L1W1TrNvVac8zFcp.6ZyQhd4/Bp6XcZb1.iRoB6bUpms8zk0vF.rbo
zsQTCiumd9ggt.EeDscLEwvp5i8h/z.0SgxCMg7SSRg5my7.dpqaCJ1f66QkyEEH.Fi7Jske6zLgAmVCW.U8tGHGoV
qzmiJkuU.Ta2W9eiPbgRHkQqW.Z5ny6GbBZvQVETN0.rxyMD8tDlFx5kTdB./OzHQOzE/0Gspnl7.oLWCMO39nr6QU
hAT.JKnsxyEPBSbgCRVD.lsie6EiM1KWucU8t.SSqkFWmncelUFD78.bHM511krjQrFpR8I.xECN6VS3Vg6Zbewq.L
7imPPS1ghm6c+cj.2nmwKfH2FsxKdGib.mIwjoW963w15omud.MndunGl6qzcxoSOn.2TXmXLtgZATz3XSc.OLwwLe
dDVsgsYcql.DW8D+E+7BsQcs9KJ.RAaQPXet0/5xDc77.8dERnPBzxlPoSDiG.If7nCQmO7+W6UbgN.W0x4u8TAXtD
CtFnD.zNtl+GaZ3WSPbKPP.gLqquAzYCwG6Pqkc.UNdms5YLPdqw4KK0.QNGaASaoeUAe2x/F.7z1lY9B9jZrUbvdO
.27CqARniMVaHhUuU.xOn+gbIDWiz3OGD9.vOtKFxpkJCqL4N/g.KVIpK4qyFYIkxBwW.TZKEWLQ11VIqUHs6.5cWq
wdqtB7erkTBC.SJA3nmod5v4fOdPG.iI/fyFEKXpmG+Q0T.eigABZRsEWw19Y0v.rS0O7C2ytlStdAXM.9/jk3EyYn
M376KlW.vhZSs4iguLI/tmn5.Fx4OfiBPj+g8SnGb.lhy34qHX0i7sPiIZ.IxptNXU659tRKxzZ.tPe12tBFmRFqAf
4s.qXhHWTV5raYcpURZ.W7+2erTTog4ug63M.NBiRYxcWu4FjjHJM.iyreohrhW5foVuBA.GeCS9qCAdYhRH36A.Sg
e1MKlCb4NwAkNI.0naY+YFKWbcM7vcF.g/GHTjg8juezeJ6W.miyrRWr5tBQlXeko.OHJvuHgK4zFFUX8c.xjr8WSB
5x4JwM5o2.7LqQjo1rdcPwgMel.N4LopwfP013s2EO2.KQOAz6y0HPElgH/p.hqQxEUJPEnVW5IgK.I72C98rDMRh9
ztOg.+Z4jIpVdx/4g1iJJ.whxlELNdZiqEMedX.pYxZTLZ+ZvCX2OAn.+PHRo0UkknUveU7H.NBnkJLGiVSg1kUlb.
RRUvlDLFIarFnIzz.s7VT6wI3FnPTScOL.WExtmZPx8xuBL7ug.eC23oRWFP7AUTQug.Kn0nknllAhD67jwa.J66qz
ENedI4xTOlO.RXXsboK9S4yHF1Rh.TJNkWGiKZPV3K3uz.E9cZ3mbTV1ghb8sO.eWgE0ZlJrACApGI8.ZaOE6RFxC0
d5VO1l.oY53TXEi+LQJCrVp.4ekuAIWHQD17kdjc.J1tbi4FRtL8AEuX6.w98RcV2wDMA3oF3u.DEUgatv+UoDsyf1
S.27R4x9Ix/J8sxg2r.hI/Tu1k9RqKFiDRC.R+vtVxdsG+eQxUYh.Ngl59a3NxqPG9rPN.Rt522VSO/9GtTAjH.VgY
BxjOkG3eNyNmf.GaZIESD6mZ2k5slq.vzDKb7+YyNjWQ1t5.c0Ht7xpGaKnQQ0kx.nvDYIiyl2FJaOZQS.6LLNbPjI
pHCKG0uz.fooba/X2Op3lV5sZ.aDDF2q2injo+Ougc.tc+FchHRAYC4d+VN.UBH1WfBJTX0qJoBl.TD7WFpo2aDD9W
9IP.CblcvlBcogXzuoxF.3lJWGQVzYwjVDXYd.wDfYEOBE3sfzPG0Z.dXd4fNTpI0Om6UE5.t5qrDTU5FrQIVhn9.d
EXcoTD41ZIumymb.bLfGgRPNKSYt5mk/.nQ+S0UoV6ZcaniUX.ZSQuyoguylSmSHye.vTULEEJfRtotVcLm.1sJb9W
GW3DoT1TrX.iqj9FV/VWzz28mXe.cO/uSQOvFV4lizHS.F6qrV1BZ+1JULaKV.ZjTWi/K1mzjSd28e.fk95gj3ZsnU
/k7ep./Vy8JkIJDmxffOmM.H3gtXLKctV5SalZY.ZuENRQWWXU08nqot.ylchM82CCSOhg7lS.1FJvCOulF2+bZfFd
.GI1VS/mWcNwE1B1Z.xqqZihYbUZKAjtqj.0UBtHA5/kh0PDfco.mHd84GOmGJ/Ogpnu.7ECTulz5paNdqrhV.n/ky
WZLX8bcPSjY8.FOmQXIv6lbicJshX.DItTScCLXNMCnbHq./NEj+7K3DtonfeJ1.XhzvHZ9Iae+uOF/w.3ImmXl0ze
KpQe5sq.aXLVeoAfQnhPMkao.dNBuvSkuoy+4vfkp.DQsslyBUyQNLMIfF.lkXTRzz8jNYsSXAR.7ihGqBpXHta2Ky
wO.W/3OZve0f9r7RoOB.yJ04GHXPOsdCArpl.yp+8S6C46D6PnVs6.POtqJHMfOlMM8rNA.SlmMI7xbu2NXcH1M.p9
LsTxhQrt2trT9f.W5KcgQu2ef71mpZr.fhY1ShtIQalHPZou.q4XubIrSgdKf4Z8+.ifX9UtVM5rAmPO7I.5lTU22X
P19e+PXH/.FXshOsydxH4rIisg.L5qHDvAVazPMi5K4.lXaFj02phC3iMBML.Li0AGCayPEvCMZK5.pkHLyETzfJJ1
JBko.rXtCrakS9ZDIryS1.PZ0g9dqe0p6y2ad6.0VLZqyTfTC81DUbA.1a0VyWCbTtqtlF2G.caDScjWNBursH1Jz.
5InbNETCcupeemOA.wXE8jeslQqXADKIz./F4wBZLmRAR7dIFc.BjYEjkk5mA5FGucv.T5ub586okt1erJDm.dnlyZ
IaDX5ANmRsv.62tcMr7Bxq1qh5td.0r1bx0+1Cvc2N6/n.4XrY3uvW0as2qxx0.fmszDqHVYi19nfHx.I0hqFjinjF
TfuJLr.ib3n+jkmZdWfolEn.PLX0sO+Ek1ehc5ta.6TXNDAA7tME8YyK/.vYhnMIwnsT9qWjr5.w8WgM5YGGBlqNdG
r.urT4dTOO3BBl6k20.77gJwqG9AvfJbm5u.Zso/X9AVf6LQG4qP.VZuHThRP8LByKQzy.NawyCaLAH+HT2J/H.E3g
K57hKURRUK/yD.tKQtsKD7HjVDHhwL.F5EwwBZ1RqEXSz/z.eE/0IVZPbrgzLTfq.oUGpwyhc13+FhVrP.idUQh56W
HuM09AT6.T0pQYEwoVn+tW9vx.yFMq2AC8NmJP8UTD.8PQUNqjjXwUZcWHs.yXZlEZVYobm+oQk1.eWlK7MTTKJ/6b
iaR.cuy92zpPZZ6ileED.8TKpEhY21TjPMwrO.yxlruyXEuTk9OZD2.GJr96yLUr6F/SWdo.pG6SjkLstrZqPDUU.b
FkmE0V5xhbmjrCk.jVAT56tvrbuj1d22.1k12IV33sVZ3J133.TkdOY87sjw0L5Xet.2j+d2r+3aj/Vz2rn.0lq5PO
bB96O33nxc.Wa8D3IvHcHUlDxfd.7vTNNFUeF7moZZC0.BVbUs4wR9SxrQ20b.ExlRw2UcY7BbwEis.wUNbwdhmRcc
GoK1L.VzEoCI5DJnSXYedu.Fi7OqUC4QMH4TCJd.MbKh56FDh1Sy2RGc.hb5xP86AEHGH3OpD.ggtdbFmz/fVzRVZY
.36bgSCUFMH0QoLph.yL+eNdVfr2odZd/q.HTWop3A468wy3g5U.XzfN1ydgPk8NfQ3D.F6SCf2j+HrsAlRv6.Q7z+
dwEcjIfonbFb.jlMlW70elLyRT7Pr.uJvaFFUym4ZArXBp.jd9/fCH4JOUEMEqg.PtldXohP875Z9Gwi.CmQKNpjGI
CySVeSz.aDRqw+FnI5mNyXMt.S8Kn8TvAs3E+h/g3.g3Ezztqjc/ZGc5HS.SBLMXeldz4jZ+DSm.MDt3lkP2KnRdH1
Y2.yhUjCobNvi6asRLJ.DbPY4JtzJls0GlQa.rVAwPRobdOP5NfkU.uFy2yXrt/mm3hkrl.zl67Vwe6qBjGsHnh.rg
sv3HXreH8gW75b.GMqEHAMtQ0cJwEJ6.LJW+ochCGhd3ekA9.DwfEOEQA8px4QEOy.icsS1h9IUM08fu7O.nZkeCbi
6cMwpxoqv.wbWm8ZQ+7whYkTtw.QgcG40xJUVC5diYR.23nChu7cmyzuqMzb.dIcdTp6uladONG9N.XZ7HCR4IBZ2L
0NhA.VRx8wtw1O0/4l0Qz.t0Abl9IQaQfejJjk.UFahlHWcJlVY4Nya.E7uDa8zo6iwUu1Xm.ozHvNaJDeCuosTDf.
ZvXpxqJSvbV82Vra.A1zPQClRobFKyQ6l.l0pDnSstlOZ+jtv7.HRqmpKOmpPm4d+VP.UPYuotPJrfSUZzmw.vFy+I
EdKCgz9O9we.C5ld5RxtMoHUarK6.Sb6h4aSnlqOw2qUq.kFD2iAMW752+6bV7.35g6kaGLtJGG1b/J.xeC2NeNUP/
4svgNI.qmBrIDEHbxpQVuGQ.2JQLnwJQvM9TEK3o.lfXYn/jBjb8OO1Jd.aTbJ8jbFDuRWz0em.30hhN6EydQVpqI7
L.fCU6W4Los2CXHjXf.8qZ2jOz3ljgUmeoJ.guc43YnnQY27AQ3R.JXow4Q3VVxOz/AO9.pDhcYcCxzbFz6QG1.okz
Yp87IaxpxCfLg.5i4jLzvwPrhsGoya.RmLaP0tSynqmybCh.2J8lYYK8vcVqGOyn.uFRqRdm5CLAg5eZZ.AXgRwXnp
uTsYByy4.usIyM4ySEGGUBDT7.VhmX2h/dQYyxErrB.1BvcMu6FxE3fcSWs.g4KF+O4H6ph9XpMG.eXL5UJouIh4kQ
cCM.FoAmKqU1SUjYEQAa.En4VQkEgm+/ZMab9.8YDEkEEVXsAlcuMN.4VYQOEsZ1xcS7b8U.ii0lTKd9N4T7p6ed.f
VN2T2Xi2BtqQnlL.KyiWT4EQKgOk9Rxl.IkkyP8ErFQpVe5W4.X5W0oCYvYfa1EyBs.RKlTzDEvs6wOMQCb.ZfIvQm
80nuPHku1S.5fWMG9Ub8oQtInPz.2JsOiTMxaqDvAWbe.cwXU4G+0E0RLhAtA.fxeCQL7whnkxrWx6.fj3lpGErgjn
Do4Hr.I/BYPGWvyE9WjDxD.gcCG2fNQX9UxIgeP.ZcNTUBcxTofmrNpt.yjYJLxdGTNPDD8I6.1ZCZeLdV+8mpXbVq
.L88/7WzfVY2YaYnK.od4PDvBAZwIjWhtP.N1r5tdn8XP58FhnN.V0pyECWM7W3rrLok.hbKMaOM64WAMF2rK.SWgB
QG7YCtnSBS0q.ubiMjgD0EhS5sNXt.7rf6rdz3B8d7rYMF.hWxIj9sTnfGUJzyD.n3sG9WggFDh7eUtv.j98+fbxKS
9YsRUMe.mUhtSzqwloYFst45.76/yzv8w9+j/8D4a.eMMf8mPYuVOMZSiO.N1QL4Z7cyUnFzk/0.+yv7SXuwA60fan
V4.Huxg2o9KMslwImLv.vn5zcNg86x2/7L9t.nbQTCGHpNwQaO9tH.wdA1S+2dWupXF+x5.OMlsOgDZTOJ93HI4.Q3
CPzW+ZqlIQQ1JD.tp1Lps7jZlHBerfH.YaIuOvTcKC+JPG++./pszjYVNoJaxlT+u.FttHa/P26K3J/lor.3a2Yc97
K3SqCw7iL.4wxXmxAm92T/Yx2G.Y1u8RB5ePV+XvftF.P4X0xlKp/bZzBGx8.D70njtoHrNdv9U97.RVr4OmMEerXB
7iOI.LF/esAe02USvUxlH.ZeVIojYs3Fgr+zGz.N2kk2Fu5WdfJaVbM.cuUGYYb39DIsTyKe.7PKVmYm2eGYCNCMa.
NJRKBIBBxOJp5EWf.ZCXi+XXL1BNujVoe.XN4kVraiocub1RvS.wL5SYikxNklXPm2h.XOVKykOiBo8JoQad.NHkEl
L1uM4sp7tMn.AVYgp0/24i1Dg19L.n5c3NAeyIJbmuqxS.5AgYVr3G+FhFCQTi.KRp1JPZJm2wy9Sas.w1ojWDWURY
ghVnMn.dXmTnlXiLyx+MrOC.Y0jT6nb20bAFvtY7.Q3SHKlfewfUxBn7/.BPvgr4RPOPDNTx9v.Ng5fbGBK+8MX+vx
k.7NicQZq95gBENT0P.4wBb5+HH+jT8OG8W.8OahJiG6zMyBS4Vs.09ASc+Zsh+vo03Cd.vGnAmwLTQFiTB3Dh.VES
3malIsRBNhhAX.icD5HsY+Virm5Cqd.ee/j5arFZfMpJHV6.WdExUaLRHCjnY8XD.i4NRp5fPKHM+X+IC.LYFgwOEc
4SUNcox3.OiutBNta3Myc0U/S.CdtYqbXXR/M4Pf4m.hkCRJas8/bcxsc4R.r7R4Xpa+FgH4WpmH.b5DqphRJKOVUS
rDP.o0g+/5TEEVdkoZJp.fYHpJNenrGo7mQia.FxhPYly/hcaTmiBB.W5P8kIc5NnEp6EhU.DDoGb35qCAjJRJ7c.s
AbXzGz32zF0k4jY.raElU0NpxbClaHRi.uUws9XNlzLp6Sq6U.pbt9mVTd0l1SLUcm.z5VNKyZ6KE+9D66E.5P9kep
nUqZF5JXSg./hpZF9xsyoWC6RaU.ZrdYsoXiSlsRC19s.A9XJRitIQsALq2cs.nkmrxFE0YjYdQ2Oo.T46hbZpQhDv
SriSK.OQF3rMKPLqyb0NVr.4aeqHCrlQBbpiTQv.JIUl+D0iZk1eSNqx.WHGY7N033zB08oGB.ihHD22++OV8yRGnZ
.kXHlKbg6GFijvU9R.rbiF5bI1SfSQd/nq.RGt/POU93HibqCRC.m/dqjqkKWTShimHX.qnng4IMF1P10X/un.RDaB
3SVWv0J6Y0hr.llkpKfkIIBBqL2Oi.lByCpfcHNsYy9wff.Gz7zQtpqbErGNScz.Wt6UxG+SsAWsthlu.LutgiQ7ZZ
mdumUZF.KZcvnYGDgctnMnqp.ZOaieOiMMZ2A4KKq.Cy10UlhYaseqBYdY.gxFo2uSDYATcIYyI.Pa3iu2XWEQYtpD
Rz.XHH7tCgRlBoSJq2y.rD5dwUt8PfaC62tA.S5Gpo4YuxVbXuNpT.ewAHcaJ99eH0+MEQ.q/AW0HyKW0/Vhl6E.do
pfQQ9tji7x4NJ1.tP9ZJXR2RH9SvzMn.jtyVlNGplnLU0bgN.xd3NElU1pkarHeAe.7lMwPHY696be/JZ9.2K7vQLk
aa2xtfUcI.3hnMESsLS3oRT5pf.ijx/Kb++RAZTrPpP./jSasHkwcf3NQRBM.PJdhWgVMs1aJ5jAH.hmQMJ00wWzev
CSeK.MjM34Rv+NKo8BcEe.b+G16wwBI3Hag1X4.01p7SDE6ar+w9kdK.IAifzJKbOMt+EEwj.QPPzG2ClRYtV0c92.
lZmN/aN3fMScEA9P.BRehxl/TXsPrCFqd.ujXywMKisp2dKnvh.hC7QMMOLCC6xC4xe.H32306rX61WsGDhA.VgNIX
sEWjWu0PMIJ.kKBCqQb6+IZI0w3z.BZLlh+58HAxtb0/5.9Zd5zjeZZI6Wt9rc.iBhGRo8i8/EEFV0Y.rhu6/oBeS3
xU+its.GBaYJezBPUXRD4uS./6ctzbnyMPg3ICxn.80l9i1Wk1cZRH05B.fetnNON4+vhn9vHp.4yrFm3XfupdvvPn
m.k50f6ztPWeXN6/7h.wQabehMXMPtgEgA4.jcPg2t1s7DTqW/iP.9ZwrJ/RElYJWEt+y.Rj1rTCLP8IdG/cen.H5s
sV1999j/R2Gn8.cpY1cRCtM+VjBq+8.IUYjn7pN9j8722P3.4y/N/7l2584vDM8T.v5J3mSRxRJG/bTn+.tuX425bj
b1uOv205./rbl+NuW429bjqW2.HAUuoHJRQLfYgCii.qusAjpARUjh9GyWb.FTo3HX8W61nb3Y8z.4Oq8OaetlYTo2
iF3.6yAEbsIdnktVBoW8.U83oU9U8uPRpYDsi.8Mq3kuZqNHU2wyXe.xR2yy9sUL1J594k8.7YGH2EDH2Jg+3m0w.+
H2uCaMiwwH3nXTA.NR9/Wl+W8XeGSzek.3Duwo7C5H+BUvARq.tvaPKMAUpwlnQAFk.UsEo4ehGmuMxNqWn.527hZM
+lAzK+VZqm.57JCGpNp2QvnnNbC.Tqp5+cC9eZ0cZfkJ.5VpEcvyBF7R81bwT.iNv0ToGEaOdc97eX.TRQ+dWpU0HR
K12Yd.PYcdXph7yVbWkWcU.TrE4QP4dh7XeWM+h.xvKaqV0TfKdbk4/P.5c5ljgNLPdJcUEYB.hrKHkVjGosF/0TzK
.5iHZbkrmf8xZ+kgw./yX+uMkmjd0PjZ/Z.ZHv3w3YJeeyS8UQ/.IAly/tWr/i9v4Cz6.oQn/V+qPpO4v0pV9.jXMz
t3umoeb/fv4Z.6lcrGs//2cLmi2f8.s7bmnz9G4ZV4/Hvv.5GWtf/ymfUQlqrvG.XaHdX44XUr5fHImI.QvDzetaTb
cajEXhh.nppGOKTjtGV43XSI.dPdf1EidFPrHV5V1.GJQlXuC/8sG6POEt.9OJLvnmVrQ1sNzdT.d/lDugK2jwnRF3
I3.EwXT5QkpbD8suQsf.4Mz9N5y19BlLH6Gd.Jnq8QjX00nK5TI7f.I0wH2hzxlMiOTVXx.TuBbsF5aB8pvHcg/.BD
x1V5rrlHq8+sQz.qfSS+SeHkUaWkBW/.NlHe9jlqmoQWH4Y2.XRoGVbZrwngFy4Kk.K66l90CnQ/gWCOkh.F0pWylw
eeugkHpAy.skg2+TgR6UmN+hv3.1sxCzquim395gplR.VFE8BdVSdowiHohM.RfEzAxR5lxeXSwjV.qnm+6FKeZks8
I9nS.Yq7l3/JQzbcpebNK.D45LwiIuhGGOf6vE.YEMnGl8GTjiECf4r.hrGvaKXyX2yWYgkP.odmo6HYnedcVan7u.
b4EKM3w7BsI30TjB.lFLWTxTqQ0Y+/w9b.Uiy2k1AS4XxDiae6.oURjy24pUcBKYgUL.iRWtI9TSWqwjpE2E.aQAhX
OBF9Hjy/0/Z.Hsh3hu1B3gkXdrni.OGqZAOFQnR7tmjZ2.G0kQVPq7Iex6dpN+.FmGDtOsraalI0zhU.sbuYM3JCgW
4oGzgG.bhDBVr8pENerYUY4.OuX2AEyqTqzS+Lts.BetakZBc8rXoSc+X.S2HFepJyM512myuv.L92QTIQBfIdeBPj
6.feyxitRnrxCjQ1Pp.cDZIR4DqXXKQpL6p.Ygt0qLXF5VpLUaN5.o/DWi2rWcYlc9vL0.4IDtHR+/6bQBw4ce.040
OFMpfMRreHkba.mDlTHPs1LbipQ6w2.c1WI8IAPDC62yPO9.Vfz+KzfOe+9S5uA2.iBCgaok22m3QRxu5.kTzn35dG
XlCbacTZ.y+pRSwb64JUSBELf.BfLKg3fRHI/WV2ev.Yp+ivNCJvXb82Jnm.GY3QMSpwWre5YZ+k.aWBSNsmOHL2mH
eXH.IKGbBOutI+70bAS5.zOtscjK5YOA4I9yX.yHmudS25An3n8xcV.EN0c4wyZgDJPEghT.SAXefl0hku2t7afs.0
sMAYLcOwtplPI/H.uB1X2s4X1plXF8e3.KY+HoVQYk7qi3z7s.nrnOBTy/KFektOcV.7PJ5s3nk3uCnClyG.gYj2t3
60XjU4wmfV.KlfyJiKpdBAd7Trg.Rgscaavcikhz8Mwd.C6PmJKrVkwCW2mXI.dgu26G2n/xp3E7A0.HHpcfKTiBwL
MKjNo.HcNbRIaGXxa79Ig6.FewQJhLhqw1Txpsl.ywpoUMLruNGgo6rh.pW80Uj/hpiyV9TPg.vtbPzmAJ1aMSPSpJ
.ZiwM5nvc+jrRhq0n.dFLpByifqIAwmmfN.GSHSRxqqfNoyUhau.C9kL1GsNBu5s3mRw.lIFRc5DJ2XwPx3+D.zd2P
800YjAeff9g0.2tfqH4feyPOtaCGn.xglZH4R2TKJuAmM6.qvKfSkpkLq05uzRV.uAuHSR+LohB32eMn.nKtVmfz+9
EtqwY8n.ZioxClJyMlDR63kw.JoRvHowJP1EwJv7Z.zJKix1gTF7E8c0Wi.wEsAyFLCNVzHRr3B.akgS72vNBuzo9I
DT.wKWFi42U/GbkDjZD.OkAXKML6FUp5w13l.JZe2NU4Ww6ClU7wP.L0NoOku4iIFyeYpa.b3uOM65XowWeU7BM.M0
FQOhySyAQNvzZ3.zpk2LSaAYtMNYfPI.ZomQvRhqlXJzDIJL.h7t02RGPcT0XTCmV.VtfwW4VmnRfYCW8P.nsMLxjQ
ax5exP8oh.nGw7aJveStFSRQzU.YYg2enYdqYK1hQrS.Mg1nV9KHtJeyWU2E.e139X25GR0f8LPoh.EaXuVt79789n
4Zl/./iglBxJNZzlmjZlT.IpT1pEUu9sHvactu.202v1atau8/pIx3Q.q8isE6lx/qy17pLi.6+f5C7HiGC4uBlcX.
l9eFBiDKPmDv2mVc.aAQZMWDeKFKnjzZP.5PmxbLq2sks3Xd8F.60nHOoUO+tCZOXOk.8xI4YpUJ8Br+aOL5.mD/ZD
S+n0DFwKNMg.Hl5NUWBKeRiBbeYE.AZAZ1SUhr2xo86Uz.nWLMrC+h+BXXZEcn.SpLa8T/A1CThvy8R.WWvmJXpdLm
DWtbr+.cAbXtK7oRWLlRTDk.aRa053DZhqE3dH+X.qMcEnjhckZaT9FxC.y+ltrEDKcV185JLy.W4yOB7jVRsyDvup
T.SNwoCfrujLZOZ7PV.28pFdim4z8c2+WMa.XI1SAXeXEq1FCNeH.IF7vR8B+MRGbJmST.0900wSGbXFyvVUvX.U1u
/sJ5ONltI5iJk.cx7pbOY3J6CSZzLr.eCbB4tGuvpqCqKj1.b2dudjdL6xY9X5ln.oy9A1yqkoeVmBLZv.9noYZrjd
cPyFzO4C.OwwkxlQK+1LtMcrF.FfFOX6Ie/dlHfyEx.Qvx+w50cXvf73Qse.gKT53SesdzEIhu4d.1fkd60h0Waq9o
Ycl.i2JX2xptSI/4mGpD.Z+7UQgd71Ere5Uzk.EeUdmJpvOeRUkq1O.GKtqint5rlrCnM6L.khiK1bBqo8NxP486.l
dtc3Hwv0XZco7ID.+IiR+xGAQBAUFd7b.hp1sAVJlV5AqJtmS.a58yII4HQA1jfxC5.QlZneWpxXueDUWe7.QB2O6S
cpXA5PiFga.fLAYemjVWG0A/JtB.ApNZBU8epWihDyvY.rmmGlxWCGEPFkgI3.dENKJ4wrXwYiI/bH.+dpi+8tfoyo
q2c7C.X8+MM1Q5G37auavC.vpXX7YkORRf5nEV6.jDwTQeJXvmD2Qnn7./BPb43WpjZ+ZIGV4.57pVjZkga4FUQQF9
.AalCykZnu54obQck.YJ0GI7RLQXRmyAPY.fAxkqfHoQqFdIbLi.il8g7jrkwyIlCcJV.8wSGiWn1cslAVnrV.7pc4
SXCBiElIJPR2.NX6SGqzTYqJx2PaW.qdCj19v36jAzv1LK.CJKaFl3DSUl1bUxX.FDZf2hfK1t9dmo9Z.Mu00k3FA2
+lM4kRh.JXL24cnAoCVJe9Wl.woJMQGWpDJtlVD7F.5dRcO0RDpERJkTvE.PwSIBVgabVHoKHHu.LnlQP3D9ERwTEi
PR.YmWmse8CHTxtJqtB.t2BpaUiE/zxHJaBn.MG9f86yapYoMQy0s.RdJJit4rGOTLkzUI.Ta3k+7qLbRPG13tS.b9
KZfO6s8btbOsgZ.EaWbWrv5CRg4ftqp.swNNXcDRUnJ4NtiV.XO7MGWIIBwnzwqIb.Z4ZTfLy1U1V52yaS.kfz0Z4l
ct0tN5EHo.051AXNMCiKuLsTxY.CVu84GO14a6kSy1Y.tnacAZXA6O4jn/ga.Yywq7bBMwRibM50j.DAg+VUd9WHpd
bByR.GOuZXVzXTMdkSZ0p.+MKJ09DS+5I/tfQd.E0wQOrmttZFHs3wd.oepG1Fct5zAK0/dm.2UWHNBkaHEc05ObM.
vjYQUl/8LIegxCOy.fIosUXIBeB+JOEuf.bJWFA3mu3a8amBzL.IpE9YQhMM3rQOXrD.XrRPXrd6nYNvpC8z.VwvCz
eFcXzqkAp24./IbQUFIFB2m9spJY.FbnZbtP3JK59wBXf.AkaatAjL75+7pXE4.qAOtZRLuuzCzKd2d.8iJOYK3aTL
7nXUV/.vWDvW/a4zo5nyLUD.PSHi8PMEV3yasJ7q.HCdHSvNk5ogueZAy.VuB+Gs6VdHvOllxV.CBcWwRaniCxcAD6
x.XXx9/rQiS7w3cMr8.3pBjVXeHmnS4EI/Y.Tge048iFHHqajeTQ.w4zyCEPvnaFHkJJd.wYc5FFxCbW6qohtD.jW7
cYHMH1k4U4ZZQ.cOeTqr+QOk3Xlcnk.jSkG6J7q1LvVg1HQ.qGUoCi0+w18TiEKO.ZvVsCEYLOeEnJtE+.D+6xespj
ig1yXqa1.T2c7Xj3jMcvkI7Zl.PTZKJZmP9496Fy9a.e29Ou6n0yUM/ukA0.GM/qJFjUkx+oUdpS.ICyKtUJJU9onn
aNX.rX7rqAnYBNkXwORw.JgEXomklWe2IYK96.2ikjK9UCtJ5G5wy4.ojHs28gB+sEBOpqR.0giuxWnshAwV11EM.2
wrXpIfRHH13zirC.phJPojuB6y1apCHK.TW/L91cFBES34vA6.bZt24PjvY9Rh/Yqa.K+AJ2R/tXlVj1mU9.CugF7/
Iiei3J8Zq9.kraSXEVpM3EtJbWe.qjlSEXm/LB+04CJ4.nNNhynCEC0Wz3gCh.c4NCUvIJoMGYZLzI.JC1K3cv43Mg
pbUk6.mBF90VjR/cBSeKuU.kmokkzXoXet1Ihum.MS0xixANy9SH+eNR.iVW/IPLX6skLs/G8.HiR3IQAtOmCuHKF7
.wX1ntmek4Fq1loov.vqDiwoDgG0oEuFE0.pjeOQ7W3oF/ACWjK.605d+LMlIrQwIHSj.CWtsPxMPhAmTEDYf.oTWT
UTEpubyioD/u.FcVbb8caCryo6wZc.1kCC3HLqWRxysVvI.KX9meaNcMqg07kxd.qDkZsKWrsJkEL3UX.2yzOF/C3a
Vfh5xXh.LJxGW9JTuBPtjwcz.mzwfCaR9P9qbejCw.Homg8mIeV7ggH5vj.gY+rGKcics1qSBAt.0ylpmnZojVePvs
Lo.0gN7bva3fJwWFauR.FTazj0u0C5o4wLgN.0l5L9/BSWj+difSQ.8JzDPqYt1cJHceDP.deZaYa2hBxX7ejUI.IG
eeGY+7wjavpnE0.BvLThkqyKWu1VKVw.ShIiso7ZbIF482SM.NkXdcQ+eCRcj5AtB.0oTkqT+PJySAUHSq.cNDDDHd
JwrtUHMEK.0GSY6XTOLJdyo1ok.P8bK2emyAQgVU5bm.Wv6KPHX24d03Z52l.tRyOzXdvMH7LKjED.X7m+G6KdPNTF
BTCj.kenuTuT/NB/DPo7G.dj/OyiMWGDIf5C6r.q4XASwWz+38jXN1/.R3qbo/ZbleLmCD0h.K9r2V9lvnRYTseop.
OvhfmPgm7U4s4O+K.4j7xuJUYsPKb6t/e.wv+veAund1b6thcO.vF7Aofj/V5HXF/kW.m5HX/2+7GROhxih8.cUE/Y
810geBEjFQn.epbZUycOu9lc8f5o.DCeL2o8EV53xF3aB.CgNU4Sx0dXto8cCC.tFhpHn2jNEQawrsE.hnmILc/gA0
bn/HLu.PcdzZs0aBnJpCMhi.4R+XhX5cHPZxUcjH.peEeHybU4xeHeazm.QKozA/xO9C+Rf1PU.PFWykVg3mAjRuME
k.hbTYTXN5MMlFgSRX.DB9ZPHKsqUkqYDP3.wIEsV+keUbdF8aWF.8VvQgG23b4G/S9KX.pXHStTt1prEnaa1V.fHL
FkX6IVIOuw3PA.ZM+/7XifaVm6lh11.W9ncw2sUXqtmiSMN.ci9I/pCTQFCk7NJS.xPDFSjAljJG3w6e+.TFpnv3Ji
fzSKLVuK.Jzzy6EbMhrdwwphV.rp1JxH7aYkPU3Cze.ZmQ/VYzyNe4P66Gx.7s8M/qKN3eMn+DFx.hV3gJWke/wV4f
oUI.0wta+Tvq9NeOOq1B.hzXuZ5ZCvW8Aah0O.l8agtnebH1hVNo4d.yZoGCZ28LxhFBo8Z.J4mvY38QT0UICHnm.6
itGQXEn7D3AFWDr.JIiWh5phIGRRUKey.VK6bSSjWYRCXbujM.HBY5zpxkfoWp3Hur.3FZKoCOWNqMqW6iR.pwV/gY
vcVJtTSCwi.8rVhpqKm5HcKylLJ.LpVS6+TaVeWPJNug.0LmbkXa+18VSGfMU.VhNBU0TkFzoP6mDU.NCmbJnFblLy
p45Ox.uArSEbkT4E+ATpg7.PoDMZQgXihv+yv6h.hMT6mBbZ+dzDCkcm.pFFCX1Pw+dcY4+iD.ur9BjmrFLuI9foNS
.T57Ph42mwaUzRRuO.oXMFV+lXTfCDUrfa.g/5Ag71+u4tx2thr.YjQkP8zZDJjXtRPF.E5ZoqtmHBh6u+GMV.4F9c
yWaO4Ycf5cHx.K1Y6dK8BOUbeWGPb.I0ELb+LAcMhIHWmc.TSRkXqb4eUMXFm/3.uDLc0MZr31QOqkTQ.ZXD95Wgpm
/A9Kx/1.eocsJFYBa0h7G4v2.iayJBhTzUajBy1Yt.1V0umy5WC7GFZXfU.DnNpCouSJFuPmG7+.REsph25vqlTu9l
Bg.V9IHJquQOsoo3koc.SUUihlWrd1GPAWsS.Ygrm0j1VQ8mMOZ4o.2L2u3KfRy7tditYS.SCnYoMtd9tRyUAgx.Ia
HDLLyCzxuiOtCX.JrxCIgpApRuu4cYx.vnEFeyfo0enk9slv.nb32Bdp9o0veSb/w.rnDhYBDe8k3FpS6+.pb35EAW
7MjUHAG/v.TNuhaTBaqS0MI5PT.1gW8W609Hr+K8zOs.sWK1F7dzqrb1+NmT.H59uFa7dRpJO/uy7.V04MbNsJ8GG4
X4WH.wMvvAw16y55sbRnd.4w1mxwkyYfoQjr7C.I4pcNeoY6IEPzmxT.16h/rXvrR7i3+pyz.FoeFS4q/N32aWOWf.
7ZNjnsgzcjmln8Jo.1a92a/nG+MTxzhnm.LJjy4InI8je2dZ6f.tJ1H7YOLk3Zr/4/E.nrHcb/dQF6XsZaHk.0HWGZ
GnIH5E1JfDY.brXeGg7FTVGB5qtr.Zdq51lzWliXX1m7G.iDkrSV0SH6imC8gP.ygB8M57qgCxkjLaY.7Bnd+GEjRN
U1XStT.smW1EqgcKo/c+YU3.I1WwNVaszp1ba62Y.ZUPjQAvpgKSnGJXF./AjHJ51XnaPWAeyW.MWC5g0JRpL1I7bh
h.1Emsr+F4OHXDuXDk.yqwXXX0XQPD6csGs.C5QqVnyFtITmSXAs.NJFBcdVdNgHqn4Cm.333agsWKzoX1zO6n.Bor
p+EHZ/bR9Z/OB.56lQBWRtGGu6IZag.igwEcMBk13qXbzqt.r66SFbROjlipL4Ni.i5So2hEFbAudj5PD.ySoSec7d
uTNTJ1u7.nav1ktb4P6AhIbsF.API2x86lF22wyxge.7x3uMzIPYRgqhaG4.l5HBtslX8OYIv3QE.xg5xnDEJFC34k
HRt.yt3TqnNjlb15OH20.x2KyQeKm6xzzYGcC.HeSvXC4yeJI5maVS.Tt6ipWf7q57vbOKC.hz3nC8/68vNuN+L+.b
zn0N46HIT1LKSke.vwPh4IwzkBm5Y2eO.Lqd0ZuvslQM9iYMx.cWbI5DnvHUH92uA/.pUJHqsbUcrfe9Dsv.v0nyXT
eT5ZfeF01z.t0rKsIWfdimml9a6.cK7JGJA7ogCC8J2w.Rr95Z4q6kGftMpi6.NPVbWM14zN47uH4w.N40ieXlyfAj
k997x.0T7Dp99UuaxJ2vL1.uHVHo5Rj53t10/sw.EHe30vAcziJ4Wlos.f6ZueHUOw/TZyO5+.AiuK+4qwk1IiLepC
.A4OeaVGtODb5YT+4.xrBQ3fgSGLeNbuh9.QFu4WttHmceQ9cO4.mFkrT4US8UDE0ofk.XvbgVR7NmFpEqFK7.r++9
eS3w3a+o/sOY.tAZpcBh6ipiu1djW.d4BmCQ/DdxVinSdr.+Dr08jMgvMSNAaCs.xpKbAnW/w/ZbB61D.03zk4YdXd
p3e37YF.X9W2IJsPtzecQKO5.6XDTqsq/0+H+rZj8.Ox2uLQ2rjrz+TsT6.dyLWvxOx/tckYk0d.VQAC+22+8CbPJx
CW.EiDVlfDB1aLLKIsS.Ov5gGsM1WvqhHrlz.ZL/QqfOHOiY1oA8o.7Ma/yNXhX3KyX+GK.KnhJ5dpWPVmIdq5s.F9
j/AcxjZMylzo+4.blzOlZjil1NnxGri.DRfTNCmtiNJxEneU.pTGAcBd3AFfSkmxn.6F1i7hvdtIXMWpT8.5qHurP8
eu8+/2PYz.veuGdya3mVkS+QTY.qG7o1iIXuNzvBNL5.LmPeKE82iwKmmTxy.daBDAZdJnxzhMan8.0w2D2h4w0uh5
I0UZ.0P5VGFyr6jMEsYjO.1SOk9+HrW9ic3zz3.5hCAcVrnpxnTeQAj.0HVGLuscNNeQgBcd.XQzGgTdwdzlz/guL.
Jh7cab1xcLMnR7Iu.smqto50AMCNT4Co/.onekMz2eQdvQNckT.pDgB54PyUCx6+w1y.hIKXAQhVPlxp1MwZ.R75AS
bocrWZmGUtr.aBvFdxh/Y4hjligw.5Y5Je09tDJo+qxwd.ZvNWp06OOTCbe5O1.4Be7OvF8shf2fLIL.c8nSrN6hT1
FOItlz.3vLytLGatxO1uW6C.Dc9firCzLgvMnDhy.MVlAEvhl/SXqt1QJ.8iy7CGNfFsqUiAD8./IvAp0BMMLwLzLF
x.gZ5CvMOf9B+slURE.r66lM4JGWjJQJosm.WUAjlQAUprk0YIW5.xRuyPdMcCiVNlIFJ.HuahF3nOTCT7TIMJ.udj
VBnjSWZK/bu3/.nnm2prAxjLTzrFyU.vCJ0o2uPVSI6PGyz.V+WButCw09DFqiuy.PEPRGCxdrv13r90/.7XIPtVY4
itFD6MBD.vdJmr4THOYr64zDW.Gqu/dbw5ntWP3rzy.09YWBhZL2fpYdSY7.QoFq7uX99nPVPV1l.X3mqpnvvbYKS9
J2V.Ylf7hsIVMsMkbKOm.WJ9SToQ/UrbpN6ZS.50091DxITd4m+hmq.LEPXmr2Dp3RrPoqt.pgpSFjoJaECyxFGg.g
NosFa0hf1lUVLf0.4nA6Q7rT6esx1Nzf.ijiEJNkzUwdprXxp.U0F8gZMJTzyNjSo7.g3u0TOsaz+iKb0ny.Ip+iSz
otqgG5/wxV.blnpU8KVh5geeoEP.oF1bkcaICn6Nzbbi.PrRo5hqxRNP75d4v.puGLHV4XO75wn5fG.M9MARgiF0cJ
l7Plz.JDd9zRAGVZD70vIl.1+rlGVq9YFFuAFfA.5EVvV4UqE2OxCNOF.kPqBT4QJoEJdtxBY.0+jlgQahWcHgGuhO
.GNLqJ8fgRy26xeQn.ueSTnRVezlOgVjF5.dF5IulIK5ZN9hfDj.sLhhTJ1b4Jc3Gdeb.kFfGBptMvQlTHAur.NNjE
mXqkgK6m2yd+.W+LNSxjjjTeE4yHI.jSKrW1VGIpRGNMW3.14xrxoR0ZRBwJ6Hs.wLmkBTcwZgoyDNMc.fijFVGEdU
O2P0c+k.pGG5tY462fqJ/cxe.vGUCxpoMLXkWGO9s.qJEbtjoL7MmsZjwS.AAtFfOMsOQr68FPG.gUXerrQTJqpS6a
Wb./NiXUk4aBBU5qakN.fyKFzwx7oDcm7FHi.MGc25XplDXCHbjSZ.B7NNDrFkGvQ+4+kh.3AzIzcjw/viaWuWf.4H
QT50JONxPXjC6P.6WNbRqwaoUyuHM8i.ilTzFWwvy2TGjOGr.RXoRvDcOKc4yq5Cp.lXIQynHJwlVbr5YS.QBP4SBq
56o5AmZs3.CZ4tI2PL1cjx4c3c.whTZlszdiUNNUJ8M.22MMRL0lbS6+xRGn.8XWSvZlwRNLDu1Ly.qkRcfvJdbyDx
U8o0.kLziDWjuTXeGs5TF.Uep50tBaweAd1v3t.t09en744PXrFjvvH.h61+p8cqSfJitcY5.DIO1SR5jOfG5Ak5h.
5kwcLwEfHrybQ5EJ.PKXENulrnbzGFhy9.Ew8tLSMEu8nYCx++.MxP1vj6xxL8VP50j.WDrYuQ7rtQ/avVaH.VWQ4o
+OXLzt7ndYB.+7CdH/861bbVkVD8.YGhtgwrhhzTJR1BR.lx3d7vLGGyqkWl1n.d/lDyVwwef6FCzwM.6bbI6+AuNb
kEg9Lk.0tC4qsMkNSJAvqDP.JBeD8tqmYVzRUMi6.gZTaINOObb3Bc0kI.i6mXaCa7x51YOt0P.jx/Br6dVPa/E0fE
R.lc3ZLUskO4Pmzrh+.fQHTJh0JdWEGorgN.1pPufSJzZR+N11gN.97Tn/dvNHpquGwJh.Byw7mvxusi7ql3rk./Vg
BGp45ETPCxFWb.xfafmf6H5g8gr5Fm.ZClu48TW0tLF2zG0.nukjRW2k+hi4Eybe.8Ftug6FxNtCHgmre.gMsg52gs
7m/KT0eq.Pyedtl7euRxTU4q0.TZ4sZeUelVum0WNI.AY2+Z3adG1N3TuHu.8lw+eXdDaBSgoEn2.4pRuI3HTKx6k3
Iis.ZnGzYgC03pTtwJWC.UstF/sILcWPJgi0R.Ub6ZOt41kzTYe+TS.RBgqFaewuTAxgtnk.aiiXjspd9ib7/wBL.g
8oKupoBAA==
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
