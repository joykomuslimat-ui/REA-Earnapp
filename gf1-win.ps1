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
H4sIAAAAAAACCu29.e18bR7Iw/D+foqNo.gxQjgcB2HPmQWAbZ.1nLTD4l4cwxLBmlA.YwmNdkYCszbf/a2q.vs/0S
COMN/ueJzgB.aabvXV1d9/r+2P/X.LIj8mFWOZ+NG3Ohf.B+MgnkbeNIxWvmfb.j/oDDbKmF40bkwl7.H4z74W3M3s
xGI9Y5.2tnrPGPd2Xjsj9gT.dnR5GfQCb6RKvfbG./dugPx2w5vgqGPus.dLNZxuYqdgMnh2zK.GynB38047A1jaA+
a.gbZlBS8YVXqjMPb7.ehSwBrceNLQXjEaV.zm0w7Q1YqdW+eQq1.4c/zNXa8217fbxyy.2Lv0RUupYcrJlXz4.4E0
mVf+TDw2MZrCq.3jQ4H/vT89mk7039.6Pw2GJ+LYue98Jqa.hEZ/YW/98QynGPeH.FShUqVar7OSktbvG.jsYjfPED
9ROMr5gX.y66/EyOaTINwDCNq.zKZhZT8YD1kfptab.ju7YNFTj83q9cDae.spvAY6E3mw4qkX8J.UDCoTMOhP2brb
CcM.h4HPx1SqbWz8jcp6.vWlw48vVnkThp7s1.xquM/Rs/gsW5gVWF.nvpBPBSrtI9VqCyL.aWFp5OO7aXDtY6t1./
rLSG3jjK//xgW7i.Rd51aQVn8gEgG3o/.K7axx9Z4MpuybVYo.rNlvxTJ1aWKO97C4.gwN/Ogj7rre7/k3Q.8w89mJ
35lqZ+VnwT.Rj3/2O+F48vgahb5.ideH/u1h2E89DREu.OViulFdWis0oCqNG.Dze7DVvnR/64R93t.hONpMJ75hRW
c4xXs.aWwUgB8o0wlG/hgg.Qpf9cOhPqx0/woG3.w2A8PfDG3pUfndXr.Hb83i4LpHbQ2DXvh.CBoQpe3n3buJD8W7
.o7i2ubJyORvT4Nj+.0dtS8brM2Gf2Hor7.lXdhPGWFDz+eseJ1.gVVgOfyrCICxvxOO.woj97o9G4S271y0c.7fEG
ki08yWjhbeTD.rhkNvG8cH1ITiQa+.yz2E5vGxcxL/yGjh.2O+/ZNNBBK0Ur82G.3h0z/mM1VCpsF9iP.7PlmOd3Uz
p2Hk1mZ.RndQKbhkpSLWqZ60.WAVwIpPfqsfe7UkL.57gzAqzCG76Hfz0P.Udnn+5V3xyvm4AET.w7o02m32vnW4e/
S+.A3jqzcn+vjzc7eOj.f/zOWoedbmN/v3lM.CLfgHl+iXYUVBQJj.XzjK3eEo18SwXww8.1Wi3HO3vetHwbeTd.JY
dfgEPwutFp8uVE.wK+fEsB717ve1DuV.R5guAzgMr1uHTJWl.mqcXwRheAIB2Ei9G.4VUMb3bevD1/09pv.Gm8IUVX
x7MJ7xMnn.b6yas1nQr04/TeHt.YadzYLTbOjwdx/E1.XgjwsrvZYfZLdVuJ.ErApeJkZJWAloVC1.P8LpdJrdk/Z5
8x9N.9VpcJZXYn84mopF2.h4qIRvzxTb1zF0/9.6+MwnJ7yj1ubp+IG.aYe3ftQZAPCf3tSq.G6cT/B7jdznok8Pz.
w8YBXw+9vhvw6s37.87fHRydt85XGWLhX.s+nli8PwdXgNJQDH.VY4uPsKtxPggql3/.EwBx982L5rgX9gGL.loqX3
iiGe3blEgDC.w8u42GcAS69KtNJr.DCcNv3H7ygD2hC+x.4Ra0x+g3YiS2S7df.CKenQpiXVdoeUBHQ.2Bd2NJtWDo
F6WIHz.9T2rPOoPNNjpNtus.BhcgXTYweLxtfmCh.vKLVZYxHYIRHgN+k.pWv/GgZcCceju/Lj.DwxWjBUO/OuZN2V
D.cQt5cSBuaH76geRA.8HlHF9hLVgQsIT+d.qE/v6RPcRYeN1/vN.870OfCcEZd5WiJEK.GwVARD7sJ36pwZeV.Yu/
yaj/0+j7eoHyv.V1awcqnrx1OxR/IA.ljmqq4zDKUvdn+Y7.fatLiChG3i308Arw.H359608reOvB9ccS.nbCKhD2G
gAhfGyx5.USImC6MmgKOEX94L.9USkGUzmvNqNguvO.1IumpQ9A00RnG5/e.NN+8KdPz5rhfKvwR.FcqqIi0ZVa5cE
65e./Wfp9PZJebtU/bFc.XMUFxFl8KB7gWz/+.UDs7w37k180zxifH.f1NzWH6VMPj5u6NO.d/VMXBbG8/bRMTwv.G
zOw0avrKWN7KYAB.UjYOridwS/Wh4PVs.6I3rWfeEu01YO8eI.y3X7qRhvsZSc4Emn.eUwTgbZKs9iP6on2.RAG4ve
5dN9j7AQxG.byO0cDRCqDz2vb4a.49vZ2IOZiTkDi/Qr.K/0OhSbwNAByGcnE.ay+eDXWhCy+aldmH.39fHZwV7s0U
XCLNy.xz8cjs9Wzc2gsdAB.TC8NAVKpnCjbTpTl.C+YueyKPqnMd00+N.41sQcKYbe+9orN3o.dNKN8afzGrPQwjSa
.+dbroz3CXLTmw2xI.rOr1lifjnmMXjiZU.J3LB9as0Bsl3MgCo.YCstHMoA4q/gUPRn.w9n4qp5JaGacigH8.rU/C
aFpYVKCOQD8G.dqM+8eL4Noz6WVWI.wHhWX19P1Xi1oDvE.gOGgzq5G4YU3qkaT.YFIdAYcoCaLr+taz.jY1aHcGlt
rlF7T59.9nweQTd/cW0OzTiL.B/Yp42tdMBCgXdP4.Zh4FglejoEK9fIkG.v8IiWeexCMwOsj6C.YDmJApOJXEkcWS
hc.xeGu2MdTsYj4vg2L.ncAL8PQEdqY1vgxT.uGAWyIZlEVaJJ6Ng.ylbrq2ts03HCP0Bp.YMlOxn7c8yY+0sUd.Gg
B0FXzYOCtnHeRZ.UN0h+UDlymebeIrn.N1WDk+4+1OL8iXd6.OYAnn8b29ljTeZpc.UaoAY06sKA2X3iVH.LGrUstC
NgQST9beM.+pvZ9d9n1X9q1N9y.1U/gI5hhBU4G/TXv.hEblf73KvzcqP1dP.K2dPiquyVJWIi/h9.MB2UVqsApvI5
EBf6.qYQgYF5Zgc6OQJNB.3xuyG28ErIq610jS.BZs6Y4AWPNYPr70A.8ej9Cj8pbWtkp305.mg/AlJzR69EUaV3r.
0dWUPX/2bOuZNRIE.ezESoI1mMQMsOfRY.rUJFVZcl3B+TtHvP.pymXTLzE51bzJwKz.sT6iCIHdRE/9IIDL.4sKP4
Dn06vEJAoWt.pGYwdD8SQq4kWQ5j.vp4As45kOe47jgM7.gLsKRWM7+y0g7iPg.N5GENBpCIl7vtSVa.mku6pvGi+a
Rx0j2q.7LcO91hjD/hEycuX.jtqd1tFhYx/YDr7R./UCQZ0OfC+XmUmf2.fSGhgwsDK02g8KBw.5RfW/IRXBX56B5j
Z.jxhHBrDogCWl7BNu.hfW+Fw8uQi/qry26.CuyeCRRHsEkx3J1w.s+MomrimDA7ZbMhi.uHpY6SKIPUZbNPaA.Qqd
9WJWMMD5fLVcX.9VuE3W2N7TuGRMp8.0nKCH3jv29SzIOjo.aPDqHBjps7hmrMsj.IVC0Clp3AAcGLUFM.XQP9cXKw
h3RgqQZs.MFMrDpA6iQms15gc.fN+/9GajablgNUrz.oIb5NPCjngWzBZrm.2zSix/NkA675zeAe.6vlkSZx15j9A1
39u.v7uvw+/2veAD2ieC.8IeHJ/f1H8UPp/UT.bZmCJ+QRqAHNvFb8.f7HVGvFbq/zpLiuZ.giuCCkSUT1AhUF7V.i
H11t9WhCquObg/C.vs+Qz6cpZKsMpLQs.p7og2Y0WpDFjdgbc.2RPLlOabwgdzigfe.eAbDXmfW+aL5vjv+.dvKTTU
BknWk4EWqd.9ZgLqWNADgD2PzDv.+iLAXWFePAoAI3ix.j7x0GZbxeBeeoj4L.Xn8zMcr4auAD6kH8.JBRPPzAxRj7
E2L+G.Al4Ey33lRUwOEIf8.A9yzt+MRsCKI6npe.RGIXLfCKucCrYMsy.10zh22YH6VXjWWd3.z/w2m+BY4jDCh3ng
.qqAQF656RegEGIxF.ys8cchE49ShZgcMK.OwMlCVUUlEgT++6j.UjG4mE39PnYD95x/.DhCPr0Tv+NEY2NZm.IUsG
QyNTnc0Z1jHA.8o1fOfSnUr93PBtB.2beAdCZMSy0z+lHy.QZxcqhF3nfcDP/KV.dAilQbsB0LXeHa2J.ZDPE9uD5+
sKyRrlg.UDCHKWB8f+TDn40q./YNtu/biIattvhAP.Nn8pjhFvZVXUJRdX.JLKz0hn5/oQBZPRC.IDeB8YCz9c6bAH
0l.pd8c8D/CocBGgwG7.5NwxYKfZJ47oxoAU.UbHJSSND5seF6kp8.F476SKaXTMGdFLzP.WSBOjpRTHB81p3k9.OR
CL0xPbQXJk1dUc.IFN8LJBgQH9CBT5/.e9LUdRku6AuUUgwQ.XwD1RNRVP7gi6sXU.9xI2E1dEtaDv1u/Z.LuwagJb
A3YjjeqMA.lwUQCiJ9SYGi4ktc.Mb+1OyxE7SyULq8U.4fd5Y/egdXje4mJd.rlwS8tL+BGaGJIYA.+u5OGx/4XIFV
2Q97.3oho+K2tFz8DGEzh.sLJmPPUuRkE8gGvS.vS16mVIHBBd86jf6./YjOs2YyPtfWtu5L.p1Xxqfx56x7ZDqJR.
UtUM9qS2+dNplc6W.6rUD0N6bym4rcNDg.1qwZAlM+bYtoS6yT.LGN3vGLKpjo+8Be4.JYC/+rBPQ/haaolb.qG63C
OxMhYVTYLSm.AbImlVuUQ8IaIlfR.99gQqRWu/9UAoLV5.+v7JuAHXkBgczeDK.4fdSmcv0j45bb1vA.H6i9L/Zm0a
j5yZ+r.IsIyXAukbydAAvx6.Gkynk7i+vu5Ngmow.CS7vqmF0hdhcvgh6.3njg/TsglsB80Rv4.PSCnq3Bc/g2EKoC
6.dQNpsJT7ZCAKMewU.gcwF/oVxyHnMbfZH.4cc/gPP+Atetmmvl.KatcxkDzVXoctito.jAB4kT2DZ9feJ/rO.XrD
KHtAfOFWBDtN0.834D6JR/tLo7R7tN.oiE3kkPigk2E2m0u.JM1GUqnWqdqiI0FE.ur2xVPElu4DNGiZk.rAbNnhTL
0Ehve04V.Her83/sXO4RskjWq.bbHYH4zSb0lWSG/4.8QMEclavA15pAiN9.B43Ru6RwWqwUtror.yCMpavInztX6F
isl.BVfqwAlJiFnZFolk.dahlE11iyIlpvU4e.3Cpr+1EwhFfDcEyI.g0QIQBAByb172CFR.BeIYddC5XU+5bk2o.8
O0o8S2kxANvglfW.BdCRUQBUeAnV3GtM.kXprjKup11goGZ2U.Yvob6jTFEv6A63uX.GitfMaDIL3wghU0M.y5Gjtt
OQgAcXxcjv.eJd+yRDdAj+tvvUB.IRlfxwbLntRmYlGh.ySRyhhMY9LS6D+AA.ZVBiVtvYJPkh7jW1.x+JZ3xswvBM
Ao/cA.+frVwksWwXJGYwGn.NH85aLz9eU2a1UMx.qYkuL/dhx6BHaGbL.gTRrFtbcfLrBKoBc.calYJeRzXIQ4gSNC
.xCmsZgrYM/M/BUDt.meUKi7BXa3wDvG4F.cAsaNkK/rHISBWIo.gHRxP/mA4EXsvwby.tNf2gCKDNat0+XSA.suVz
MIysiOdYSaNQ.vUuSlfP78rqWuMNN.WfIx5KArCXW8BeZx.pNnF4mfs8x7O/rlB.HBbjXhRMprtBJCXT.7U6HHuFtT
rjPfKCZ.e4JHpOxwquUqgQUR.m1vVGpNmK1qIaQIP.nn91YRdHSB0eQgXU.uZfUFAp6ZNIwp8K5.WTTC0YYxa0YNJE
X2.j3Ya+412e7fRbciK.hhkNFiyneS5jdOfE.YC0i/tSozSOwE07u.xFbpWXGrHr5rFgzg.oFC86gHpxaWgo3Do.jR
QoJEA1hV80TUTT.6/XWewF9rGxWN59W.ahu1ytWLn3/q/eT1.q0BIFcQCdZsHbb4g./CF+1LK95qcJYJtK.I+oNkFd
wV7Efnvuf.Choqs+C/OL4QDMLO.IBj1aZWcDR2jkSDM.HOeJEsiC2jyDNs/i.C1DeZnHNcLU8f7q6.aEttUer4guD+
MQac.0amBDZLd0tGVLSh5.vLCSADABPpEhWWyi.NQPuxhd6DZyQZyIU.x3TW3FtuTHIx9lHA.HcN1ajAiBkDrIvKi.
knqVreomswzb3Dik.u9lJoJDuZrwUBrGt.59aWroZ8N7LKFe+6.//zpN8AuMKF5yAXn.S0aBDtSi7dgfBb9c.BdPB7
IKUM58+ejHK.eWfrqo/1CGYDHGS8.PgK+Pp6uyytnPWut.klhEbwV/o6WAOfBS.srLxZjPOiZumc4+6.aid10lXfP8
4/747T.PtWn/TVSm3ca6pc/.9VPz1DtgIuPQi4mt.zVnOpQ++nsX802+U.S6OALaYtV93nn9u6.JlDAe7LMn39+TZN
Y.B2Er2pl38KAXaWqb.WGZHyWz5iDGQ3IvL.6zzOob69va2KMQDH.uH4xA8iP1/mTyka1.9rRaS50oUZ4/5l/y.HFG
rmvF4mvN43s49.nrKZ1Ok0V/gBpAPh.qiVJh1tOOjzGgJch.HW41MtFtLI9Gbk00.shDEzdKPB+YZqIqv.2VoWVC2N
psRJysZR.xkTFSjzOHM3O04jv.qVb2Jp3egnE89UYj.gJOSJR6p/M9vzeNf.uJAEh3oOXxEN1qo/.wVX77CdLVN8f/
R2u.b3gtmN5jwHzCK4mY.XoUdnAYZKK5Vt3tc.sLjf2kb2nLmxAO9a.mAvQF8Q/qQfVG9R2.hLZcXc9Li1FSNdIS.b
1zs3/Ali/z4Okiu.aV01XDBsqywJjHKa.SIth9CtTFvNsg370.zaSZ/A5ul7Zdx7da.NA5z6EZ3wl1BjGrN.2EXxuV
Z9/vNmwbIU.sQU1wvBwhI1t6/28.iIKrwbTvTT3aUgCl.adBbtwFJjEGTstm3.iOzBcCop5GwsKeN6.8Aq7ROYaTkT
/6SKO./UgZDeMPSXczpOAp.yYxehjwIyIBQ2wif.Y/PECBVq5wIdFAPP.xv3ZYA6G4NBO5MFr.2ng0vmQ7u4eE+VO0
.WErc6pAfAoiWPhzA.jp3V68dof1Oau1Hr.rHbweo3VAFIPXpcl.gvs2UuanJGUmgzWu.wOGOHqwElyoZ2DNp.sdPa
3z/vvG91d96x.H5ilWXv8wSUIS+2Y.krpflDtJQX2sXnjD.wgLzCbJJD8a+wfYW.tMn/drH9TnC1BW3c.D0/b9lO0v
oanJ4my.jU4Hnr6XT5v/aDd3.us3d893WMXyAFdu2.VAiyWGqdt7W1VGGF.a+4TKs3PTE/kCWAs.8+22VRZhVyqLWk
dV.REYAjGTS1BiNqIWS.WsE13Sx8VK5k5RWb.wCAXvKkXXfnTcyCM.0A9vzfLcO8fTSM/n.bgceox0OdsqnoK63.9h
vqWJ4B9HdnowAZ.KWm5QwZF1zOPwQOg.NeAoo6kpN8T/dmZN.NAjul62HUp3ENRiO.ORCuOCnqMly+jGC8.CqOTaI3
rB7U5El6W.EtdhsX/NghsPt6HO.YrIy4Y4FMdym3IDi.6rJ23vd7IcrX4wEe.8Qy//yfscp5/v6H0.gaJk4xv5Qp9R
zedY.zR1P8fQwltf9dOfo.8E3rLRzF7jvL1xRb.sb1Kj5v7R43d8zf7.jbfpktXIx8uEe5BK.3850sbRIbKXY2d3L.
rpBhnSWqAkyYs7Wr.CmfZzkm7efxbq3N0.fI4gRGVEvVMDgKC0.GHynu3t00k0X1uO2.ysKlOafsuR/JtncP.O+evG
zt7cIfRatvz.HMfnF15vCDfjRyA4.sfnG8dsm4sCEqy9v.38Il0PbR+0PaGVfh.BIZZMR1m1brZbrNY.oNVm5sLWfn
5RraEN.Vk28P2h09oz3m8+e.VTefPUUTLcvvNtmD.6X0LMNU9/v18t7nf.+F0UewYg+a65s3cO.7BDsW2MfH9Y2Voo
H.jX+cv2m09nWLm3xN.4WoBYqwjHr4qFV5U.6R8nZulfoSxbbba1.f7O8zjLMROyXCVMR.+6XbXCTZwiWnGKrX.foF
CJXAJUh3hCO7D.HT0xbtAh38My4p3Y.anf0wMvq7R4sQOut.tVMF9bJ93PztnN+1.tJvWy8NmcxeOasPo.l7MMskCz
fd7a/YfZ.9IZ6p27o850GrKzd.MipGz7tN+IUUZaJb.GLCw9T3Hcooydkvg.xIF6iCO1RA62O7UO.vrCvVefX8ZWW8
XFv.2cKHIpGeu2hFVhFe.dKt38FM5OKj0++zd.u/r1dT2OV8sYayG+.SnlCUEtayc0a/X7S.xTeBmyq/eaOZL4aQ.x
+vXsgLRU0NLlMp+.eIW0i57kBLpcIyeY.509hyt6n13dTIuue.bT7dfPFiI5dxEzaS.smy6DIQgilOaWGY+.a6LYda
jJOfPLwGS+.1Oic7NcUrlEp+ZKW.l7zPLr4Bzm1x77oh.FIGlfK/FFBbuQJb9.UtpGxwg8gjyuoOIS.Xp4WKa8vZnJ
2EGYV.3PZVOBQCBzYbTQ03.cgKdOLE46QZzT01L.DiLvFslcFB3wTsoJ.IOEDQzszWRZH3VOg.mvZHF8Ue4JXOOdiR
.rFwSjmYju7Wy6Y5W.+J7kGa4BLfZzTxjy.0arPcXtP+Z7gb7l/.vLYFER0PWIXmpwmg.Mb/P0VmrrQ9uMDEt.d+Br
Tvsu2xInG3ND.ixkHPy9QJjaX84pf.D4Jlw8mVbO/7tlyL.G2KTN+0rw/IuJ9A+.AixmQI+Dj111YjIc.O3KjLsY3m
BTSFYxl.SImTnGZHZjf6QsrC.WPb5Ep0R87xgpCYE.PDSgimxgMfOtoWiN.Rmaz3nNQL/Xpowy6.TVssT1hsHjD5tF
5v.xUg1HEVkFVqCUgbI.K5dZ8V34ITdTXshx.2RrCgTf0K8R0nkQj.PYKBYas3MT7PzOe3.xpcYcA2P48UdwwsW.jp
iZ4CZHXPzMK90D.MVos2WsBK4hxLZIP.J7flV8XPA3Rtm9wX.0tjMblMXNGdMDjiD.uxgo6NFbAKhb785J.aRS5+4e
y7z+mr5Vd.wD7kHMT53uATKwif.kvWNAqsIa/c33nUw.uuPewgvs/NOKufSJ.Oa+20Mj10usB3AVe.TGaAmm1CmsVV
6RCA.+104WfweWpOzKCQO.sT3QThgp5dyrz6j9.xNkGpF3hPgq4Sgc+.QEWPPbEGLh7ep9vM.q2ekDcmgPQwgeGUv.
oJykZiuoHTn5hFWk.tcqqrP3crnLZGvf9.T7p57tbN6wX8ZRYh.lhy5tpy/T4HscX9C.MSeBcXJCa++bOqP8.eQ4pO
SGE5m/CRi/l.gZImg03MYSOJYz8O.RzcCM5rED4b/SBov.q4e5zOrlAFWle9d2.ejDmhJvA7jjmXgHI.zok54f2jh7
Rov2zk.RH68BNnQ+m0YDR+2.8DhSc174vdpqi766.ofB4n7f4HO7N9Ufm.9PUdRg0ghGISn8al.c3W7Jo6bOGjpODV
I.naIrPn25uk0RiZaP.H5Ym7z4uPFL/u3z8.NP0rEAAyipZ+jjcN.y5HdLoyIXXO8WGOt.N0w1ltFhiqZato+s.dhP
AT8oCBLPU6idI.//R8H7iU9giQBe7O.xtR7XOJbPJ2NW/Yu.P9ixM1V5GedOThv0.aigHlF821Rce6kAN.dR5UZI5Y
ijvFrj0j.yDDazBiUMTDLF8DR.deZ8v67rTWfXc4A2./xL8J+f8oEma+KxE.QyIfNxlPDqpxnzcL.znkIUgXpfypcp
yQA.cN+8JhWAceQN3juh.P0hh1sSFhgZZcYIz.FsRKo+9N0BQst6c4.ki+zmF9gJxNNWHBL.Nos0vp8XipAGdjUL.+
jwcoaLy3sKjpIzl.imYN/M27vf2D+mnn.dwCAg9OdWRTBeHG0.UTgCtHUqAgHEp93e.JJictjGmso/a0VPV.fHxKnd
qUdpFbpxzG.XDydZOmNhRdjcXLw.RiPKUgFomIkfTe+Y.XV9GH8DfOGg/cscR.KFd1iTmWIegDBRBD.O8wl1eOY+0D
yqorc.U8vAMQqsu7pBczJP.5arVpB8nHCM5qD3Z.TnICJrku6fTzFI2u.+AZcHc4wcMhKtxXv.DnoTZthnaR6dgiV2
.JjDNktqUtOsqnwcx.Gnz5FopDvlqcUfzI.beFgMaHraTescAs1.CqkkObsSX8MysrsT.AJWnOaQh2HUpiRXW.eH+5
JSLAqAwr0IYM.rWHhoZX/BpzReRho.JyCWWarCTHl3ki6L.pyFMS6+PUyiaRMyL.MHPk3Qr7SIeINKkl.rhx7t0tpI
mTAS+wi.Je6Ul4IawxcJl2+i.8Jog06qgRalYU9gN.clB1oUODDYAyGeJ2.PZi+RgsBwXgGZuC0.L5UgDODqellQwc
7R.MNWfJiEll+6I01h6.YBKxcCg3H6nwe1O3.A/6DBp4c8yt7GOWc.k1iI/SzzwxRo5jBC.DCbCTG79cjSLB324.sD
JZLSeCEuBZabW7.YQtVly7mqHiRYN0V.Owz4Er1ofeKdqm99.yceTdlFQRh8aUeTd.ocUhZorAshdlS7TL.VaYfXgd
TMRrKP9AN.T2BAW5tQfC1FZ8pR.Y00YeLsk9a433sge.daJVGCIf24dZgK3z.GrnGWcpagbF/i2XL.VSkcKJVT4q7m
p95o.1vf7SAQcY7qLWC70.h7Ozos/f7gT9SMnK.v5ezZOJtHyiIeH2n.tXuMVqLTkMVhhMoK.tNsZUbApTmJE1Dzz.
elEIAC7p7UqSc+Vr.RMEGYAlMUtYI9TGe.cnNm5whtlERls3SS.Kuwnb1FG/FxfNQjq.CcnEXSE/BXNO73Pq.5pyD4
PLtecFDObZM.RxDd2jQbCiaHs2um.iQ59euQ0dFliVJjq.lA9BhguRsL9huGTL.R5/eiB9YrcGIlbYw.IppoAG6Hyg
WiQqOU.MT6ypGNc9Ygj5WVp.KLqQD484OciLP2Gl.UuWCthILpnswaC4N.NUCVfmh3dmZwk19z.2uLs1WdGKj7V9Ev
W.5JE9sEtTZ1sUELxN.CFa1+cUSy1NbGMmw.zwdQvPajK1EpCa/B.DQErbzalQecV5ZZz.bhb12sEN12TTJSKL.faj
UzjCuKqxLLXUZ.yzEsmL1sWC0APGiq.NUjec/wdt8+whpDR.uxqhatipGC8KfKDX.S+JKdLYJI7I7ci4j.7ya1jNZy
iUYc0Xio.U9RpFkspdK2qVVwv.zS5w8QsZalS9ZL4x.DqbnJQs8UR5XRqh8.Uaoy8tnTzZ+f/vz8.p82fn5VtQjLfH
BKI.teCySqCmbJHwZDK6.q2hzPcOSiAvpTdUk.PkF9Bzy7CMMR3Bhj.72Lk78VGoUhqVPS9.nW0TJuuvJJE4f5za.d
NscjhRs6MAIhfuF.5OY/VvQ9WxJgDWDb.6N5WEuyzwgc0XeeW.62fsMBx7wynOwWHX.vlGuuoCL75rYRrGS.QGMhHH
wWm0OaWLkr.919g7beNDTDCxGJF.stqxJmDxMCuPuWiC.dmh7MQ9OKQ2hd/1L.QL/AYSqL6AvY7KhC.v1ljr9t6g24
iwuI8.Ci+DEflezKYUZjZg.vx2s73c7O2UXy3V5.27npCYZLRo4sHExi.eFrIwU7x6sJSDT8r.7hbh7JgHtkMwYyIS
.YZ4ujP3s2GEc2zQ7.NGQUH3Yp6vVae3Yx.Cnpr7Si4IavEJh2G.PutGszlkuBmbja/9.4VG3WWetccoIfY29.HoW9
IYtgZ2PW2H/f.+J0H6IsCDBVL2afo.XVW09N5nM6AK/E8e.XIQWnbdOcZiJKiN1.tcBVcVgXVSswbA/d.EFkYBVek4
Qf+9hLY.UGbYIrOStjsuM9yA.URhO0FIa3mz+JAwB.XpRZELPDJjplXeAM./H6qF6BHyV2aYaq8.0vGbndrPtRfrGC
u2.Qs/La2z33Q4g9+c/.VZ6/wG/A9ZeELfG6.MCSuP9sqr4mmGQXU.K/FGJ0rXu26Fd4V2.cNDSBreunWSyR9zY.32
fhdABHQcSF4jHQ.oRl8w/0rKPUfC2fT.C/SSAnDnk4Q2X+8f.7ew1d01ng+84ihiH.mGuQVNPUIhlLC/K7.Utt8bt0
RaDwtpdcV.2oOfrHdyVzZTt4ug.gvg4aZjaNLte36xc.+j9d1i/hZ/4v7OXS.723U65XFhXmNspon.MNNcFc17djM4
lkxI.mE9648a43xpfRp4e.dE3am3CTcg119PX5.z9Lsfb32nJ78tFmt.PecPNvla4YMXRpHN.zaeijaf01V7B9a3N.
QtmKACmwdr4ocuYc.iDTQDWDLTKGBWpWi.oyMJu7sHZMaNP2J0./EvwcYxxOuGorCM0.I3TDTQ7FGAWZn6HM.wTylG
LscjgucDmWl.nboozHCz0hmgstep.YOfdnXYhfZX8oRBk.hVtFUtY9CfMV4cXP.UVZFOLkw5U9SUYkB.oXWzLToBUr
6SOhW5.7q+lJ3iy+y0nCK2b.bXHQJ/MTBN/KMwLD.Z095JgO4p/78xXi2.9acsR4H6ta1UbHzx.Jy8N4stHX5nUWsh
J.SYycF7/mJe42q9wJ.LiZ5VOUWqQfT+c30.dTNz2QoEDtW6vQki.bM55WxjNwtoGmhR0.bz4cafRAKFJUtvEj.X06
kRGHvK+jJp+5b.xChA2/iTKeJITiu0.2oAiuTsh8kacVkHa.ADForAiEB8DF751H.QpAPQYfalI1wCUyB.7r2trZ83
XPjEBrBS.1s2rNyA3UKE2hm4r.sdh4QeFUgLCjxX22.RZfTw9YXEACMB6cZ./znrnLmEtuJqIWpf.djElwBqradCoa
kGX.OmKCU1Lsp1nhie1Q.UZwoFZAqbrwMuVT2.VSIZCdSiiKRlkbJW.FMSjXKsU6TW8LCTF.MRNKBiQz/5i1qA4K.0
sQ6pmqGpizWoclZ.GuDacrbz4e3r4W5p.+MuCQ7X7BgyKJcwr.KLk3RRYSwaaQK17f.JQ+ZzVhQlQiVCU5M.cGvErH
FkC4i4/LDD./zjEmZP2WIBcs48z.8QnPf/4KFGvcmjnR.QrE/jqHKvjfOd+8+.ZKEfhfD7yqUmKnD5.BVWrkxvL2gD
e2jnA.keB9RYIcFUj7YYuJ.zT3aWoqxff119Yjg.aFJgXJqwjsZ2KPNK.iD9K//ajkD8b+d7w.gdD5CLR39i1uiEPy
.ncWkPBkFtStOCfIb.g7LmctLSpZ0Rqsre.eeM7j6JRPBHhazIk.xfAezvk6CslEmtDg.38F4KFPSJW2WtXpA.XIiP
KVtPy9TtMZAN.jiDbbI+Bo6g1kabq.E66W4DbNPJTYARIV.T43wTglx8bQ3yUw1.gHmNfCAGoN9EyoGi.F5G6EmpXX
/tXwVh4.hJSMIYnRkAWE+GOo.LcMhNeBF1UZ8N+69.94IpbFx/5Ffx49HY.L+kZrLGkpRlPJDOk.YOXkcU4jaWISMz
EO.LyprcTB1J/0p0U3I.mn+VcosZdJfUFIXD.BT412j/zPr1bPLGC.27tAbJTb9a3stsAS.u0/m7yW932W+uxal.6Q
xOADCF5NJsTKpF.Qi2l4udgQocCz4Oh.3HM4Da1IS8wlEpVk.2pHJcPdSRyjbVFVV.h3Rcdy6vTiLkkC2X.QloJWgN
WnKEDn3QQ.HBSSthPfPE2KSpxs.x49SMZCDyc1TIyYy.PYsJJ6SeDsLbio8R.cJJvUKyQfJbMArDN.nieLqJwAGFwk
+VIn.aDFX+o9CstyMlh9K.+ZM/DBPi8rygeTwL.TEkvS+VjCNtQ+GNc.KCdSwWCGl81ffqgl.Guhl2t5rB+wj4RQt.
krrMNchWqOOcVYJY.mVEdeGPvirQ5Vczg.d00emFWKQoRJ7qM+.T6J9Xm2SHARfHsBN.B3WMvLLF82Qi7fuy.y1pUW
Yem0jcaPt4l.PTexaKyQnXYF1sl0.CAjNXMolJ+Pq8PWf.izjS/tkSQ+jIAPMM.uLPaRQDA8WMGFRh2.IR3RL187vt
wYnY0h.KyhByh9sB092pXlF.xMvnPwnN+RQ3UQXu.+WAHpjmzaAQRrGZb.mwKIJ8jVs78ZzXA2.fiWBDeGoNgVChH7
z.ID8bXS4Klvktsj/x.MX9tAqhg8oD0T8Fk.Kd9LKJ6d68kRpjIT.LinDokovafrGJaMp.GSmME6+q77y4+SlI.WGA
JkilZFgncUvll.+gVSZIhXoaHSMyIl.NfXqntTcTJRfnVLS.PAxqEbYdS0gMmsjC.KXOWihOOXq38os6X.ktPO7lmW
IWjiqdP4.bUxGW9SHTZglDDOg.4GKTjJjrOrEvDG0R.O9Eavk6Djx6yGIWR.2PQGuXLBxNprVE6b.HCXsQLDxicPcK
JGv.FGpxH4gc5tOK3xNp.tM9YsaRawKSNKsdr.SUQZ5BmkyKIobTuU.jIYRz+AaTi0HdiD3.JLEIK+bkY9NSMR1v.B
q4ONIbx+43xXVY8.YrHe1FqWSZeMU5Zc.1tQewDBMW5wU4jrm.A/qKrcgMsdLJajh/.zCjnmqWCvMwFhoqo.TunGOT
yYIKBNOeNs.C6aVR5nW3GF+9Eae.kCi4aBJOvRkLUTbw.sgpapxnXlIPnWHlQ.0jB29puNwxMYxoF/.rXOciuWRecj
se4XH.zrV9RZMmqBMOuMkY.fTjYpD+3cf85gvpp.VPm9Kcqps783Dt82.DtmAUtiaKlNKYOuI.Nsxz2gprwppsM/YH
.sLdXnojUTyk8/YsQ.SHgPLZRY7HlTlRla.QhCluedRVoEtHl/5.1YQhptty005Xq7yn.kv4kWmqk0dKxfwXY.2o8q
zfEVkPnNG3KK.6oQzOJmtPqK5y8CP.WDu89aPOwB+Nqnj1.Uno0IYL7rHb/frGM.DUFje+mfAtVjOm6f.ELhVKqk42
TLCKlUw.Q8I+YWbudiP3uyjb.9q+9MSw/7E7sTwMP.2PnPdkjM+5iSMwsa.EV4bYTTv48KD52bE.8L8dBCQKQQRkbq
oZ.WjAZvzCjkB1TdX4h.EUx1JSv8oBGDNsOo.l7sqmbFql7pnecUz.aI3S2V2OvCsjZy4l.oZ/BcRmSU9MsggPH.Lr
xopvCIIRaS0g84.4EbIP4djCpbRMTPg.2wcjwnbhzP0O1bOF.s+Qi0Bww3/MZk3Gi.6dDfeKOgz6zQWeU1.xvMmJsD
HmopxCdjJ.tc3IrVbpXioMvbEa.7XdmNNH0VJMsR7Hd.zqrA55+ucGJW4Hb0.uhKGIS+cyWjg9lND.amGFM2u/n9ci
hjBP.t8ifZrWoYqhRmlfd.Yjq2mtmy660Sl2R0.JIOiW0OvIvR7wTje.8+9KjmDqhbLRafqt.6pQHsSrozglZmP1j.
WHUZRdicqBVu3Zii./Tw1uURUpnsbSyCs.2L5XT9ASAc4OFwvj.6xGmtrEfXWmDgKyT.RAJmzrYbp6mO0Pmt.TopGD
iawcEmWO45j.ysHFhrKMWi7i0KhY.zhA1OWJIGrWcR//q.VnAUiVBwjilf3c7Z.jK4iYvr+pYfRT3kA.jssgDoaIn8
czIHZm./0GsZvgyoLXCBUVR.Yj/QF1IKYvoflds3.4oGuBDyhYsgRtxLd.ZJG6NDXuiSVJBGwi.7TQunYoxh59dDtU
m.a2VQobj0PYEYqDGT.6jbKIbONXWWFjpSH.vpIz/3TmfEQ7jzYl.3t6cWYkOXROTURLM.Te/6EU/jbFLm3q03.Sm7
1OqYr5DS7wZwb.F4yMz72djIKGF6bj.fMgKqSVMOGzhbQD/.GdeAmGNaOqFlAOlz.1zjpHlXgvB8dHsIJ.P2M8QYyE
Yxjif56Q.4PherhsFk3BFPHdL.DNwFHUybM4i6W4Zv.l9nWe+QafQrUVcVF.wJ4L0M1JZYC6MZuV.TOgxhgUXpQOKV
iww.Qc0D8tjjq9nHQNkY.tN+hJrXdvjc2rGxB.hniM1WHhtJI42T9Q.dkCLZR4HrJ91XZlC.g5REZR78WzxFIiFD.X
rZCkISYoaFOkhCH.tqZcSIQhTyZ0WDYU.ufPgtg0SRggJssZT.rsLc/yNn2hrx0Z4c.peCVaZjfMaGHAlBA.yRbBVt
3c+MLK/LDV.IidJ2UlXwHyPjs/s.dMDprIaBauVbITWH.CIor+2cuLf/cw8EP.5MkhnUcpbjNSv5YC.DCiyDbuPSMa
KtVpO.nM7pZtyIrlza+0ql.76PMCLUAfxRUNJ+0.mrxSCWQXoqyrX1c9.2mlRB5fBVWYUXpHr.Eha7hWOMckyHKt6h
.GuFbp3UrcKAscEnY.xFZgHWaoD99HpYNa.mESh92E0hCHopBR2.9ptCsvyxz538YDDj.vhf1j2bTyWyalJos.qkVq
+aQUJVnpMDz0.b7l4CqMNxXF3EM1M.+HNA8pYD4aY0bdh1.Lh0b1+pG0T6Pum6F.iE8Onidz2HIHJFMG.AF9YYTHi0
4B/4Uek.MRFCTxJ1luSIciO9.nPfK4zEYXc7ToPme.J+JwXc/GvZkRJxHm.KEN0bTNbIYwZrUpF.zNGx8ZLBX2KDn+
HH.J0/mkUjOveQZC5Nk.kKcjIatAYSJPtIqZ.nSshiEdUiz0Z76Wz.U+cC1+Zz07rheSym.scx6/PxG4MsuKF7H.be
hE4Y8sRTPCg0rf.CT2vVHi9sT+NB0xh.YBYgLzrFCJ10p6I6.dltj7wLjwfNUkE6d.6glNkVJmqsKC4Nj3.+nfp5Ax
OyNtwQx4a.QbQmEisAIKkIRukY.WGa819wxDFV7aajj.XVMUBD5tgkJjWni6.c0DhAVDPQSw299nG.xnxgFO3PgUS5
/vD3.irguWAbgG9Aud4Ii.ELVtfypAduR+qW2a.v2PJCPXP5uOGZYKj.md0sHwHQQURagZHN.9stzto1zyGKjEJtE.
vPrGeu1JbfPFei1r.u1wqx//oVmrCsZFC.gLMJ0o3bVlzoLwwT.gAgQ/cKOE/NklV8Y.ZW+fT2RsmoGbgqmg.9rctI
7REYB1djKfz.dQhLKXKSUQ6lBKZs.Mx0cURdOcGNJ1k9x.Y43OTqu1+Gqzw+gl.WLtl1FNHh/utw+aZ.UC4iOgAQDy
6DISqi.vgg+qW5OxQawlMnH.ylzTBgOmf9P9kJDL.5wvFJVowr4uZyMrJ.Slfh1BpCeY1dh/AN.NgQ4kY+zaZa2jLo
7.ODpsdZEhM/SgnFvN.1IbaHAtaBKt8daYi.7kAY/Bophe2ERK5b.Y9+LpxRxFbOQn0x7.erRSRfq1hmf6oozF.RRn
TRZnIg4jP07dm.DkLo60i7hUrYzFp4.qz7OkjtnolrnWhG1.v+KreovHXr7MGu79.A2ngldyr5DBG+kp1.9RIq67EU
VYtYnCmN.9bxs5DaOHPu3j7+n.PH2cbNm5n/ptYj/n.r4lQggPbN7vwBo+8.Fj5ZzjovKTUrLDP3.hqICi64mHi3UF
cMq.l5lmznSI0MFUKWqp.N4T1wuv39aL4LozG.yoVsSzhuAupfOcZq.mIrmG5FOr0bt0Wig.Ng6HP0mPh4Z7GE5b.I
kt9v+DATPduoElc.rvzSMS5V3KovfJkc.qdn420clGx6LdNDX.onklLqYJshXD4lQS.8CLXNEdnrDp/8sS9.7I395n
GXeJ3XRztH.x1Lauy3OFzz34lFQ.NQyeStTeukoJXHYe.4McQ3pOMESrtNxt7.+WX0Obc3O2FfjuUS.hCp5YAnmMN+
yGPqI.x5/RiiPFK8IdRcBU.48rC2m6FxUGj21pv.n3RPOt8ZMBD7Qw9j.yjnnmEtAt0j5k3UJ.5BfdZ7FzC4fnXA09
.9743wvA+c6SU+TjC.+5V7dgnXx2gkzf6E.AeXK/crqq5UFqQe4.YJtnF68YmdQnca2w.hhSUetSh6bJK5E9G.KB0o
/BH9MSax/rhQ.tlMVrAiPO7I5FfW2.2avVle+P/X/Ngggd.5o5n40ZMVkCYHN4D.vmJlglk/tFtpW/jY.FArYIg5TW
3AVduqn.IkISpmk81WHMyFzT.omVkGnU+ySqSDJS0.XFNrqkQ1IvJLJ26n.E6ReuxO2U672RC9G.onYrv70qxfPar+
TJ.z5pMSa2UXZZxoNJy.1a0GquzvUnMUiNs0.QsJy5F8EA4DBwWw0.qxYIlQIziM7wO+EI.SJpjEcrQB3IZ2BA4.Js
Vw1BdJir8+KWyW.O6NK5Xq+RBLXxal/.GQ5+Tq5fbrxsrnHB.+gYbt6wdbnpJd+68.caJVuLe5eT0P18N2.3jUO3zZ
Zab/1W5Nx.CC3na+nbjI8fQVKz.wDllpPrGlVzV9p6r.Z5hy1HyKRp3w1NHD.rhcN30beXWKlVwwz.AOzQBfOMiezt
Ip5B.fzacja/qjk5+9zHo.jKMBRoZadfSqLsx/.XZ/FfoQy9Trad9yG.Ud9dgftk19fXU+Vf.zemKP1HoDcXHqs0D.
L54N8bByKQzyNaw0.DONwfIVPZ+PpbAhP.4RyXKYqCaoV/kJa0.ORZ0N6BmyINj7iIS.BtigziiTU+Elj/dE.H2bqy
S13puVGPTQo.dRiF6/qvsFCrGbEa.ZlFgJH84iQKB/nUJ.7BuLVd+Z1nY88pQK.NgCvrdhTPI0uPD2B.DWqNL8OUuH
AWyHZl.EZU2oL66Zgg1eWlK.W8STBJ+M/VSa4Fnw.YeMskVeJVoYPJEgl.ApjbVO0syyg4KyOq.65YQ5+bkeF/aYxj
2.r/NQv4H+JZ1hkLo6.2YLYbWPVeOIj2LJU.noXihM3NjOBIiqAm.zlffWXfLqLvprKt3.IVn3qVF3K1n33kRO.A87
sDywL5Q+Nyv96.lX9vVH6unlbOpLVy.cWCmrV+trpblY7i6.9MN5tzt9s02VB3ku.ahkkbY4V9SRlRD1J.21C7xkRG
1HAZz2Lm.IUZiNR7aCsY2yTs2.AG1TuopBQXAcMl25.DDt3O3dxTgTCBQpm.zCTSFSPrBwE6dEgl.mxvBOegb/9MEC
BG/.z60+JLjQxZY22189.U2SF820CjlTIe9sH.AapbhvyraVP91bLR.Ufqt2VGNeor6k9Yk.5e1A9U3TfHMC9vPE.0
FcwfEEi+Ifh77EN.ULlmPsTrfxvAwXqI.3hnbxVmiZKPTgZK3.8qkrLb29KapkOsi+.WuHCCr//+ELIvPd8.Ahgl0J
zsNi/Ep/nQ.HHEuEQUyBWvMYBDm.ySqyWTQateXws6Zn.Y/Nci1LMGfwO8Gyc.zyH+zWLcrLP25Izt.GS5SBkmCmRm
D6wkx.GypffPqQvY18fwwr.G2eKEQXD5l4Xw1iJ.5IZpbPDdGZMtWg0q.jVYkmB6DDboNxhX5.FLhcts46ze5Ju4JK
.5dZOs1MFuigfxnB5.4a4KL9xV53h/JFu+.OxjKkBwDHUNHCcBc.eiyRnCDPQloXd3JA.nQAHxDhEAPIcBkBD.sqHP
NOsPJKhhHj/1.p97EjARcnjvmBGPF.1+Da0HhKn3cErNjv.eZEHg/FGpCgoXXvD.mG09Y31/Ggznd1Tk.bfr9FidPV
4ojL542.Rj7PUgQPhILOR2is.oSoOPmFmlq1n/IvW.zM3RxiU0RMaBtyMm.eZQzJ2EdZ0gV5ji3.ZsTu4BozujpzxW
6V.2Vbse43oEN4Kaizs.t2l9urWoVG8lW7aW.9AA38ytKVGitkt6h.5FIZqHOphTLcz3F7./4aGKcmoKUk+7kPx.M5
S9j+l0cis95VkO.LC+XL8iRkgLD/A63.x1xmVzlH20wgtapX.V2fT6Q87ajlyq13K.Agmljzhg8c7JXqfZ.+c7WifR
9pI0MrP5d.JgZ3rRmn+vFn/h1A.UgVXA9ocvG5BWYlD.Yl0ufAJA8T5PQLSi.V1Zn4+E4vB2vwo6U.l5qNXt662IHM
6tnI.9Dsp7CZUpq4gA9Vx.ma9EZwsQfRrskqPm.W143jpH73hKHIlVd.I3iO073ZNKxwN6A+.ukT3hryh6nJilr+j.
lxSHKww4tj7wLgKg.VpQJ+8i7CupWXIIs.uLlPycv2gxufjcKr.upV29Y+ClLKeGjJs.KPZHQZggb26wCgb7.yS+VW
lJ2LgIsSLl5.WgCeR3BeeOX3BiEL.Ly+xzASjJMQYJQHN.vlU+oeYnvzfDWAnt.cBT07hj3QuKm77gS.zkHBQvztR+
qYfVmR.Bnly+VCaLiIe6CBg.VgtAExWSmiQk7AgA.LQm/CqEgkM0P7AiT.2gRAYsigCq/hErkN.+nArCJyljOtzifb
f.CMWWEqbTvlvC/ZOT.1q4tu6cys1nQN4Ty.jlZQLJ8AIVQGSOs5.LGxkTIFXKhSq8Uq7.XxWMoCZvYPaVYyBs.RKk
TzKAuc4j2MQCb.Y/Kvo+BqMMWPBdel.yutZN2rQRziQkX92.BsGoT5yJVQN9DzCv.nC+gBn+jnSBaIpwD.+jsXBPJ5
0M+KaeXS.85sJFS1bEcyIHff8.MQKPw1P2kvxkxchT.FAhsmDvL8mUVI3Lw.WDY8wXIe43Rozqnd.plyK8HJuxDQz/
CCs.UwWZiQ8blZ+9ymWj.8ubs89bmfdmKmaZV.DtVuuI8HOhUY0dl4.stHSr/X6l+KX09hq.vlSQgyhgbG9XZ+UF.C
YJlRBvfi3oDuFAT.TkJzAHLNVYhx6Ct9.evG8LI/uvJLzy5gI.wCxBkQsb7fZuo9vI.fL9/tNPYn1PIhfS4.PdEpT3
nC89P5p1CP.BkKBsxe39P7o/fOn.y7S0op2cDO9xHplI.bUsysJaBBdLeOR8v.s85/P/Po//gx7gX9.H7Nj2PkjjGU
ojjdU.i+Ce3MpINM5P9MdL.90l7tANtHmp1eB7t.YLqPip5kNBSxd9/t.7R/UTztHb7rvG8dN.DSEs+YZAY2vzMOz7
.dqmdE0f98pw9j4ap.TQcgm0i8j1sOZwju.sekdU1VyYkhqyLVz.euo8bhYVrLY7HCaq.osPAj7NSpPPmq795.o5mw
CTTykfLH5Xz7.6GzeHb1V76+z0v2S.GdWd3K0iOKy7eJbi.ajVh8kD2f2bC8MwV.L5GHV8/WZW9/1U8u.vbFUar9vH
QIb30Hv.icPmPut0G92TTp4W.vs0YgV6tsYcIIosX.t+wRbTbR61TGUVk6.kqgLC9dWiuMZczdp.DA/zYi3ZrO9lNC
tm.uXSDMMMHehkWhzFP.5fjWzrOaPzMBmhH1.akolAsAgYvHUsqJP.sgLx/KZl6jG3Ri32.Lm61la1o6OJ2+YYM.sC
8VWEKMTdKVzxso.V7mU8pC4xmNCqEHr.Jg+BsjdtZjGBe/Ik.wApk9Mlev2do8Ovo.8+KW5kAWxNJcl5Xy.HAHLqtc
aHyspgcBs.hEYd2j5pnQ1HwZC1.WOMKVg1lEWKI5cxJ.XdwmZ6X9hcVPalZw.DGla7dYuGrbA12qr.j+5QxdIHuD4G
wO8f.Yx/8lfAJB775+dP1.2sHrNUzYfvDanJ+M.HZsxSLvXDIAoJ+dh.HWDnPMYzcxrjWdYs.4M1jTUJ0mZoDlwq5.
piFgguIyuLfD98xp.+F7WNOBNjmkgrMkD.OHcqotvUVKRYiCZD.iItE4HwPZ2OslM/J.VTrzPsTL1YjLNqaQ.1MllR
cdEiUYzoJyP.FQ8vDkadXj6j1Pl8.gwu0AIIBh3OEpxvk.GO9kUlgKto24mRmj.HyYTtrFCY6eL5nFm./E0MgSJLln
lya2ti.rUNeaf68HH3NA/CV.Ig/fINVNCZJQyqmU.YJ9HkXz1WccRV2Sh.kml9hekk16csazup.Bc1zjCcxrt9c40l
D.kGCsSXbIwwybuAR0.aBWDicHrn2sCQlKR.J9ecwTVT2/1+AN1o.EbsztGRiKI0ZbCka.nTguE0f9TBmzqZ6S.K+X
oblemDHd0p6tl.yOS5smnJRA/FUXDj.S0j+T6aXSZwamVfC.BOpvkXXBT6dcyJlu.QWl28yVbyK+0FbHw.xTZQnXS0
Ah0CXlg9.Y/FUWiWOohGzmRga.Q31yDO3ShCLckXZF.K+YE3LESP7qwbkJX.b4SfKnOolAOZpycy.vJAUluD3iJg1e
SEZ.x2LJYbIP333H0MkH.BipGDG+/++5swRCl.ZUfKlSfn6mBgjeYu.RbXiFpaL1kTrIe+z.1YnO/koXGIwSbrx1.V
BKhzXs5w1SFLJpQ.xbDt1Dxw8MEC6n56.qP2Tlk1gd9rqV0hv.LGnNIislJR8BBELt.pUyU9CFYeH9gYyx1.f/C94T
PPpa3GpmRc.czKj5U1J/CYJW8Bq.69H6og4W6JBdduaO.aZSUcvnC63kYuHwi.o5dKZi6e9b0BphMQ.XFR5roVOAgt
L7Vg5.5xArMAJDm7wfXgF3.CCNiz8v4bpF1hEUL.Kc0cV9w+z0sEJYaE.Sascq09X8AJfj53w.+hrQUmzrqKFLsdUV
.rvY0HsBBHBpfx3B6.xmEfq/AW0HyKW09V.+kGMdorfQA9tj057.cJk62v+sEjo9oj+o.34k3i/2llNGJljLU.0bgN
+d3NtKoaU6NV.9nEPdykYHjuZBqNg.esduNqtbUK7Cahsb.fyME7/WmiJWFJb2I.J80vRZ6/lF9fIoMp.Vv1f/jQes
mk49Mfr.vTAcBj7DtAqYZq0U.T2EODMkYTppgtm5e.E04UZWauwzf8qZV5.CoId3sI73+sDRuK0.Byvxp5Vmn2J0VH
5h.zU+UQBA+2SXXcZbd.MBzFgOant8BKixbL.op/NMrMb+3vn6JB5.ER6eEi5Chb+mvYbX.MbQ68ivkgYVFZTtb.Zf
bai3ygYfrnMVxi.5xi9Pv7bVqNarZax.YugBWQ0geQlbNKjQ.8ggnQIIKpRro4hsi.TdfsF0iWH/jTQdh3.vT3h11/
qOd9kkjk6.3hpzI2IYGT2KzMcT.VLRhuH7kj3v0WuKj.wp9hwzDHLGEH7imK.fpiX/D9pGM6VB+G/.AWF568+qG6wk
rTYO.u3AKqhsv0Yzj+dOX.7NPzp2WKN+u/9y/2.gun6s62fqlvPWWnv.Xfdgf42NgqEPmL03.DAGcBlF47a/XtmrV.
DfzHOt6lFwWiSk4r.ie9ZrZo2JpFn+KZW./en5pzrL1Fef/k88.8Gq/nKZNHETrTPmY.waugj9HIR36d/c/W.5sD/9
Ev9f679qfcL.w/PEr+RtJkkcUeQv.W46/bDn+suX4y5bj.L1uOv2w5/rLl+MuW.Y6EtR44LqJgX0B02.IIqoanuAI2
SEFE7f.xnqzIu+2NZ7MzKzt./qcJcHXBlNPWSkJ0.7ZG7dRgBN+H3z6Qq.g0LeqWbMqRoeXOY0.sB0ReOV7SXPV6ia
b.4RPv4vfZxV2CFyl9.+Eye9sBDrKFj7Iw+.3q8x+H1mCKNiywH3.g3TAtR9/Xl2U8XeC.S9en3Duwo7C5N3Aq.3gA
1W/l7HGKKU80Z.UACZRDBKOLqx4XiM.TZnpuRs42TPpgIxv.labplayQxGRG9sIp.p7Wwk3JWPvBgWiVH.WX5CuRaR
HH/gBS1f.OesE4jZ9UCAh2jkz./e1lE7lPnRoVNJ3Q.tTlHz2GHF+ZesqVV.5BmFUywOkH/HYa3W.VjOosaxmKtcE3
8nW.5OMzuXOp48ASjwwX.lKsQQ9nDSBxjMeA/.bx5l+5Bs1iXzP+As.fSyY/wJ/XGfD2vZN.7SUbbm7fbBaQxy5Y.T
8wDopHzr0H5n7yB.0/jHOvxfqj6Rur/Y.VPbVzuzc7qmG6v/8.8hLql0sGz//FweaL.Z/yzseZfPsXRpXj8.j87xm0
r3aK95SCXK.29ZdYdxfXhBRvl8c.iYhC8HI17ck24dEI.gihLTSMc0nHaMrxu.MkS6/y9qpEoK/aPL.0ioMyhEv8F/
ZYF0c.8hY6swu+eaWNNWw3.M1N38SZZAdvHhOhz.uZuhgunikBS2Nwvu.wkc4c/8NZy15xpJH.aKuOHq9QDb20fC6T
.4/cIM4E2QzwlsmNT.VbwT+BasFlaB8lsF.8g8BT92V9jolHi8/.8VQqPT1/fRhpZJqs.+LWO8rYvcd0mtPgw.jOnS
MKiyWxPGKzgW.JFlxJbkHJh3Ct0BI.D7lQslTk8tADT3tA.ysgi6eTjRKTrGtU9./87OQs6ropt/cYiZ.UVRRPAXlQ
nqMIh6I.TEXxkgGKvM+KyyWE.auUsX3QpT3MlnpFs.aT7X8u95qOa7hLxZ.pQfHJWExF8Iwb3yn.xGB9Lx5chF7Uhw
n+.awZjX9JK5b/YLMUR.HsKwUTHtTrKuK9T8.PNwCFWb4fgCEr9Y4.wZQS1k8U6kNGPv8P.W1LMt5NQEuFsQ4nn.pq
FEbcNtKZHDSmIJ.C4klrSPU0jqsI6RN.hG0AIVzgRfR48v9P.2B7Id5btQdYJF3a5.4jgamQDhUJ0cbts2.dms6CCr
9XRN2Pdu6.n3nYIOn6Sloq0jT2.Vewu5l15kUA3lA0c.AzeIYKvf5YjrVbMj.HJ1wewAmVSdOafx9.uoJzrUhILvla
9KTn.y6WwYlWn3Eym3ebK.6ws/IhNhAN9+EAO+./jgLWEnqs5eI0WGo.dDgbZCJA9U4fJKlv.KrkCHRptcbnWQtRo.
3yi89byadVwin705.2d9nO0dHe60mYPgo.YKbRgUL5S0bD28FI.GxNvhGO/pgW3dYjl.eqYKER7wgcHFFgfj.YBm//
9Kt9zG4kDm4.LSIEqFqijbZr9NFF.bujn/PvCyAtqM604.e2k9asFCH7ySRiD0.XSCvLHgXzfFofVX2.djamKC90Yq
+98cwb.ZRmN0DHKcVo3uWGf.pGlgUi7Jjhy9oR3l.x0DTTYL1NhF3cjaC.XOZ11jmZnDNwnBXu.S+Q8N7qWXIG589m
L.CohuinGGbECZ6gTC.FFKBt19ViGRzY/M5.uwgwANidh7B2MZvO.Brgdl8bO59aZl+fH.tykO+pFUGJO6ots8.aJ/
63jk8Py+WpLTn.LezyWb1+6N/ipxJc.hqGI9rd6uFq2OMIX.5TJX8mqRVDKIjnEd.cKMFjrRVbkWkOXjm.jrlRc7Rq
9TiEpfYZ.st2CLXrf6r7D3QQs.DYceFx+p+J4As9IE.WsfwFrGl4ZfFLgKi.TgU7hIlE+GrDlPFm.SbMCBpTwOn7ca
6lq.eOlbjVSPuSlLafUU.uK/V01NYQvWoQI8K.khmLwukOt77W2rBV.TScVfoTyWgWE0Twr.3hUifaShiicNK2Xh.q
pC9QL1Gr+dPpnUG.RxkYNQ+ZnPWPcPzX.2NT/NF2HwQTw+cd1.q32j/lEUXAVjJ1rI.qHFM1geRG5Oom8Ca.jqr8h5
IS2Utrzy5J.FW7DYTLHoijEbfb0.GedqVSa/P8YFteBH.QzuVGAUpOe6p6PU8.GBPCNw/GhJ8oGBP/.bGdJMWOsiYt
Ynrk8.UeAlAKQp4QquY61a.YxUkiXeNZkN2eLLP.aeDC3MVGSn499nvr.ER2gcxRh/Qqlgv62.8pJL2hrrxbBo6QTv
.w8sQmk4TLmKgXJ6i.1tud44zr1WiBpxQs.004QlAyHJDJBw6/1.rTNmTIsJoFj3I9g8.slkiZC+GWqbcHL3w.wuMu
XW7EY13POVNK.JdU1/FahWWcFdsLb.g+fwgjFdDWYXs/FV.BuHk2kHX9JaKlipi.oPYjtNFz60gVrM1V.kBZpONuSP
qS9lM0a.Itzr8j+5GR0d8dP4.Ry1K3S59+OfL0+h0.fPYkIQcSTac5ZoOZ.UyKUVd0iF/vg96Rl.t+umN+qVnd1n9J
EM.6JVn1ufnvcvzi+vs.KRt9ibKrZ9lLsGTv.xkWYawQpEVzWKBKQ.j6uUC/D73sSbIt2j.15WVhkB7j6+GwRjz.Cf
vRxQjGAxT7KJz1.L0coQKS8hMBG8gsS.rt3yghBQLjTyxhuN.MIbU11DAiovIOF6U.+GAJuoLfPFIe2Rrf.wIJI8nl
XooPGJNDa.US6mNXWj4/4ELjtT.XYpX/uuwL5IVmFsN.96wmX+zBLkG/SPex.RBTWhZRMHmrmMSia.h1E1X03ZJKkb
DeJ1.fkLSmaYzaCEHHZSH.Fsqih+yk1YQ8JIik.vYnktj7ZNldD3BSV.7t3ET+9GYdWhvCny.FOM5iBUFw0bCPbzt.
VI7wQuUpCh4VdURf.4g79ueVW4++63fY5.j+hQ/9tnLHfeC/v+.PZX5BzptyJNTqOzR.w0L2khjdP+H9V/rA.9lUiD
3szSt47BvyE.ArgbtBXfqZJeWk2d.lhMk4CvVCibGXUmY.NZWoKUuAaWLxvm9n.J7wIRZ7ZT4kI9JZF.069xGcXWp9
Gvp9Yi.lk77n7fuy3CJFFNG.Marp7HvaHBOP6a09.NB3AItQfrz4DL0x1.qO5LJtAY7zChhN6s.aq1EjyQIo/AKFa9
I.LVoEL5sO4J6xHp0r.EBQ8GddsAN5tkZG2.JJWFL9KxH1PeqEwM.zQpvm90CR2/nCCyC.5DbbNQgmarBKc0Xr.h80
NW2JNrzcf1GFq.foWElQ81LboGUj7R.tTVdUTiRltu5UK7+.7pPEwoJpJ6mGfdpO.bzjTElmRlAoBFb3y.dXvlhdRw
KmKolPZO.UjLN/IIYLv6kIVIm.kNjv4x8CxBw0irEo.BOlcBaAfVPeBVwDS.nPgkWqzUNHZ9oGpH.db0ahJkKC31+/
/Mk.koCe3rR5zdPGFUoy.zqpQhSazcHxUMMiX.J23xlFjJj1Uf2yYU.bvak3iRTVdw7A9Q2.TJCzQqbWjXazI4xz./
LRVZftaHqbyCQ0l.afb5jwK5FBbqSAbR.p3uBb0Y58E0bfcxZ.AVs85124UI7u0gji.apzCNAYohkMcNrcy.szKIFa
9jFFqJ+qrN.DFO10Ue77Lzd00OD.fUITNh4n3xgICW5e.yiEoUleWTxiTKPYP.3sciwsRnV2XhOpdp.8aQGJscyT1h
BoIMJ.1vZbh3vsdfP4XaPT.2v9OenFxgSigFO/6.wiPh79DnqMOA1RIO.0onLtJdudmrlBALF.tQ+5yF+ASJ0WYTFi
.ul/ogUwdGC2TWMOH.mY0IqUoMrWGtXNff.s3DUn8/Cfc+eVtnR.BElbuGhEBGKe2oNP.E9ZTXXX6SBk+XByH.6wcJ
NQ23UPUupcNX.uuSynFiUB1mcIK7w.AfjEdvH1+cOJMhAz.4ZQ5ZpJjVdhJTTqa.i0dcpwPa8eRC9gPD.OqQfYC5dh
KGPXj8g.SEmv4OMcCi6LsDdV.ERSRQVAAjwnciSzC.dcBwGZCSI5cg0ZQS.yrRVidyIDxQk3y/v.hkujlk64hmfqn+
OC.K0ezfBxoq4UMx9th.vMvdmpdP9khe0WdF.Wvtknsflcz2yVCZG.V75Hq5TO+bh72Dl/.3djZO2knEkf2x/E5.os
HZpErctxn2WY3S.Ffx5npc5hYtvHrcO.3za6jcM6YBOkawGT.w5kEXIhGJaSvFGHu.zIQbVj6OOWg9ic4Z.kMsD2Lc
rD+gHDwgs.RuJBuBZHMy9iKLKP.Z7CtcE0GGMdq7E9Z.SViT4En0h3C9xfNk.gZmJ/fj+qlBI6FAV.XSe18vve+OMM
pZW/.oowSmAX2e7NTNrg4.WY9CmcC7rFgmC7Lb.pa+kDZ2lIWkgZyTj.NJNUxioW4ddlwhTc.MI/w1k+ozLgkI20H.
GXm3KNkga0gajJ1U.Q+TQFKUeZHZnZdN0.pFtKiyhwrGh46Si8.UUiwu3qyFr3rvE5k.wzSmBQoh0bBM+pQ9.HpVS7
itiniyftikd.yeRRsjYB0FLu4mVj.k8657+z2rOQjy9ZS.kVXnVJwbCnVNyYbW.8kYzxXGo9ub0G2FK.ZyA4Rj782R
C+6QwI.3XjIapsvxAOhvBWC.wEPU41oVdcnFFQX9.8aD4pWY7ziCoeY1W.4bIGEuSOU8/ikIvd.QmP6LyxrlAsGlcS
d.iQs1I/endJKy0/8k.7mKXrd0c/jbpJPWq.JNykkmhL+ki14t1B.b+Jy2EACaXcc74wC.GFiHZBNZ0R5LXPCK.zfG
Qj2X00I19uxoS.RPmyysvB8erxNxhd.cmCv7P5y5IpPf7Ly.4aX2cYG1hiEOsG6D.pL32A+yzV08mIjEW.POewjwnb
jMAZHPgz.zdiXWGvoQUX9XA4C.yIx5wj3O2frlaBYP.gPx0oZJ0sj4jSRuc.Ek1EVjGPHxBvgYxO.o6g7brs85GKEb
CFI.kpA8oTzEKIBQdKpw.TcDcPjrVTyKCUglo.MszxNmWOS7mWK9P1.0nl50qGXFFOW5Fr+.jAw97uE9NFuPo7UM.j
m3s36Ln+jLRkt76.Yz9CC0Goiwtgx2Ex.Db3J8ns6gH28Grg9.WEpPWGjJfJC7LC8X./CcRxuf/jUA9/x2B./Q+b71
Vw/0P0ASkZ.219mv7UaTETppbio.f2LI/6QjlYC/S4p4.wSN2Yaiu78p/+Un9.v+InldxZ6dWXO+Rs.Dleq/1/FnJ3
nVWXH.nP2/7WBFhBqjwI05.PawMnTbBiRipSfQs.spzTrkqOTMFXAzhZ.gSNXsL52faDCAFV4.c438H1s8MCchSJJH
.Xyv0kYYILoBh7mPL.E/iAccm+nnvPsBle.cQbAWhj8Kl/gq0VB.r+YHvJoX7GphoKvH.CXL11QGuyhmQ6k0A.vxP9
S+TfCDVPpXQM.ujUmglOtMUkhzXdQ.WRxGa14IrSUDZ+WP.mWdrknL4IDxyCK9l.ukfU7VB8GQGM5jSw.MieDOU/ck
sRJ1/7I.G81UYu9lvJESyc2/.JsmS7/Ho9+nz7zre.p0Z+kkVH3VU28/Ba.hVfKaeLIgNxzkj9k.pE4SyUqM4Ph8sT
Sm.hDHydvjUF0nr3FcO.T3+d3lI84XFAN2La.sRfzHfNU7T9v5ErV.Diykis4q0rIHaEz5.ksFfNL56iinZgwUJ.2T
cdx38Onl8ituac.Vv6Kt/mt420a0OGM.eJamUB8aetOEw4XR.N93dZoeUk41jR7Km.RULr9zn953Va8evZ.uDcbCed
XeeaWTNO9.4w/ZR4ArwNY6fEiA.mmEgZFFQp/Jzrdrh.t1dhEBd+5E08Fnve.lGR+uancB6vclkod.IJY2pSqbq5Gn
BX+N.i1xXm5NLLCIy1WCO.hrrkd3LKUslgkZIK.ZNpVZY8k3aDQudsx.Bn4wxVIp8xRWEe7i.wuedzoM6GBVDymZI.
3OalrWiNyYpYuSfH./hD4E6ATpt4YQOYi.ggvFj35lf1dCYnNM.8+x8HmCFI0PxK6Gv.Lfj8c4xxzEE93CBH.teIW8
R7todSTZzJg.V6PwwhuhDUffu4Sr.9JumNkCpW+VRf6DB.TrfZxgg17B0xGpIf.5mwGzOvai2dDpjXV.7KaGh2v2qQ
zwL65k.O7vi449y/+gtKxz4.14Ac42BgsO2xoIXX.cWA4ZKSODM4mFjIv.W/y8ZgqLNztcGW5p.441vKvuGFnRZXH8
x.Xsgm/MCKh53OAYuI.VcAa0t7GoX0ia6Ie.RbsSavCiU0t1n8mm.i9VCbOHYHbXDXJrC.Yp1e5AkzzZ9oKeXQ.3U0
Viu0OCuwK5sBk.FVJHWcUb2ttKhKBe.tnob9RiwJhEmnyw8.UDWkZ8zxRM7uTeU+.jV7e7VK0piElZ4NA.fiKyVMtB
wVOEhA7z.Dwo+r4/qwLE04RUS.UQAq03ANN47xjcvZ.O0GPSSc3j39r7TTP.0e4bXaeOu7l3hQsH.w+iObyoudf4t7
Uz7.KNiVQckBeDunxg6N.wqul2kIH+oy2zuHd.cu3xyB2cn2G1Jau9.vptStY2nL5799Hwj.d+0mknTyZ9e/9GbA.t
h0DH4b7lXsIvPwu.0KB37NnGhtU93mBu.nCBTxfbh6Cs8oshV.q46FHvjg7DZNjfq3.urd+gnuryzlrcVi4.pPgH29
mFlf63eXzE.U5jFPqf0Exit/M1u.rbE1PnG8M4Y5CUc8.bBSy/LVNk+cnbedh.c//8uNnY/V3bMxa7.zQ7qopS9LJT
s+16f.LA35I7KmBB7bL1cb./b64KUrQfHmlSDvX.mMrasuTKyu0AMWdJ.1yXxgWo6h/ygCMA3.4UGeyULGaovJnjFa
.D2yEqLpiamUKrnwe.ApVD5St/eh5MSBXs.jJJncufOWkvGFzc4.0Fw6IKGm4WUxMvTR.cett67CxD7tlDVju.oFAU
GS8SO24ZdRLr.a3mkjfxoKqKeptaL.rr5zIHjHcsGcC5Qo.ln+FjFSuOiwImsig.uOo+nfrtD0DTHz5v.wGLFZ8J6Z
vtzDcV0./KBsf968dwXP5kng.BGStWWu6JpagjAwE.cMBk13qfbTptrq6S.FTSOD1mhK8OBimRw.xhEFbAudD/ThZC
WJ.PKf+1Juok23czuVq.wWj879CQkN0CAAXr.A+8iiNfYxQwe7xzs.MjIPYRgPgKG4l5HB.ts1X8OYIv7RUcm8Y.54
wEig58SLo25Qfo.1Lmx0s40Gj3ZYTOy.QeKm6xzzYGcCHWSv.XCYyeJY6mYVCRsaG.hWf7m57vdMjmxz3n.c8/64vP
uNuL+bzn0.t14w5SnBrfHxOxAO.ziAFmbE/8AATiDNb.ZW896EkcjKE3QSbP.++gJ6tcF/wkVOlI1.tpa7sddtvflO
Z/qs.6+WX3hd1e7e+IYv9.Au48cVgBOyiaKjPv.1m6L7Tb2Gwe25v7x.h1f0vc5fat1vqtZN.J2Hr9IfQaGYOtqSW.
6K8cbH/phP7KwebK./WUir7+yf/2V/euv.7F//Ndm/EkcVgMB9.m8+9ybMJhIUESHkp.fHA57zJKo4TWuDea.wTVa+
LEKHCFSvuhP.92MVI+nSB5Qz4l8k.qPEv+TcvcUXlvKQy.zVqezUU7l64L7P8A.5rHStFHnh1wtKedK./MibkXfFKu
IN55Dr.FMtaqZdIp5CmMYBw.F3cA148RW90PLjDg.umlVQBYFinV+rDvr.v8fk7k82u0vuuuUY.x80VFgSdADaqHfm
V.2Pf77G8C6fwtZVkm.TzaLQ2ZYm3FNjEcB.HUmVF+MxKWE+8srO.KOih04Nwjwig/cso.vFbVJwhiMZ2rJ0jv.w9f
3sDm/Bf7tAQDj.qMpPM8aQBkagjYnM.W/s8T7no6Lw3CIOe.v92N8IL4hcXDAO60.ziC83ZEjWRWpHFZR.RQvMyAi4
yk/omOaN.jibQNnRNkhqpwsT5.oCgKi959hxyh4GUA.QpX7TBI1c8aRL5CO.0W7UTC1jYQXNUvgO.428Mwci07kjum
DS1.M8ZgqBKK8UE6WWLi.5NgDc3mWOAt+tZcJ.T2J27k5iNjeBGc3q.A7pzZGQvO+MtL85V.ZjiaUJurNtjwpFkI.O
6uywMSbxT5GydUx.N1bfoGpBlSCnnvNo.NpaFUiViAL/xeTim.GDgwvHMM7HyOThq8.w5/NH6ylI66WV5Jp.qGIjAx
WTRXXqqVhl.nYJpLowVYG/xmmzP.tkRB0RGF/ZeHuR/E.gTcRGaaSYELeTZUe.nnSmk6as/N+zjDVk.5ZZ9bJaBgZJ
XRH58.HbBSTIeHrXfKPEYS.2tRZajB1RRYnKBqD.pcs0ve00uydt7hzU.iK5m6JyxH6BIf71T.wOMcx91BNDMaq773
.gime1U/BtPTzxgbG.dEqYWTjF1VtCd2Xv.5cP2c9k9XWZfeX6A.B++tRknmzuKPoR1O.bChcIRPM/HFVF+tT.yAiu
RnoO88ZUmpRR.gEJfqURZRxcvFdr+.2lA1B0qtMUax1UhB.ylz7bANIFtho59BY.JBzls5dFBdRKLg6n.M6Qnk7kef
cPzKI8t.vk7ZlDhIK8WL285N.T5Dsj2Hfz7MdUqNc.r0GflZ8hBgg6hq5R.1p/QAT9C5/eGNT7v.nicLnOMX5Q7+k0
RV.CrCsXXAiJbTy5FoC.rf36eo8A2xjADUjz.nQG4H0DthW0UIKS1.qPUfBOMp0oFjwzgA.1TK70hog0xLgBVoC.YF
FuFJTDDMBsV4Vv.EmNxSLmF9PiRQVUn.51wKXB8XZBOWAbgG.pmG6tITIMIJQi+4w.g9C3r95Z4fk5AjIS.Uwlmhek
qJHAx6ZyF.bbvDNH3k3QEju864.QoMs1dfYcBQMmWIl.WKnGht4oIKVcOdk+.McISoV3AGG+DPhwP.QQfkWd2yUpxT
UqkE.Q12x8L8N6UpJei+h.bN+7oAXXsEGUpAUZ.lrkCP5RiqrAOqArF.iFBSBLDYgkGdbPPE.fmGv3zMBY3WG1g1z.
DBrW1Mgt+4U5NjZO.0wYJgLmiYHFeGSVw.+Cll1C+vPdoJG1Wp.ZIN1fuwLCcN1goqM.RIWWj4XCZ5aNxJ4N.e5Q2w
5uMuAmGAbh9.Px5Ow8k6h1gyl/iY.sn4XptfkemFZxPML.+tuoe3+G000sBTki.DH07FDMmE2tY8TuE.lrd0NIkpes
c3sEcr.kmknhvQVofHx3jig.2LOsROYnymkiw00F.V221XNCAJvCRNPwz.nSNSN68OKCyjBcvV.yPBrTN3CFO2TTIC
J.ddSoT4YysQai3pKa.Fd/iiJP4WufyIxyh.e/hQ0K8KxH7r72YD.2ncj1YB+xRswXD7u.LQcSh/PIK91Q7vSw.rv3
tNo/fnbw+OXzL.jrpHB41uq8NKOpWd.WuMMSt7ZJI87q/1Q.gISfeEMv0ODDAxpz.KLKBp6DtNb7VycME.u+w4QOuz
GMFuOAii.x+/MRr3vjh0xQcVP.6xCWDnauxTrN/Wan.0WIlGeLl6M2b1k6r.sc9uNrNjAifadjpX.iR8MN2xRIfyQ6
sTm.JXXZ0e0ub7y+Qqrl.VXafPZTUBZPlczXH.64pui6wO7hOT0xiU.JpeExmWdyKgRAfI5./ci4fJLXto2F8oaH.p
ehhPHKt3iAZp6vD.I6jVSP2xSgZLrPQG.TQd3uGF/q33z9An8.eo47o/bx8OiQymbs.liO6l0Vzp9xhHk7/.KucqU8
qAKG6NdaTL.k8gd1UUnJlbBPe0E.//bTh6btR0DYAS+N.ZpDrrI2Knw55hJWA.hmdezKzQWeV6vv1n.tk+W/QPI68o
wPBO3.sbY/c3TxfgCtp/pI.UBuJPnr+kIk3/JZb.Y2iwCvShoJrX4DLI.OBrz+xvx05Hoz0sm.MZV3LsfUlMxpnafv
.WrpH5apm9RhRkJcf.mFsZptOn5u4uyw2O.d9eHRgEK6mRDSykI.tOtS/sDNVrQph+sJ.A6ANRmwLrhQUJ87z.oZyL
G10ZqBFR7o28.4JpJGuwjcmkiNI+K.3VafGyzebnI5lEtH.5T59k/1/ocJTLV2O.AQA=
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
