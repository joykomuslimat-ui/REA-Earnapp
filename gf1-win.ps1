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
av.s+iTgCyg0IrDXvcR.yLJljSpZv6mUxwp2.PrX4TKVqvkIrHshR.wAfcGIu3gnNcbHNs.h92Cgg9cHTb/viMp.Wt
SoP2WlZE7od6Eq.JJeFTwcv58ULX9cc.W4lxLTVJFAM7kdlW.HEDiVmozV/SFjXS3.0WzyH1EZ2Rs0x7d5.yaEF3lB
vef51Mmlc.el8ecn9/YBLPNK8a.4OEmgTsy8TBwx5dR.jBWyfqH8maiMwHAI.Ax1EPep45LKIxF4W.efDkT0Yrfqas
RYhz.PsuevYWomzjv6scc.N0dzTMuMd8Rx5RtO.e24qovtPJZOCy0Dn.TDKkuedU1QnnJW8Z.1ojnJ1Y/pPbFS3n1.
rTzI7OZC+8kFNAeq.UrNzv1xO0NajonEA.KsdjoiLJxEOPVcAx.gbGz12oeHAMY+6Qr.FiWBxfLIsn0mB8NT.TZuh1
Wl3liknLemU.lghsOv2BxmlZcmAm.l/IPugqzwf7ePHjb.PGBD8mDUs+mSodSS.nJuXgBaOsHXZp3Lp.E3XlseKtR/
54Lup6.eW35SOyxRCSgULFI.StwfolNiLeW3bHd0.Nqs7q2DDdPhVogtN.Lo4j7xL4Ai+stsaX.IFC2rimGsDuJ4YC
2.B3gRXfheyDqTGy/s.Dr0gqCGTR9UEhQ70.i9r9u8UKdUSN7aX/.ONSOJWkuhaK5Ws2k.lZcJiamBnkH5iaG6.x6W
oyvSx9G3Hu3LH.sPywO5E3890pK30x.M8jeRVTLXEgj8FrL.OnsXOfeem1by4mbo.k9IN6ZC+qXomznS6.z5yPzBTE
8z8SuYdX.8rJ1aimbc3zgeWSf.ntq5KI0nYsEbnkJv.VP3xInAvNZeENbQ3.xXBcRhQDGIfovHru.hrGiI5oCUurZ4
IBr.GTItcVz4TZJiBn77.qCWkd07t79CO6Zym.F4HmgOXRT5lMq06H./toN/AEzMs1V1hgv.M5pCH2MquZe6nujY.+
LqfqdqgrUbnnZ58.NzvVtHBb6nTyGvD5.Zxsc6w142EnSCLP2.O6cyeb75VNOPGdn/.Oh/m9YgZ/7M98qd5.PaqUg1
QVOekxm4pQ.79n2VinmcgaSNQQM.0GuI/a4/jt57t2VL.7QGnog2afasG5Tnf.nGRwIhb6+FiFQCbd.1idqVCfQpmg
+z0wu.lcTszqQSiCtmqOIT.tMbD2eEGCHwdYCUo.89HljD1/9mzr2ZyT.RKYMriDSTlMDsfN7.nZSEOOjIwnWm9rSn
.mXgwE8tyWtmYQ61h.JUepaUm5qrWyHv3L.GyHzpTInWqZ8eTNn.M3qKiRlwQ6jIV3Ph.R/4I6fOYoi/+QKqm.xfSg
d5PwSn9Mv5Bx.G6tlqVLY0nuJ4xOa.IC1pXjGqHLlLzS0m.vSSp/GaM2sDSqZSM.+LMt/4Au/GpcKC59.XxAG6kznu
rXvUK2D.Q+VlWpWHfhlPN+t8.RD8PNiXe35xZiQFt.E5NJRfRN73khr3qu.c+buDXlUGFu9jtU9.Oc+uqU+0C0ams9
9O.Jw3EC9NyPmSDzBKm.4hvxNoD/adeAmGNW.D5ZoabLnrnncO6zC.eT88OIATfsp4PSWJ.xwDiH89IcHov141y.r9
gKBNh1OvYPLUKb.teaA3VpkfrOd7JEN.+gyqq4aLkL0QouuT.ykF1bTYrudijgQUX.pQWLVgw0QRsXytjj.y/iTr5x
oOu/QZt/p.3GkbVjEwQzzG5rBw.mhteanzg7IAXyz0O.2D7vutKVBhnFyjz8.N2SKVP2SomKFYAmx.oEmDNCEWu2DF
SWXt.T9c/WTZzv/XgdjQW.RigJ8uCp1GDuf8iZ.NiA+fC+hFLIygfmI.CYsnoAJqtgi3GvrG.Oyvzs7wLp7uKla+A.
+R4enab8ETNFQH3V.y/ciahYVFHcriW3+.JHMPBz+Qxwd0HqW6.TXNcK/uYf2cbdh+J.jJGauJI6nbPNqBle.2vxEq
tWBhzojtDf9.7qjkV1mHjGrVl0OI.b23j2trRTos2uAy2.b4LJZeBdewF+dgPH.GPWYFqcPixGOb12i.54YDZaBL2q
MW1iFG.z4s9NG+phUl99GES.jgCEpIaLWSzKyQZT.8dhFAGY8cMPBYTyb.xrO01mRRK3IASWtR.0o0OJgfeDVdPYXK
u.KOoNw1jHPwsmb1kI.bsami0MXsuZy/4Ew.3ONFCoyKCmngee2T.LXv+PuVq8pU5iwlf.gvjnXkg2LaH0JFVn.WUJ
UmOgVvFceTsDo.cZkG/VNlgNtVPO7H.WlpRmKPMaLfNTNcD.LABXLmFJm42XDP4l.MfgZ/vjkyTwWybqX.vMBnmg1y
k8ThKq+e.KKuuUswXsqi6xLWY.k3FfWge1LnB9vjSd.dDxPxNSWOYGf3wh8.2QXHa7kNrST8gbVo.WjZdmW0umVcmG
+XY.m0VDpigw81EWnWFC.W7pT0fC/nVBvh/Fc.kyo0MamMhk5vGZ90.4aty5LmD22wtEyvm.bdgxD91t2lNJFQCR.V
MKvbMo4PT1y4ZSf.qr8s1vGhKYEHnzZh.oTYtPN0FsHAfuGc/.Epv7bGNjPjKK/udg.olx/+PeSpC5YBpAb.MOyVgu
rVtv2pCNmV.+6W2af6OpQs6PJtP.G5bJJagPs3zCTAsT.aeQR1/uvzNk2LiGL.jUJqEvLmG+v1J/XN.F+v1vO2ymRz
/0K1M.GMdmhgDGU+Qbt400.6l8Z1ssRKPqVHaXm.iW4M8LmzgMnY1POc.+TPB7W8b7o6pPFTJ.Z7z6tUVZSonGtO9Q
.S6DrNrO5RJOPU9JY.WvRT0lizu9NuL77a.zKyTKdFuGfMUz7Ry.KoyLSA4Axf0LnkXl.q5CTGvpUTATLOOWs.zPVw
0HD6t2QcUnJ5.fKG4RgvmdR6LIras.fDmZGSBU1tjVBH6D.DQFJ5FM8y7OW0XD7.hwftHgpkmh2US6u5.1lBTYkHfc
1XeUTfE.7QvXcq0Ct1m/y3Zr.7LnRjBIU96Dx8ay/.YlRNu/IGWp1J9U5a.T7/V+1Gkh4lmPb8/.EiwW1m9Mp7TFoc
Ql.G9Elmyo5is+zN24B.JkoBMZ7czINBVahX.H1YTwDFN58wNZO9o.ctnMzRwrrLDd431A.89/2yboq8zVR5iKC.dV
3E/nfjaIo5DqtV.duUpLxjhrPY45TbF.nT8yRHcprj6z+/M+.In5hQZLa9BbLBbQ7.+C7NmS+0oee2Qqbo.YU9MmuX
ivXOjljqe.4lf1Fqm2fJkH7p0l.zkBsz0LZVHW4UnjJ.LP5l3+h6sIT7wVia.HUQa4oz3QT7ypeZY.Gns3D7/BvHKm
7Nm6.ucnb1ObOXxPh0ACn.OD53hw+8Fh7521sZ.DjUr/GYut0EfLGIz.eKJkW46+Qv6lBSvB.wgAzZXSn0RDXndcf.
GiXxu3AArDj5zo2c.NnmXFlg1B/NiECWV.Jak/ggZaIzj8SRYe.AvdgMmuPgawHmATS.Qqbu7EiTYpQ4A6Ex.SLhVX
/kyWapS8rcP.ygI+FBuYsDg6e7OY.v8s38otTSciLEvAc.+78a/MkT+7I391pH.PZJbXx/uHB5Jzf22.OF+Y7iUK/J
rmvFam./tZVNfSK9QA/hCGG.9MXQaK/VfF/c3lJw.e/NrlRZYLiF0UNym.EPSLLYtmW3r4Ga1Y.qlsj3lHyXwVXHtW
2.G5/2m732eue4d9x9.pOFA5I1czHxpnWNh.tmyeIS/vEihuhskT.zReCZ12NZO4DN8C0.EHM0zsWk+7uVO3YB.10c
QSBdO4Qy7crey.+mplQdUVbqQ44Q6/.Sf6T2jSqO2vId6pH.XZouA157GqCmx/k9./H1MJpqxUzGrtKyI.OF3yHxbt
ttmr1ZUf.jrx/xX6IYbZH8bgZ.kUeXH81CF2TElSkW.PEqC0TsiMs/BLJUE.ZuKNpyUkxJiKkyTh.G7neGrzMNtMnW
UOW.Ab7QuTX1RS0k9gte.C1JDJ0i9hv24hBva.n9Zmn+H2ECcNP2Gp.Uc4Gk5ux+Grv8C0a.gSTk/KtgcgkS+kqR.0
tTcoR03jXwUEsOl.4eipLJYNo4Ma+7u0.AvriNg2RsQy8c38I.ODiMg7jmECkFwR7z.SuxMAmBpjjye4twD.dhnEQj
gmpUkwEPXZ.v70edl4QtKpifbZE./erFVc8ZAj+nzDl3.RNfX2DF+g41b1qc6.u6Q7t+441Svc2zxU.gicrYjvvmgd
vW6y8.1/6txTiGVor19H3g.E2mR0GQG55SRGwOu.5Griu7t6itWW9afo.oAtPLSPsuuHobeje.plZ6RXPpoKTEFpxn
.iC+wuzz148AfxKN4.fNmwDPJPDzOiWDpg.5HRH2YKc+a8bcYTJ.i6+8Bvrq3EzCgb0B.z+TQWF/PfP9qzlD8.iSJv
aApQfe5jTks8.rFyjRjqQ8mgSTcaX.+JQnSzoHihdUKPeK.6oX/IL2iCyzork/d.UDTO3EUkCrBBg1Eq.WOclK03lD
7F6csND.8LmDFgGlDqNIePEr.LNRqToaXOPS1ujfH.oS/If/IFJeqFz2rv.dM9JgiRJUQKv0WfX.VBnj02PYoPb4Yp
LR.scW+7Fd+oiqmNFbX.UiFsMF0cjtdHPx57.mQrpsf9x4zRVUo5W.hgPiZ2qgzO2qfprn.4J1XDNp2S4hzc3y0.J3
1rNF/meaRfI/+S.z9BY3aTOjNhtbdV4.zTfYskyJmdKUzS0K.Y6kHoybOV9/adktr.u2ltm+xCuu1Tre1W.uu2dTpy
GXNgfGt7m.H5vV/3ar/96o/lw7.qZ5Kz/PSkFfViD74.s2F5tQZ4Lx7D1ZU8.nHe702+m2/mwyEXN.JznXI36acYif
Zv3h.bTCRQzxcxnHEXKRI.rF6lNgDbtChsgNq6.OhxTCSEcYo1jmUbv.Zu7iHAuCSznAJdEV.kA18H4NzpMHUTuAs.
/I33eQqMiDfgHjwS.Xehiy4ZgrJ4qtsL6.NoVHqtqHGU8CzY2g.jNVs2MVqRRso+1Yf.qE4jhYNpe5qJXKH2.epiFP
gHzeQr0FUx6.kkoZpMXubANWrukP.8frfBnQwHmKkzXYp.Tn3Z7Hbhyxv5NLuO.26lNUV9ma32oFXZW.+P3HF4JPUk
4A68vo.k93mH/Fp3rc8pk1F.gULBGtMEhHm6inwR.jaA2grfWktmYMtei.6pqavAMyG5dzSH4z.BDfjrD05Ze+1cDe
N.JcGitP7VlISNL0NK.znVnOWRvQ88bw8pG.uWpEIbDZ10VzPCO9.YZYaPDpVAfZGh8o6.GQqhRxODbvxxVT4F.KZe
ts26rd9ypooNA.e6fVrQFfVIxi2CKq.V0VE9aoV3h/JL/MW.QBlRkKcFdNQAzOXH.UsVXiiykcXGnAer6.CBDjGAHE
c+QDD4n5.U7XMu2U91IFn0r1I.ApYrc2FOCVZ8Da40.67XMMIGIFXl9N3QB.GDcgQ0H5yh1FbOsZ.G3gzfzR/oBLv0
xu0.OXu6Qta1ZuDxAm3w.QBhMPcTGOppG4Scs.SrX1jP+SWErnWEdT.FiLtwJt51lwqF5by.dNS0CnMClXMy/nDz.G
V2dhXLRykJT5r1G.fAjvBS0W5tusb4Sx.qNRuJV+3lo7m10vL.SlJorFKyQ+ml0kjn.UgulpRLA7f0bOhml.cy2l5b
iPpS/w7V1E.p5N7XKosASDycv2C.hJQMGPrvcHvMFXZV.oLspBFKvyeomhcQG.o65ajsJml4ogQtkj.DlS8e/y+2+o
+Mm0i.Aw95I42qP8ql4LY1.41w//pl/B5BWwdZB.4trfMLCszDGxIRc+.haB4n6cwWvErq/F4.NJ7cjFdhRypLzSZZ
.3obYgdzm+cT0kVR2.c9cFeQVppI7rfCU5.W0Dos2iXhppveUM7.RvZ7SxyKTPOEwHOa.7sazSZWHdA0wvL0/.4h3V
llOz/B0j3jhe.YZrC9aF77gO3osIR.AvfSbxg5JvLw5i6j.L9vzrz0WTC4bRsXp.3x2pZT3RdNjw2e+O.cCff3GBVT
BFWXCu1.pO5cJMuQevOsAryI.4tx55fWHEza5uMBv.ppjxIsKMF+jCr9IE.tz57/RjzXnQmgd+/.ZTyijIcx4EpYgY
KF.+NuPNDD7qpIQy+VD.bbrIXpGkDjR6AJ7I.SVuSkLEjBDQ0/Cod.Rk/64hxeXPh9H1gM.mSDjNVwiN/4AbgVB.s1
SgRCHV/hth2FLK.dNp3Q7l/fNzeNXX3.9E0c+wNNKW/pBdXy.KRRCY4D0hKTKSElt.GXilEihrr5JQOkdL.UPMGZl8
9AsZGfHUM.wKjyyQNM22iZfJI2.yrFdqrydcaP6A15A.SpRkH/rBgCQTowXG.kWBJTU9gDf6NPp/o.iXAG5O9MMMhn
/iAv.V5TNzq/XkjV8RTB5.ddT3qOqdJer5gmKe.BeQZDgQ2zF5g/qKG.2VV4XiJeW75IoAF0.Z7VuUxlZeDk3z6Ke.
tBTWqYrCxMeN6s9u.9aJZfXP6ZWvzrmJk.WkxMDrXeZA8PdCad.qrXzdKflXxuNr6Wv.J5HRfdmRQDjsiX2w.yoLa6
DI7keeG/SFc.qKmArzkIuWb7yFa+.bN6X87/RCYD+BeU7.bXY6u81eM/f93uFO.c2/ORzaix/2JTiL6.nWfN906gHQ
FChWAW.9/Th8MPzp8v0ZK2a.NuBZptS2pNPYaVQg.6zn66SLv/A9yj/6P.n6K+P/gxPzecF2AG.VHG8oVkI9+RW2iH
V.ONGfLuwn7cEOtH6o.1eF5sINpPyrJJMOR.yNj97v3efuOke/im.96F51EowhKXfEGps.bR5MBp751c6xpX1l.zp6
Ho8ymA5JNJd3H.LYczBPfY7JapJgUp.JHVk27lk6jwHGn1Y.63Q5TtTEgL4X5fn4.8u5rv7lBLHwCtVLM./HGl2D5a
u7fnfE72.19pokWfZXRHpVjEc.xl0cZ6TahDG5p/gf.6zgc27Ks8qIM+bbs.7W/6U8huLI3aH9oH.IMZ3MRLmoLXHu
r1m.77hbpIfvAyPwq3V2.H0Vk6fyGPaDPJkYQ.y5w4S+cftlHh+kpp.HDN7lwUTf+Z067k5.3YpZLt0hzPCeEaOl.U
cSIN3lrlk8pXs8E.3Yj6dWUSAWQQeZXq.eQlFmUMyv+6ZesS9.UUv985vEy1Z0dH6z.fEca2pcdllJjk3bl.ywbqVS
6kPiSq8/we.CuikywPg7HWfWbhA.MicBViBnTPb6A0OH.X8uY5zc0B/Iglu66.rFzkCBhevQZ8rKwU.Algy+1LzT1p
no8Af.sTZrXsKqoS5CgFjJ.ndT5TXpWSey3+JOZ.FRxDmlanvYuOLfBr.rT3A0LZS+SNcH0OQ.949wDP5KxPeD3Pz8
.6Xp9//VaHSDZf63P.T2aczgHSHDUHISrp.eZihLLZ5jGN9GuM4.bxbw5qEmIYbMzIFr.hWgapcvY33PPvUAe.E8/V
wfTcPDDhzQIw.i586kWuz/M5zBwGS.r31gvViVDT30iThq.7mfwUzbPHk29muDb.47axEXKu+SsmZp9Z.Mal9ojUj+
kiado4q.8RgbFYuLlvHf9wmM.1lL5jSlffnruGMsq.qXXOYeKwIo1AYBSR.4DPKLPMbXKAFBwWu.Cr7DSYd8i4+nzl
JH.SEu1mgP9KPEImfGk.405zp4deeHrKVsya.I7+sUP1IM2qhfcAb.zZ+XZax552ilxDN+.SKtWivOU6jBlP+CJ.R1
99SYocKO5Tqc6+.wUOTm22WddFM9Nlz.fDQxFeRcH01NX6Gt.SX6WzBzXuxR2JJYM./aJofKkLDMkkK12z.5mPNbPe
HoS+CJfOz.kaZAacawpejbYrmz.LO1zVdm6FUyulGU4.YT9pdyzDJc1yVP/c.prVkFZpS4F97EpP/.yNpXqVMji97o
SP09.SsJ42XowBWvBKANy.sUowxW3DolCH2AZq.k01wkdR1EM7V+Hmm.5hsn0UjZdAqN2WE5.hbYZXBHvyIiT2P8E.
3rEyP7qwbsIlQMtY.VuFYKQGZZ47SeARF.Jfg9ImZNwU7asVgS.TPbx0SOGsUQAqIAY.3j56dLoAROlAkokY.Krg6m
IultUuJ0Lgj.56I1Scydd/lWS+t4.WCi0P4Ibbx1tUeha.X8nxiCHHKbRkbFsN.HBx98AN1P93XzSpR.geBwiXOxUB
IZSqFF.zlBKDQMEhPrLeEIl.h2Dh/YGdscz9wfeG.z7yQURy7kqnwyVuX.dyXpm+Q+gaqth+uL.Blhgqra5s1umUVY
2.7HO372Ks/VQmvJUy.YxQP3CEWohDCWmWu.I1CKCksjXKUgiFWA.QDNa700uQQgFiNjz.Cr5b5IRh8ELKAMjt.w8+
LMkEpkLCinmX1.6QpeEFKyM7m6ArIU.maZwGFJsdZVbV7UH.cBBH2q9jOD1jlGe+.ih7QS4s7aVUHfoTu.kN/B3G1C
lwSK6abg.P9bWnYXodxp36saR.t5TNO9VTjtUbt6F4.VFtiEce6jdU93MNd.yp/Ijmd+4M9u2fVm.bQu+q7L6xsbfi
MC7./RlSZeGwL1KQ80ux./G8vnDB+fbEAru0K.Nf1v/jQasdlk5I3X.+5PJyPcYVuLAGpDl.aAZzYMjGcNZkMg5u.e
Us4URioEjXgN/xT.r/CqFTu8BxSdgSJx.3oOV+dNqa0BpXaq/.sNZnqm4KP5lfruMs.e5NJEAGZn92ARC96.rIhxNi
vM7Ozv3cMD.5oZ4eMq4CFX+mvYa.XkfQa+BVKdALP5X9.bFXYa0wJch4OziK4.xM6w4EH0t61mrVar.YMOJC2w1oOQ
FbNGw.SssjYg0JK5QFoodv.iDVdM18gW77vzYaT.ge3tMb/+Ms/5JpNq.0/JWmxsxwyjoUTJH.XtOkA+B6oTfu02tJ
.j5w/w1VijvfDDtxT.lDCzKPt/3NRiOPcn./waC5a4/q22wsnQO.OejBKahtvERvkedP.X7LPz59WKEWx98E7.f+/P
1p9t/VTbes7K.79/19vfWWOCPPKDs./dEE0GkYTq689fpW.vbaB/7Gue+GGvmhS.0BnjB1avZX1W5Bm+.rtd+ev65w
XLN4if/.FQ3d+i8nWU8K0TtT.oWzwyh9gAvvAa7D/.2tocep9/afzXlTdz.f2F4nviVvM0kiyM+.+ctl5C+Xkb9cRv
5y.GfnLZeQvl5G/XEb+.chlZ6DJS4AIqFUV0.i6uJYqo6LtAImYiF.87dRslmhe9MeT+PZ.WsIDe5+nINX5M85b.Kw
3RlUtR3ZMQpAlv.cCpNGZTpUHWjT1UL.FNOngf2I/C4/SJ6r.3tDFDI9kF2/Azm9T.skj54xcK6AcZYg3j.b2P68W6
Nwd+nmjIq.MuJ8P8o4X/Pxl9VF.5cinuHSUUxDlfdjc.azgVb4Cbrf49mmD9.5UQyoDw1qfylcHQj.Lb4Zu6r6kVKD
NXGy.pzLOGd8qS9Mr2SBN.ybSClzPOa+EgtmPE.87LOahSPy08otyJS.fBG8oOWr5J1A3KaP.CiVEP6d6WL/sovCp.
U1BB1ylbmxV6jjv8.Yx6MW15FmVHE3iKA./HcEa7W+msON5XVT.vSL8TvcmH58qA3n6.OLDUIy3S5XKC1Q8A.EgssG
v4XLfJuHpLN.hhT+h1ykj4Tw7/DH.DTaqb1/XX7LR5vb1.poMytmM80Q9IQpx/.9Sv/wzs4iX5swP/L.tSfS9hfpxr
56UgLO.3lHjf76+hPaVsibz.f7WI+eIZ/1lb86+f.o/BCPP5H9+hNtXf4.vnVAX1S2jbtCu79c.P6Ri5AiJSHbwcjU
b.MDflSQ/8MM9MI+Le.cdoyI3M6q773L+qk.Rgb9w4vyKgBlSUv4.r3y0Lo14D934nG9e.eWMN+63kySql63QD.7P8
Jq1fmSjcjhdOl.ERlsrxfchQ9w5v4T.zlr6jKWP0FYDA2uh.GQaDeVwnx+8RpiPt.GtMwlN26mz/XflzL.0VlVhOCP
/eFFwfdl.1VkFdnAVeELERnWB.mouXerz8amRKMiaL.kpxQgizhNX5toBLu.a9QwuS8OhrYGBAY1.TpvvzA5xdU5ql
r60.JbT2ldPAWNx0w5X0.JuuMDt9joZ7kWs9y.iStc990kklNmSJFV.nhNaQlJA0qL23rs1.rlbRFNMVlEZYrUd9.i
ses4mRhFHlNZHmU.lwxo8F1efjGhtavk.xdRLhZ2tGJKUe4uF.yP/A04ffphTaMuTb.wyVhEdfyMHd8q/Rs.Azcank
/ccAAT/FcM.sC/pBvMf7PdiSXOh.OcHoji159yGalu7v.SQsz/DAEzjoxacGU.Uu5VlLJEZuP/g101.5jtiKJVzvif
Gc90T.o75hd8Uo4IaxhAvG.ku4Xamkt7hfS6cL0.sBCh/KKiAeUxSDk3.yHeGc0PeCRf+xeI4.atUp4VAdH2ybTnxr
.STJX+ndNOA5tJ+PM.owbpEF4yg5Epc6By.kDH30g0FuaEK9ZiA.QiSNfVQgP1ndzNR0.zB0OmLTNWNX9d9kG.1rUi
LbwUnDEjAF8u.RRVrSRnYdCl4bh0/.90JydQb0HfgR0OtP.sc/K0mC+RK4RzWbE.5SydAKp3yUGSBq2y.LWGj1hdXn
C0kjeaN.wnsvarrHJfLYm+O9.PbZzePi+3eI5/XWv.BkXyl8zqt4MZQ6Zu.gLBf0YKbRspKI9dG.CQ84YHCxRf7YXy
Z/.QfnG/eSfy7rwBkMD.bDPxWdt1+tHGbiTP.+e8LM0iozTTyBWYN.tY5BPnijhIDQ74J4.5eG76I5nHayxt/GY.st
XQib1yx7Eb5Hml.0DEqcFo3ueeg5Glg.UjbVkYReM7/yY5Dw.TUK21wl3ejaCH+dt.1jmfXTABnpG2jK+f.PrQUO/S
dz19UIHQz.zJdkIsosKWpNqSF4./zVFSDY3Np+zcx8T.md26iGvn8Swe4nZc.aDtf2ChfmZ+npzQc.hNIiTfaQXmu/
c+K5.Z/D8rFSW6qS3sMun.jcaBd4M/lbHKh8ha.uHqwWjFEzheVCrci.JzqvdDIg7TrgXhGc.aKt6n8hz8Goyc7P/.
JLbbowkstcdQrhdy.14d27x3uJlBpOPS4.+MjF9wWalafQO6bp.iAwXAvnZuU/cqRCt.sLgNX22YMt4sWVFA.wxLex
ov6bdUML32j.k9oR95Upr56AJLd6.cgJLqB459MiRgl04.me1w9+7E3Laa8EnO.j/B9YmPCrKRV9xKJ.PvJQpeOmUU
ZzVSh3.oF2z3/emswaDowxC.n4tCzvonOP5rbOZ9.nq0DMD78/OO60b/W./jD0L/2xlSzktDgi.94bQTknUTWBMRzX
+.XamhzKU1Z5fmCrfh.MOmwKA5xmz19xiVk.VV3y97GjFvxwZJa3.o2QrR32VhZ8nlUL8.5kml8CdKKsV/Nqvv.6Ln
ixEUsz1yRbPYS.AbKccBXXsV6rsyqy.xLtatxN2cLzHeWBn.7mIjJ78eef31kA7Q.GerIfoWv/MG2ivZL.OzMni2Hw
0inZh39D.ZDrLuAhAucJGrbe9.7h433NECzyjpp1m0.Kp3WSVQnh7/Wt06Z.Ni0mkGLdC2HzyCmK.iL0AtUI1RvqTc
5eH.ptkJj3E9FyxzlrYH.8VuFZp2XoApvD15X.DmC6HMbn8fgyh3Gy.7aBtektlfRW5XAch.OgHajbAK1+ZaYEsE.z
rbkD2kvZbeajviq.8j/cT4+O+En0Y6Kr.3S5//J+XJ+HJ+PRJ.Sqckus5KzJowp1Qo.q0mPXO2Dv6d1T7ab.XmtXsQ
6fM0Y6MVmR.WSdq6fxZa8Mln6+e.5i/EkjCcnfUvzs6v.CgEgvn3A0bXLuBAE.GZViHhSp00ebJ+oV.WTZdW9mFm67
vgvWk.Y5tCB33gTt0Z8nkJ.HrHyCGSN8eXIH2NN.by88D2BgkFCCSTy4.CFBXSrVBQWzmDAGw.GZUFqbtsZPONGwSY
.++tbOH4lNdnJidKk.tsfXMDXJ+O9KQtac.+onhmCurdbPxeDCF.a1q3JCOz8noy4OUi.tOdw2YahP/D+IUmP.iTxx
uCQvJ/m5hJfT.+1iClePG/sgj67qA.jifq1SDmyWv1KSRx.moR9d0Zfx9Pp8n3l.ErsU3udTm3yY+heX.qcTBC5nWI
ozrQzCv.92Ngv5mJTTOyyelu.mOiQLXivt6qm26mt.n9tOZ5stLHMRtjmP.dU780RSNl2cyWwc+.6ouzqr5Z8uSY2P
Vk.W98UwZtUe7dTL4sU.zmp+J84ARPQq1z4D.1gkwf3cciwmzhEzV.dhGOWpErx6ggOn03.CDNydjj8RjF7josJ.so
HN8JIfRqf6FDXy.SmygX6Iu/bOLoVAC.Qvz9hsdvvOv1Omc8.hUvjb1+w3Vl/MvDu.qM0/sI0k1E71PT2k.kKowSG0
bR6pysvKJ.zFVJCTavFMxYgnxe.nUYBrtUSHg57eYyr.3IfiroOJIeQK7SAg.Ylx6n2GXBK9R5qOt.2Tka4GK2BRdj
cjS5.vjG8MijgAqY3IU6G.PN7yTPK8zbXRZrNA.G34JjFJkHp4QH9W/.tjiZaM1YtQ+incEd.k0sHr4+l2KTrJfzm.
NKfPMmGMYX1JITaG.QKVr4pXOBYWBTlbm.+37+GlXQ/nYS/npi.IHn5ZPBl664C+1Za.tddyFEPkCx1pGHmx.hSSmf
c7shV331Re2.w9tSHy+ZpJw0uO7R.Y9YAm6NwUEhfQOGQ.8g/arCX23D7pXoPJ.JfrEIL0xVAVsNgSO.1Xh0puii0G
ZxmzDw.fW2Kn5FKBhEmegRg.YuXAXA6ROW9bPYdz.C2dIuoWyQu9XEzWp.wxotJjqmbW6Ytj56.vXmvATPzc1IOmNS
1.GBpOSmpoY7riY/Ol.faFs492lRZwF007L.H3u0ne4oTmxZoiwh.ngzM25L0V1moR8jk.jJZ2smnGGlRchc0N.RwQ
i1YKKvAH+Q4hY.QNrRFoWOEhf8kge1.PW98CceENEy0WJlp.7HrAIgeNZDWIy3EW.pmP444UtgT39WeuK.Fw51yjLT
tnAiSddh.+qRwkC9P1hk1tZKf.ah72TRRfH0m9SRcr.urOmKG/qKGckzW5o./ebXmOD0aavG9jRL.AidLyeFZYxdyu
TNn.iCEeJHINi27cKU7x.6cZWRZWmG0kZ88vv.DoWNOw0UT+inO0G4.ggKEq4N5RJiDPZ5x.WG20KxlSyweuHWcg.J
QDdfVQX3wPGoooQ.yxQM2NxghjggRFid.9OHXq2LjiMVYzezi.quahJr/UufZvnDiB.lt6X/Kml75jJCLHT.Uju+dB
WhVUe0Vz3n.cPLBJ/PbeYc0AQ2O.IzqRcz2ABghZNl5K.EJTmRH6fYkuUygDe.RyLH0xdbYxG8nutz.rACTsMzT5hO
FwEqq.e+2D9+x16+hds9ve.eyTjqLnFEG4O9+rc.JevoyOM3hEaSygik.9cpK8mTkFvRN35O4.9hNuExc40qBFWHz/
.3C3MAUIDaD2T3t+D.mQV0d8qLOMG1SiP5.Pe8q+vN1fj+wpzV2.OEVJHPgJUWqA1/Di.04T1VOc4OVJaFDUn.dMmD
lB8DjxFxL2TI.dfbLZfVzYRFqcYzE.wgPkE9vF1+d3K7HE.ewOnzO8NCau6O9Sk.w7l0xHY6oB9XLuTA.19wnB34MZ
wJx6JM7.8AlTsiv4MIeCK6/N.TVV8Y6jxjWts5sLa.iU+4kxTc+eQFUMjS.ppvRZH3KlAB0T0vr.3fKJMAhqmQZDyw
3x.5yTBkNAsX/DB6CEn.9cUo2uWJRZav6kx5.SU5LtPbpgs7LF3Vm.mZLLtsLOxldJcefd.g+7Z6+bO++NOqkL0.YB
ydIRmMpzVSFur1.HRSUtioP8/K8UF2Y.1lH74G2z1zxoADVB.8QUoOZxJoIXodUkO.PSKfrV5Zyyi8NYes.p8k5A6l
oCPt26QL/.4AIfzcieBNdiELsh.Q5t2FMO2wjXpYybJ.sTdjZeFuiSfRG8H1.Fs0zHuVW8OX7q5IR.YkhzeJV2W9tz
x59i.NG/9ikYtkAnZP1vd.iiasy3aUTAze5WUT.W1DGNnslbSTlmNIe.5FrVbb0adaSSDn9b.yWshRfBUroOUTwlX.
imYDBUL3BpWkFC5A.wJhsvCiWLb66l1+6.UTbbUlcxo/oiWFFb.bvl4w0lpNZLJGvyu.9TqRHRNMCzwmRMey.umM+P
Kp27DdkHVu+.PmM2l9iDlGcEpMXg.z6WTkM+578z+jCpj.y7ZSKdTnNJyb83xN.qQDXiqYtRzhUf3PG.BZqAXr5e4M
E/GyI7.DANGNxqx+uYL8UB4.Nwll8wE6OhkNky8X.N+yaWcrVZS5/2J1c.oV2yE5/Dnb7WCf1r.dFqs7noXbhzMoJt
z.JGMi5LdJCTetMxN8.zr0SouvwWrOqF40e.AaYAWJ1bzqULYiKw.AiXyrywPygVApWl0.6uLOKSYuw6HNeoKp.O9/
m9D5Hjk6HQ78q.i4DoNHmU0dDtaHfY.n9rsBogZu+NoJ/AB.sC6puvLyOpe5wQC7.48mdK5iLI/LMZsh4.LbJdacZ+
6I03j74D.dGnAXpnjLYbTYms1.Cuxm9nGBFUNTOxi3.Tjpw6h6BUqvHU1Fp.E55z3McKsFqKLI78.ufFkS6w1jKDye
y+H.ARRPNOW5Zdj6RRBH.Q2BzbSQrW/1Xq/oK.pyRhVmtYGBiYRF/m.oVNcJA8iGnF1Rb6y.Jc2wHo9n8YgUHYof.F
jGCWCwwqR2YypVY.Bt4Pi8bOmOXyr1eK.lBpZutBfNsmiEv7S.0tGfUfLPDt59y/9Z.esuRDMfeDeaoWSYv.4ltv7I
V460FbXAAz.45oecUUhWLMh7OPl.0B5KWn7CJoZuCaXY.ynJp/lIJ+/7/SMn3.n1Ep6KD1QVULOsBg.zLK2/RX2W7v
JRD5+.yoD+J9YQSkc0C/y7.oNxWPDcnJuV8VPkr.YPn/l4Dl9M7K8PrC.yeULxDT/P5Vdfl54.s5ld/n93pDMxaoxS
.NBcMddZcJAhPBKQ6.07PIpTuJGU5H2u1j./AicLOo/EtJ7JmTZ.Ay4MSIU7N9ruodUQ.cyqMpXUBa84AeQj/.HATz
AfY8hR8wA+m3.awlygndWrKkuF6a5.LJbiclF6y/mpLeel.tVyY0vJh0ll+cyrL.Sg6mulOg78T/EvsX.oIWrnM02u
8ZEGso1.Jjmk+ZGiixNmzkuW.uWSKzOLZcU2LVQHf.vAdO1rnM8Ei6LQY2.LVXhnA5su30L8l1S.CS5Nk668wA1iX/
Ja.y4QFiyP9EFUbPZfX.ucmef9vxPtHKhS06.6rZvcw+v8fFKJcsc.aZh7RvqHnFqMoiyZ.VgaHL1ZCKQFG3g+f.ep
XvR3d2C3i1D6Lc.lf9vzDS4QIlnv4ni.8eVlbNlpPPiRTxdl.NvGGG8asfOWOIvbz.Bhug4Wj+7qNUqtKz.r/BIXR9
9hV8y+Bdd./J4+wx+TIN058Zsm.VZhD/pdIrj2nl78S.bn/vhNsadlhTnmYZ.1/vm3tbxcGH6bfuw.+TllZec4kGxJ
qbdU.0cM+SKTjeNoAAjqL.p1S8UC9mCEwqENgh.P290xh4r9vAcOO4b.fwBbSayonUV6tnKf.CrFLcmUPQMI1aSNZ.
s4I5f3BZuPRwFY/7.cSASdkg6VFsyZ403.Yp/grMG6JynPfDTW.A8+POk1VG3XVrEmy.CkCce6E7dVnkujNS.jxYWC
O5tBV2qnpJY.2oz1cq6TBC34a1zk.htqcQhokUb4PC1c1.pGhYUO1MrsJUaSnX.1S0fkmyHwg3CzIv0.WNfgZTyGWF
WkuBF5.eohGKGJR1RSSmnJy.Xi2v9pj891VKlcgb.gSgHLNXMHQPKnIdw.yXrhr+zvSp+uwzTP.9eoejlGyPpHSj5s
6.4j/HP0oH6v4+UqoX.uzb88D0qiHl5J3YZ.TM7dAN1qBu4F0LLv.Wu8J6X71Qf9Ah91e.q4NZ9dg7ksnk3cAl.Mpj
XlRvFI5Y4D7Dr.Oh6u+HMF8F+wKWZl.64eHcu/wLXP2vSsg.jpE/1DQckRAb1hEw.BBk5Rk0IjIR60NTU.r+l69c0u
908wHCS0.31RJskQnaChIStFC.ieoxKx10u/ssJKkK.W0gXKIuhjhy8+nR3.C8+EktWgd5er0RCr.hdTCsjtqh7nii
UVJ.zbUnTPdIo6WUoNu7.ckqdLuo2HR0w2YQs.d8bnzSReV9TlWLZ5.B00+sCYhFv527mlF.S2bM6UTB4XU/CIJe.3
u1SC5lgSsEOPR5F.qZaDEr4JZSYWZRYi.8QAtp2PpVS2Ux4BU.ui8hbhzjG1dwdMIe.XXZoHf3W3mmdoSs+.Rkke9Q
rvCtejTsJb.vqm41MW3tDsboA5c.VmoB5O2eaDsUTC6X.6guT/uT0dQbvluuP.ZxvjMh6rL9ns9e2M.mm08ffHsp+c
bhVu3.kKWTf4TLEGqbab8K.g8C/3wUe9JY929gw.hscbzE4TxDH3BnD0.FR1R7KrRxiAPHDiz.T9354HvdWz/BvdXj
.2gZxWLhS/bEZZsbK./906OuR1XSOPc/op.ilb5brfW2IBPHO8c.MKeTgKe6RDVIfVPX.g5Bh+KC1d3bUau7+.M3Ex
LfVaXTTbKRdm.+HKAwiE6f/JH5OC6.CyhZqTUHA3FTlKH7.ykqJdq45k63llysr.N0OknOWkLalUVNcF.dColQL4pr
3xBzkRG.X0yOjKkPYCNE0xXd.gOXYipwJUg6NL0FG.9KdkNbdm9tU1FtZW.SxZd0aTyQuYyGbxH.32K5jMOj9tv2QX
MP.dssAWO6gsKlpL1I7.bvjZkjrAiAUNvHAm.Yusy60VX3xkwvGO5.YNYFSn1WfIW0+vZJ.KjP0JkIV3l22Hu7v.QK
Y/ftmAxYpOhaPR.9pc6ajT5Qdn+snln.S0vAK+MKzFoz1nRN.LEEFBQiQgMnV+C7f.m11fXaUraB4dMKcn.U5iLCrn
aEZX6FHU4.WVkSz5k3c6fqZGu3.c6XmaJ3/HToSam5A.IH996J770Ro7j+Hx.zv4uI08aholtGGrG.GfnQm3IF747o
S1tQ.7BDhjEnJaqGHZJZU.EbhW8yQr78zC4MkO.i8ldi0cTcMqDgwly.kL9yucTgWeZkOk5O.GauFZ/u7nu9sHYuH.
Pedzz/ri8273q/9P.OfQ3ro8JWJ2UZpPf.gXBwhhnMjLyhO8Mo.YDqzNfbWhZHEwRi5.UxTy3E+u4H5t+J/y.NkCux
nQIaL7vtd88.SsqfN5LllwExDXO3.HOUDxE+7NF1Ix2Y4.1+Q3yWODgECM3bBK.f/PBFHchz9r5JPBo.6rewmvGQfX
Jx/WBu.Gkfy5uhwH9jvncOD.XYZPH1W4rkm6PXa5.I0zdyXGJvrjpXvfF.3a00qfvTCJ4683Xy.NAxvznGYflbuNxi
f.cwQrivuKuJNS1s4b.QkODezrLt8ao8xiw.XhgX8wDmlXEinjZa.hvXcy3W+wnNPU4+I.VWr39b03rwW++2U1.fhi
TJSWNDgNfMdPV.Ktv4G5BZosPwu0qI.z/X734dffgGMl7gx.AJUVLLkVcXfbbLe5.19w3PW0eHryS53b/.csP4rm4Y
2fLI3cEI.Os2tjpw23/5VHfkv.Y+1f1ZFtVXl14vVX.Xd6/6vL+VZf3P6Yu.b+qoAhLYb/O5N3k+.g7CQAaksRQ8u5
l1G.WZLQHveDGK5R58da.5M1Q/MI42x9rWIKC.fkBlN/6LUh3+S3kP.lriiCl5SuW5oz+aS.nQvbBfa/gPIYBZRp.8
ANuG5dzJaH4TeBe.sqp4w9U0DSoCo2yc.JB1leQxg3MUdwI20.pNsZ+OdYqUh3bSG3.FqW/eag76z/HRfZP.dpNN77
oRyMp9ZhYk.owExqhN61cgDKfdv.guj8LeMJKk82iyaG.YxeZA11Kj0325AiP.Sfm/vXBS3QFBGoOU.pCoD+r8IJ1e
q+RRR.LMJz1VhBrly0PusP.Jz4FwKHRBqXv/zqf.TIJfgHFCIdypIGce.jXy4vVZFgbNVQEYQ.NAKQGD9jkKgbHE5n
.7TGwV6QrEKqCRzTK.1I3RGJAkW8HOoe83.aMZwKvTNwWGv1eDx.VmdhPGZ+BOLq7PlT.djz2P7MroK6o3lPv.zzBi
poKi9EHrt9YR.u0HqxESPbDZJenqE.IqYQjgDlVfxcmtZz.SZSveFItSWuZ2Rdn.BZ2tOMrg35iamiUW.UYkC0tdWg
0EzkJWi./Wxd9NRRNAGzhZZZ.P/zmMDNer/jMXq94.bq1iXqf4rFidYl6j.+KxgjWJen5hHaqtN.lprYa4ozSrS2T0
o6.YU8lIo72tfrGFr0i./2DVPCO89i6eilX5.AUdveJEg+CohIn6R.ZMqvrKQrxUZakVgm.P02qw0aqMCyAszBb.ib
n3a7I/0/EKdVpU.mUuSjYEf+e5UFIFN.4w/FPVb7SFNYUtdw.5X+fz7xmGjI85/P8.aZRmJPSiK5+VIzpV.bL1b4Vn
a0IXUsPqq.y7g0RSUcLF2uU363.1Tvu8LDBZngZY9jW.no8WrPWug+c8inrD.MNY6q31w/Rke4s/+.rPzzxgZmlUt5
FVmt.M1vCVGvu5f32c9k9.XWZfeQmve+9tQqv0.nZUKXvuGwoU2xeJ8.lw2xPk5Oekcy6+l3.szIcBj7aOKTNcB2D.
P1X1qSvNs8JXVrwx.KsgChSlzIzc0JFkQ.plHAQJdKoZG/LCql.X3pxOEcjYxwF51cb.kKrZCPPj5adlB6ys.4hb1N
RzEQcx52zEZ.hs5RE8dDiB4nSc4G.sLSYqkKMhpHZnrjg.je1m3WngC0yBv0OK.xOZIn9iwFshyFIbs.HvNZwAB/n4
AIIa9c.HFMumPiEI25pHOMo./EbINsksDA8mNy9+.0WGF32+Zmt80QkXn.CL6Xu/4Cjw9FKePx.IB7CPoE8w/dYx4Y
n.FmxIRYFl6CWswDxy.mWxLilxWqxg8CnL6.OemGSRZBya9ee/7T.T7Vn9c1q34Mu65tP.f9p48eKnzY3av/1p.lsJ
C7waBrW9aKWyK.Y+P7kqI1xc8FVslM.YdRcCmR+C1QHUNiF.e4mXhyvzWSD4MlGn.IU7wpIWBTN7HJrMJ.uidEcszU
8TZiTMj7.681Rq/sOvSE4sRPz.TOZT4adZHV0qhIU+.0yOqnnyVBAoWiQIB.hv7cZvf8hggSIhjU.qXJuukfPhKPxl
MQA.ZLJwEfv5pykZtKjZ.9f4zTNP4H5RboXl5.oQIis1n8KjOxVzJE.mYCiP5MQ3WnBjzrB.XBacSpr/U7e1vlrl.K
xkrmcf1YdQI9zpI.vGm+WzCm6XNov8Cp.0nBKWURxUMYhzAaJ.8eDM+gvTK1FY6tDt.8PwGE4Hear6J6BWy.K50Rcx
0RX6AjIn7K.fZILeCHq/eqB3aLg.O4DEK8Rz2GwWT+Ev.8NA0xDzSlVQ+sO9M.S4rRE1tJ0weaeVI9.5zssq8U961x
zXTHn.jA4zOg3VcRO9qoxU.7Q9ML77fAU95oRJ6.y9nT9PQwUemDm+N+.q86bzQE33nNBhmGS.i5YHyjl87+T7fAEQ
.vNm2eQRSe5O0R48z.zIXqJwxiUhq8kOMo.AibcRl9/YALTFrmO.rsn5rSmQDZfRuXeL.LShQLE+hXLBcM4z2.Jvwp
E0cpuUTaWpNs.DzAnZUxxfdTWScUK.Eg+YjW3NhrUqCm66.pS4RlJoXxooxbas1.IQnuo11DhSmXD6cg.ptUB8wY8p
KGSF7H8.mNxiRyLihfMn+I1k.LJONZuKEP9I0N+9h.x96CIJE+FisLxN/v.zaxkzdGJCiRlV973.++EkmlzMlM/PTh
yi.xPobcmaT8QlMW9eg.pIzX39hct30X6oqr.Zv632sCNtLflX/2K.qjxD6avmmMWTb08Q.r+dawzXjkW0peJSw.BK
agbezbDOfz4jrO.b3Ywadr3YZuo6z+P.caLh/xBRLFlrJPgm.tRTm4DRphCuASObj.FGkc+JJklv9P/dkG.23/Njpr
78HjowYtK.TRHMhJnnwQqSgH5X.p9OfgeiTuYFi8kee.WQ8ML/ymkfVT+JrS.jYE5P79DaFaJohyx.4JAoCIkSzD5V
xmFl.isRQ+QPmXXUVZyXN.iMkYOD1PQEaATMod.yVpGcjVysiFlBEiq.RULRsGRWSk6LTIBq.AKLekuiDbxHiNDsJ.
ezTcpzKvxLQlI3x0.klcOGcqS3/UOkjQG.mQ6SV7wDLfvBnZFL.wZJH4VXS0UrBNIjW./e21jt4dvz4+eMsO.e4f7z
V67y8qK3VSh.AZUcHZu1S14VJ0nJ.UK2yKUjPfoI+vNwS.xyITeQy92vc5efUN.OHpHPgZiRYh2o6Ef.PvxgJkv87s
hSsUT8.aR/A0sHOtVm3tdfq.NtusLBPDHr55095p.N/fY9WZ+xaJU39Y8.I+IPFkMyZBd+SJMK.cmUVjzIKfGXZRB2
O.jAhdZXf5oGQY/7z0.I3MSkBAXnzfAXWpy.CQWlyaWxcdl8KtSJ.QPmCKVW4UwNvbcbN.FC1eo8dPqA0yw1xW.67z
6nwioeINRdDs8.xr3duX76BP56XtEr.AR4cHtC3ObtlyQlu.MC2ZzBDfcKfLPCO6.BRJJ3Brryuwf3P+9.2kPvGlbF
Pe2C5J89.NB0P2MoZSDsYEbjO.Ouh+1qXkKGW4s5kb.MSPhdqVRbP+ZmZ7E./APE61KLwRK3cRKK.ZRniwxB6z4yRy
nmS.GqPvjZh4w2+5NYax.myDWCZXjGlwGOUdj./ngBPx2p8RLqLGqS.yTuXU2oqar3Oy1su.PaLK2mKMGFJq2MfM.7
pKXqDgKD5eXEYYP.N4BOAQsaSm7WsngU.Lytl5Ki2ZGFggLR+.wLbgSkFL2Lx0QnNp.o2Ohlkgo3weuf8Uk.D/YJg2
RFQl+V8b0x.t5Sd2eVyJJeOyl32.Jvu/iuY3LZ+vAQA=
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
