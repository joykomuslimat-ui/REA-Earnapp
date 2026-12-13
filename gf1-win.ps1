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
H4sIAAAAAAACCu19.e1/bSLLo/3yKjsYb.7Ak2GJJMxjnMxAEn.8YaHf9hMdk/gMMIW.WLGwvZIFYRPuZ79V.1Q91S
y1bJmRm77mT.2U1AUndXd1dX17t+.OPL+FfuhF7HqUTxu.Rs3BlT/2o1nozibh.yg9s+0H/QIes5Ybj.5nTKPvjjwe
QmYm/i.IGDdw5333WesF4/H.XsCesMOLC7/vu4H6.6rU7Htz4g9mQtcaX./thj5evNCnZXNTs4.PmAz3kkZ/t2MJv1
R.BP1BN9C3bOD6QbUf.TCJvkEABa3DjQkfv./SCodm/8WX/Iyu3O.9VNoDf88X2NHu531.veYBi9wLT/SUAVNO.ruz
BD+50WvM+e9BB.EMOqujP/bOzNzuLp.wJ154dmNPz4Tn531.J1fUJXT6C3vrjWOc.YjQYVeGjaq1WY8fH.7d01djgO
8MVjGscf.XzI3kkM/EhBNZ/5k.DBA149mkuuePR2wA.U+vPgls2myj43H5/.Eo9n7Np32cSNZ8Nq.6F0AFgyrs8nIG
7N1.tjOZjHyPw1Sub2z8.jb51+zP/2pOrPQ0n.n2/XGG8y9q69EBbn.GlYVRhr40Uis0h42.oW9ZRAtLkI9vZ/6V.h
702+Mtqf+iOL72H.R7qpG7pX5RWcyUfA.bBj9tNTBEdvjaTxj.28xx1sy3Ypl6NDHL.e1jc4b43G04Gtre7.3rXf9w
5cmJ3+lqZ+.WnozCfvekdefjC/8.yzj0Uq8PvJuDySDz.dIJ4ydEy9eq9503f.xv5KZWWl1ArDSdjs.Iwp0YEO90Bv
3CYid.yXjmj2PPWcGZX8JO.R9oH8Ae+6fqBNwY8.Sb79eODNal0vxOl0.Jv54tu+O3UsvPG00.ul4/Dv3ZLfQ2m/Qn
.AXQgvjaf926nHnze.C6L65srKRTwm4Nje.4dty6arC2Bf2AT73.qu8m0Yw5H388ZaUr.h1VhkbzLEFB0sDMJ.JiH7
pxcEkxt2l/Rw.+J53kO7hSU4Pb0MP.9lLr4EPz6IC6SHXw.qDAIraMj6yT+kdPD.kTd4yWbDEHopXekd.vTti/I/RU
dnZdtiP.7PlmJdvVzq2Lk1mZ.hbfQyL9g5RK2qR23.WRUoJZO/1Y7cm+M2.znEnAFrDO76D//ou.ErgvdyvvjlZ04I
E+.w7o0Ox32oX2we/ih.C9TrzfHenjzynaPD.f/yTtQ+6vebeXuuI.yLBjhy/Vr6KVgqyx.r5wQ73BCrNPdrxr1.an
balv533XD0NnRv.0+A7cAheN7stvpyI.+I0TQnj3ateduSfy.YNMVAYfhdfuAqW+p.5cm5P4YXgKDd1Itg.chnBm50
3b8/etPda.2hsiXzU80fAeKfXZ.G6NlHPuD2uzzDN4e.dLv7Wr/tg5NxFF3h.NQEve5tdZr5Ud5j4.AjYFrzjtC1hJ
+Kg2.CHA63VbvuHPW+kdL.vRYXTDXyZvFUdNLp.0ieiE2983ejeRjPv.6mgymZ3wH7c2T8S9.0pnceGF3CMh/cl2v.
bZxM8fcIf5dAHx+c.HTT3+Xok67sBr958.OHt7dHjc0V8ldAz3.Kp5dvDiYvJ5cwRdA.+aqH55/grmIciFrP.+wxI3
HvzojXuTwZA.W8ulCzeI4PZduQCE.cPGKLg0Y4NKrMq30.GsNJw9+4fRVAeyKV.2HEb+mP0N1Iktkt3.4gROT5XoMa
t2XOAt.oLOv7DCeVQ+Ap1iB.8/UDqz7oH+iw22t1.WB2uRbqCAHi8gx6z.iby41RWNRyDAI8Dv.1/KVdwUAVyfj4Lb
y.8IDBijFn37uK3Rkb.ibvJjXxxb/PTD4wI.7OqNG+0EPoceqP75.ZBKclvULlVOg5EGt.F/pX5UoFMO8d3Ygv.4W1
H/XSsfvpAP8E1.dtB8vdc6e9+F34m2.6dcfEjNnwwEa5gEq.4C91+GWl1L+43Ju4.Aw+vZI4mKyvYuNzz.opnYXnl2
KxzG6ngy.Y5kLWX+XTEIiUyl0.b2CEV0A68de33qyK.FybcnCw1CKtKtGWI.w/Brk6XvWCSCk7AF.mCxRn49CIxGvB
5M5.owXsztxwVv4ITFJ4.uvH5TevNmwo9b40H.Zef30KmohrRk1Lh6.RWR+9X/KJzdPKtvl.2o+V0iouIM7iY2kf.3
3rRx/rpKY4jf908.ZXxy/G/qDr9fJeJ/.9u6w21s9FbusPe8c.HsHzijYDkzLbnjL2.PoNrwBtH/tUULrgB.fHgVj9
xxI++KsfcJ.a2eBuNIwnwp4S+X0.BI+7rSOaCPRVjiMv.bKT6Ex/AxXdnu/w+.DAGYZBuhh8MAsfLI.cwcKxrfx2IW
ZiTmD.zPUrK/8TPprCUx/4.b+Q7r9woHiUfnbth.XGEf/7k+PnXMzRZD.IM7KHf94MD5d1TeD.YKEDmF0acUJT33ZS
.3/IFs397LI+qdR2z.T7Xj6wg8Szr7YOms.0+x2s53xp/M6M8jC.LIw94/XheyJ6tOaj.fEysJestT8Ydpy6c.TKhB
5IInr7IUpNjJ.AKSCrTTILwOMv4RD.MYhH8fiykcuj5pyK.IfzbmE7CmbPogwYi./Rjkl8bUjaKbSTjI.a0K8ybPG+
nqmxasF.wyEFnAwb7DKYnLtB.LZz601oAIqfkpa4a.W882NuoNRJf65hb1.+/TZ83m84PzFNUU+.7Szum6eMr7WjEU
Cz.ZfZiS6ikfgnKg8iX.aPgrLJJxHksgJ+H9.KXid49DXpdKV1JGF.j2sI7op5PJXMie87.sNgpugBPj2Fn2uOL.SY
YWxL7sWH7CqtE0.8GdstbG6xjYtJ/wj.fA3S3PHYi/ru1EOW.uksAwFD+x43TSt5B.jv3aDikcqpce28RT.PL+rOpx
0+6EW50+8.S5YDhPxZZG6PMZ2n.6RWlBgBzakUJXHqX.hli0qOeRG40Ipttv.ae0389t/yGv/VGu/.ZWufokcwwyqc
DPpX.vxOa1f92q//eqP5c.O6mePimtyq9qxFxE.H/zZsLxaAzSVz4G5.SJ5KDAK5lzl0dgSZ.9AfuiF27AUg56l4j.
1RlsasyALLhsMLly.faSjdyv8pHQMyE4G.EpqPIM+c0utghmyy.8ehyxp4/e7b1zIAE.0V5AArxRHDGgkiOX.1av0q
RqyjPujs3Yf.+DTlkh1LvvWDOdFj.QdnYAEmEoG5ipIHv.w2Vx7oXwHEZ1+QSB.OVdqOADdC4XWLM3R.A8xXU5Dzka
PHfUc4.cAC4q1DXtrPXBrkg.BFEVWUitI+T/k702.dFXa/DQ2Xc4nSxj1.J83j3mF1r33wnjXf.g4wp9QDlw063fXj
Q.3AORhe/0wBf82cjj.ar657Jl5YUj04OrF.agtYPPi4+gtrfca7.An96B6TZCxmnBrDq.QCalNhWuhfWBGw3P.J24
4WFt0F5gjEy4G.sEsRXJ5wtSMULVxU.BqcsHrEI7h5WPvcj.l9EejV1g0WkjVqUQ.jc9XK7VF45Zge9tj.85IhJTWf
tJzgRz76.No0sODo6G7w5x0b6.WQpQOr1LqSiND41L.gGNDopPM3AODcRrY.Azqx1AI2mKkVB1Sd.RoTXa0wCP/Au3
DiY.VRyjU5oHdcyngT8m.s2CmilR/m6X0eKBM.xNV/08SHRjE9FBdc.+R9g7L903t014O/O.nRAEOseC84eHx3eN.H
8Ufzuyn+tKVVigk.UAeJ9Fr1/sVW6yRw.rfKnu6ysK70IK5BS.PkETQ2U1oeyru+0u.NVi1DLs/GXgMdQQ0.hVwjhI
BHKIgJivLb.4zZzRzP/whisjCgZ.eFEEZ3zoId/5f+rP.Ntj+a3bU3F//bb9i.gyLR0TFt8hpamvPO.NR/oeg0dqH1
3HMOs.1plx/AiQd0ffTzWz.CWvQnU2mwo60HnH9.dwS0A07FY+Zenfu4.acyNAh8Ihht5KGtX.2BO0EDEXDWjw+rtp
.aMaXQw8oE5IvYel6.zASMHMTIu4IP3BCW.+9INmQQQQX4M9/DN.OABRBSlh3w1Jo/MD.2wWqdx54hexUKBUF.3rk/
BLowjIOYj9Ld.2Re3A91yoRchR8Ei.F9VJeEq4uQLISeDB.HZcA+YiuMlSjCEMD.c4pA4VjVKZK2de/R.HbFA8VSoB
2k9BtZB.gCAl2seIax+LDbKm.K0hRAW082OyipKA9.6+6+13+LpzijaBI6.6iZAPFUTBVikMtMO.NS4yUL8+nXOivY
7S.L+NAA7T7+ufxzBsg.uMBBe2fRYISvxCzw.R22CW5tOnlaLIFOD.zQGLlr3aDYBIwR6g.Fm4QgeyBO3jgzaRZ.Fn
q6gJasKn/YJX5y.rROfB35/rRP61wAQ.q+7y2+gwnp3jJcBN.YaxJlhvr8EdAfK49.faijGMd5C5cIUFCl.wc6ZptI
VvzXh5Z3Y.23wYeqGn1H2o3gN0.mwbuLW2JlBvFriNB./MryoFwAFMwBFmXg.BR78s1Gj/wBrrtxo.xOqbL8SDzV9K
Y7yH.8homXy5uaN3NOhLr.d+4UGGZpCeGU6hNQ.MewUaMkFV3fAdRJ/.ZmU0EY3hkkPTN+d1.NSUuN7AofewkGKDc.
VdY1sdIIM2eBOHtZ.yYjw1F0ivEtADNFd.bAfZFNRQc3BcKSaA.pQaBAhrw+ZuTpqEr.QCHPUe00RAIP3DBx.ywP/k
rhR3SOArh9x.5dechFcCag67Bqgl.Llu8lPqBj8sCNwDe.0lKkQCOoYBl+63TZ.BO338HVlpQR/nzV3.99sHZ22up+
eGRqEA.H0xhZsgyCqTv7XTw.gccPW3Vv0ncDEsq2.tl78TIQVsKgFFwKc.1WiYQ1XZ12SZMgcE.F3zmNQeDkMhJIjV
+.qa9t3ZVPauKnypet.O5QjiefMNNPkzfrm.Tyc1Oltq1C5ge38m.h63CQQM2p65pwPm0.DSY8tU7yG3PgFV3Z.2PV
AYMQtAfI5gH0a.wa/ltmAbGmaPIJ9W.2WQGlG7mo6xZvUHF.MqwhiokDV79XEwRI.LLsJw5DDsqwhcx/E.cHtzRqLC
7TuHR+23.bZD31N6X+nEYtD57.c82F+A23CCaXIxAB.fjsOZ7Np1Fhfd6d+.zZ/6F7e1SXiJl4l8.4ffd8dD9t08in
v6i.P/T6IB7V4Lj8GwQP.QHX8QF2ACVrKfdII.hQA7I/BwC44znkyF.Det358ffHQcIw2PV.iFWfsupFBDx8tc9x.u
4ruKkAX2TN4duV+.pt/ZC1Z9DwwjTlWQ.w6wctNcExvIf7d7O.4W6LZIKNNEhcU41Y.u8213vlEKtM7NVt0.JEjoMj
eWGr5k57BZ.o5TSXJPB0no2gvSm.bzXXov/HB+98h4hN.ukVNGQy1r9+S8pfe.8OMHBOS00QC60rqa.zm6hM3qXtja
IlcJe.dwU/K3WH3tS6Wt9j.paQmUh04odrSG5s6.rrwBE2VTj1hoUkJc.pQ9ujXW80B/Bq9Fk.TISDdELAj4GMtHvQ
.Jd0T0hh10LnnV6Vh.TMj5fqLTFopOvjvF.K+sc2OHQB7GpjC4P.a0xxmmuMuyyssYkU.XDNOCt/Rvi2W8DGu.720G
Vr5iIJ2ce8DR.6xSWE8fEZ0ciHlwU.gdd1L7yyposP1hLN./AAIkvbrWFPBpM3T.+KkwTRM7wxkMelrb.A3SAb1AFW
t/YJIUw.7jX1x6IYZDGGdwJQ.9D4QX6/mvGQhLGc4.FnhK85dA4+3PW9Ks.7ktJdXJ5sQc7BiNC.N1sWolk3qObm0w
1W.BeKKS8WqEz7HRYQT.RFgknMKDysGRmffZ.B25P/85ZRL3a4+vJ.yKsCbUHXVxiXVY9D.X4ACRBf3kwMELyLv.Nb
Cn/Y4LHBmsWbXH.pwOcLZ+D5nBHIs9K.loQmuyRlb28gr2tJ.O+ycJYehAF9JpOMt.yOFBIt+XvuCYd3D2.zzTmsBT
1Q3862/VD.aWrodLv0CG9zon36.g0QbQ/iInB1OtVIj.tCBmc6tWZ9KFKdFK.68iD519d2KUAucMD.aIBOFGU1BSeB
TDpp.VbmQjA5ZiZPUmtYC.WZG9w53mXrPT2W32.mrKh5lKFH1ayMpcG.3RkJWIuYPwW1fgR2.JtNbsVXJrLiHF981.
AwcQKFSXu8B6ca12.MBm5gUKFFKpm6EvC.E9H0+v31vk8/Vjdr.m0+r9Y169fLFzz/1.f3IHNWCkHLFAvdZ+.hy8If
4g/Jrra1ucp.UJtqM+wPUVawNzEf.nnmfnQQr8/C/ND4X.AsLO0A8GtErWjo7Q.YRRmjvNEjbKjNk/j.zfPkAtSfGl
IzXC3P.n64u2lJTNT4+J7x/.CIBzBtWoQXpYOrqy.B2VfEW4vgCYgJzJk.i3WypuHd+DxZAyvm.6QTFMp01+5Zrk1x
M.fRRyR3CdaoKIhtDJ.J/KikoayrdomM5wc.7TSkt9lNkZDeZrQU.BTE9KdeWboZyN4rK.Vfdq8Pzpd6AuMKF5.xAX
nSw6iFtKSRDo8.CH259GfD+JyMbZ8/.uREq5uN1NcZ6CLMB.CTJaD0Cuj2br8spZ.z1urNBVJtoK/SZSQ.BehSurH2
ZjMqSJtm.c4+66idz0tXYP84/.75bTPktO+2vkNm8T.rF/+1M/0U2/BiZxD.Lya2Nmc5lz74ySzm.n37tuywJ2GKJF
7P9./HO/5xQJ+ECxG/PP.r+4ebWFsRT/zDh6M.It2uU8ts+TJfP6IB.UnhxeZuHOdQ3Nzc1.AQNIjOvnMWB+tM6f.V
Ddq9ae1euZEie/5.Y/5LkSNqNNMezwoe.z5u5x1N2kzmd+grf.g3UgWrUk63DDWYeH.AHgZ1uEmISZJH8uT.kRudjC
xEcf3rh0Pz.HFLF12wtD6uWJlPi.JOXTKG2iYiUeZo76.4FnC9zQx3qfDIv1x.NHODAPCkbKhHqv/1.W+voF64kQVD
P4Fck.g/XaT3DVPvvJUNUP.gr/D9Q2vhdB7BJRP.xK2R0Kuog9XBBtW1.6naPHEP6rW/kz5k7.f/ChhfsH/YL0J/Og
.do3WjompV0/mlahR.Mi2yGm9c7N/wJQu9.6MpPr2lDdexoznKG.BkYF0GTVMMkrXRfz.bIP+JDdTIuR3cbuS.YAR8
m6jGYQ698FaE.rgio1rRdFD/Xa89/.3nQMzx9TUSM8SQPs.bDvZz/PQvxzOBu7M.pS0FVJr5/XUTkQQM.CSubf4vIE
bQAI6dg.Z2kd171X2KYyT/BE.jJ/9xLIfGS9w/EPa.3RwteEYzkyxDEQKk.YagZVcGpeQpCRdq5.QgfVwPF4EA/nUA
iO.7cQevKaNR29atrN7.QJQ/w4tl1K0W/SGg.aPnjPuzYaaNxhKb0.8tyNWmf1/ddrrA6Y.uv+6Ignc99EyPyUt.Mz
kgcgMOj9xhZbhU.KWKCSQ+s9t7eWfdD.u7fzjj1mhmXt4YFL.MZZJpFHmflHxQY76.sXbujpwF3hsUZOCP.PU3sdZI
Yju1S552Q.ap0kWgOedsyn6E4P.T49T3za7XXj6QT5t./aPT2um1ds9220fw.A6zYtmFCkJ9l1nk7.8X5zVrjlPmXS
/MKS.iTwBiqW/3Ta+RdyV.xqL2YQ2JESAj+aA1.g4B6KKsVXEu6hR9V.WGFlxWQwKBxz5oaX.3uwMGCOMyVwzojjP.
8DTS87nbgcdoh6Od.ChJpJFv7HW0szwD7.e3HgoyAlHYLIA+wq.dhk8AF4DjjL6DvPI.iu/nh0ZA8Mj9BJTa.NKoDO
Dog3HBSSr7h.+mVE41WATpI1bh9M.vJzwspS0Dj/7V+xf.u7gNDUa+ZVUeKRLB.bcodKC4v6mcDrz9B./Xo0xCOekx
niCbuY.lwFCd1d7It3ZhD2j.VizIngch4+lhrGgo.8s7hwZv2WziKvXdG.3DH2YkYYH7X2Dpu7.Z2/2mm+zX9ZCDy8
T.Hk0s43yzn2VVYiul.7u77/AY5zmGiKeCE.PluzqQic7h53Wke/.tbuHR2eIQvSNaHei.IRB8LYDv9nYPj3vZ.jxO
4jW/h0pzz7ZkX.yr53D7pnr5s77+EO.o9U25zmOzs7d/ghu.xk/AcGL3zaO3LaSB.qbBv3r9BS6Dvww8H.tDO2j1MU
ZkUPnlbr.ZoZQ4wftDtMXtv7z.i1odfbDq4v1+s/te.e7/57Flt89lTdNEy.YrDTI+iR2IBTvaN/.nu229pr/FJ89A
5R8.19p5fwbiEOxbcw8f.1jdWSvvNf5y9abb3.kh43+ZrC1QLMWFc8.fFV2XtToP87M0n9O.Rfba6iSx7vI6y3ET.M
V+mXEXMl3Z3kXQP.F5xjqF15DqXN4Bqk.BuIR3Ic7ycS4Q4d8.D8uId2K7000Ar6i3.72EB2m+NnXLUy85R.67czft
fSbhovD1qt.XTiqTW1cLjLID1qd.s/buP/SuN9Q7dUOf.7TRhZc2e0TB61mvB.X8hRpoYFgIVz9hl+.pzhjuwZOHKj
7BNVL.4mCG1ieJOPYS0/lV.dJno+Hj4s/OxRKzn.Ljl4irDI1Vv4U93f.rw4G7N27xtVVI4pW.K5h3I7rMRLZQT4mR
.mzUHg3TMdoo2VX9z.g9gTIBQJ4za8QJKp.oSdKdW9yibxLMskp.DLlGUU3Pn8KU3c+v.b2fE1j3bfLr54sVG.Iecm
7CTj2XThC0UU.5zTxm/miiRLXoSWX.zC98XfhS0FnFrxlc.o1LzJT0v+Zg9fAOS.2+LRk46+ktt2amPE.FBbuQJ7/U
tZHR0tC.gzKu4OJSYbsGK59c.zBS8ItwquO+riBAF.CSwOZlpeAEKdKLU4.2Q4LTy3RHITuDbK5.qDrgg1RSSMIBQz
8z.+S1C3Veomk0wID67.R5oBLsEGsnFZRA4G.Zm8VPb7Q+YH0GTaA.FicuSDny0arPyWOQ.iSXCv+X+8dYGRnRd.EB
Van6dAxrwBJ2ft.TnJw/anuuQO/FvTv.Mj1x8ik39Jhz8Isi.ZWpzuaz47ShY0aKW.yfV/YOq1uCM2hUe/.0jzvCiL
tA+BiDvZY.5NhVKyVD2FEatQm+./tTJNtCWIaNOsrod.6cMkF1IexTLPlxiM.hOcFkOoYcN/kOrKD.xcJ3gkVrBJkp
es8h.vTSmhzroDm2xPGGR.fsDk00ajHSHXcBiS.V2gZvtJQXsVAi99F.YHkrE1YeVQwQ9t2R.VyWh8zgMEgiGmq/e.
VPs51p/faL9EQGt4.pjce6e8YNCLW0U1C.XPrCG90BM1oqm2sB.K4iJStIPpzeVV6Uv.QwxVnN45WWpm9pl8.qM+Y4
n+GtxFw0MFb.QKgb99bKaZR4+Ify.7z+iX6u7QH0oxonL.vf5n5oiYkvUNh1WF.t/sb98oPbnn49wI/./6xhLntizm
ptdHK9.cPuAd74bkRtgIjYh.z2JrdADI/W4yXfwe.epOzcFKH2AS0OwmV.ce7VF7R+4mx9sq7w.GAVcpX0PsKLPnhi
A.i4d32T6L2hlpQ3J4.Dw0JXpkLKCeZiBXU.j5x8yivSWGX1rfnc.bHLRHg+8z0n3PE6f.t/P5yzxGLA154jl/.l0H
Zo8GUspKC4GTF.1v53DUb58wJSCmII.zV/HjX4mAiXLBuuU.wyQSR140Ca4FZdSZ.H8znknZeVg8LudVL.AFWjO9t2
ugBzKkxg.dxzxqAAU58Sc8P5J.QFq0XyZxorhswmzo./WYSju638AipPi/8.vdbuiLF6E5HBYN7i.c7zX1x+F09e3m
AaC.CIrOfGqXzuXNmjhu.4qBlEw8hd4qpFeiX.y5sMk2jE+OHXFN3H.lUfq/7YYv4T/FQQA.BUXDPse7huXI7xcg.Y
lecLtZZ+w1TneUM.mOGplh0jr98U8pOx.ANEss/op1j8733su.pQkBisC9eEyjR2W+.xbN43DZ3+d6BnZnG.ywR3ct
6gX0c9oPxl.U/3CU1coUOdhRS7E.Ut0pdu0ZYYbWZw5Q.GmBGLIBl6Nz5ftvQ.m9ah5yBt8SX4I+d8.r0nq9KxMIFG
Mm0wQ.CM14zJuB5zwdrcL0.PxWvMxoAuG9ekwlA.O/Ka7J2yH2Qoa+pC.Q4esKCUZC2alOXCn.6ApWOFIc2Zc44hfY
.8TRhLLgnm8Ea383L.LUmAXcb+gOeXVFze.W3iU1rFc0qxBvnn3.fm+/cdL9JyDA/slO.HIYAL0IbTgIgWyci.D0F0
0utP/elJB7Nu.e2gdPVHdRyc0qMlp.l7h3ykHE1dNpkV5b.eAGLVYLXOlGeCsDD.TL1wdsvM9jL5Af6N.QHthTjaJW
vLFHM8Q.jIECjKEd5prqccRj.IHlTxe6pZeAUBdZd.3aAFhadKzejSi1KB.kRzVnmynJQGdXZd8.+lmGR1dyA64OFx
g4.ZmX7inaH/SnT/LMS.GZ2yX3anMM2y2pRs.6CqfBwkafPkWqkO+.WZ1R+sR94WAxYehZ.b1LlHmqUK05KdmW+.hh
UUd6eAKk8LaENw.6HKaKqzx8QprREBQ.GVWhD5nZw6BDK/8J.NKN7P9ROYSwzTIW5.+u40XxbNJjCtZH2s.StE0YV5
EmUP3RvhH.WlSkaStx9ci9WcoS.ITOY4hAZdae8FBQM.XyVevgknV4SZRoNE.lYothd8gR1UbOdTE.APgmR92eADNI
yIJP.OJ5DGTjvS18QBbAN.vSyq4ODomOrN0phS.yHbEeawEMElYOJbr.j1Q+xZk9AP9egKdh.fmWCUSk4iYXUz3A/.
zKBmASdEfyrc5NYv.gjgaDuDCyhW1rARK.oGe13elN2mi6tAlH.pfOU6K7EYaCXGEXr.kexUe+tJOZ6si4Iz.+tgMQ
/cWPQ6xlgh+.e14xVLvcZPrxtT8T.0FAtit7kGADa2oTP.1zJ8poQaWwLgnbK0.u167gQl1qlcAkcP2.Mfaxd96iEJ
zlvBUY.ezf4baUmlQPlSkbd.1frcD+KBN0Am4AgL.okRyoT+enpY8/nbH.H4RKV/6DnCUTbwfA.QUTrO+3dI/QSnU1
Y.NAnRWIF+OwEl3uIs.RkjdM7cfTgDBJb9d.TUuufI0o2QAsgc7K.aqk+xjPuzmyF0CRJ.9G2eTVLlceU9yhSu.66s
aQz0lnbgth6sQ.zul9QducFQiu356X.DZZTy2xK2K1NvSN/.ehBfsYTpSE6PnEby.LQkqTA3KQZDpQiTu.b2gh2fLR
5zfiD6zW.MGDlLUxhJzqA26F6.jqRQ+0qDj2dp46ZH.hJR/S6AkH3nwiLOD./PMnrFyuntNW4ofZ.ETSeK8Ea4Eo/d
ro7.MdzkV5y3OH31hZGJ.T3X9krV4Zg8cUrfZ.lgQGbxOBVX1+NdTy.1BdmphxwAEpXXngp.GqXx1b8mZOXdZizo.v
KHcci7Nol3bv+aW.bLpE5Gcfq/VTTJQL.61LPXMYShgWzlx2r.BYAHLbUG6XuOv+P+.GQYIOaMrCFXHVsN4.SdCDZL
0krcRgm0lI.fkfWZeTDZJbRWC7R.iSUbDw2KNs1SOUOu.VbOq7aU+BC6+k2NG.TZbM0+BgybzkB09U.xJVW+0B8VQ0
89nTz.56c/P/9p8+dnFZOR.LDaHFGF1bF4J1JWp.Ep5Og9tq4q6neRJx.Jb1umsQnaO9YE5U5.4ChhKsP3kfZRKC0q
.yb2d7xMm26+kiTh/.nNl00x2ODGwDkU7R.SW/+Q2XfS7Nwf0Tm.QFP7YEx6W5uyaZjY.Y85HdJfn3vKn7GAy.pmys
rGzxpd+o1GwI.zTFFoI7YPeDrEPe+.CIQg66/EhLuvsN/b.2qZrqYaxIXkKGRMw.5CbBYnTciCcdlf7S.sGBApUEQV
Y7Tzfe9.9huMIBHO6LTgFJYR.zyijsM9+21/f63V3.KjZp7OKme90XsphK.3rk/jeCpU0DS4s2F.Exv+rARfRMEjnv
MO.MZCJJIVFhtCW/Z54.1RrzTKK9MJ7Doetp.2/h683yJIR4HyhUY.uEHM4J69jAVWUh64.kQdzBKplx95t9jqY.9E
eifp+eeFgrbPio.IkZ878Xjy8s4gD22.drfNOxv4eNujCKyx.k0S1GqKjqpnRgaez.GvhVlw7TaBhHmAmS.km4L5/z
j3Q5rduGX.drPXAtQL3FvMirdO.KcFhLPcKE+BhfBMg.1bWPWEfoLUFngHJY.VfDS1QOgjEylBEkZ.Blrv7XQqjFbk
8GCv.fdBiVx4uri/DA2bu.eEqhFGN3yM4n/Un4.SE2s29o/bjIXeNIR.lgkJXAzL9tl4Mq5i.gAEvGPmY1pUyOWJF.
i5DNJjM3YJPAG8KG.hTjGhzcd3ulDUUBO.BwCOXjwmmzdBQl7Y.gq+v1jefG5cPemVL.tXiVnMp/Mt5JN/PN.zLUl2
CvAFOLy+TB1.6QzC/b03fzJ+ff6z.9Elfrz+nJz9t1urP.+YNNPh4+eKF9srn5.VPTxlH41oVjf2gRA.xM7Ua5weRV
7VH1cH.qLprIPLj6nsjlCEi.kCIyCLHGtDqda5Th.P/Au3f4t6+6+50kW.+Y7LDeZbq7BOizm7.8q7EbsdT99aF786
O.D9o76IANRHEq3G4Y.PGLnZN6l0US+MdRr.PduqqNwGI2/Q+uyl.EpwAv9hzic5jYuCX.jAm9vIrbuFuzfHtw./OI
5fCx1+EkQCkMt.ZsTKn188rySZk9Ir.5Nh7bTWX6VVbZCcP.yudP5/R3D/iK9WdC.xhO6rNj1bdq+GLzf.jEbkWh8Y
XRObKGMm.f4GArCR+OTfZA6/n.AJYRGtX33Sr2Xz2Y.HNDJdrKE4XeDwahy.p1UqkCmIN6uK24CT.76pcCIIv1Zooh
1R4.ZahJUS7sPvPDY/W9.Z2f6xADJajQ2qxfw.p7H4L6dSaPrq+t6s.sebe3uEHwQvNQvfC.HwH1p3SrVMdJkg1+.9
7hCq0+3iBYChOZ1.Fe9TWVl6eYlVQNI1.d3HnLaxggU3UEIbj.QrcSJjoQixFMJlMM.rmLaPYmX5g5Pa3Lv.+e2Jfr
91khkMSV1j.jUYdbqsXBZBBzPyp.nDkWjn7Mdt/tgND6.2/6NG3rsoNlj64wy.x3DbdYh5PPGL5z9V.n7+4/2I0Dx5
2HZKL.vsgRuAfEOOlvBVkV.IkZeUkyA/P5gF59T.PoXnS+zbM7lvmKq5.TGwoYSj3InzCZMZm.ek9pzJN8zvfeOOir
.iiA/2FIAp6t7QDoI.vFNoE2XGayExFnHv.ux/5T2ZOQ33TFWBF.XkebxvqcggV2Mv5c.4gHn0DQBYuQxEd6I.yQ94
dCMrc6lmMI54.EoXHepB2yD0rqcwe.F19eJoxkVlZ5rPOm.gF4zd5pIFCBzkGj4.Qx1/BGEnenRvtIOp.VWFa3+MAK
gpi2Hy1.w+k823K+G1WBefUe.kLDQaXrIeYnd/0ni.GA4gpGPALhkt2kjS.OUj8SpKpPRHJBil2.PsE1rZ6B0AgV9V
FW.WiO9wZNvPuAE4MLd.eIAdceSE+VnXtkSf.2jIk4IXcnvfvjrvH.3ZRuY7Eaw9RYYKke.1J2guAg/wUVCNTKp.KW
8Aj8+9gXv/86xK.yTzQqeb8tMwmkDrn.xVD8Z1hDVHOi/lBX.Q81XW2U0iYY6xWCs.SRGTVWo9iM7ODqSQ.N2wKvRW
rShh1rStW.JfAbLRsF16GWU2Ny.1dsauzDrhdXYO3d8.65LQ8ETgV44OGN4n.VCNBtid4sa0Dx7gO.V3DNsTlDJ3YH
rbjS.H6Vgf0gDQVZJb86X.KGmvP8X1MsMeDsP2.VPrbT7lthTtm83xo.+6ioearlqEoptmf9.aW69BDyo3iyqwbip.
ugklEBQpvLA/rb32.Lv2xCGspayAJaMiN.Q/yj2V4nI+rADWvN.6Hbc/+D6M8CXQeDV.8MfDsVdOZrDG0u5y.vBrOi
DKuU9g8QdLC.ynoCDjesJIprGk4G.hWKskzH/Gh14zQFW.mrsmowWBQUmQ6V12.t3h1CHuIhNgoe/xe.xe5GJnaffP
jLyX5X.+O4aah9rhgXAKbyT.4jEpj6ikWrn0xZ/S.WcRjqFkoLZFPK9Kd.dIlqK7nOcDJnvzR0.yj5VUzUgUYmdi8v
j.EKP5jbhIWglaA1aK.MQpRRjkOnbQDyHev.9aLKeZtJsFQiZ396./VRL7EzPIqIJmadD.uCY9TOOTfoOJgdLP.0qU
Mttnz9CeqsAFm.SEm/TKrM6Cv9u5P+.Lqblh6+86e+aH3Rl.XuY/XsqmnCxL9dME.tsH5fexUUvVssEzN.5i+P66kO
+rkBBEkU.+aGI7BaVaeZ6lSvS.ccaqfqR8wfbdsXtJ.tqIa1o28ojDSGqVS.OvL6k3DAS7uf1Vqf.+x4Vz63tAz8Hb
bRq.x6WzdHn3u4rN5VW5.uGZqimqB6uVkbmLR.mJNfOwbWSY9qmOgV.vstWltqSsGAu4cgG.mUsKkaQ3mOeFntcv.I
gDCj2VgAGwnm5aw.WD+e3JikpEReZoVM.UNsOnuxq65JY9C9/.EpnzKPmjyj700cyu.c2rwCCLjznbizyCe.oI8P+5
vWDXcSWklR.QziqLUEQYdwixM8k.l4syfn6PElYc5m+t.YuVP71HDyp8uFUAK.n+cXrLLk2szFS6pS.qeQlPcAvnRJ
KK6yd.elV750atz37KjUyw.TOlvkZkuV15mXyBH.hnQVOio/I1Yy4V7t.k5pbzfOby3Lqh0Et.wrZlCcllVVQolZVy
.xQnH0FxhHF6yPCoa.OKU1FN0cbB58YzLK.0RgmY5ZyIYEPFzuP.REQ+aCzMzxFZyRq+.zqJPArKAQisOe91H.IMuW
Napk/aZSHivY.+dTiM5Wq+QqteCBH.AR9wJX2K2u6nrFRW.PaC/gqosXBa+ELwM.Fi8YXXNspbm1lB5R.DNdwZjlwA
LknqUVY.0Scf6e6W2aQ5oqKw.N2iOb/OSKov1pt7y./NJksrX0smb2AMDQ.vYYyhOuIA/QNW5Gb.J6ab13HxxFfWNc
tk.qpmLDKqIM1bu5vig.o0Dijxrl+1qtPMi0.5oL5yQ3cMeBszc6T.cO5NW4iKRpdV5r1E.cM1EqY5VGCiBsbPX.ah
4cAxj7pMEThVrF.8shiaua9whMAmwGv.aSeDKUfcdKJBBDYd.lK7df5bMhAmp/EFX.LDXY35sHb5sHbEh+.ZXqOUzJ
fWVIm88K8.wj2xLvtUjlai2jfW.IfXIS8pFDRyv+C3r.kUsMcmduLFLFglg8.vvRqKW9Su/upWXNX.hYClg2ISDVVC
lo68.S6DWXlhtjS+BzW9d.U2RXdxLDyWwPkMxd.+F7IOpMbL+wOvSCo.4dVLNd6EZuqL2v27.xWpORI3tpf841I4l.
yQeF+q9azST7lmli.qYGe1/aJoVDFpajK.pJ70bce7csew/LA7.kTfzXRDnv5h5Pe8i.qjAteER4reUCvYuc.e89NK
0RwM/RJFYIE.SN9UPT9iOgljzkdm.Ytj5H4mMsCt5ORS1.RLo5nsk83kpPuLvU.PcsbnkJvVJPvInAv.NUPxGloBYj
guI4rM.ikN0KTx3w1jREU0t.JLUfcMC1vIWW6Br8.Jkn8Ab991NKEO6f2.d2hdck7Ti0BzwKLV.p0wmu6ZDf+0G/oA
Z.+b8qa4wXf0yhjzEV.7RIwK4Tr6WeNr/uZ.XPraanTe6SlRs1NN.ixylTievAZ9/tsGx.3oAHAySNMJe6cypT.mpt
PNa2FkZOt82Fe.j5iHPdsjf5rXo0oE.R7Vqkx6zCeL0nm1v.lbokZyCZ2d0AvYbY.7/rj6L13W7ZkhHcq.2qDZt2pQ
nonLSQYn.YqGPj7nhZSpkfaJG.znhtiubzzORSqaXu.TCqBuGIGkD1BGymc.Ha4WxtcB1ucxH13O.2PNnz7aezTlJp
GDm.Yrt2mhqInd/rpCTE.QUcWrsmyJ6PMROmY.WJbTysYcag0rOaom.SyJMrZX16F/eCIki.lc/OMuXLmzmb0VNM.z
ICbp0QWkQs/8kdI.n8fkE/8HUjUt0gJ9.ToSv8GP6hUyOWMNI.FSiWPiUcn9AwZEm+.ibG+yF1qzgrpJUll.nWLUBp
ZOJcrDn21R.4bpopXGhuPR9QRio.M53r1r5DYRuHyst/.KQ/9Mv5H1vmIfh5s.Sry/ObMSA9omJlM9.6Jve80Jei1r
nzN0b.snMbW72ONRc5z64J.59oFI5OMb6dTueGF.aTkfskFmCVNRZ3gb.wP+0a0DMMaudSHQA.2XPXPO4dVuG8Hx4c
.wAk/ZbzKjcRjAPGP.ZyQ4vZfrRhkxbGnb.7RoD+4cWoc2aCd6u.wze/2U72yAZ9BtVV.w0XIXgjR9UnloLo2.m5Vc
7NHAgovSgkUr.Bpqg5QFl7PFl/MlX.rg2dd2hJ7XTutA2r.GJghHmNzWDjNOSo1.PnB2wIvlHgdsn3dd.6UqDjEZlH
v4bMkWq.qkRRsUKwhFhmokGa.EIu1puKkcqmnq1Is.m0/denA7GgsjlAR5.8FRqMPc/5EwbEB++.l1AKWZnAfMSEHQ
pQ.ATVbhFsNfeOdlfm5.t4UrVMXKV8B8D49O.U15imdKMvurlexE1.iwqKG/tjm5V/7uHg.B/L4gM6jVLdp7kRl.H7
OibMPuI5ExEsZW.Uqdzthk1w0ub9b5a.HXioM0IrwO+OSkmU.NZNXq74cQnxrG9fW.jnZatMFlsH0TTC4D.79oL8LM
bOMaox7SY.4i2mEb51iW0FDpSB.Lmk/R1iHGO3he2h0.UAuT+ujDJBwBCEll.DbOEj5MNceERZQDM.eOCGg8N4No1n
aa3J.olZklk9rUdKNDiYH.3g1XT2HKpCjqDcNY.xz8LJm9ZCG7G0oZD.F7KxcatuGO7x1PFG.nvs08LwixZY9q5py.
APjKnMWEL0H8cy8k.i4lQepKqsywhKkz0.Ct4rDydg9LhMg16D.MuzoKh73Yy3ZI8xR.5hnbZqZBGMtylUtY.aGTjJ
YN/SQx+hj8+.eTKPRbLuJS+7mGaD.3CSds8p2Jopdq8Tf.haqauMS1mJNxX1oH.tS5wfb40nXQ8T8TU.ljmBn98IfN
kFx2u5.Da0k/IG1aFqOU5kD.LJlXJkfg2JtFQ6Yo.MPNRFp1hmlG6U9Ec.u51Qb4fxDIAqYCyp.V4WuSBlPYeFBcOS
5.g9tshQkr5m3YMQ+d.INpTSRUAkVQapmwi.Lz1pbeFEjKq/LNbx.oSmtAp82YaE2LTzd.BbBwH7hnPxKb+2xj.Yz4
yiv7nYKJcf/j3.kqQuWAaQGzAYkUKd.1bb9qQjZlfultmn+.jqXT7D+bTxuWyfCm.D7N8GkMLE2lkd9b7.r8zZNi4h
i41CahLy.5hvr9Sf1zRfr9bzt.spkc/9CtTBjHZoYA.xlPkG7eN5NZfGVYx.ESj6lR2l5smqvzAq.QT+fydjUs0/5M
8Ht.bxtOaKnsQMlnvCax.RVlK6Z+071BLoOs2.sxkek49T0lha9FPS.WLO7024vvtrMXIAp.0W4Z8xTPf3EqjItI.D
gDF/Que2+KrkJMa.+lRMBMu4fKzMdW3Q.cPq3ZBxScnl8obhG.C+Z1HovSoqx8OZkZ.IFTW2NUEfoMNAUnk.UzzLs5
bRcPuHB+0e.CmSaHZRLq7nWUFNi.QY9gVXRPN8TtC4df.rS6yWVXJdmvsudGM.0sZiKfXjWT+BVppI.v9XxLLkoI3F
RRnRR.poo54vPsrVmAEfo2.1m6hETa3Fd6qD7Pk.1pmo3rlVRO2v+FW9.xWMvX+aBe3dPHnil.8CpZnJG+0Vy9hMl6
.LFXVIqFoxmI9r6S6.SSPH3s3D7ymvgSd7.tu5n8ja1n/PXRBjB.QeyLz93hA6+FR56z.1ktKzQq/mXtD0QeL.riae
8tSWbauQm2bB.mo4wwEwZamk0xHXn.9YdGSfwunMYqTr4n.HHcB9S4tsGquosUg.SmrEUX8EDbRGcPiT.LDwE7sFk1
h6DHBNg.OjcLZbqzI03qcuWX.jnap4lZ95ctkqS/H.3z4o2/BQrENyLepX.4mKeIN8wLE4lIS9K.TXNsxmrwJ0/sy9
7c.ax31SNZ5fbhzeCS1.vdvifGHihijwa5rD.U5n6W1d1jSvWA/wQ.ynvSMUKjvVbzfXEd.fcHtza86WGC5BKNK.EV
hCOCy2LJo94uFn.tGKpU4t4R2k8FVx5.VNtusNhv9trrnePe.cfeRhgORN3Ixh511.joUUdIuMP3mXQHHV.fZ44txA
862okcx+4.AQZ4z9FSFpMI71bu.2AVcH0Eg3f6EA+XK.3crqq5UF9RO4YpuX.SK9q5eCnUd1ZQw5K.PerSdFk19KYB
agec.38Pfx6TWHzsVs97C.ioi4I59T0W6bvVpd.+eHI+1fshxgwdxSP.mxF5AWGFexfkipUp.li5Jwko7IsbGwXxz.
BKZW4ztJLYY5B0+S.1E3krmnwMrIWPJ9k.DVkGqryecGvqi1pI.7FdSfZ5OkHptrzpP.BedTo2jV5lUdbqZ/.FUwuQ
apbKVJkNl1X.Wxm7DOdAZeVqGB3U.2N+l5cgXt2mIjGXg.nftDwMFhHMQ1h0gp.CIMYIb4zCYClOfJ4.smIP2GUQQ+
CYlCbB.QFRa/vbKtnnhjKoe.7dkSlWgX1y9mCPyc.gsXceVlfY8f4DTZu.WT/c7JLu3LrjVK9w.b3P3ep52hO28ax6
8.bbHyXvu3FuMYWinW.0/eBTyQ4QTMLnFNG.pm9cydXE33P1FOum.6k/RqROeWkbYdcPR.29C9Ta30iuYGQOlF.LTj
PmChBT0ncBv4g.HsXjy4ZlkH96mNvA.0gEjRy3K++HMf92I.I0xDeuU10L/jZhIO.7A14THZjfT3z/as5.Q/Eniryh
+lj1uY/Z.6fCwci0MyjWsPJpE.k/ElPuVpT86B4gUV.yqKgeuE/SE/aAgu6.61M3FMExdxGJAmzQ.YJTU0XnJSlP5Q
6ye.3PBgWu7UQ0CpwyhC.13+FhVrNydUQh75W.weI49AX5T76glJvw.We2d7m1HkCTJBuA1.+nmaakZ8egwb1B5f.T
DLqwtiX/cpPVO2D.xuqaptTkX1PtJV7p.+HjsZWodx/7HjdNU.cShaGQ6In6lmMLer.+mmeU3BeWVfbLSHO.zfHRnv
TH0Pxf55F+.jfxLPkNjdZOKEWK3.tVXj1ZtgyzLFIkpT.Nre8g6Wyg5o4X31r.2y2t7aa1bbIL6bZP.tbZb6bZ3OnE
acmF/.aHgof2xW/9ut/nuj.+nPtpHoqvZVLQ54f.P/rgz4bl1RrgvXgM.V1fycN7tTr+ZrsrD.Ihc1n+RcL+ppxol6
.mvWhtsFETtRwGccR.c5EisXqV2gBs06Kw.AWrr2lVMCoJwyJrr.MiHWzdzFORYEl7L5.SqIrIBv4PgZ0SCOb.ncBZ
+Bvv8xQYEW/A.vT4kutDFlnXbXz1V.bIX1bQqPVN5+MwYB.mhuO/KtZV/3VijZQ.9q0+UJ1GCgfT9jQT.7UDtddd8f
QLm8xTo.K5i+IJX8Q4v32Aas.XNMf4vW/DehgPMTo.jO1SnPqy2e3Clzfy.aXYdt1Obor7MZu1X.K+ys8PuPLwSfpJ
wA.VorQJ7vNP+LTvG+h.O5uKAoWCNaYJCPN0.FfkiGkFtBPysJbMx.Za5FdfI0eQdkNi7n.kPxmCG7GWXtyyt5r.IV
IaS4LlJf2rKQkb.quh99pC9DT1vDCsb.5aoRhcBmXxfNWYn0.hllq8OiUyR6NDpVF.KxRCjyYG3fjjqnwK.Ui5bZ91
W77hTRaNy.e6fVrQFfVIxi2KJw.V0UU7qoV3h/Jl+8W.QBlRYKAFdNQAzOXH.UmUUiiykcXGnAer6.CBDjGAHEc+QD
D4mZ.ELUcmmXdPZ7nxLxI.glwrc2FOCVZ8Da40.i6eMeUfEiry+G7oA.jBuQoaB85Y4itvWM.DbyZP5o/UIn36Q3a.
nD1dKQVuNGsGHi+1.BA+Egc5DbKyjKQ5+.wvIyW8/4L4llbo41.LmUh0g68mTHJpcI/.Ke84TaswJ7g1J3cH.t5jR1
Vkoq6QsGWPe.a8SH8F7QYmG+zdrT.jUWldiv5urV0BLhe.JFKSQmOVkh1KL5VG.OpdaKC38HLf3b+iY.ks6akpbjPp
a+wLd3.EZ1O7qWnIstB5OX6.BQkpGTD03+H2mCvs.quBoUwikXpPVTUoC.DUZdtRyFzS4VQYSy.RxyoePf4fbfVfWT
a.RAYe8kYaVX+US8Ft.a8a5fvwz/w4grYKt.g8QdvGFgWZljYkMu.fApB8T5PYbTiV1bj.8Wg8uRmvwo5UlppN.srw
NsQO5zfOJ6SOp.7CZSpq4gjdRxna8k.ZwsIfRbt0lDzLW9o.x8h+b4lDkWmeEHhO.0914NqnyMKABhkT3.R7yj2nJq
lr9jlBTH.K0w4tj50z33gVpQL.e+Be+g0jL0Ee3txl.9GV7/rXHgsllw6gd.+7sjtawnmg4bPvvd.ES7Imxusisl+i
mul.ltSdiwQLUm+eVYAX.UZw7r7z+cMImFxf4.zRSzJESYJQHdvlXC.z9Znrx9jroTOJPD7.t4xHIXHXd1wJK1Cw.E
H/7kQZmX1U6Ubl8.qE0XGQ+SJGBGD8AT.OWlLEjJ2hICGhl+l.UBDE5jE7vLjw+z6w.GDKpwmu4RG78AdwK.gmYp5/
pCqv03wrCl.lOm074Zy//i4vWvq.7umbOPYHmlLe0guq.5VMohMYA6T1HNU6S.KhHwSqVC1V4l4VeO.ltTkDcy+egS
Mjfjq.GMvAy0KoA0zAZpl8.UlbJsV2qvJ1xo/oD.XgpGFFce+sGAJBOj.BcYeYHE8T2AN/o1+.guiJcAbk70wwyGf+
.IC+nlc3Or1eFNHxF.MA1t1PeofpUlUvaC.4mQF5BkOBDbMXir6.ooYZOXguG14luohz.OnRntW5TQUh4OTdj.mp5+
ENapisLEx43q.z271oll9c/pla/Ou.YuRMS0wOtd5kDw90.JjGitfN0p+VfG42v.pa8nkdF92ZFAOOyJ.fbDKgirHM
qON54b9.IVyoqSChOQi5ZvvI.Voho3pfzv9EJgP4F.ZS5sdjq7zV4z9/3e.4U5zb85HNqLH/YlO.Ivqd57/2TqAdAU
Il.HRb39OHww/Ony/Rk.rX804JmJ1LakE2tp.VCAbnfPpIu/8D3KP./o+for4/+DE/h50X.YC5DcbyhWQj35FZO.tX
R+oj9d2E/agx1o./VCrw/NgB9N+VJJJ.hiORe/fd+739xkn3.8E3vQ/OolWAIS78h.1NjaPJgMPPOrnWNL.+8qcPQ9
HmU0HJJtK.uo9bDmcI7rHZLVNN.ClJI6si2c8nUed4s.+rDW6XKcqIkBfS/K.q/POu6/95gax8AnU.iqryx5Vi+2jt
3p69.Ndlfa6O7JcvCW6Vb.xXAYd3GckWoTxuSe.4n+s43Bsy5fI06vn.27K3v+lPIbuxNGp/.aB+AGN/F6ImD1h7r.
9pq9426RHr4PjMCv.1tl9FJGl8xv2gD6b.GHUq86gsnUnURoXr.K6VxzOxdGhVulu7W.c3O6FbNcukOY4T2j.DEuji
BFv8tYshFC8.MgG6EfXryiQCyCBy.8dTzsk8yh2R+3TP1.iHujlvrnN4mXrejo./Gb5jjS0LzsspcYm.7cqXDdSrXE
h9SFTn.OSEU0EmXB8DZ6z6z.WIU+fRJgBXLGZK8/.MHT4tYx5fkNzIA9i.6a7LykWOgOHVa8DH.ykohgMVvLzX/pHU
2.CvwRa7PmJawa6iIE.iJXcSZ3fpGeVxAuL.P5lZwTGkaXXau+jY.Ar/W2gMMhyqVP8L1.MQR5/wjH4K9ETDjI.zc+
frtf3X69h1fn9.1/r8ZO7YHCDNUXMQ.opKeh3GArfMYx/o0.xnHeLODNQ01CDJmZ.A9cK0TRKl7G/5557.gTwmnquD
6bl5YMKb.BWAWP3UiP2P5necO.AiRf+8B6sSobeugT.cdTcz+CnbJ49mnpd.sLfHbWMj5FzzV0zM.PrNiUvtEa0b0k
TTt.HFXiMTYqFksrY4bv.E0yrpX8bU+br9Nwx./lFS65zDxGFFGoHA.KCLBZ5RZ5je4QAsO.ClwVfIeTDvkWH0+d.p
Y6Qlp4zB/pR4hEy.42mQneZOD73w9DSf.mGlFflmhSnBm1EL7.gDeaPy/LWPPO0UqJ.Z4mQVq0U5ynVYcp+.wJNVvv
qSpCtX3KdS.nX2DhyY32yzropno.s+f4aGL6wLk+mpq+.QluT/MyKOa53KexI.LBn6RdH4UhcYkklw.uWbN4ZnZ7g9
DGCbR.5FszWKZAacawpejb.YrmzLO1zVdm6FUyu.lGU4YT9pdyzDJc1y.VP/cprVkPYlS4F97.EpP/yCo2qVMjy1fo
.SP09ijt42coOBas6.KANysZoOxW3DIuW+.2AZqk02KkGSaF87V.+HmmehMn0UjZdAqN.GUU5hbYZXBHvyIiT.2P8E
3rEyP7qwbsIl.QMtyVeFYKQGZZ47S.eARFJfg9ImZNwU7a.sVgSTPbx0SOGsUQA.qIAY3j56dLoAROlA.kokYKrg6m
L+jtUvJ.s7gj56I1Scydd/lW.S+t4WPIPq64DJz65.uEDX+kqORww5TqEl.Y9tq4ODogx+o++m+.blaJCgSHS5yLhZ
LI.UAotcoZSahggINRf.xhMqOQQL7w/sjGXu.D743fOaFjOLYlUyf.Tt66vCtJ3yT3CVRt.PVxfNMACU7XNnd0y.jb
KyYZ+7fRfzo09l.klQpM0bxwB1i1QIh.rFXmOgKlqLA0wlUK.glgFCDSj9d7kEoRQ.gIg9r+C7RU4YBi+k.DIDcPvy
8KBOUAglr.Y1lWn67gBSElO5Or.KyBLkWkKhyHFVle5.dVV7AAdxpP06htMz.Rnnmq+gBvbS4k1Z1.4EfoDvkdzN0m
dEmg.mG4K/mNt3VmIfqdx.p24ceUvZvFM95Vi9.cRuKR7UlFnGswFbd.wz3cpZx77HjmB/7s.ll1v1rbguyqrb2z8.
jQi8258hVRYO+yJt.Nb8Uy//2wgnj1xcL.4NquUNP/5k+jEZtN.Rt54vT+ZjHyPYfUG.rOZWjmYwB4ZsDGdN.JuPgl
reEE4WBKlFj.hUpiY6UtqnSww3tA.0RkoEuc9WJk/rbYG.lAqk+gtrfaY6hfCT.+eU6zrI3mQQRkPnZ.DUj0oseKGG
ezwszO./t49PGBuiIenjItQ.5a9pr+F1BL0GXpUC.vfBT2c9Whb12Qw94.mMFZBJfYGSbJj/62.1azVahVsOHGBrQa
U.vIAtGlZpeUSsIWGF.skD08A2xpmvmC2TL.973ZcDKwvT3m11/m.Od9kUm1a3mpzI2YY.BT1KAMjrYHQAXC/0.xn1
6LemR82e4Sszx.ftiBe4qSLBZl/4+b.Wgzn/uTfQLDc9We1.DVaWziEHPTgFtY2X.6C3y/OlL9vn50wql.tfU+eOfv
/dn6s62f.alvPWfn9u97+3hoL./JEHlL0/mgA6DcPJ.lbde36rXNvA/1nUv.3NAXTQo6Y/zA6rWs.z4o8w9f12k/PP
zdY.rln85L+ioVv/5STr.SZFUnRchOfDKH2DS.88BrsP/a2hx6n39p./NeVN3N/YXie+JW8.zSSLIz75y2XkL5eR.v
1xG/nIZ+ctl5C+X.kb9cRv5yGVnoMlLg.AioVRXSLq4liqjou.0AiZiIXzt1GyWaF7.0x5PY704vPd5ClKd.P+O8td
IQXbkU1T0J.QZrwBqfSlEGZ9VQ3.+lS1QDF9GtiPyO/y.g+S56g1dzPBIdvEG.7Pw2JYuUP36hgH6Q.IdYw/jamH+/
WGPx9.qimjIiPO96OM8zUf.f1ldVFh4iks3oBI/.sKOwuddwKt4AN1v9.ezTBSqqJZEB5alI5.L+HoRlp8M3alVwFv
.4mRPZZwzvlWWpley.QZqSaUUSZ5zXwkEq.eWXH/VmN4nH5CeVW.RIovghe0fJW8E4jb.9FGhhOjnVA/rl10U.PnUK
Kug6ZWuzQs9x.h3/Mg3HLqygzithb.BJD/jmCt1ldzuLG8.bqpXhN/p3uTjU2Ug.Tx8HlnqkRbpcTjBj.PkBigUXD/
6Llms1D.stmQwv+Qi/SREP4d./rjBRvXt6/pLNtrc.vt50UMZ2jCf6AUmI.869+5X94ByfRjw34.f7n2RNr+It3YVz
81.S8hnOmr8z9eX0L5S.1mT+rxYxXzzjP2tr./vVzFF6Ix//oHr2p.9g7ftw7oi8q2cVdo.95frh1RWGCERyQ5e.rm
YD5qY86YEf5plp.RNw7Tltm8U1nYvf+.RZ3UyKB/eFFeBaAs.aQn/lY/WpRHvoRuf.880rb6xhv7kFwUvX.6QbYP9Z
dnyvdjBRO.l0ZksL1ecBc+wJn7.Tzhr6TOWPkJbDQys.hWYYDOZxnRy/R5iO.tGtMw1B2627+XPtx.LUdnJSpzU394
UfB9.WXVWgR1cBZ4QsVFd.oObipR4vvxqZMn7J.oiQnlCBLeI1fG6iE.+xo1TO6Lg6GtAYFB.jdPmO7NDXJ2TmqUv.
bQmtfeU0MBY33XAl.vck6o8P3WKgnudaz.XOIK1303ieSUGVKy.RdRJCkha1N57t2Y1.dd4U0xWURljhRX2K.x6ziZ
GEUeU1kSY2X.DGjwXV5+MaG1q+TF.1EuFna2AjpR7i4XI./8BTTt+mFNqqzDku.CYu4loe541ulZxu4.0fB84oYDmO
C/YoB9.STeY/2C/F0uaC80J.RndsybsP0bR0f09a.mOGHIXDWiUkLppRy.r6KUJTKD+x/sqjHf.EUOpnPM9MZ7rnhj
1.DbsrRgE3jCVcMJZ0.v1BLa3G/kE4XpoeF.COUXWfApj0HKuUG+.M5wb8k648C8Wx1Gr.aAiH6vhg23TiW0uS.udK
/a8JxaDsZZx41.SIfwkhmMTJkDlYOM.uZduKMgNVTXHBBQi.aeyjAvnJ6mampmPu.cMCkbcaq7r/LNrCu.FWnhpeCM
GQH4cimq.WEtKh6bLh3Pr+LkX.kqszoO/Aj4Bef4p9.VpYG8yVyjWg2Iy5n.6QRQvUsOkjRolW0J.G7W+uOJsIWk0b
xTe.e1HTPS6Rx94c7+2x.ncPD9+0WUPjQZ7pX.gyL5S2b128GMIVM3.QNivaMFNI2WlkWuj.hAccMLjYIn/sL5O/.o
HzjfvLPZS1xg6EB.tpn4rO06/WhjN5Ln./PeFGSTUZhr5ArOG.WscgH7xRQkDod0G8.8vBddMezDtbY23hM.2WroxF
6549gN8rxS.6BgVOK2b3HNQ8jQw.KZvqSEKvmV/5MUj4.JiHb64Q7PRvBj/M2.65zPLpgAz0hbJmq3.a0NLsUPf+fx
FBUI3.w3xJJqLMkkLIlBqC.919ThGRzY/M5O/cx.kdmti7h2Hs/iIW7H.hbbzhY3ylfl5ekrD.QSgt0mQP6bX2Oyee
.ewbPz0plqU56C7t8.2mgceDf4Uxkuw4nI.Wrh6sFoxRM4XlQq3.Iic6r3QyIO064F4R.nGirGpHIc/AKJHOz./yS2
26MJLLXHUK4X.cteHdu8d7iZQaTj0.uPjIxfcFmpWn0Dum.6YgMFwL52blP3KkQ.rbAgCl9tmDLeLFlR.QMMS3saL+
m3VDC99.o5PaEfeVKa+egCS3.enICS6geOfTIkYJd.OJntcPfuxNy2mvBJ.zo/wfWJjwqykVfcS.iT7yUKXjplF6cV
Uo.d6Bds9/3prMGg6MM.Qp+LQs76Jzj+a2zm.fZ6tAzA+/PzjutG/.1v4w9C/9sZUs5LQ4.IveG0E5J1E1gTEc1./l
2pocylNWeX5gq3.4TDpsCgOcZs9fcYl.ZFWR8Pexoxb8cGSW.RKNkK0d9lYWfJ5VC./OZJpfAnSirFfzar.vei54sR
FLM9ckWz2.EgGynHAV17Feq7Mq.ssS7WrcTdnC8x3lg.Z+5iIye/Hnn99ZAO.0BnqyH6Fr/zBtor2.SzszJ4th8NIp
2Yd/.Q2Q6y7gIQLnCRq23.vVYbN9zRAs8o6adZ.6Cid1klUtIa/1rdO.mTYtJpBi3Qth88gp.ioi9ALVCNUb6k3OX.
h6bZCY9xPRcsjZW2.B/FbhWadl6AKbw9e.iwxguhzG5/H4Modx.su2gbXpLZX0VuVwH.IToB2o2wCtfmWmBL.BM625
A9pL2W3mo74.qvI/3E+PjvhJ9GOi.q90uf/yflyfhyfj0.SUqnJLrOSsyaMKdU.KKtJj1ztg7+ndU+2.m15rV7EOnz
NGOjFZ.kVknaun8WWvDJZ+v.nuYvxJIwnJ31L87O.rwoBIL59wNG1y7gQ.BBmVYh4UqdNHmyfq.FVk2XVvZhZuu74L
1.pGObQgd94E7dGfJ5.CR6x8ghkjfHlyB9j.HWgvPA9gYJBQgkk8.uAhQV0r1JEFs5gwB.sBmVBam7bGTzjRsE.mPv
rWzh+JTXZyYnS.pLbH1zA1yfjvSkLW.nPqJ4Zgrq3Wz8Xgw.hWtatyQjs/J6MuDl.IrTncNmGoT/w/iFJ.j4k8cbgk
Lyf5uYSX.0/tYgpXjxv7II+u6.gI4n6tUg5slr9Skk.cZqEfXdGX8fT6fJ9.5RK7FN7nU5t8mPoX.l6nEwQuZ1iKM6
0Mw.r/djYL+ZiU0zssnp.bpjokC2Srreqptup.rZ/bTmebLSxzEbY5.j3U267QTUskzma0d.HvXFWVXfLHlyTOx6.s
q1viuBNqr3bqZdF.Cmc1vxNnACJ6lWuf.AesEmL87jsWEWUKm.arsIR63IlVbdEgTO.6btBmJGzw+E3itlz.XEyQDa
Ra93gYnepT.1MgrsYF+ibr0zy6G.QgkI8fcbHr/xrtfr.nPEULo2/fcF2Z/3J.wLujNv/ANpJQO9X3.9JBCqsIgtW0
cqcrJ.yicyVyUl2LxSMGPZ.6nl1GgW4Vkt4OOzl.Ma5yH4q7DiaGkCu0.g4CIcel9hl0SvEaZ.j7Zm52iAi9kWXIzJ
.0eT6xvRJGAJcwPQm.xMmQx1ueSZ63uTba.bBZowy+BUYrMwxPi.o/rXFicTrRmr9kG0.M7hjcung9bEUm3S9.hN+c
5vRZJowxrC8p.xMYQqHRNvNK5oDDQ.ycp8389fowra307C.X08MJC+fDL5s3VVg.30qr9lqOYoh8oSMN.Iy+2kMS0z
5m9sOu+.+sJ2eFvq4yWTlJMG.1z16zBpgcxQOCukL.KBxS/kGbtcSe2yfd.azC5RJ8YpDeGqoDN.hsCxGo/OFF0U2i
xu.Ewa+r03xM1LJIMJE.jwBMrByYyyEy522r.53Bu4QxJt1BW6P1q.oiZ1WKPFRMe0zQ3T.1kevN+81YGZ+TsoB.k7
oWQ8NJSQ1tTFd8.bL60L5RtvLu0iLNg.2mn5Y4+20x3FiS1L.lCXEk4F5W5L+Kgv1.CJmc0dJONs1Yg4qr.sLnhiEC
kWlCRN8B/.CBELSDvaotBR4oJf.8qC2540v4ZiQhokW.KzONXQ9Y5KCRrAZx.Oc7CdAx/vLAlsKc/.a13xwqFOWWba
Fk4k.6TpMnxQO8uXJOqOm.VvJTzcO+ieLrI6k3.6WJFd9YU5U0d5Yyk.2Q2t3/waE5w+bdXY.nmZJ4GQpOTxr7EIu.
d+YMMcSDRK5h0Y07.xSk+3diqqNJ0Iylj.fvndobBxp4HiCf10.JwhXUIBwdTCPCHOw.xzMOq412JUNq+cC1.4wykB
KC7j+rie8BY.VBFimYIBmxvMEAeE.CKuTPvx6VWwcsRir.mV1c1TzU5Jc61/6N.EyfQ0vuSP7X0HTMZ.IXZyP2+jVG
jpKkKr.jmives7h5INP5rfz.DmkCGhxHdCLnegAN.ELJsvJQgKM2J/D7F.liiVAbyPRI6nL7bG.Ing91+dYASZhmaf
N.JwqBlVT32gfv2evW.0btmt733SMZRc4sh.3Bzu1blL1tGRx28I.jSSVEUjrlZXkycgt.6Ju+J3HtJ9wmLnCk.QYu
w+P65W5gDhAbQ.eia9vwczC+julBdx.gmuVRvJ73lX05+v8.fmBPa+xwipI48BOi.1ACv4cWnCeupznFy.pLQoak7o
kgcpPwYe.I+JeyJDr7JfL6ufC.ItTiGImFB8gntouv.z+9WYon3Bk6Z3xsS.VnV3qEmHc+mI7XRA.P65cyIGvuU8O/
BjO.BOLQJ3fgE6ZkV/Bh.DgVXXpubqvjGUOMb.19jMhbUTn3AnKbjz.yQugkKVNN6PJ+pQp.Aeielta75RNhENQy.D
YaWG+LPSYIhoVm+.4IPRQ07qi1G0yxOL.LF/VmfKSnJZo7dMF.nZcv6swyJZdthZ2N.r5LizrsH3bPXzZ33.x51Uhe
jBODpDMhhP.a6Qs1Os7KChtVR7m.5XmhujCto/bB22av.edAAaoLiC1ByOJNA.C9Hrkhx6RD5bvbKW.UXhrDllPk3M
GUtEQ.9u3SBf7BBT6akT0J.rsUgdkOGNu0ohm2F.a9LHTJJjb8bKwt0S.T6I3gustmmc8yq3g.y/dXJSPEkObwKu22
.tueOP8Vo3voVjVog.E7J/troVTViX7SiZ.GLzLyya2oIxt9kra.SMoxpT3ItarbejXq.SCUd/raS10KK4Klc.Bymf
Eq4UzQYKhO4N.KkkpXICAMdl4USxb.fHUvv3SjbLalrmJG.9UWworbc8vGGk9Jq.JJM1+F3rdSI7JpgW.eEyIjmV1x
3x4VO3Y.b8g6tnx9xmwusQcp.zwhIi8GfSychn3Pf.mf0ZVcaWbaVSqM9p.ODfn+ZpSAa4VTVuO.cKj+5owLNAG9fL
3A.g382RHYYBoxuNGL1.zRfigfBuEsrmA3R0.MhomXy5u2DWzlKvL.XP6wO7lCu2QnPoc7.fa0T+tfotFjd9S7c.OJ
hBN+dIxkTIb5MS.blpnJviceyVE1+G1.ZlUvGj0CTAGwOrec.SxfERGAFSuRfWR6U.C4BK0+jUxZ1TTFyG.Q5v1BFN
3vs3pfY4c.nQ6HflUWAdFp8iij.odvR7rA/tdkNEDN2.x9FO4ANgXVJ15eV1.LnODAXbHkztXMBdH.5JnNkPFaZLvS
jP3Q.G28efQfo0oC9Msdb.DKfF1moU2M3s4wIr.hqZ2MG6ddODUPQKl.Vo+notImPOe4jxVg.tRRZHPlz48mWWGsY.
QeX3Xg4DKJ5oynPL.sPWLII6GwObaSFa2.+q9W9RVOScKs1rAw.MDCJvsxDp7hIHkQ0.4uqKfGVLmmE9Hs/i.ESk6F
D8sYgSxWGBS.OzCVK7EMvB8WjZ0x.y+VfrxQpNbJ0ob9s.kkUl/KWloz+j5J8d.vPuW/7P0liMZjr0b.zFGzTF7Et9
7YC/HW.g7a4AGbGNT3iikKw.ZkPYx8uhPZS0/IRN.DN0SSrGV5dL8pRL2./f+Rku8/o1LQQeuD.qhZ0gMGYZW37K+y
3.dpOJfPyUAf1PrCGU.jmgW+HdBua14bk5M.yvmo8lfA8v8vAcvp.nZXh9YWTyxeIaf5/.Krv8vPBmM7v8/+5I.Z2L
UGKVoLhjqrLlI.EJ4ISHWmZ5FLdxIz.nI6028f4EThZ1H8k.pPdMyLIHXBiQCndu.tN1DqyHmVBhL6wLW.nAHyEP45
COYD7HkK.P2AG0m/XEuQE76xY.U10uTHNZLMXlovSW.81NbzktruTCl5cOk.s/zmVJaVHEx1p0Df.if8l9i9AC1c5m
212.jYk0lGtMckjzI0UX.J8yclyxzyRSZxbPj.mharAr55D5ysc5nh.kXRbDGxaqsI5Hdh2.+xbku6QSXJomXXmB.G
8S+5LWWCQsWR/oh.qjZ6Lq9zkz3/tuN9.opULW3TUbd/mHl7j.45VKljnSMPeM9A85.tRhFWTKtDA5frIRS.Aoy8Hz
71Kt+P7uwW.8GofRLkr/9+YaXCB.Es9+E8Xjy8vYstN4.8COfLsps4g03jFn5.yh1F7OcNNkDD0fzd.R6lUpWdf4ZG
6PvoK.v2TwL7r4PX2GPyZB.unPiN02qMIf8L5Fc.e04vfyXc/t4JtzXs.sKY8zTKu9829rePh.wvTb9mHzc8rKznEg
.2ZJSb6mih32QSMfx.tAEEdBZPqXihXswQ.mFQgsEN+3uiMPVbs.4Tlw3Df+ALaSWFE7.i/Rs5T4VYpfkyh6A.hGvS
RrJmBXP+4LJw.6eEqHvfjQCTskHSo.tmTOGm/EPsFZg3VP.Up75aKwHnh91mqo2.6qpZk2QVgDj3Qnfq.ssh1Z6QeL
SwQ3NsK.ulQ9JbG0GevlXCcJ.WvDXuMgNtTmFNEii.fB8WrmpI0bCg2plc.hanSUq6rWz4k2Q6F.G4SZF+mxrsHLeA
yx.qkhxI/L0EI1QxKKq.KSQ15eS8Wl7tMfnv.q5QqkTcCUQ5Yqpk7.BpQ5D+GS9cJf2d+V.Pl2HaZ7r1T0co2R9.Iq
UfN3XEf45/lA7U./X2kVC92bfjhe1QQ.8/JO7DKYnLsButUM.3AugZd+13hPS/eqD./oEOu71WB7PqsXck.k8m7gUt
kMK8rN4pH.LHEeYNd1PFzx5wrg.v2BTzMrWDw/l3uFb.5ux7V0AcI3+oaTgi.ITasI2AIMnKMmhAY.CfWgqalf0/Xq
m13u.n2A4SGi/qZJkiU7Q.UJCUooUS1WNWOuh2.91lIUhW2kC5QFkMd.OXj16e4Wngklq0Hv.LlejIVYLqYVld9QO.
c8UTi5Kaa0+Y7pFG.SylBt3fllDpd1G06.OmCyCVnujM+bSbyu.qMuxbPMOmnxgTUIs./O3c04qWzJjTiYLD.634QB
L2826UWMsGU.gh16PIpSLQclfBPK.TCzKLETiAVpOx9Kr.WiiPAal0X0LcOMY3.ruDohD267NA6+q29.0zpDV3yMkj
zqFd4V.rkedhLd8U3Gpi29p.dzZAHbis1ALI2z3R.diiYXC7VFyb9yenr.DN4t1x/PNsZlPFZf.stnr2xk123j64tl
P.zzcKt24hSyf/CJch.1DbTfhUGgX+/Czzo.LXu2sWEMjzeYnSaI.Y+4N4OgrOqLYVaON.QR44cGafuvPB97q3.foJ
7q8e1DeKwcKX6.YzPMjJX/u3V0yOu6.Rh7n9FMUrfLdbq2x.AZ843jlgTicBT3WJ.apD6pq4HIcPwQWvv.7KjV3P1n
4mJa6rW6.aLZTLszw5QCFQ3T+.5I/IwXUXULJSaw4G.4qYoQ/eVlRLtXHMm.W8svV1Zuhkg5y0lb.UqmorgvoVEqAf
FNe.+YKciYy+mBwZUx/A.RoimK7oBy7EVOROk.HBpfgozoT8lqbs3s.q2ssrK2WLLqiSeWF.zGUyeI++xXIZh0ft.t
+2D5h7slgGw3EFh.U9NepHbc8LMldYAR.Cxp44UzE1mXWi66+.M2B4x3LBrAuU+qz4.Cmn17ZNUZuhNhCq8.u2w93N
+BTH/8sgGL.FZ0KR6PtL3XUaPKD.sv1l886WloBXxhWY.tWas6ZpYggoKECAB.k6vxXb43u766SlfQ.PDpgTk+mMBc
VcrUj.KvUp6nCysiSeM2/m.TtXJ1m7nSs3ROv87.dCTU3IBA/vrQPfej.NXYew+Od/V1GnjQM.E9sw1Iwz8qE35Qre
.HdGXtqDYIcIZk5LV.Qg/JLKkicK3mSVbe.mYXBkx0Wk7sWjybg.lAcHE+Qgf+VyicGz.zMl0nJwyVgvP9nc9.39k6
Fg97zuee9cXn.3e5X/59y6G9cHxOw.OinNJr8D4eAMM5gZ.eUN3hlHAdGZr7K0L.I4mDMXKnKOS5n1zB./drwP+Vtg
FyN6RDQ.fN9rv3mUlD9vJMsv.A2Ia5m45ygeIn3Zp.upCOzXCuyW+SxwYB.gRi7YZX+5oMp7kKe.tfNJ4NHUb2E14y
H7.5OL6wdw0juTN0eE+.sN87hwe7DJ8+qnBd.k3R77HJHmLqT4xJ9.cdO97ou7W2lS96cR.PHXm6+RpGN6c4zD9.rN
xvMD7nCFYU9xVx.J6WsnTeEhgb3dJZv.jVHnMWC9MC7mAcwr.40Q8bbQM67mX63yF.556mHhGr1O7re29e.C3z3y2r
8MCZLShod.Br5ipqtVtvE3ILNE.h+F3lRCf6/e/D7/8.AhgvcWMAKitYcivi.7rbZbnOvuW962jw8.eCXP7f7lhvFd
3TCy.5ZG7gxF0mlsdOW2+./as68l/G2r+qI9uq.8urE66+6vH/V5f2r.Lu9/TF3e1FEFJLDf.5nNv8nwGYSEDUlmK.
HlzMu4yyJKE97gcx.XKPOj7XIm6H4hXG2.P9awBAX9gMpu/Bel.OvyX8h4scUUVvKRy.3dCezSU7F7YL7H8B.5TEKK
NPgB9w2LudK.QvGbwL1kVfGGq2ka.VARG2ThJOsryGMC4.izuAG2lJtzPwz7FS.ke7aQm4tSn/zUHfW.f46L7J/sJp
vedSOQ.lfvMLEhGA2JUJ/Sq.kQdS7t8E0flbxhNU.nmwWTQzHLjIHupQe.m+zJER6T8n974aS6.A4I0BilJVQb0fxF
O.rlTzKaJYhOeqsYJc.uWh91h9OfAqAQ6MN.St//dT6ZBL8A44RC.uFNBzjwa+XB7rYoC.Z6uAjCBoBCAxfsYg.UTc
4nM7aY2CvSFcg.VAWPaJSpG6MxIEm2.gp1D32/QjOFU6JuD.w16rweOtzsJ4zPwI.xNXZ86fseOx/ZldA.XVG9p96f
YcRMBUXp.g9ZvrSN2g9SJiR7Z.bJL09AhFTCEcAcqr.+Lk0reeSKF/xpFqS.1jKzL84KOltxlMG/.MTU1SyyiEgWkr
60G.g2YgK0X72broqaNo.AmYLLbN++M1hZrxe.8Zm9XvHcWsW8TvFZ.sTrFvEbxWcEaxbw+.MY/UVpssNbHXFGeU.a
G2flHTCnkpEHO1r.9Y0tekX+wap5Rnjt.XTwVq/IDjt7wIkHw.VUJE/CLJlF9ZSVeK.jbQisUx+mlSHjVRh.WABnYb
YSc+/XZH+m.4xXqtKgylyQbAz/y.3akoApvGH4p7rPaR.prCkruHK/z6fec00.ZHjO5/nTKM1I6EVX.PitHdKrYerf
Cs7Sh.C6lh9VWXcWmKSjhY.ulyn/G6rd9zhYYPN.8DLGsK09Hy1Y610H.z3kU9YZhrHVW++D6.MzzEn/1Z+eeNDcwq
.l/IqslpntoSp1tzL.++3nsnu6zL7yEl73.3tuEVuk7KxW89g2F.C22KxfkuG2J9nJz0.jmTW0+9mZTgMfLRx.SJvh
OgZ/qupTV5pn.ha+seGNUkAUKU+ZG.bmhIsiBMo4CBLpVC.I39ZVEq/9OJwjkbG.OArOrzYgVbMR5sfL.T8sOWDntY
HLMP6TP.VDqzyDsHTtfn5tE1.9JR2I3bc3MFgbE/c.6cYOs+408AVywN8h.BV9zPE/MVgvEN4o8.dgU8MMDfJyA1yF
sW.x3SyIAMPMY5xFH4J.ZJtk1oLHj5t3veiw.wq+0TJlvGqGSoVDx.eBAPYblBjuBrq+/C.E8supKKvMnQKwJhH.pp
K1SZGpahWDNkE+.PiedLMkAKHHVa89/.+qn2rL5Z7XvQZX3z.6U8bL178tLlR+7c/.zVI26N0gbPVNK2VL.cUp8cVJ
nvDg+YnXK.1LbOPfnmt4CogEeA.qGVelq3MZ4HgywSZ.BhvPkwUGMmkem8wm.6BYQyTFTx0pvO9BC.fYtETiTFilP3
00rp.3GZD/IZoDDqJ1Kly.FLpHz4R38ZRYamRY.cGH6+SJZMmhRE+b9.Z6hKecv4ueSYLhsv.kznGih7qm12+kkF5.
eewFhidw83bitvHd.ov5M5zb7TUElbVNa.CQq4eUwWcREWmo1G.4lGA9Rem+5swCaF/.2/kNZpy81Zzg0P1g.V3q95
Xq8vUCPN/yU.O78WcHfT+9UjiEVl.cQCJlyLnsNlMa8Iw./dAHzMT3Sirx1Hc+.aMUOm6125gPNPCnT.8h2W1eIHdK
75SJhz.Rs8MncDouInuO0ZO.8AemF9/vgKfcHQm9.5expeno8onT2zPHz.VOfN5ukZ77nALDPJ.u8kD5Ry+d/KdiwA
I.3mzbPAKpvUnao2sT.Jt30E44oqUFdyEMR.ARP+ia8/MIFpi3wU.1+T81hTIhm/iHP9Z.q9uiXJ5CSUe5ChIN.G/h
TJmBPskW0tSbZ.HmDyw5gCyKitkwpK.I6YnG0SZjZ9UFNz0.f1wi+jEvXhKDp1Zr.QuTYRwW6ioctH04j.n9UB8wbc
d76SFxr7.mPwvRyK0gruw4zdS.XEs2mokT/khTEbyH.HXsLnHP6WKwskLO+.ZzSt3e6ZyNopA+a+.3w8n0eRippxLd
uIQ.5aTfUEE8GZ/AtHVR.PWUl/cbmupG1UFdc.B/C/1dhq5Fct/+pX.VIkTypM0x/6afHuC.eD3X7KpZKWxLwcNR.J
TAFjTDfZqGdF0Bw.frOD2bm+D9tEXf95.jBMN/4fIKclaI8E3.qaWwO6ZJI1wBRDIf.p0jjwJcks/x/6s82.2P5rdt
Tch8dDD15U.aopgJsw894qXBPS7.ejf+DESf9NoU/D3y.zMJTeOE3jfSSwqmR.bgxMLvkdYoBKFE6H.lW1E5UGUYPa
pBAsr.k8u/ClSfd9VVnJU0.IyaDrfSA9IwAmdTV.kUVz5GrkpN3JCJBU.9ILCLsl+kZwWmWnT.AES9JdEH3yLEaXYS
.9mi4T/VEiWlLRvjo.JK8cssgkv+sdJPHy.mQ6SV7wDLcz+zgja.twTsv0o6WimYb8+6.v73W0bvj18cHb9lh.73C/
2Wt3WVmxm8oH.vZKjVLJ2ycuvJLH/.1SqbgvTsJ+jD6/pw.LDKRx1AkfZ+TV9+A.o3fkY8RPhGg3Gvrh.ww9mssTvj
iylMcSf.9gEsHexcm3Vbe61u.s83KMgPp4Zs37Z12.c49db+aXxkn1bU1o.If5g1R1DduGHNClV.VlaBD6PAVyY01O
HI.0MNVdpcPSobxz8tz.MSfTBXHxeQPcpSaX.UFCaXBobl03cQZ0I.lC+Yu4Nbz3lrM0Cj.aJUU3VFfbZAZT7Fa.52
XmhOf+GwzX2uHB.1O3O9dMn8Nfzil5y.7uDwgL7N2S1L8mmD.acmkIPiGO10mtNBN.XUji1lhXppkQ9e57.6MbBqri
nXZD8s4em.4wFbOQNpB0PP1lkH./Zy6lIWjDHc2cyNm.ZHauNIrtPzPzYJh/.gHhdasE+4jZOYn4s.Q3wYQu+ZMVLJ
NVJj.9L0RE2/4LbfGMEgQ.xDqhclyDyyDnaMwf.L+CnIzVeQp1F8St5.53JKTdWT13kdxaVH.VOlBjBFDykH6mNl9.
vxIVR+Hh8lKP8OEG.0ClgQUPJzVq6iOL1.i4xkyJZwfwZI6wds.C64UNP3My1szlzY6.FmqJhPJ94PpXTPJg.nzAaU
2SOVanFG3Nr.ppldLkdy6ajcZW+y./wuOe6dSNKgBAA==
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
