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
H4sIAAAAAAACCu29./1/bOPI4/Dt/herN.LcmWBAJtt5seu00h.bXPlS14kbPeucKxJ.DHFjkpwdQ7mW//2Z.GUmWZ
MuJQ+nuPe/P.du9asC1pJI1G832+.O/L+E/uhF7HqUTxu.Rs3BlT/2o1nozibh.ynds+0H/QIes5Ybj.5nTK3vvjwe
QmYq/j.IGDdw5133aesF4/H.XsAes8OLC7/vu0Hy.1St3PLjxB7Mha40v./bHHytebFeyuanZw.fMBmvJMy/LsZTfq
j.CPqDbqBv2cD1g2o/.mETeQEEBa3DjQkfv./CCodm/8WX/Iyu3O.9RNoDf88W2NHu531.veYBi9wLT/SUAVNO.ruz
BD+50WvM+edBB.EMOqujP/bOzNzuLp.wJ154dmNPz4Tn531.J1fUJXT6M3vjjWOc.YjQYVeGjaq1WY8fH.7d01djgO
8MX3NI4/.vmRuJId+JCCazvzJ.GCBqxrNJdc8fj9gA.ptafBbdsNkngc/v9.STyesWvfZRM3ng2r.oXcBWDCsziYjb
8zW.2c5kMvI9DlO5vrHx.N/rW7c/8a0+u9jSc.fLpdY7zJ2Lv2Qlic.a1hVGGngRyOxSnvY.hL5lES0sQT6+nflX.H
vba4C+r/aE7vvQe.HummbuhelVdwJh8A.s2H001IHR2yPp/GM.bTPHWTPfimXq0cQs.72Fxh/vebDgZ2N7u.etd+3z
twYXb6W5r6.aen1JOx7R15/Mr7w.L+PQS70+8G4OJoPM.0wniJUfLlcrKSqkV.hpOw2cfN7sDWeaE3.7tNwO5PxzB/
HnrOC.c7yEPY20D+APfNP1.A28MGKG+/XDgzWpd.L0TAOxN/PNt3x+6l.F542Gl2vH4f+7BZ6.m036kwA6EF+bz3u3
.Uw8+7wVRfXNl5SIe.E3Bs7/BNuXRVYewz.ew+fe9W3k2jGnA8/.nLLSlcOqsBzeZQjI.ONiZBJOQ/dMLgskN.u1M9
HL7jHaR7eJzT.w5vQg13TOnjfPDqg.LlIdPCoMQuvoyDqJ.33J6OPIGL9hsGEIv.pSu9o7dHjP8xOio7.2w77gT3br
GS72rl1.cTIrs/AWGvkXrFzC.NrXjNqsCTWTyt9qR.e3PcxjnuBEBVeMd3.8F/fRVL2+W7l7dGK.DjxQYliXZqfD3r
cP.dg/fd4FOvT7e25OH.u3N0+Ns/Wfug22vu.7bWOiOA6dvhS/SZU.URAw9oWT3B1OcnUK.+0WjU81O29L/rhuO.3o
TubRp8Bw7Bq2a3.xZcTEb9xQgjvXu26.M/dEHmG6DOAwvGof.sORbanly7o/hBSBo.N/UimFxG8Gbn9Zuz.1+29lva
GCFUNzy68.R5p89tpoGcf+oDb7.NIO3B93uvtZv++Bk.HEVXeCHAy95ml5kv.k9tKfAGbgpeZ9gWs.JHxUGwQ4nW6r
d9w5.a/3WSl6Lq6QaebN4.KjrpdOkT0Yk3vm50.b6OZd3U0mcxO+I9b.myfiBulMbrywOwTk.P7mu1zZOpvh7hL9L.
oI8Pzg6a+3w91Ppu.wKvX78/eHB0ed/RX.imLhXsWzi+cHk1eT.K/gCaFz18Pwj3EqM.A1HreZ8AiXuvn7fG./ckAq
Gi5dOEGEdyz.KxeAEC5exqUBA1x6.WaaVXmM4afgbt68C.aE/0EjtuQ3+M/kaK.xHbp9pvA6akS5WXV.jgtcBHT2hR
3Gs+oB.cA8rcL6+Y9UH/QMd.dnutDqvDBUiXDQCP.t833bCKv6OQyxiMQ.4BHgN2n5yrsCgKuT.cXBbeXjAYMWYs+9
d.xe6MjcQt5Ea+uKH5.6QeWA3b1xo12Ap9D.D1T/fDIJTsv61ckp.kHpQ64X+VblSAcx7.S3ffC3jbSX46Tn56.Tz/
BNXbQfLXXOnvX.hd+JtukXHRIzZ8MB.GuYBKuAvdfhlpdS/.uNybuAMPL1+OJisr.2Ljc86KZ2F55disc.xup4MmOZ
q1d/pyYh.kakUujcwwksgnfjr.G29WxQsTbk6WGoRV.JdoyxGH4tcnSdywS.wUnYAkyWqM9HoZGI.q4PJnNECdmduO
Ct/.AHYoPN349Lr1+nWF.nrfGg7Lze+hUkoa0.ZNS4ekVkfvXf5ZOb.x5Xtcu2HSmkVFxBn.8aG0j2+96EP99BTH.k
b9unjI+Of43dYff.rxLxP3t72O2tnopd.1p53Do/geUWbgUmZ.bU8Ze5fBNeCCI/9q.ChfcAD68ikfuuJF3.xdj7hL
WzQFxpmE8F.vKVyeoLH3dYRTQT6.KseRFzZS/YkP4OK7.s11+74cAjNpG6OEw.QKw88txBAuObeOzC.zMScQbr6hZX
/CR9N.4akPnDZymFduFI/U.R+duGFfYh3+uj08d.c7PFEIizcsc/HIxP.V/XNIFjoAGaXRpzQ.1Led1Ld8wezfHsuj
.al3H7FPt+DoCz1Rn.7y2ddZrdbrYz/nRe.ZwZZmIWxZ7w+fEdE.j9Z8lI+JNbXe8mTc.cerCyUQyiFxw9SpL.QYqd
DEAq2EqD/DLA.+Es4FIN4FI8vG7k8.as6pGMK/jekknDmL.Pmgg0o9BUmlM3Si6.mYSDvCbEmzxtrK9n.WrxcMBxSw
MmwwS6D.ybkb1MKpP60FIFxK.XuqqsfV0Y6PeQHSp.b25Rv0+ePpvHC85f.XFO4087ivnnK+Fo7.GgE0W2YvNkUl9U
tQ.HkS+RMNfYJGM81gC.OQnvT8HrHIe+Ln+u.pI4sfFxDcFfM45lI.l/i+A4udogvw9Bh2.pj2+mGRoQezLjuUn.rB
pNA3/GVhura2zT.csI/wNcgzR2Pvajv.Tj1kqbsEAAzlf9g4.reQd5Niv7ZBqoXrp.sU08xfO7qsNJtx9q.cf7EO7U
cIM7PInN7.jOk8Sa8oNQCYUytK.4NK7NMSiRT2P3GhE.MN1+S2u/md/+fV77.J1r7LVv7FD2CGVbh.ZNC/+p3QrP7L
rf53.o/pT7aR6+ri0Kr+q.EXMRvfdnw/JqDdBU.PgfmQj2VGARyL3Po.7Agy6Q/cEbt2A5By.knuNlGSwqTEDsuCy.
weTK9ZGO3q3wk9Ix.IDsZSGg+gDxzSq+D.GbLJxqPLGXv29OnW.UwMSRHsBCfBGccSA.So5cVq/Sp8mQZdwf.nbV7z
6cpl+xY8q3v.zYkeC8rGBkgiBHUT.Iw18Hy6Lcy+E5zCq.yycIzHmicAPQvVDo.x9IcPcB8NQU5Hzl6.3HeEAweAuw
q1ajt7.bZALQhBVkYXUOkL+.X+21oZXS5qex6XI+.WcKoP2ke9w6re+2D.d6z5DmRMqQcoH3a6.7cOD5h6ILHynB77
g.z0YeV+jNZc/MC0Oi.B1ckVlvA4sHH1Z9Z.6xPeFfjTWyDNXsg4.NYBVBzIp9aZwLawP.3Gh4PnHDwdqiu8Ac.mXA
xgF2K4PKEqx2h.aOGiMjhl8YhFcPew.8rkfuYz2aOwCi04b.sSqFaHy+WqktGrcE.29sem5cMqaP5pOUE.P/DRt2lk
wdHR2eDN.OTbSz1KA0uldShlp.fGhcAhwblPYxcw8M.xmlgD+jEUgvYYJas.OKDqNCK8XmMS+IF3.4cbBrOIYndI8q
GM+.DfxRzYKZylD9bZbS.44EyEVf/TRMfGsX0.UFxw5X+Asf/ceXvX.gL87d0IQ6BwLzh8e.Ht81fhB/OLOf6ktX.W
qGQQB0o6bXq/Yet.1kngWuVPd1lZV3oR.ViClfIzGhMqqouyr.u+0uNVi1DLs/GXgM.dQQ0hXxzg9S0FTQ1.pIdRSj
imzU7DO3Ni.uZYAXXGhT3HfHccA.9jozzhfN9+3Rt9O9.bAIh684mU2ESWo+4.gjsC4gBo/z1zr859.3BXmRoEPFMG
NPBSm.K7CMR7vwFG1h8Pqb.qWDGl0MPSA/SJ2G0.+p4JGDmIkXcFH7gh.LPelGzIJIIL8PVy0.N+MAZBEkdX03JJXN
.d2wXyNp54BXCAxR7.Au/cH8LBH8ZBzEfp.7uwL8k/XWOhFyDKw.yEV9ER4DbpQAehF4.cIkpIB/RXYV6EmFJ.YE4R
KByrvkQSr+49.uiMeJ54K/R+tx8A6.CFAcpV6MuHqx2CBr.ugYUNczGg80uigLa.s+7uO/23eIoziiah.k5B6xNNko
gCL1Fba.ocZFBvIGuAxfEnF1.EgUyDjRAE65/Hs+8.AYILLLJ3BjQCX4lZ.4I/aBLc2nTy1FUGW.DDYHLFr2ajfwvC
ns.AarZBhEIF7iDB95M.Wlihpwtoyaryh11i.GNc68Xng99c6oX8N.ALHqLr9uDuPZOVJ5.butiTTLNWIc/AuJz.7e
lDHcU4zhu4JaZM.qahzppkog9+Y8PJO.7G3eD73QS/R5qL8D.dJsG7i1tiRQMxa4j.QfzC8qBcABTMARZl.4AUe/LN
Ro/8Aa67c.aMTqm8/Fg82fS2O8.aPIaqi8XN7TuZh2J.9Vt3ChyxNHVwSvUR.qBh2CrTkgusz4DqJ.P/GbaQy3GFqx
OTOr.aWm5BSVRuE6CAQpW.ZV3VKq0scxaI84+V.jIxO3SnpXAJiyOZi.O8hokAw1B8cTzQPw.zCAxQAM+f3PSNHQF.
KOQ56pWGSOCB3SV2.eOBfErupG/fp+hF3.es1RzBBQc9g1QC1x.2eKl1A98XBa4AfCW.ljIDWjkFT/Brp8sm.aIqHr
ysrJfj7rLm7.3z44a3NFPLckCg33.YAozQ55QIH1vp4MP.PH7YqnuTvhuQ1LW1.9fwnIqyARS24EOCs.RsMcqsq+qG
XKHBBc.8JnXHAxCIidKLPxc.X9u6K5/UxE+Vz1t3.KCgSU5lppgmU9c0f.T2p0tpJRu4Dt/Zkc.tgoHDdicuqbi5tM
2.uOzUOslvzIFXdG1i.1wOJELcEyOcA9mkE.v5bbgm1omD2CAFpl.kxlQupmPwmT1BjXH.sIYoBw5c/V5VCKBM.t4p
hyGFZ1pB7D2K4.vTkjUeEGnMOj9ps2.CHTJ3pf6cRi0Pnlz.7YH4DTf5qcsRiAC/.HYez2TRqrK+7U7/m.T/2L29ok
vMTLRL7w.++546P7XJxlOf9Ef.en2Qf2pwXP4LkgWg.On6QXIAKLeU+aYRC.gJ2RaLiJxhlPpsJI.9bvzw++OA4Th+
6QR.qz5h1YsImPRqn+N2.FT1PgC6yp/Dsyv1E.v7PnrPoOGEacqiCH.WUFnrwmM5W/t3s7h.bouY/o00SFwVjVi7.z
dXa+UQq0zs1W3Qk.SKoyN5YavmDnsFmj.lFZcE7LSijSC9KZv.tceig8d773yHiE26.RS2xCGpfvyHtLr3h.xw8IyG
mjAXSldTWd.3UJn9C5tThArhb3u.Cn5WKge9qXW1vsVK.SVVjcuCE7kpvbCqx.8gZU2qQesdCkZbhK.H9wa63ihP4J
Xo8mY.CAcpfYAfAxlp96BL.yiWkMclB505clYYx.IefbiU5bKDr57hSv.rHNgh0MfxKYy+jSs.sYTTXGPcJ2GNTaRk
.mvFC+IYGbLGE3+P6.3mZg5SsG0sm5Bxy9.TmE5cVROORLx4KII.vK574ZU1ZXuwplTv.AyBI2q9jTceStj/j.p8L2
TOwMZzDoaW0P.0AG+QR1nfWOTNL64.19Qfi2KQxRjeCUDR.+0B8vZrzgoWwnOFY.4CnNXwKNtz9vSbO6.LyXVyeXFH
uwYjAjd.bFmIZt2gmptPNlgV.iCsuFatO+BwXEU4Q.YZFwChcpB0dm3icf.uD39O2cR9WqPrycj.rwq0Bb1YYVxWPQ
59.AQoQXdxPDhC8iLxX.wJ72Oy5wZLBm1R6f.DnC2fA6aRx2JPCtZ.Eqp2Scre3kBe15J2.2DlLDkMBvpJIxxuQ.ww
Ml35c+45h3cPbP.NOawFPVDfzrb9UNp.S+h0u/QIb3OiffoD.pY0hfETODqdaqRFa.ELO5Vasz6aOk1M46.8uD5Ty7
sUoDc4QE0.QC+JcjIFR0EmvbCq.XEhGjyvlBbWmtUBW.ZO9wp7nX7HR2m72m.bKj5TOGHlazMpUF3.RgLWIuYvgVo/
AjuT.6a3YKjUr7sLFd83A.AQQK9eEusF5cbR1M.Rm6QoEIKVTP0RfFE.NL1+f73v04/Vzdrm.k2p9o169fP7Tj/0f.
3UENGClHLFCvtd/h.C8If4o9KGdv6NAVq.U22G/SHKCvYm5sMz.75OjsDIP/0vjcyEg.7Az9YECrZO3oCD1C.YeY4T
1QZO8nmabx5.nlyAClJDaoar5dmT.1UVbauq+x+eE9w8B.cM6gGjVID0tHV/aQ.GFCEXwugCciJDNli.naxpeDc+V2
tgxTyd.oFims2bfcm2Si6lP.gtwRXKeaIKIhtPpE.XlTSErZV22SGF6Od.hvQ2uykS0tuMlqIg.pqvk2tLNUO5GUbn
q.Xg2ePfkG1AUmNI+4.4HzJA9RCWlTQwoPQ.l0t/NozPyZr26aMb.oWI+Xk/GWA9hNiBB.RusByPXRbF1eOet5.a5W
mImor+BulhCxA.l9KNtTebUUHaNJt7.1JN+Mic9GfuH+efd.ctpn6rS/Qm7zVmH9.8qd+pp96C07kHHox.sbU5y7n0
wVezmH/6.te+yJGCLKTdl+/nn.js0pEvCewjDmn1/d./9nC2Ip+5h08GEX6.VaeW2fJlvn5EA6Tw.4vI2D3Oob25ua
gIG.kBjXz2PA/GidP6lu.1OpPavXMiRLf88f8.lyJH1GimPZ4VPJ43.c4+n7CZzOvUVvgfr.QLRqSdbhhrMODwHw.M
qzDjSImqo/lyciN.TkYWorj+9cOheQ6p.4mu2lodVS5MpcZLy.aZQ2UbESDzNHffAs.4XuirPPpCEd/HM3c.IAA8KR
vqkerff20d./cyVJAjqGfyKZLBe.+xGu2qc/Gqr6QfAP.uL7htRB6j4DyiRA0.EnoT6mD1oEF1bXK7.R44h/dY38uf
MvTv4.0MK/g35B+pN5ULtG.a8fE1KureSk1SqZF.VuONi/0rvmShF135.6TVtJB07mjecoYFJ.ImSyahj1StfFPN2g
.P+pmUkJ+F7dLRRvg.W6Uahzn0wlsRmyKg.WtN2Ufxcrz37adMx.XHtMRY1wFQ2ws221.n+ehfzmcDdyZS1sK.qDTz
++smIgkYFCub.f4vIEbQIIqdgZ2kd.171X2KYyV3gixs9+.YtmPjJs3/iHtbo4W.PKOZUctQhABpGGqG.TXBqnoIwI
e1coYNq.4Hg8iIdzKATHdmIP.XtHGo7ss29k9IMqf.4cUy6laL/hBQtPxh.H3bstNE4QlN6ee5G.rbP6/qs1VgdM3X
9V.kQTu22iZn5CWmTwM.uQGHh+awMlyqFBLB.pItVe2/vrPu+3dt5.y75nhmXt4YFLMZYq.lChzvyQBQE7yY+3c.HT
kLvDcoisAfe5rY.66ggje1S562Qah0V.jgFPO+ZT9JeHp8ep.b5vdLjx9L5+2fuu0.dnqt3bPd9hH8ACu2.bZgQ5Ge
Zdd5W7m3O.Crfcp0yan5mayGOg.WPrbbeNbxF1pLGof.1pAYATKSD1ozCKiH.crKCa6pb+DGJG6ys.mAwGxVvO3PDS
m50B.Y4RBl2tGmOYZnkZ6.Pnc78BjtcLRLokAa.amu/oY3lKWB/Lw58.FKSkQxB5gF3FLoMH.wGvAUUbnYB468e38.
0AgIHoSvQKlNozqA.owPCDScl9Q3XLyMa.rwJ0kqxx+6DycsLL.UtI6/Ow/sX/t4jY0.GPmWVXkoSAS3KXeg.uLyon
w28/gT169EQ.j3hOkofH7GJeMgfd.Xe2xdGcT9oxasSh6.HmWMp4exorHGO4cH.r9tv4Cj23hqBxdiL.GUJ81No7bO
6evd5r.vsl+WQs9vEx4uLAM.5M1+llWJrZS6u+/y.G+Q4h4mmgBP6bM2m.IjK6e9xpHf3a7h4e.nSEK0Tei3YmGQPC
1.AL7b2z087mU/VnAb.38KlOefbMy+Ufe8e.dM9eNXfewR1Gq23O.cxydnbv9EdyMH4Hh.xO6bR29aSANTcd28.f4O
WQN+H7w9oZ2wf.pyjMih4dnaybGSON.H7Q7TF/Y+k/Pa3X0.waqL9/vN7jvt/ebT.p7XNp0/QRcsIsk6P.oIdaA071
jv55ttva.a/5TfPYUUPJta+fd.GYhDsG/NPXxY31gp.7Td/O3vdbO+pHjf5.msLVAsxYVzx8WXae.1+g/zszSf05F9
trq.qGB2eZ3luImYL1Ou.IuZLu7tIuocLzjHU.rjyH8mJwDVID8Qju.wx01Me7QId/DMuKd.2O50FeCV5O07WID2.G
2OnnORl56j16xm/.a2k3jZcHrdYuHNWm.Ni4XGeQHrc5Ze/c3.veuN5F1yQ5/tNGFl.zZ7RMHrWa8FfyFGm.hgWAhX
P2GX6XcMZ2.DZw4UPeJmpfEwYyd.V5k29pTp/Cq6VDo+.Ht/sfCgR67lLDp4i.7nH1Fv5U9/ergwF7.+7ZxddWIotU
KJtaI.LjOhK9STMnKz5mCQ.DspO0abqr24QewKE.InHahheImhp6olT3.JpfIu6hJTmHINQpb.evYEpux+enU7I7bu
.6eaTzefPNwo5N2En.Gc+mC18oojinid/M.F00ScR1acsn8wteF.rwQ6q/g1g2tUar6k.5yUfs4dvQHJbPLrq.6Au5
bac2Rkxh4Q7k.+S9lfXS0LDMo4wou.LhWXa7Dy6mKm6BTh.VsF9X0UIKEhgcTDT.Av8JdaLU4mQ7LDw1.pTkI3Rtkc
1F1wAep.pJCEA4Z+ZvJbhLqf.oGo2g4D47B55BLgE.G8jGZREaGJi9VfQA.Quc70mfYAFqcmSDl.yEerPidRQSZYCP
+W.+8dbGxjRdUFUaH2a.AhnzBpyctTvq4PpT.3XMHfi3o32V64uRT.bugx5+AXRcrU5nJZ.8etRsKKFJZPr/8DU.a3
FHbIp/fql53hVE.2gfAxRzsscixq1ZK.hrCjNGoTfP2pk22g.LUNGnWR1O9KHURdS.HsUyz5cYjITnBZDq.GHDf7Dm
yg8XCt8Ki.NYLMFL3nkF4a00Md.dIe2WJ6wSD9g8mmj.0Y6QazgMySu0DF9p.KJ8EOYvfReR4KxM3.HlUMEPbdkVcl
ofM4.DBQEQ81Xb6r9HOvP.b7RfIqA1PGkbD+V3.DBoR6+gmIS595o3u.gBktlc21gBXETCTp.h9ObysvS5yHGIk7v.
nCw1M/tUH+ozpvif.4W0EHHTwBhDqxr21.cholHv6R+Pcf0a/V.XaA+FOPE5V7/E3NE.TMn6hsOqwtv9tXvl.B7c8v
nuBn3/WMJc9.MWe1Njq5Xrh9wDvf.jcgNUIlNyLPYGh0A.cr+dTBe/h97kLJzU.ITYB7U7CxDj38jNa.P3G2PllXeI
wCrtK+.B1jRZ48NwMXDu2yf.Re2MtCE5vIeGBC/N.BZSTVGIF9SMnn/KK.NFY5+dZ8bja5aI8H.3ifVPQ/E5+18/jK
P.EUtDrjzn7zIoezSY.UoJREJys2Nr/psEo.f15ASkEMofnruNHP.RKBk2WCdcphE4siL.JsG1oIw684MJW9LO.y8n
DQm71EsCk0Z1t.O12AORUmsDuOeFQA.inNiTnj/KJAW7ZdJ.nCjwmjAber+ZhKP7.LTxCqs8Lf6+1O2Ks.3kSkKJi3
+Bzv9fVH.4fTVLeZ5IIKiM5/a.pXN5syaOmzho2cxC.yJ1i7gT65fImwyQa.MX74NUX3ceVR8n9b.jJ/ifwUBQEHRs
M/x.rmE58vsFiNgVp4t1.1n7Nks5yBszwVMuO.kddvCvnJWIBolln9.FOufne89l9KEAEXg.Xjym0aMy3+JZPG6b.u
3zvwM5M42WCOzlv.0K+jHlD+spn8wnNT.JKDOw4pciKW6U+za.U8IMrc8coDTAjFgA.y9C58/26oTetQ89B.2uJL8E
fO+V6T1OlZ.mUCiGDeZARCa8Zg3.A895vtkE0/9UvM5o.AOC+eUUmAO3Ia7J3.yn6QoaypCw0dsqKU.ZCyYlebAnaI
rWOFI.cWRf4ohfYMdTxVhw.TzaDNb6blzySALuM./QFPIJlweW/gUVrH.ckmzBvnm7bu9/cZJ.95+AAPsnO3EYArwI
.bTgJgGydiDwE0Umv.P/WnJx1MoO2hdfQk.6T46oUFNTrvEvVMO.Iq6eTov02sILWKwS.vNZJ4qkAPMzUC2e3.zGwv
kx/g3wi0F+Zk.k6ipL+Z4hmAMFGAM.7TDXVI8jHgPJmybs.XrIMnKLAuic3aEHh.qVIzuvSiVGAkR7XH.22lJQGfXJ
Z9+luHR.E7kBV4cLDByzsn1F.u8P+lGn+WUpGp/SW.3SlMs5xsSjZ0lc+D.BA2+fAvVIV+tzih9.5L5wsJgw9Kw3qX
IP.NUoGJyW7Ml/DCoq7.U0CVJwW0ITh0OU0V.1vh4hTUiIKiMqtCH.zOxh0KGV/wWa0b0f.aqcwlhmmwlx9d5ov.i2
YTmJZaH6tSNE2Y.F1Hm0L0R/pEWFWna.Slw9cm+WskTIFKU4.REbdKS+FBIYvEi9f.h5MrwkyjgVKlYkvh.N8hR1UY
ONTEAvslR.tytgBoos+ITjOZSB.8770BVEA29DLogoO.jo6p3iyNKYVsR5zH.UoBJwsKxXH+UJEyc.2QPw7wV4GuaX
JhiV.gpNYSP0M98MMahZw.QvSnwk1u/SKIo+EA.LqxcUctKoAR6Vtud.3qSNpkubcFQ6T4nu.iTgM9BKjaD2SnWpv.
PCnHk3VRcEYfmmHo.3qLHIZYFwW/PK4Zq.l5tMP7zyZwIaKjbR.mxwDQFub8Plahs+U.UGNLALxTlnbXazcw.oU71C
iBy2D7EPvbO.WxSCs5y3AmPvBr+t.1KRyoFzJqLtan/pB.PPAGyAQcYW2TSC70.h9PTksff7viDMNGV.fydnycTbAX
AQ0fpO.e/cIvURnExZNQjRW.oN9OQIm3OIsRUvfM.7YcTQHDJb1fTkitf.I0o2AEugs7Jaqo/x.jLszWyE0SRJ9m2e
T.TBK18h5ljtb1VY2h.npJO3JakVQjn9L6g.bc4KBNdvz0v3yqll.Nufr1qbekT89iK+Y.YjrU6ZHTUN+SoMKS.QTk
IMl2IxP0NLSRb.Pvr0WvyB1RoGrLyF.KexEB3A7VM+RFGpf.afDxLG3c9IiQ8m8J.FPWRB484O8g/f8zK.5eo5bSV+
mB1B47kU.1gBX+qHT3YnhJr/i.vMXpy8+MTHxJ1y9Y.i2f2wCF1m21JYPA2.Edikzy+GWp76wtST.Aw5A6coLL0WjN
L76.14SsvNuMBZ03lFvO.pVm0a/vX3JJNl4j8.7EO1foqZcGFd6pnL.WMKwYPay42QB4EEr.WYP0Pcffcf8MA4Sc.0
RMIk46thvGSoAdq.vSStxGCbSUh+R9Zl.5MNkltFYLtGJJRsP.DYo2zVI5Q66TZlXb.S30IXHwnx4yqlszT.4GBqXv
KDx0nElVbc.QHxVDTz2ZPOnJz89.+3Hzp6cVk5EsNocU.YXVsXgnUlakSnk6D.26py19M8ibiSXjdN.4hO0d6yJ0ht
wlDCV.4btI+yiUFhV1b+f7.hMn2K2kizh9nNt10.hyMD20CkU3TSm/9Q.2ffSLNwfkTnQ1D4Y.k97WpmwaJvaY8wHd
.5bm3/Ck7mIzd0QzX.zeJLv1Gp2RCaY4pA.HbF7wNch7n0WCEHW.X4kJd19gv7e1Tddy.CWND8hQyJmDITYLF.6LgR
Tzoq/aVhwYBK.gyCaOE433/XarzGC.RDij04JTWEY8o5TB.Pvt1f32v192p2KSx.i5vudV/IYknyzv1p.BE+dApIWb
y6c2PDn.RPBFFDziOe8QA5lI.UlhkCG3Z74lXrTHP.JNoL4zkcup62ja83.z5cY4nGgXIGBG8QM.7tnLWGAl5YEbeT
BH.oFp27N1mr4JJfyRK.8emZhbUahY8qYsR3.Xjy+vIwD2GNrd9u8.s4GPtz2KwBo7SVSr.ITqqmhkdeDqrgV91.6T
CNhnGEmSApq7Zw.zj/e7bBmF35pN3st.QL3AvcWseOuU8xvG.cq8wAR7GNwFSXfuI.dYTeEnQGKIcFAi9d.PQDKyFR
KkJRhoPXe.TqfCaEUOD/baBy12.5eHi+jI8YOaOpxRK.MXaH7HzSn4SPkol1.W/vHTeYCTzrCOiCB.i2HZPhtPxlUM
MOC1.H7+ndaVMjliyImSz.ycwN2CTwhrBhIY7x./nWHd/pQFJDTAYCj.F4/J5k2QkBe24Our.9c1nxuWDXtlSLV4l.
p/IfjXfSzXwzc20J.9gowhbh8PkxdOoNw.f+/NH41fn/0kfdLX.68/oyY+btfoz/mCT.j4cPnmufbG4+EX08.oV9NK
Na3NgEQsTP1.GqdHkVf1x9UBqu4a.iPy4+t4IZYgIpIgM.QqwxreTmGqXwD7xL.t3/LurvveJJFvuNy.g/nWJlinxZ
xdeVdi.t+Ope+vCd2fHB+0d.dMAGojgVbjcMHrFz.Mu/SaCLfGOq1nm5V.ktwGI2/Q+uSlEpwA.v9hzic5jYuAXjAm
9.fBK3cbdm+fbg+Pkz.+Fjq8FUQCkMtZsTK.n54/q6jMSekVcuy9.tprL9KotspMH5bMn.c/q7B3zF+jMh4wld.Vuz
6Nm1fDN5vRiNy.rQ+MrolNlDGTv0BA.VpRfzk32wOs5gGWE.RvVdt4r9Vw8mB3Sy.nSxh+N1gMKrcaZUq.YArizari
NuDkuyoX.guBLtSbKIRVeGWpS.lAu7z/zwWH3r2Zk+.MUCyGo3N6gX8aSz+.y6kUmn5yfW/WWHNv.7/C94IVmoXvhj
4D6.U7pVKtQkyQa/e1yh.1adbRAsBQvN6Eu9T.WVl6eYlVQNI1d3Hn.LaxggU3UEIbjQrcS.JjoQixFMJlMMrmLa.P
YmX5g5Pa3Lv+e2J.fr92khkMSV1jjUYd.bqvnBZBBzPyJnDnW.gP6e7b7dAaH11/0b.N/TYQbPH1hlljuG2.6xDzeO
IXz36sPnt+./8VoHjzsOqiLvsgR.uAfEOOmvBTmpNIy8.pJgA+f3BLj6jfArP.lti3p3LfMFVzmdhQ.wlDuRfiYyYz
N9J7S.mKt8zvfeOOiriiA/.2FIAp6t7QDoIvFNo.E2XGayExFnHvux/5.VzOnob7qCrAir6NN.Y31OwQI7GX8m8YBz
.aJoAMfKYCG/E5Ac8.upGVuVQzGEc8icL3.epB2yD0rqY4eF19e.KEYyK6t8r/OmgF4z.d6okCpA5SDT8ro4/.grAT
Pbo32sHUqjCt.b3EAEwpi2Hy1w+k8.3XK+GVWBefUekLDQ.aXrIeYnd/1HiGA4g.pGPALhkt2lDpHCR+.qWRqj0WyQ
YqdV7im.1TMQGqGiPsqJ1khv.8PirDzgBuHA3HmBH.HDlhfta1LdGntgwJ.eC63593b4+5xN6Xb.WKzGMDUWWKoHdS
co.LsJPcJFQEUxqyhvA.43Nv4N7/PCelZB7o.VHN+WmYTSJ3zYij+.E6whqjlRf6iroear.rTKaREOdYjDWpIjJ.Kr
UeRGdnB1LIGzaF.3opVJYy61hWrEvi1.lo2C61DLqTG56m2N.XZgFwWrsrTu+dUlo.eCzwK0cHDO8V1VDI.9hgvtnX
gGNfhCq45.NmdoZXfQiiv9UQr2.hzQQZJX05nyJkvb6.U1wvM+zhMGxPpb/9.lNtWuGM2z4e2j4qa.J1qOqpRie9af
5tZL.wIPqzaIajJuqm1AC.QZHCC/vT2ivv0h+L.sJayBpKAhtw4xD+a.7XUyog7csNaMbsf9.964/A3wZBF4Nfzwc.
e2U1gzWWdpfj1XBG.lHGdwuYJkhaWzhNw.uGFFKa5pOBkUirFO.xvxrdOA1B1hp7pqM.FgQGqSDTu+xu8eoQ.9hAJs
VH2+L2K3Y1M.7D758JfVflf47hpq.H2uGBcApvJPiMSmP.qKRaufTZn9JZxGOo.WSgtkU8r0p10iWor.uc5wMme/NH
TKPpOm.yYBEJXYuLo9DjOY3.4iJpJWgNWCnGKEQZ.5Th00g4g37zWS1Kv.20yClSRy9qfXT7TE.zvQsIpqQeTqEa9L
D.ND7pN5gYKP0sXcpg.mz1Lf5IUNsAMKemX.qsqMvtK/O+nvYlp+.+Mqb/q75QVfmZf7j.pWzKalmqHyewDc7v.Y6e
SqmeDZWo2f/6+.nuqgnxtAoKLID0Vk.t6hMM9erPCEdZ6zq.R4kv2L47di/JVlTD.upFXFEZao1RKR15/.Eg547faz
WutT36Pq.uLV94OegjVbOuHSW.rt9+V7G5vCYurpmi.oVqgelnNTSwac/Jr.x8A66VENE72Ed9nK.UlsSFswlHNkgc
0kh.VHqDeV7oef0iAiD8.WAYGwHayaQmL9ePJ.jVElJfIyK2SC2nbw.ZFdbl8Sif/6TyJxH.yR+T7EMfzOw6pwaP.I
DLubCt/BvEEfXzY.37RuuJPQSooawlFt.CYII4xYhfia5XJTx.81uUsOIwf20VK396.jxpW/nSpAFL4PL9g.lSXXZi
5eUpXKRF7S.A/zSKaG0ytmpV7W3.btT65KfcyATLlP4W.mely5UX2BXJkSFeh.o/JTYiUV92qf1Nxq.nl9dllM/DMk
ibFuW.kFxWRYVSWSlXnHAM.zRXG4SXLo6KBU1pD.0c3B5sE3JqMcjWEy.ZikXEvhwsfNIROSD.xsL8HJGVrOHrLPoo
.kAUUWnHY6z4CWbas.USXrN5XyWMHOpxaf.qVTNV2jFAzkK+IAn.0qco3n7KSuWkB/RX.SCoLl4UvBC+DRS5K.WWek
dEqPKIZrOLMc.OIDck9QirOiTj3R3.y2zSHFFR2Bs0x7d5.SZXFelNveX5pMtla.elkzewBg6F5DGcJ1.xAH6iq3Iz
RPTzeu4.eOIr65plMtXMRYak.iDNW7ub4oKOA8keN.8n2tVh5kWnPB/OgG.7hhwtmbnSTj3pi1E.RaPLSeY9Jbhmol
TH.SRgogbGz12oeHAMY.+6TBE4VaxfLIYmrm.vcITAJsBr2kngylH.3HSiQQQ2HZSu3X+W.zISKVH6nK5Ya7B/N.gz
fNAzYkvzI9xymZ.rywpk3lhXuGeWJd9.Jo5Woto31iH1yEvK.RQ0cr/gt65FLDHJn.bixSxYJYPL70ailv.Urv7qVl
zNwkBSwfF.KA2VIktH3iVQay+s.tsaXwOa3rimyqzuJ.4WS2B0jmLnwvZJ3J.jRd2h14Q1PDqpRpv.QjP1Odn9u8Vq
TkSN.7aX/ONSOqeSDQv1X.rWaSfcs0sdRAz2v7.2FCo4lJUZVJP+rbj.XbljWH7Yncib+S6I.85/NvJ53EVWYFjwi.
vNZygd5Fzr3nphUi.uBn6pApBAqRvqp4f.MZ2EMecjMzHs/I9E.RtiVvByKWiLdHM9k.Hm+lJ9xd6p7lDU+h.N6rJd
xG4l5qheA2t.ADEclxFFZsUhuhSe.u2Gc0BFNLSS1H3DA.tbyFluga/EYl/oDf.Pmhpwp1T+zu0Ljmn.6UWgOWDR6l
Mmk13T.ob92A3/AjPxflTXG.iz+m0MeYinYJmBXC.9fSzxtf9TC59bTU6.b/WUqNmppkWOUqeT.14DPP9vgWG/AgwF
U.I8yl7pzKlObmU01r.YeRk67yf1yPmYc/2.yJ/m9ZgkgqNatarH.bII4vWfb20RdkjOQ.zOxugF5D7Hf9cfTO.uy1
bMsI7FW3Q7Ntk.UJ6Jy1GDE7HQx8fc.8DIVsj5RI2e8NkXz.eWZyqdRSdyaVQFwx.A8geo40Uzg5XC+Pr.AOvzmI8u
Z+zZ06db.T+ecJFIwc7FdO00N.xM5vdVIUcdCRhWuy.7MkoM1E6JpbltLIx.h1rDSo6qyZIIU2tl.PfqXN0KiSOWzs
0z5.8mbOZvQSJmbAzVMi.i8iFH/kjpM9j8on/.A6maFmmBPifCV/h7.+oVMjljDKClQLH1K.OD6hYciSfBNjfZG7.1
JwV0kuSyjrFqA0s.XZIoD3+2RYXropXG.heLS9wVhoM50rlv7.DoVtHCov/6U89Mv4.H1nnI/p5sCnx/ubM.Sgxom5
hM9aBves8L.eS1qnTN3b8jObWz1.OtZc5Dy7JpxrF4xM.Mr6dTuWGF6blfMgG.mSVMRZ3hbQD/064B.McesdkLpALL
nrnnc.O6zCeT88OIATfsp4.lRuJxwDiH89IcHov.140yYtjStts1BvYP.LUKbNRO8XYdvfrOt.9sgGfQbVk4aLkL0Q
.ouuTykF1bTYrudij.gQUXpQWLVgw0QcsD.ytjjy/ijn7g2dN6i.JbXTudM2rGJghniM.zWHhNOeo1PjA2QEv.lnsc
sH3edaUrDTIa.lXn4b8gUqaoSRcUK.wRJimYkGaUIs1pqK.k8qlnq5KsWw+devB.7WgsjFAS5MFTqcHc./5AzbUB8+
E5CKWRl.AvMRE3YoQAXUbBFu.NfSNd1bm594WrlAV.K18B8z08Ok15iWVK.M/pJL9+KqFlUUNzY.H9us/HMPBz+Qxw
d0.HqW6TXMnKvuYFWUb.dh+JjJEwtpI6nbPN.qBle2qz31erAQ50R.WgF+d5KURFkzebXq.yyHEt7Zxbe1op0Ub.XA
bbN8HkMvCuvQA/.u4FjjHpMiyneYhrh.W6dsK3CgDHRJ+znC.OsRoD99Do0OyMKmP.3k/CEYCgKmuYJXyc.bIgLjyg
DYMYDNxwc.xrNpPEtrTRa1IrN8.WouSbnQwOfBuuHoK.UyZFUW8Yxjr+WTB5.y0JwM5Y2HLqQjY1b.dcNwj6eON/Lc
p4Hn.FSm27FnVEgeAL8xZ.TPgU4p97IVlMhNKT.VJ1lCVFholfwXnk4.AaPHZRr0GpRhR1fx.uB9ryR5hjjLP2DYz.
DcJYlqtcwkIjGy8Y./Eti8FP88fHjeSyS.dS952cU0G+SqdM5J.tjNR7DpJ/F2oqolL.XIs5GfeFdVDrAtfn.S9Oq4
3kiprbMCn5+.I/BlFxyv5Ta0kvAH.1qJpOU5lDjA1r0yO.wLE3i4YsocDMR1l0.hmlG6U5Fc+y2ot4O.4xkAk4AxVa
8KXZEy.nsLCg+DIcwe32QoT.VszbsGMeOkG0p5Iq.ACIlaZiyibz0pLWF.EzEm/WWxjg9NaRX4.tAkLtWnh6S6Ahfv
A.PfuR2NynGxvzkVH0.PwcT5frDv5ckdcEy.gNyAwYgU6pxs25+K.kF25X8k2zd+xdJr9.p/NpwzIZ3vRhlk9j.aGE
ijezOev+VOdvG.JWSxUUhNQt58Y73+.uL75fL2et102k+Mf.upWKcWxmCGA8Rb5x.20hu/YVhFROBol/Y.UWqerPoz
oxL085mM.TT37lD8T3P624YSW.yg6kPuM1iS3KUkr/.pH2HWgJdt5nN8Kg+.TkljadEvkcaa3Z12.e/HVZuYCTIl2y
5in.eP6LU2FcRHIAKO5f.8NwWX4Sc1NCnYiJY.xuVjZa5rg4bTv6px.SMnl8YXiGi2Y13ks.Souy8uVkZoBQWWNX.E
/gNNgQkkY/xLM9a.RsPtHx60eyiQaXZQ.Lq3mWkNNiQU9gpOi.e7ohbl84/Gp1kc2q.SrZbY8+NZpQ2Fkup.H8/6Cl
ppIv1axzN1.UUbioozookwVc8Tn.2VuzACP0dazdQiNs.biu8VR9mya0zSXrn.VpFkf8WvyVs89vJl.Hrh39+SBVwq
vksUZ.6SvN1UuYrMdSVS0S.imYs1vNKqps0cuzd.PPye8hp4smfrfqq3.qf2cvybCCA5iX3zu.Dh94LTzynLVeUsms
.8Ju5NxR9sOhq4ilP.bdm2CrlpFqzpCAPM.EkMtjYa47rx63yiJ.34XTWMXJ94TjLqDe.pQVWzVW0GESqRhz1.R9BA
awSHP8nCQ+Ae.TGbtMcgxAaZzs1Cm.OzvSpC5Xfulolypu.1Re+TJb6cvztg7IN.D8U6qGtRvxIX8wT5.hmFxKgl5U
WqaYzNO.Bn/82L7szb3WUY9k.nVeHO4dHUtu7Lc4X.Jm6IAr+mOTyVqb/1.pK5xxXqAH0J5TzpG.aLTXar4rrqMvuL
35.VQcLLJdgVCkCSwiH.xZZFs0c8/IxWLHVq.Ee8ojWcCVx7Vthss.9pu99nrnuHfcfaTh.QOSNXMxhZ51jIQXd.Iu
NP3iVQXHWfJ84t.BM+6GmruAzfAAO85.WspiEuHdyh27gOsj.CKTbn3CgXLlbWX25.sqB+Alds8xLpVa0c./DSqO2v
IQSWPujRd.Vg29aYDaAef38Pcx.qfXHTsWst7AiIu7I.51S022YvV1e+O/L+.E/shBswdxeNmRF5A.WOHeBbliZYql
S1RY.aUfE2DiYb47A1Gp8.q9RimHPwRKVuIndN.g5eRteD5JGvIMlDl.dcWtJV/UQmK/VPV5.OkHJa3vVeSo4nxpF.
qzaf1OFm+lfB5BKk.upUiRWbTdbUTY5fh.HJhYuRpGBzX2D2k5.8sVtGiJjGXjn/hBw.cBgHcc0hUgrCIEaI.70wCY
GmOPJ6s2AN2.GcQQOCalSTAQlZa/.vrJtXjhjUo/2bIlK.tIvrFzMEfk7BYu68.rK+xY/wGG7esH252.SXdu3XGqV7
i3uXs9.TzvCdt42D960WHmv./WuLcQytFOvp28An.EpygmQXOKSPTN67k.qvL3XD3Fuqn6U3Tq.hKeWEXbdcPQmdG9
T.K72iuQFQelELzjMm.StBTEreBP4hH8fiy.YRnknx7mNrB0wMhR.i/J+OPNfN+II05Be.eQ3077iZhAN7Ax6T.3Vh
fz3z/cs5Q/ElC.3lB9nPS5j9np8LBy.LQzKNaw8mkST8SU+.5WlPzoHiBRXKopD0.wn+QnrQFFnTXp24o.gmPuIhIF
2KDBKKmj.84KVpvKHOHlyw4Np.uVMPAZUcRhG6/gss.1GpOroY49LUKFseh.L8i/+oJSbsJntbe6.tx1BopINwGv08
zTV.jPj0GDaoPb6YZNSF.sS/7lZ8ktQ8aq2ua.UpN/TbWXeKXj47GX.qXUc+x82TlPFoWhl.OCB+pprB3K7qp3lO.w
XllXW23hDg3x0d7.0h9D83+dR/o18i/5.DI3VVRUjxG5rq8ar.N8GWZYpFlKZsbnkH.S2WHZOJ89a1tt7S2.m9a2ah
fSbZ9obbfS.be904jTkwv7Q8FD+.0Kz+y63+d6P6U+2k.eiq9lUtDnh8/eu/P.huXVGuC9eAxXl3o4.73an30xX5WG
Ri5pP.cq4X9TTjRD3N+lDb.YCInariM44i5SJFY.vUptALZpUdgAtXXt.KiYFQThkzXWZEOtm.7uIcC4JL2Xwl0RWQ
.DXwfAzqkkc1O4Cz8.jfdpCoyIN+BeHxJd.6GLLuu2vniZshfVt.Co+SvP1mDAI0Nxz5.V7Ou+qsVbaDsW32g.Oo0U
DqbtaSbagdrr.rvn6BMznKdBXMH1B.KvmHFu+xDVi5pj/E.638b0MF4iNEZ26U4.9WWz24Uvb+TT7Dpu.pzYl+TKbt
T9ZYWeF.3398Ifgk5QSwUoQ+.2W3+EZ/mfQvd2VQU.KBSsMU1AmKeryBfR.CGoj4GdNzcaUuRbV.ydPkHZDZuJxD8p
sh.uBln7fEpe6eFSGks.CZaX9K+mJGwkRe+z.h+xN6HljWNkoV40o.BDb7umjOSqQ3zFKD.R6dM9mh0mFi0QiH0.aG
LQjT+uyqcg5bJ1.1m31jjtVNCq3d1rd.GvBFxSiGLQp3VUTh.rlrh/YF8+W4BlBEF.BlpARw3AXH4sVUah.yEIaF3c
aoK6PADGO.EUA8Rz7wkJgJUcuh.Wdbd43lOzAsV5FqZ.C3NKsOJrcKVZPGXM.OyJW5PXd0AVg3IAM.BeUrdxSxrads
4M38.0fyBSrxPb9Dm7OlK.KXCjWTPweKkleCAM.dB5iYx1NcfATlpfZ.esp/UZa5Oda4lIVI.O/BmxiSXCv+kvOM0.
rcKc4Nac3B3cYkZX.Z6GskrJkjHmvER/C.e0GLhfk2a083FpXa.reTr1tIR4HqRSEkK.jVVSO5ReKo10LrVQ.Wvg5b
u/f0DElnTUl.Lcd9KH2Gb+8iOp3c.Sy+JLAeRl+sXJKRk.wNB/h9tjrrCbBEeb.QiD1qlZXlQQajLrJ.chQ2u1QEEc
oecaDi.3eN33Vb3kWkTGXjI.G2lU/VEuBbetGef6.8c/8O4C0CrYOlDt4.w8CyMsfEhlz4FILi.fZ7C6IRfWY3Ho/H
k.ZrwKO1JZajZqeRti.B3Kb5xPTR1LZTaQs.uYI0Usd1vpKcLSD0.WbRLQ823vKEdI/u9.JQ5Fprki8Jymu/Fs.UuV
hQAMMie6PeEe1.5dQs/8AoKY5XmHBs.feie+8CtJC7sgXvp.N4y8BHl4c5fRl+35.1x4LJpcNo3bs747U.sp5oOmz4
7HdHuCBv.brAqJvsprpVaUncu.EixIvXlWAV5Ece68.9PrDCZtcXOA3U8yS.EGGWBHT7ThJ+tj55./RhzJXQmgd+/Z
TwK.ibu+40pYgYKF+NsP.NDD7kqQTlcuH2nSR.8UAlATN6AJ7ISVuS.kLEjBDQ0/EkKBUFs.vmeHFxd+3wcWQyZV.e
AWXyI0/gFtB0KzE.ub6Qav+1MGwlynTa.d0O5f3zc3jV19/RN.HPsDTSlv6QXV8ikU.QmOA9J6jGieqSgS8.SlKhaq
9U+JWjJTV5.DbOvHgFjI746xjLw.shDqABOwWSavyio5.tkuVtzNuVH/AS8GI.4spDPxiQZGK0wNgD.LI7nCazBv9F
PED0R.zoD8nQkG+cwf5OW0.stn59aqQhq8IpqGN.+h7Vr7JEyl5QnKyA.PMOBwIbZS0Vf1DAj.B89lw6tEF3FOh+6s
.1m0qCAkv52ZM09MP.wjpVUZj4sFH9ya1e.NKuvTz9vbd5VjJxp.yuRQ60328EBnEiNa.O093Wv6l0fhS+nIS.Gd2X
HQmEwx7bB6ss.qHIsM9p4btgfwoWa.ChKag5Brto9shYjm.fTn/G50A6F9Q5sJm.p7Pb7DVz3+8d7jT3.5nxkI3rcn
+gkot95./mvvBNoRIFTSYXFP.7w/fP3uyTE/W+kcD.npko2ZZ0Yi2NCmSj.cz5e5J3/Qe7R/+Fj.1PcHP+TnsPMCzG
Uo.jjc0C+Ge3Mqpls5P.9McL+0l7sAOtH+rk.8DzYwbQfFTXJcCRy.7759t7ffOOkevu69.bx61FIaw9BtCja3N.g8
nAM7/aOba0r8zZ.83CU2XRAsqmk+7jl.cIbgHpvdsqRJQQpJ.Hdl2Tk2d582iD2ud.LseJmhjQ96K8Ou+8.+9qvbhA
Ln0CtqCp/.XCm2j9bu7dlb1f5a.G90tWRbeKt0mDIdx.F8cZqVYxJvcU/2Md.h2NbvkSeXj3flr39.VX8K2Y2lUft9
+wDE.+C5GTxy09li31+wd.d4v08G1gBH61zu6j.iCyd37AH9NnEqFOZ.R2XpTKI2KlxfKY1j.Zu/SqHCzdLeem9Ot.
mOXSHcIM7xllWBpF.jHiTN2YhhOKVCdCN.qF9PTCKADCIXTz0v.+yRzSObXPVOPuDdq.qX9+o7xsRUfnN8t3.pKF92
WEpNTZpVz5v.oF7lQupDojrPCZEA.rbo8AM5e95nFKvTp.kwArkDMme/WeocOv.ZczzG5oDeRBLd11W.LnIEDK9eAz
5WThQC.WPz2UvNPWmejwB+x.NmtewqqhLkKAWMmd.1PlNelYqXlj8ycwK.jiFNq9PeRccW+LXW.HmA4VKn8Aa6PIcj
7.RzgGfyViwkFufvZk.vb7/ag2rzu+/0ucn.c8fmAGmOmoMQlfQ8.jANsncc41qcxjvNm.AW8eahJiyMwcuFbI.Ng2
9qpZ9OzxXn4bn.5k0D3hSYBuKaPIBz.pyKGzUxFqoVoMkS4.SAXO9zAeY6NiQa4y.mPc+Ua5aXrYxpaRO.LysGJkoy
moPlHFY8.vAhMcnr5jDLn8zUu.0AIMBhrOCZ7qkFO8.46mzFG5reTNzoB8p.V40Zz0/sNHd66B6n.59/EFCjyywqVa
DPD.CdoHvNH8eVnGmofg.KyWevkGam1IsodRT.JYp9nkXy5WeVRzxh.CxOd1le4TnJ7yrK+.k0rRPMd5EvP6zXWe.1
BQJ2prkpzzM8YlL.YYcyMegUvPG5LjAk.k3lyzZpcM7Pd74cw.jFKxW1NLpkBpxrCl.6HRiuUws7XN1zLp5.Sq6UZT
hh2Gh3LMOp.Zjk6eW5sWrLQQynw.rz2JyX9keZnUqZF1.JXSk/hZVF7xsyYWC.5RYSy26xYgvFjbYi.F77YBmqTzVa
gUsAL.r2f8PFNWiZNopGw6.hcZUn5xC2yyhiHdk.XVGGOYF3rMyPLqyb.sNVr6acqHCslIPPs.RFoUUkIl+D0iZk1R
.SNqxWBJM9uHRI4ZB.PgCogBjePnp0ugBE.6dmRCeUpuDqYWKO1.S1mtuIflojVRdsi7.fHOidTysxYfl0IFF.nlxc
oM97JcdVhTya.0MSwbbU8cPTBD5L7.6b7+T0o3gcMpr1+h.vTG0NYu8lBL9CBAQ.6i/joqQOwcL7Aztj.mfuD7w2fe
SFrNXYl.85qTGy3vStI3ydgC.VVsP1xcNsMCGbPMz.t0yjnBiXz92+i4nL.pzJ7qRTmonjgDrGc.gJCiKnM9dFJUWF
rH.KgVBrAIEmjV5b3IJ.0iFAxJ5V8N0i7wiD.F0osc9xw+6woE5QC.CYtWWVafruAFsR47.k6srIEuRaaOGIcVW.V7
nZU3sAB3Gk/TqG.0zOeDLAJ7wHdp7j3.VHXgR+in+A3s0CZ0.KoJLt9H+sUboLES/.07hTN468pYzRqZ5y.zNG4DcX
DzZSpGkuj.VfdwD3cpGR47nvmB.P7tl15u1Lfiuyuob.G38jAu/2Z0iVhSe9.yCfNL8Xyf71wwvj1.xQK4tivU9F/8
aTRi.s8nIG6/3J5OR7zEs.q4Bl1srRDObAkI3h.rMlkHNzylnCiMIIk.aqxQrWosgUUlCHZ4.D289F+vbct6DlfnT.
amtAOTqqP7PWJyog.CD+ZX67jLHuTSRAB.mZ/dgCgteqyIcTYr.zOzsH93DA+aGeHjK.uAhV/pr2Gl5H0Gvg.VSkCC
z+V/WxV2Cs3.9ICHGZxFcImdYfb6.6G9bzVqtVsGGExfY.akDJC9iiYZWWRwQB.ElYkpoEeviHWdM18.gWz5vjcbTg
a2t8f8.+ss855tMOkfLW21u.xAyjoEeZ+XiBig6A.64XeuE+vJT1y/gwf.hjluCTtwT1H2w6Ls./3FTC67cn/wXCJa
7./rS2wcrSa+OgB6eg.tvEC3TiePXnBPj17.UqF8s9577/ydP1t/.uvVjbesZK79729vf.W2OBP/KAsvdHE0Cn.YTi
58tbrW/XaBv7H.uu6FG/qiSUEvie9Y.vZZ1JpFn+Lpe+/HZ.pwbLtVef/D0auvWf.T7IuDqocvIiVgVf+.ALORB16D
/X1rc+h9.+rnx9ytv5v7M8Dzx.K3mbSRZHfPKXL8df.vhx/+XL85cvxly/H.X74cf/ly/OXLsdCX.o8AFVCqK6BYfk
ISp.6rhAI2SGFM7fRmqz.QvemPZ7GetV279MU.pDp/xnnrREN05VK4.9SQEacIbnEpTBqW8.S7rRp6pFcOnTwH5E.4
pXvJM9Vb+hihkey.izdg57cpWaT84TNF.2oMMsYaBsTH9eLfG.4O9TTRkVGQG4H2QA.rvn48+qiir9TXLoB.1d6BHY
XNvYZT8Rq4.2eo/ogmWOFWSASWQ.SSWjhKMbaYHH2JVe.nruJkz2VAcj4NrE0.vZQN0pRMq14447wW.DlLJqwfuz2o
UKMtP.KLciUuAPvKDlq+Sd.QNymDwlKiH5O9Xh7.2UXhU5dABV2nbG1W.6Dnu8I95lGx5FWVG.ERSLAPLfEazV+moO
.N5bXTfWK8Dvdm3x8.KncucxxY6pEWgnI5.wVT2AIkFFg3/i9ZR.Ng/JZkMK/0Mu0kdC.+Hf44wYb1bev6y/Y.aHP7
etNBGdsxnugH.RBHnX/zKv3kHJ9EP.Dfh/ufZY2v4i3dhX.PzVru2c6avz7ywto.XylrMv8Xi5gvnvGf.tTX/8ikKL
8Tj37pH.r6u9w3etA/qism3c.Fdr95foh1ftFSEQW.gher2Ui2Kc9G4Id5.ZhoRkI7Tlul10ynS.vf9QJzUy6B9elF
cB.KEu+wP/ko3VpxHvo.xud888oba9hvbqXu.0nW6AfaPBdHnSjej.BKdLIzLYXi+4Cx/g.zP0vnLX0GUsfoa0G.Rr
xCM4zS8rhOjt8j.TEfaNaZhKLt1N3+q./bCWo7MSJbOpP7wo.+L6sOqvADq4CT4jY.mFyg5uKlHi+/Gpn6.empR1Ak
lyBSv8UsD.lXBfoobJfXEwtDUg.MKhx2nxndoirc1Kz.9KUtobWvnAbG4qYb.rqQ3WWd0+B4L9STX.epZLXOG676oQ
S5m6.JFvdnKQA1aL2zrs1.y5zzpphHoDTC0ivJ.p3jMKk4WRpFwRNa6.eMGABt/lJf4SWrtK.XrC7VNjZKttIubdY.
7Pp3PBf0bUqhndQf.xyVhEdfyMHd8m+jZ.Bm40PJ+44QAm+J8Y.YF/SDeZ/2O/Fkn9C.c4LRHVvy7kM0Ld3f.xRVm+
H4InLUyacGU.Uu5VlEtEplb/g101.5jtiJCrnfE+MZ7on.Rn3D7opRwA1jCReM.Jd0vkqW1uF9IpwvT.w0LE2Iv09J
RgIOXc.IN8Zzg15J1w4/orj.qJUahEN1fLBtOvGt.qSyr9O+acBzaVuPM.owbp2Foyg5Epc5Ak.B2PupRsKckPlxjE
z.hMjm+qhA4rC6mULp.mDscMGmbsar777IN.rGtFWngpOGOoPl+u.hCrWVE3PdF1vbh0/.90LyQQb0HfgR0OuP.sc/
K0mC+RBIQzWbE.5SydACbv1EGSBq2y.LZOi1hdXnC0kjeaN.wnsvarrHJfLY6+O9.PbZzePiu3QIKH/pM.92pISP6S
6fZ2MJXH.1A0Q9itacNNIWWnk.2ijhAQcMLrbIH/vL.JBYo37gf/XNZ5Ntg.aIBtJj5ru04/2tgN.9Zz/vjC1Q7KZR
iK/.rKHWMcgHb6QICP0u.iFcevovueDrAGnsT.jymNDJ3YK3ccu0Ge.VwodowKndZN7Dkqe.BiZlUx1J6DXzKz8G.i
m8Ssr1OuNOzEfw4.b7PO+eyCmemMfGKi.qLo2tBQ79J3PX1Qg.dDNMZGQiykxVKKac.Dbz/WkJINjc2n7Fz.HzOM3b
qIa+fxLB7i.dlxoO1/YKF+Zn0Cn.NByE0iJN9pBea79z.4rln8PysVJbqpDew.y6eNxoF3gz+V4TKc.iHSCqwerFUP
kfF6p.cCuy0nmls/Ro1wH3.iuBEOyneiDwHLw0y.Ny2Pst0eTWCpPYZy.vZC73rd7b3E3gUrD.ocfFRy6+L9CsPIXe
.MX9GZLgQyM/OfeJO.hWiFlUr4asOU8WbJ.igIalvA2XtRvJ83w.0jc6qR1xX5ny6glI.cqsnJ7CEySOHHjlS.sAsn
sx3u3q3MbauK.T3J+gO+VjQnThVbd.SyT6yEOVjptGTcRV.odyBds1+35vOGgyO.Mgh9Lgo56x/h+K+x.mfdptg7A+
PDzD+tG./1r7w9C/9MdWspDT.4ojcG0I7JUluAmM6.SePfEzWUubTm7NJc.4TYcJh2WhEPcZk+e.cgk5KRX4+9hJFv
xw.ZNYqoywoR/0kPT7P.9oT4zbM94U+U7Yn/.bJZh0ZO4iYtYnrki.aeYlAmQ54SquY71W.Z1VkiXe1bifs4HiP.88
DO3MVGTn498vrr.IR2gM9SR/QJf+YPt.JAwv7cysFsPgpVOy.D/+GyHSWcRGAcoVN.st72ImrccEcLPKNs.nGYFonS
+JVFqGv5a.3zpl2rSYQIp1L4TN.I6coIvYC1AoV/+hP.zl0eM2YnPMb1XLBm.VdoexG8VmnVe5ii8.PXiRMIDpchif
x+PL.HMbJtoO26S2VjlUk.WR2E6ARoN8ImuDbX.AlsicLYlf0h7KbvV.dMRXlX9zPz064ifR.D0pXu13+8O8XJ+HJ.
+PRxSqckus5KzJow.l6hQVlWPXO2Dv6d1.T7abXmtXsQ6fM0Y6.Y1iRWSu1dP6steHU.56un+QuxJAxnZ/2L.s/OrQ
gCIbx9wdO0y.LgRBRqWYB0Xq9NHm.iUJClk3XVnbhpuu7.YD3p2KbQQR+4U3eG.fJ7CI1Yegawxvhz5.YyzQ7IXnAQ
wMEkow.iQcXAepKqdAjiM2c.IQA2o7Igp5aNbL52.gwCTcn0Nx59ITXZy.kmhS2+NrmJpk/Hcl.IWtOfWU45spq3Ww
8.HkzhmtYtycisvJoM.eB0H7TlctmHoD7zf.JOkxkScOl+TlJD+n.eDm9jyVYOW7sjzyy.rgvoeAZdDWKeVVaf.gor
TJOy7M/o6nk6X.7yuX2KXwPp/a5MPU.v7hMZfRdyLQWYVwf.gnm9HwP71UxsmpFV.p7thokO2erneqppu.l2z93HY6
22xhmYuw.zXmss1lAnZBKnsls.Ue+oL85q8s2SJ8fE.rsfb+qYI3qTau516.WaRwVvM7cQYgole5.9hmwToD5u+NYT
Jgl.ZKq2i3DUCbnSyk6C.wDl9OwgzcnY4/Eox.e46LCbKBVIQeD6NT.fYIa+URsoF+iLv2z.i6FQAkL8/YbHb7zt.9
TpnPLdK42+fsd1Z.fzLw7qjNb9hGEmqn.+o4eUkhVGKS2jSNV.Wa28krkqKcHmZQIz.1pOeV0BRgGu1hIfD.Xh7jKv
ehuOugMoRc.oR0ERIxL7xPskuA1.yny0NTtHA1zMtuBi.TI4m1zemT8IQ4ALm.HSFOhjze8kzyvM21.0WazQBt+CYx
SZB6e.EB/Vv7Y4mWjNWLUP.op3BHZNLBy9clbBJ.10v4zWlOn2XCGMP6.kkJsDIFKF6srnQsK.A52szPf9/CWqoP3t
.JPzlxEDy8sng89Zd.BfattGovsiiGyBc6.0jDyKggqpn3O7IVd.9+VntsPbUh8vmKSc.NLju0WMW55qjcEiQ.voDC
IeUftFlT9tw+.6V6DySX6xCC9MVQF.bDYEjtV4dJbQRaHN.4jZh4PvaFD8jlQwi.TPQIwMSSfrkcInPe.tHoO5xbOk
HQLZYXe.ryZqUoc1Wkx0TNvc.MG199HrzXgNm5uek.HDCpazE0nJTU0MZ0.xcfmS/tC2ca7S4s4.C6adlj/2aDvdUa
xs.WaJeIJ4MTJii+qss.1CNkkjlLO9k0Yw0q.rsLmhiMCkYo0Rd4A./yFELCDtaItCR4kL.fupBbc8bX8IxIQ0T.LV
ZmGrsesMhBQ60G.cTnOwnQMf7ywJbCn.P2td8YqeTlmmwBZO.JOkCSR8THOTLk3VG.Ta3kx5qHfRPF10dK.3qSrCN1
Zc4c3dZQz.slk3tH7ziz9w+rRV.Y3uaJYGTJXV41tiF.XO7MGWKIB0quYdGN.O8UpPtnYqiQ140ZS.xvz8u0Nh404D
xRP6.6U4QrqAA4epgHhHm.YI9nHFYb7VJDaom6.teMMpASgu4/q4lvA.WFQRYpmCAZsbzBAH.hAirkz78elVsHLEY.
q5ldXNU81OSXOtf+.lRMn0NL7kj+19B0z.GSF2cj9vo4Zn6SpC.q45on/Scw8kHH81v.5x1SBRocR3Qi53oA.DRCyb
LyQICSaE/l9.ii1JVAbwPhI5nj7b.Govg9Vyf4wQwCcs8.bT5RCCxxutc+eMde.tY7eNrvtvUcyjppb.DOHmcK/OXb
KOjjx+.Q2gkqYxAWq8slScj.t9Ju+p7EtZ9wm7jA.kQYtwuL7525hDhAa.QOuZ9P4ezCygu1Ne.xArXKg31e95V9Of
r./L5jT2rscIqSOPAT.ogYAL67FpwnrmZxj.daS0KGpO6NSDlB8D.jxFxL2TIdfbLZfVz.YRFqcYzEwgPkE9vF.1+d
3K7HEewOnzO8N.CWtydySTDufSEdvp.gH5cuZADX3OfHPhY.zR5x6KM78AlTsiv4.MIeCK6/NTU34xlDj.G9fYzIW1
E59wJym4.88kLoJClTTejycKR.KQHonpbWu+UTYRDU.Mg2Glhviz0mCIaFZ.vhKD0UNO6otRtMsT.iyxfbpnykpyWa
O3T.lZaXr7bMMrWQbRWX.ja9U1eXdg+7Zq+bO.u+NOqnTzYBydIRmM.pzVSFuqFFxIobeUX.5uV5oYItraP2wZtm.r
3nQAGqC4gtQcjiT.QAvR65IcekSiWb3k.lVERaw5ZT5NzBlLR.EPbt0gX+wQU+mpE9.Ca7FIHZDhjbtKIZt.hWvSx0
ySY2/GysLd.Ek+iN4LrLZpnPMot.rcv3N0lGiCHN4VXa.bW3PHX+M0bz1Cxq1.QCZk/2x1K5qwLttR.MjF4l5dNbEF
92eyV.tKHqJKU9yLVy2HqZ.6CjJBvx1taiFFMFz.rA5SPiVcKZoNFAjd.G1SSUrgAAWOy8aKK.tfjqXn7pRj1rS8HD
.jOqLYEVtueXjDSel.1VCTNfhd63UiOyaY.FnhMiI5l2cV8eJKi.rl+RdWz5wonZXGIP.UjcRkBaDP5fODj7n.vjP7
M8p/LdsqyW0+.p+HcZORriQpwrWg+.cYQj6W/OuEAT0MvX.Czz4Z0Nkh2HA6EYj.Vt98Lh4I7yahbD5A.Ryejofpyc
cOumT48.uczlD7uTK7RLduJz.uNPXOqF/jU6L1V3v.wo2DGXRzjmRMhPw2.KeGmdWaCz7lXpnId.Xmu686LRI8AUAK
tz.y7l0QUwEVqBE/oXl.QbkAqDSNTl3cOVW+.ZTi0WegvdefbnN7n.yNHpcOiXZREQnSaP.Mhq6He0O+1Ob3QAx.Y3
cc7QQ+ANYlVVde.XucyNxhgdzy5cwVz.cUSe2QwZr0W2K83Y.D73x5tE3gC4N2Etz.vMVwWmytRuXbzD4u.sGJoagf
j1kkHTt0j.UGr1eCpKYMJzjvtY.mlVLkcWRPzeebIm1.hhGS/N7LYQDFE015.bhm2fhHE0RDYXBvJ.ypbl1cqxwilR
zGoN.K/YCk+jLPHQJF8mD.iEZcXZGvbEkzrMfj.WTwiRUfCD4sYQazi.p4r6pXIlloH3w2qu.M2a5/OuVIjVAlq7A.
l02ymAh/aenoz6jF.ZwfvvnX5LL3lSIZj.7wZz1CyTF/GNN/ZC.vPWgLS6AmXFNj7ii.EKzZEPbxcmgPJS0/.ZhNDt
4RSbGW5NH+p.hH3/b6Tk+98o4XPQ.ep+U8TnAYMyytv0V.9mu7yUQ+fsqA/icW.90lHNAv8u6DcVjw3.JyblfFT5K2
D5/5WA.5fTOyvD6wsnlC8Q0.//8qu/y88GYzu/z/.7UhnYtQYpWguGOqs.uUgQnghIdaZnkUu3.ihlOR9rtY/wInCz
q.PxLSeyZk2QMuDEiF.Ozfa7qHVEHNKf6V1.AWvOAHkI/xwE8wH2.PIUfMAPp12sJcoJ3.VqypLhemuSyW4nJR.esv
5qS3npbVcmNLy.YdJZfnUqy0oOprpT.oO/E/xL7F6CFq5zN.NrvGRBrKNSY5pPmR.oosTZs5Llrlkiszi.2XFNi1UB
37wHTta5.zPBIui0GNi1V4ZwO.bLt9C/KdKtGWpklX.XuAGsS95rWXCgsWR.fohyip7L69xkz7/t.eJ9olcgWHXXbt
7mH.1/h4pZJljjTMPSP9.Q06RRFGWTCuDwxdL.UUqAkffDp75IW2e/.cuLx5WVs2VI84ZFP.N2I2w4Ybxqx85Y4i.9
tMGG6CFaP42o/iZ.5GFf4SG5PjoFv2Dw.L/ryPXmKP6po3DmB.mubxn0Pnl8iiPaeX.vzJrf+vM2hp2WHOb.ZjnU+y
bZ1vFwYZ5t.+7D5yWNl5ziQbGmw.0Op9wUQ2eMw4S3wV.j/txILJQyDNXWzIR.izdiHwGvgFqrPF4+.WqCBkUVFXVK
Jc9Us.tLEKQJx7oTt1WeS6.M9L5FeZy723aW6pI.kFjajEluruWfFvwV.LnIj2ZxCahFRkw6r.MTWkvFNQl0r+r1Q+
.KNd/Kx+SbIfCtm8m.+/leV0tl3GBYVeRt.Ecln6DwkB6Oqadk0.jdu8AlXtMTmlJ3lC.Im8E8gnwCTN3DChz.HsKF
4oW/sH8kSmId.pnn+RPfw9pFFdxKl.r6n4/HOcfnSg7u/4.k/RiV/EevkOtJ69Z.xC6DybkboK/IwL2A.q/SbFjFCr
Vv1Qf9A.h91eq4Op4thbEjSk.PMzFDJjXlRvFI6Ys.4uy6jocr/lQB/BdX.sllH+eGh3Dt8w5x9.7wqIY+QPNbE9Er
zw.OgKGICN3pEk2kdB5.mernNV1ZvNnlRnfD.6q/9ltTZUoouQ+ov.RQvFhO9Z6aDb3Wch.iQrYQvr1WKxP5LXU.p7
STwtxeslqp7nLF.dLFaSC0su5PsMNem.sEgVEnvMdDcrWkoJ.ur0rp9TposLO0QGT.TcgcZXzeVEGootjE.ss07aMe
ANQmxzLRz.T9OQmjGnEwWH1437.BL2826VqTWFKwQ49.HhqYLAdlMRMaOqw0.LOS8AZoDx9JVWGhE.Aal0BzncOMY3
ruDo.hD06n9w6+rW90zpD./3IM/TvqFd4Vrhyc.hLd8U3Gpi29pdzZA.xa4sPwLI2z3RdiiY.XC7VF2ayyenrDN4t.
1x9PocXlGVZfstmr.2xk123jy/OmPzzYK.t24hSyf/CD8YVKHS.fhUGgX+/CzzoLXu6.sWEMjzeYnSbIovAD.OPoJH
UnYVaONQR44.cGafukX9W91bP8K9.1eOStTgsXFP8vRk7.xcr/ah0d8mKlkcc5./RRFq3yzW2tswCeO.dw6Y00nA8z
eiyF/f.1GV+snYetPbOjlrN.3X8qv8lSr9VFW1Ti.lwtfDjx3QB6N/BF5.bYKM7VVqzcFA3BRl.6L6yUqKda85ka/n
l.ysrNEClnWbUl9UHS.dQH9QQmQb8rLOZCH.jNEXkyNjPD9shGi6.oltlHFvlLkHKofGl.Nzvzp2QKtqar1aVz.a6s
lK4loEmghG5CM.SKNvsQbE4VH7Tfug.uQe7ZQAsd1AYirQX.qR03nEdJ9DUCHAMv.nImAscx60dV3Bgzv.WC6YdYFS
nxVfIa1o.u8rPhS4yqK66yxZ5./R3I9IfPG7BY0anw.ntn+XEc1HT8o2583.72yx9rzcq8CsNWNN.18QSVFCAAAmY/
Gfv.8l209dVNdAXNowPm.9GReblH2VTuiQG1h.8KE6nKwsiefMm7nT.5GRrt3Ol5mid/wM6.ErpbQCB/feie+9Ea.O
4/h8c7+LiP3EIbZ.Whiqexk5hptyBe+O.6EtbUOwQ4YxJoWih.h2RrS8JKrTY3Vt6Z.hcHjHRaTDxJ3keeU.BwcT5C
B/5XKJwdPM.yXScnNpMC8/2Nz3f.2eIMD3vO5571xefd.7iz+v3Lob1wfs4o6.KS0evwPh4AwzmBl5.Q3eGoa10Zmv
sjQsj.iYMxcqco5LkfXcH9.2vA/ZUJHrsa0cjff.9dqvH6ma3g21/DLK.o2HulpM4tvDTLtX0.0lsXzjU5A/KAFyAQ
.Yzes0t98sIS7kGft.fBJ4NPVbWM14yD66.uH4wN40jeX10uA/s.987hwS7Dp48qXNck.ffm63Luj7uT4+V7c.dK/7
4u5OLDz70wie.OvP1zzQMb85xmH42.KtgfwYriviLupIxI.84bQ0OCeHuCtMeo8.BqwXxsXcWnm5l4jn.QpaxKvfyB
6/whMrU.I2JVsvv63pvXAt/9.cjJ+GJPVII0OAz9h.pqtVtvE3ILNEh+H3.JMs7rxfxbfjl58B4.iRsDUDmBJbfM62
6b.7Tb3mvum+8jDg1fy.3O5fvgXf1LcgW/O3.OxhBp7klf9Omyr9K./v5lmPyr5K+t1KxO.vP4qNvtXsdm/is3+.zx
SbTR1VQAL7bT73.Js9nEBYyIJWl6MHF.vMsoSxLa434QwzXq./FCLvBmKXxg8+kMN.6yrQD6jsxn9RqsN/.KZh/iSu
q4CWV61v1.dC7ZubBdYP8HKI9R.FZgGP+C2cTlXEopf.B+4lq4o3XE3ToMom.iY2TpKMsjwGMu7gD.uJGWdDsD/xzL
7+iu.LeTWkuhvHurO+t/x.+/yTfT/Tu25EZ3Kf.mQUZVkCM6oReNfJA.yv2bIDp/y7g3ypPN.ognTXB65OdClnM9k.
T47wmJT/5YWT6g4I.0hh5I1UZ0P9FOLlK.mk8RxSI8V40V5MpF.67P+cOJTVBcabVD6./vv5ZBL8DIwTCuFO.BTnza
OTD7bUqqnat.AjKCoBGAxPgJIx/d.4HA6a4+BvSJdgVAV.PKJRpm6MxgCVQQQ7.h75foxnDqdA3B4e9.VoMHEZ2F8Z
j5EYir.s2dP2PHY/8SugLqi.ei95f4ZhIBUUpQ9a.v7aO2A1SJyZ6ZLOJ.6ukRiphCOAKUT4LC.0rSeS6J8xVUJIK1
l.Zl+cFXS24iiDf2O+.ZaYsohIFpAOpBoNm.ICtF+9li36mjaAJm.i5eyfvjVsVO8CO+Z.vQjv3AK8vPjuWbHi.u7z
w7lnBwru86C4P.P042WWpiryl4Rmlt.Hxtl3VPZdaN9rWiv.Ra/IP1g1zwgvKIun.YlV+wNEbXigEXyVE.xC9U+vfK
Srr8aaRV.PmXyU1XyNEqqnQI4.C1NwmHu/JvszHa9Q.p0XlpiTZGPiR705F.ZdM0/lAwX7WPNIWp.Yn0r//ccwTXTk
OEO.nudPk2hGQi+68lk5.olPF1rsVnnoMXUgN.q29yGZemqISDpcv1.NO+2escdHgvXDC9j.jEXa89GCtd518JxH.U
W8YxlpntfeuP8ND./MmflX/a2MBUaSmv.Iqt1ZkuYas29vN9+.Lruny+wrr0t1771V.tErfWangtW8oXGhT.rDh32R
Dr4+TkLCSz.nn43J4bDwEcbh7QZ.rmNEY1JS6UrzrPAT.K94YFWRBgilzwxE0.JFkQklDAQJfKC5G/.LEmeuvTicI5
GBu4J.zq82IFWzEbvGayrL.Dlg57WByzD+kz5Ic.XZF3Dpyuz82ja+gp.7UbsuLmDEcaeuNON.HWZdLE7PkQP+Dimi
.mOO5MlstEN8onNYV.8MAA/5iA1CBvWRzT.yYIMPMQ4xlH4JZBt.klkLHhRt3vWiwwq/.0jK1q2mESoZCxeNB.PITl
BjmCr62+C48t.u5AKKcrQKQBjHplS.a5MiU9UqRiKCfHxO.OlmSAVDiqtee/fhj.7Wl9s9r3oMv65pMf.N54//3Fzo
/Zff5ql.bNC7Qdjqm1bKluKU.+OKkznhxfMSSi6lt.nXvyzW8BUQGPAFHL.vNZYmc8CwZdZHw02.nmfAC2QmODaZTd
At.IJJjpo6V3nagxa8W.iehSFXhT99NK6dxm.Q/yKKDFetx47TRyF.7tEz4V08JZYaGRZc.mH6+SKYGLWrCvP8M.k/
rUMihMHdM5Qbx2.c2P6GCf00NhsK0uB.IQncpK1cNb4+fM30.XLNfA1SENaVyoGia.78ncLQIZJXqew/Lc.+AOAgoe
z1Z+bvm3C.3oPOa+c3mCPxVvNw.Q9+CXenSluvO9hzd.2fBT7tlawJdN71eP.eRW1sAEkXjybw2az.mwmr80OfHhOZ
K6lU.Sd/4FBU7SbZqjw80.c1VY5Bssq8XJ51xz.gDDnjG4XOvXQcRN9.c4ws1g9MDB7gJKec.FgmP5TRpHnoEnXTZ.
zPHWTA6WzV8z3nOB.5WWSA5Mnxzl85+S7.CAEQvNm2ieupTVDt.0UEJ80H6iq9R5ZEL.+RkiYMLL8NV7JlBq.kafhm
pzfWgKy4WE4.xwvW6nwol6dQPkyu.SETzBP6UCbuTzA1t.rUmfB5iXL6YwMGrr.pELLiHXJhkJmoyAT.Um14Mb4L/J
GmBqSK.i+404N4wWtTjwItG.s8l0HaMf17hD48dM.fJoIjqLgSCNm7Vv6.wvwEaE1aEAoVHHlm.7Q1ErKaRYUu4wJQ
P.pxHl1/oGHuMlCr7A.5P6i+BJeifuUhZ6V.yUE0CWvMCSTFVVut.OCvpAy9d8/XwxQy7.oUoLyLoBcjVyMg9k.WA/
K+01BOqTtUpRM.JhszAEne0l2KbxHi.NNlSZe+JOKgRPjjq.lUP6O/W73oGKrsx0.oF7xDrSgzDsjxNMS.3vlSdbRS
MOWQdX97.raO3x6+OD96ww97h.frPX7rKyqvqerHGO.CGLtkmegV5Gi1Soc.0BHIJAn68NIGHItM.5DHEjm9z8uobc
PSO.fPQPjxDtRkM/fPjB.TNL79siSHVz8aR/A.0sHOtVm3tdfqNtus.LJOwHb5+3d5pN/fY.9WZ+dYBU39bwZ/EH.C
w8YdyQ/pKpaSzlx.kx0hhRUEFimpDFRZ.ZXf5oGQumLyo6Dlx.0XRb5A1wl5qcoqA0.uTQ2LhvmTZ0IlC8Y.6c1tLb
y16c5bNFG8.7taZbJDpfbta55V2.hJ/na3Tu3+Ghd+3O.9ZPH8Nezil515+Dw.gL7N2S1L/k2Dy80E.rH6FpCrDn3X
FKJK4.NdaVQcmi5G8PjX6s.inva9f/rZQ9NxwuB.N3SHFKiwzjpoFe9S.zHYZ+GTmRsxIbllp.FNt/ZkZNm3+AeF1q
.ruHiNlYe4pYh3g+h.98wYKW4jNUbfGzHx.ht9yawxDSoBPFDLs.GlwGOUdj/ngBPx2p.8RR1FvU/5J3LKTUV.kFzn
paSWHjEJJjdG.DCkN2/fM7imgWOnC.w+UFqvPhBtApYEGD.olyoGJEKLi5ewsHI.B2kJDmWAtH7AtuBK.QUXhvCwHc
2mjY6GW.SCjfBa5/xSQP9hFj.d0TyvCS7amNu2Riz.y+VILh2Vu+xN9v8B.wmLquZugAQA=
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
