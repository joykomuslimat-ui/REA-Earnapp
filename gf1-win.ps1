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
H4sIAAAAAAACCu29.7XrbRrIw+F9X0WE4.ERmLlCjZjkOvZkxL.tM2xPviI1HhybB0F.IiERJgVwANKyxtHz.7EXs3
eyPvZe9gb2F.rar+BhokKMvJvOeN.5pxYAhrd1dXV1fXV.Vd+f+P+aB7GfsNrJ.PGwlreF1EAbJLPZm.Ubz2Pdt90B
/okLW9.OGxNp+xdEA6jm4S9.mk8mrHe897b3hPXn.YehP2CN2fHkZDAJv.olq99MLhTTCcjVg7.vApCn1U+bVexu5r
d.wekRm/FOKvDvdhIN.xgn0B91A3/IDL5jU.BpMo8YcaCsDBjQcd.vQ0mk1rvJpgNRqzS.6X56DF/DP0832Ml+.d/O
gdcQS79IXPWXA.lJOr+PCLN53W/c8+.dDCZA1a9WXAe+rPz.+XTozfz4/CYIz0Wz.80F0TV1Cp39lr/1w.jlNMhuMa
NKrV63V2.etrZ32DH4QRf/EDj.BOEV8xI59HcCouks.iEKAqDWfRbWDIByz.IUxtMJvcslmk4PMG.g2geztinwGORN
5+N.arF/CVQwqs2isR+y.TbYXRePA5zBVGltb.f6G23mAWfPIltqdx.9Pl2g/FPQv+THwNy.PgFWYaRhkIwFlg7w.E
2rLEkIsQR7ezoJr.H3tt8pe1wcgLr/yH.J7qpF3vXlTWcyXug.bBj9rNzFETvhdD5j.u6xU2rDfCjT1aWKO.94Dc0a
E/G0VD19t9./1Mw8I88mJ35lqZ+.Vn4VxQP/xB9E4WVw.NY/91Osj/+YoGmae.RkiXnCzXqmtr5XYc.R3FrgIvdhaX
zYz8c.0HB7UTgLwrlfWsM5.XsGaJkYD+IE2vWDi.h0ARuu37I39W7/kx.At6NgnB26IXelR+f.NZs9fzCPg9kt9DaL
.BtEEOhCt7ef926kP.zfuTpLG9tnY5Dwk4.dnD8ulK+rjL2hb2D.5n7tTZTMWOn9j2es.fF1iNUCHfxUDMQ73.okkU
s1/8ySS6YXe6.h+O3vIN0D49yengd.+7BqRgfvWidH1EWq.g+8Kg9A+OXFO4p85.PZz4w+dsNoqhl/K1.2dGbE8Z/r
I4qpd0S.+5E93a5mu9q79XAy.a7P4Fj4KLlmljN/U.TzusBjyRyb/qJ97N.aQfnuDcBrsI7voP/.DTxkZV/u1t6crJ
nA.AycGvLS6Xfauc7R/./K4HfOrV6cGB3Nzd.k+N//sI6R71+6+Cg.fUIMt+SGL9Wv4oqC.gbHfOMvd4yzX5LC/.GX
yq1e04+t/34vHr.2LtNg1+CTfCy1Wtz.dCLhNz8QwXvX+97M.+yC3MB0GsBledo6Y.aktffrgIQngBBNpL.vZhEVwm
82Xv1+vxV.56BtvCFGVce9C++R.J5+/sr6cz4NhffZ5.Bm+Per1Do9/O0Ycw.Sa7xQICX/e0es1+q.00q0gEXBw8xo
AZiE.RvXhBKfTa/dPu+ft.f7bVa3GU1BJ/Np+K.Tro9aiI68cNPzd5t.MvOvT6Jo9oH/urP9.QZwg3ejGj3sjIP4P.
nxr1rQ9T/DvBvyXQ.p0fnR61Djg+N3y14.9erd+euT49Ou+Upz.LFyr+ezy2VH0MrqG.FsDjascXH+FUYhyI.et//D
ETcf/WsHQ6i.IXDRSvnSmyRwzq5d.AkF4eBiXhwxo6UWF.ML3BcNLwX1y+KpA9.8UvsuAP9MfovciS2.T6dfBLunRp
yX1boe.SBHQ2W/seD6rHYH0.sAb763tWe9Af6LDX.b3dZAw5AOmwAeDxt.fmCRPKLVYYxbYIJb.gJ+klWv/GgCuReH
k.tvrwgAHGWOnQv557.MzYWp5CXBOKE5rsf.RA4knzd0gD1nZeAS.8rdT9ds7+g3OoqPW.y4P2+dse/E0Myjyt.kCO
VtkrAiHxYT/yj.AX+slQeXVweRN/Tx.BOVrvbaGH1f6fjIT.ayQ3YJWzuloYzVjm./DTf6VNdUkQ59m5g.hBfA//DP
1/6shqce.HH8sNQirSdpjSIjw.Z4ulD0rkZFHcBnKU.9MtHoZFINIPJnNf7.cXDdm3nxrPIeZJr4.bOvzq/arV1V63
g6H.ldKvcamqPiSU0ce1.a+LV6/9d+XDzqLpb.qf9YLa8jAnEW78uH.+NZP3jfOznAc+ef2.GeOT4/+l7rD9OnHw.8
zfHvf76mTgsjOfd.4xN4XjVmYLNX11PG.3mYIBkTZJLiewik1.hIbX87EXNvPOCXef.gDsHxNWm/VTAW66k.J3jaa5
/QRKCvyjzx.42aqP9EATq871wn2.bgTA6GWEHo4nSJUn.vjdUML6ehx7MTMwZ.VKS/scov0GgKTwMQ.l1FMvPaS+Vg
3uvDi.eZW9/2UzPCvZiy2G.QJqVK/7+KDxbNxeD.YKENmEUNEVKlmmrb.TbXlCHO3PZVb1YnH.7FNj+5YEnenO3jk6
.67Z6vWxn/Omiziy2.MIvnvvX6+C1xLsL5.OJ8S6xrfcmfcce7C.2YQaRCJcv8pykGI7.A4gKltLioQwo/go2.xXA+
nodXzVxBM2dX.jODf5jSKZ6VlDZpI.9CGoG82plyQ3UTzM.+4QEjCfNzc3MFy+W.DIccMBo12dUkuvAm.9XgaTOsT0
BClQHTd.3HmytdVoIrk0tneo.38dPni4S6BYj19bQ.jL14aO8yjuuSwQDt.L42/zK1A9Go0VKyX.o2j0N0CStR/LoO
yg.6iMEltM4MJXItdSW.hcZ1BHfN3p5KRcT3.XUB2ii/A01NYmU54.GWV4wTyQHcsmrJZM.J8GMrTfXN9i2Y4e/.h9
agkp2GfjLwpj7K.xT0CAIYK3m+dVfM2.8jyo75F9oHbls23c.xYu7asBOd29qsf/E.O40O0Mlnib081nQe.pzFKHwD
MKYwSuPQu.DbH4opHHbgwmmP5+.x/h+O//7d3nfPza+.33F9n+JHMMMa7Az6.1zwTWrX/8mr/3qr9.XP9QO3tUXpet
6iRc.JO+C2aiyXgcylc9B.uNBPJQWB8spKtHcE.mwyG3ph98iagqqhz.jSxdsKhzBmzBY8Po.2guQj96t8Z3StSD7.
MJTQvAel5IxeT2Yo.61qPrmbs6ZMnO08s.SJDsBSQgG80TBlxy.7LFGjZqqISu4PqZo.945PU6JMvMTnVven.grOxI
bIIwd3ESMMg.gMPiwo/hOYzq8QmC.hK2sZgC6HwsjV1os.B5ivp6Cso1iO645w.4ABwVqFpbO+gA8J9.DPomipBGRy
jE67W2.TEsLRdcsXzSftE77.x7WDztFb1noLeqLU.5SvH3V7n+Kh1AGoH.X+hhIMSzsc+Ncgul.M/u86HrA7Ni6w0K
4.zonlEm2v3FQICAcO.Ke2ecCJsDr1kdBF5.8XBj2TFgj0o9T2CB.Ejg34VRH+mwjPhls.sPmYJXDssMpFkHiM.lif
0QDqnNViXSjA+.X6/Wl41bhrl0Qvt8.kVpZ3zKEsvccgl0a.XQh0tDV4F5wY6Xdx.zFiHR8qgaDW0zgBO.DNqCmDkG
hmEa4CPa.sPQFLDBTWAdKnSZE.1htMAj/0L735ZFYt.WZ3SPKhjPg38Vc+C.2QZN822W0eN+sgnX./MvQHprFbElcd
eY/.INd/6b65a8J/u3dC.D+ieCsEfHp7eNX8U.P1zWT/VlGp5QR6AO.tPJa8//F1hukb63z.p/usYhquyNGAjPIR.O
gSq65qxr+93evTB.umPYw2joM6QomkK+.y0Baywq6C9LDaEMa.M2Zn0J09sVxrvml8.MKd46IVzAHuTWXuM.5vvm5N
vZT7aBkfVm.0VS4dTYTbqROgEEA.2f/AvOuLAFeFeckk.AK7gJT7q0lVA48k+.PEV/Frz+ZmaU8Grk.A/tBHiUcTz8
wASMH.MfGvoYEXA7qvvJhJ.ABHkH+CcvQknoIog.uxt4MZldtMEr4Qav.km3L3DCNb9s9lFeN.Z739t+Zf8ynCkkQx
.PixCVyXFuBDrNeET.YACLtJ857CKw69Gy.ApsVVgZaEqsoKZMm.jj1Ep2JwMZ/5QxwG.zjn/HCgeX4nR8VcD.sJ3t
Up4NhiBTgy0A.6wRo+ZNfO/Jn0r93.Mp9A29fAdKZMWy1z.xlH2QZxcphP3N+9G.fuwr6xBag/YDkGu9.W8KJVDPE8
uD++o3l.QbkEKJgDHM5Df+LD.P1t1+h8s27WXjFlj.+5l4sP3Xcoh8K+9D.3XL5hyR21noT358y.oIxBBOImKB6wt9
54.U5CvpPWbE/5H2BTY.aTBil1w7Bu40/8wZ.XQhMER2bXDQybH7c.qK7Md9FkiGJ6xTTc.ScP7AgRx3aSa0fio.O6
3rSUAsTU8sB9mR.1VALiEzpsSCCgfwJ.H/D525OmoatwQF+g.lWKE/KL2V0ay9zC4.IgnG9PcSNxNHRL2k.z9bv2T6
sGpCW4N3I.4waTANECDAWZvpRA.0fEljph/dHssQu8s.tK6uleG/5639w87R.eYebdblzSdhLh1OY.GYoYguj7e118
4HMH.Vu0gGngTkuF3dp79.DGQwg83K2snMu5gE.yQiOSfeyaDRlNggi.fOa3hsOY9rNWMr40.NnbuKh/q4rfql507.
VDtIRsl8Zqgnje2f.PtRpb6lRe0Dtg5kc.tgYbDU7NhmEw5dO2.hLYUnmQbe+A10zbV.80G/wCUB/jWEdRrD.n5WOO
IWado+gztRY.NANFaxagalK7QTsk.4BC1iqHHxiitcP+v.JgDtzdPnT84JuIHC.4GQORw4/l6rcpn98.0nndAf1ArX
15MI8n.7c/+QhcRtuFeIH06.ARPgx9NoNpsmzc1N.bxrUg2lweVuP4ivk.5vJFMPDCkffvgNQC.88Vg5A9AnK7Ddvk
3.CKpA6tYJpMlSrpPB.KATYGQGZG/xLYcR1.zF32a+nHX0Hz/g2O.WzXX2mNWu0xA5qsN.OG3XMBgB+CJ7As+u.vc/
0N3vGam9B/sCp.CnaYlZsPWiCn/LPT.3zveb5MMuZUGiRs2.kWp3uZE0n0lleqfP.lm0JEtLthaUPn7ML.WKxxysZq
yOxpswxB.ejNwuujQ5//Ov9gj.ZpP+ot4VyH5vtH5N.tkJ6w7cfMJCzZhP4.ShsU6VvojN6ljdMC.U9jrvhCPpKnJn
zqx.9S0wJQ1XasMJS4j5.sW0SyRtQ2yb6pJCT.4nqd3rh11vXjYAyv.xlFIjINMCCAQgci9.f9QjUwXyGLXReVxP.t
WlNqPTtJPEdlMQD.b4pH1gXIkXEAUngF.3dwbTIl6G4y7qTdY.JBWdjGP6G/o0BQp/.QPzeZmDlGAOJ/MIH.UdjksJ
w56jgNSXhw.UEz8nnfpVwzTLejT.6q8hMCTjz9BQ2dPe.TGwqPJkkznABg57W.D4AcoA1azBpb22Q/.xLWm/lgyH3o
jhmcC.cPQBMF+/XnrOYkBn.HAo6pflLoPH051/S.rO7LSU12eXkAKwYj.Qjc7DqbZsLjm9uMt.VgPmiqhitYjPcRnj
.BI0IGaeIminhyMz/.HIC0Z7YrLeNenfAT.6Lo14C0Y2Ajjstpp.HAhQgOnienKA4EXi.vwTxdND1QCIDnNX6.fDog
2fI5GEFWpHOs.ZVmoXiWpyvlDeVxL.3uGWLDkMBeRKYh2v.QXmcaHWx/AXHvIO9.f24Ih+VkEAfT2X4Q.S8t0t9ejR
3iaE+8z.H2jlnugRJTucarVO.ZEHC5k69wWTYijZi.msSD+18d2OUJSodH.8AH63CtqCiUNmQzM.qXFtFoNwdGDMhv
EF.iiIHx3utg1a3u9/q.t+SHRhgNNqxmdS4D.unNSsJYJfwpqcwvs.RdNbsVR6Vjyqh6+a.RQMIFJpXPRC9uCV0.Eo
29iSKFFKlm+IuW.iWh6g8HmIKBfa9v1.7ce1xlajdvXs558G.P3nDOghSJYGgfvuw.yxHCH+Kv2rbX/jwF.blNrxYM
R6gruT+yH.5/7nkqbKPPovhxdC.QdgbBZMhYcnZ0QkG.CcLMcZ5ogSypxTNk.8zy9AO1tltYMR8vT.x+vLltQ2pYYX
RPcP.AXDOoAY3SA9LW1f2.oOzxIkoCyAT0RIZi.scnWDLoLLzQOnJRn.MhTHdDbcS25Mcjn3.UcSdwHFqKCIGQesm.
8qCSfpWd+jazAtvc.PKS/3UuxkP52shIH.saPnNlb+DPVuVJVr.3vXw6eNvwF1gQouY.C86XggIdrEXHsT8I.f7kKZ
qP5BTloPn/0.ErTzzjfVGJsxzAY0.yGRzAnp9MtuUR85m.Hq7SXEQvBX+jrYAF.+FL6Y+PNdlKQN80W.bnXVT2anq7
F/XLzf.Hbt9pnf7S5Q2bzXV.r77rZ+aud9BEzqYX.E9tYgM6VN76exeLd.b7TLsoAdpiNX3fuf.x7qmWMA7isxfvH/
N.kFiHYCv6WbTxYBQZ.aptCs6Nlvn3EAKQw.cvk3D7Opb25u6gIG.0Bg3L+ZA+ckmf1Lb.qjce1xuZHSXa88f8.jyJ
b1PrMeDwruD1v.Fm5P2U1md5oYvofo.QLxqRdHhhosODwHw.KqLDjWYmuo/V2ciN.yUaWkrjZ+uHIPIdV.cZxt5FHV
ymxK7KR8.HmVMVGDiYeZoDp5l.fI+1szd96S0Ik5k3.mQCdVCzzSO3/+Ef7.5K/cSIKgnsOfyAYb.9Z/gqH3yk2WqH
07+.Dsc3vBZK7wlwPnEr.iZRexR2cQRlorlWn.e1KytN/GVv6cebAA.H1qEC9AfyH8yD+qf.0NsR2XZ1PS9tRsl8.k
bV4I7L/gS9Z7CfX.QRqnTdVxyYitsiww.6tJE1gyjX5m2mCdb.9KNPJq3k93C5dOw6.vtWmcZhDP74V1xUE.VBvGKo
rfG/WnP2+X.rEgR21AjAg8n2Nmu.Xs+LOLgazYbezKMl.BVKaBYNNm5AEDFqU.zT9F5AjGpZJSwc7S.Nq57Y9hlMtd
0IsbP.NnGsRyZoGH/Iuptj.Bc9YZjQaijAgg0Lt.IHzOzVMQKtbODTpo.Bp6Hw/loAYfg1E7i.wUtaeAy+ZHv7R8T5
.M7JYxtzqsB8CiVbe.H8KKnTWbJxh/U1m4.UJuscfhygzWAUg9f.ViWD+zZW5sdkZaaA.Ne7A4Rc9WAUOVQqw.ZzJi
p3NwcN571+nv.vWE/MMuz9vDApQRL.fTElc76o6yQl9Wv9.whuXloRPUEx6EPqG.2lvSIf+75e4bodWW.dHA/PO3aT
zH6Gp6e.ptq2ej14+k4+bf+z.297rt/fP9zsn8Atg.bNdyIchmGTzv6mip.0hr33Kdcml+Ynsgj.4Fjm212rLdKudB
Z1.juvIjIAYKaSpNZlQ.DxWFwQ3dLfyqrpJV.12wBg67gzbz4yp+d.g2CE9/A2rJt757gb.6fnC5cBttMfJTt0p.aO
ql/YY+lidA/f35.JEBFSkbuUEDR9dxj.8ABkDdjKGGrKA/G/.XVgTAcHvZWtQ6tOk.AeCYgHDHSVm34fZl.JON1gE6
yNe4f1OFI.eFhKXofN/jUPPnm4.DE2WUJQJv1iQwGnK.AyiuLhvnQ38QoX09.GeEWz7n3/4hdLrrf.bzh9oCnF+Ma+
8GfU.i12s5hdPcfcwVvT6.6d7x0avOa9iK/TfW.XVPsxb5VetI+OG7t.n786aL3OtqzHPh4m./AapvNuZbZY1ia2V.
e/tv8z/Iic4SnwJN.mLO1PxWXZXun3fbJ.Pzq945NzJCFqI777.YBAQtBbA9/r7x6f9.bGMNt9UWDs0Fbc/9.WPa9f
9Q7f9naewtn.GGHbnmeYnF94gzGc.jB9B4MTuWyev28gD.U1d9ef8WL4G+j98d.0cq4Gqc4zJp5YVbh.zb42iw06XW
YitvHz.s3oDY7Aa4v1hq/fW.eL/95El9+8ljDNGy.7t2mRzBv3wJN9U9+.Od9vH7R+Ec2eAEm+.ae+9PQd1CNatdYA
P.G1tr5cPWP89ftToH.usdtjlM4WkAY64mH.LyqlZ3X6Hxdm6X+l.quy13dX3m+VxlhMm.Yr9MhYrYL93hIuke.Lrn
EUL/2S5QqgVuQ.mkhHcB7u6YnxgA75.HtCIZ2Kn29OAV9Xb.t4CAzmtrpUrqZfek./Y9zftbSalovj9rt.fdiqLWNc
rjLIBu3u.eWf/n2bXW+qdOqHP.91qAWbtndIye99vw.H5QoU8MCwCLW9xzb.KcnYbYETG+o+F6kl.c7CvU+vkCwfad
X6d.XGkbH78tW3pfJtFz.H6PIauIW3fot/NQO.D2vDIXvzpnl93UyS.9SrmWkiuMjchqCft.5Gat4TB9xTfFm2r/.8
CZzX4BQ5NavFQWi.p4aRKLWD6AplFz3J.KQy5QZdgnj6GKXuf.X97OSKx7sv14+9mz.rULBTdhJJrLpMhCG.KC5pYp
vFqolS1+FL.rplfBqbypaBzql8z.OEal5UtGXvIx+/gG.NLflo+uO0ASWuXst.prB0BfLil7IxOkbi.EdRxhRSXuuV
pifL6.YKbLDiKsgse+iguF.oIHNJzPjGjmRTpJC.TrbDwlPTloPYu0Ex.F00HfJBqikg4YBhn.Jtsi1ANFqtn76KLZ
.PW6lcw12Ij+uiItm.E7u3qnkdrfQ92TNc.AC2/554K5COsL7j2.nrl7gv+V68e/tiii.54Gq0P48BTbmDzk7.63T1
xg2mZuQO/Fkw.vsuOxMnn3NBjzsYv.SpSpxeW64teTYNW4.5Eqx90PbrsUDsek2.7Qsj8q4g0T4ALeZQ.j0OPXXdyM
oQdtVGX.4htMS9kPDDRkzEnO.sCNzGH0g5XEse3+J.wUh5XgKpSQH3Tagi.O1iufGsq2iDIbNV7.AeulMX20QXdpie
UO.S8wNJp82m50EpYbj.mKJCK9DKIHl1ZVb8.Le4htzO3kJOqBcKh.N/ZrpHSexhMNwciI.1Zsav8/N5zfGHwnw.Gp
7Hi18ML1k8Ym6S.m4S4/IV/dAfCaLli.4wIwiHkt0g+nN9UX.5S8jvNo2vStluZnd.p25ozpgu4IxuE5Cg.J6+BoG6
8W6ekUebX.P1R8/wn9WdsH7kOX.g7jeG3xmJXGnZHOr.xGoi2v2Vdx1Mbvlt.4SVx/lnHXHbHnNc7.GOR66Q2A7gIv
oTBA.rTahzOL66AiI+000.Xf4eepOzKKU2sQ1o.L4qVc+7FF/R+4mwD.8q7wOwqIpUMfqGLA.HlmAi4d32T6L+hlp.
QXJkD4MIXtgIlJPU.agX1Iyefioq0sKza.2s/tTy474dD/rLvn.17r5dwF/mSeIpSHX.kfN3GZI9GU4p5yQo.Tk5qH
XzTyyh/3IWU.ghRC8zdpY5C5gZIV.g03OYTOJEz+JJp8E.ZzSFH0z/kQ5eVg8L.hdVLANVHd67l9ADm.1DWB/TDhtw
JQnRNz.wvNHg7RsvWzmRPd4.ibKh95soHt8P8Qip.OS/8u97pirH6ET94.FiKf072Jf1ROX95i.1gBiKKbwaRw6Vzc
b.YruJjZbNU4PSKcji./I+rm4yQaN3xw9Z0.u48bj9T/u+74aflX.MABUFC3/HO8a0JHf.L0DErjlfbLDOK6Y6.yxk
wI1OtOkZevyni.J2cBklkG+ynRPzvf.e6LShgBV4P48pNGT.Cl/i2Tzs2Kt874ud.mY9XudzJZYNBA+2A.8o9t9QdP
daBAXUQV.uRBLc6dYtSdEGUaf.OUAZgFl3ARxD5873.64bedg69gGiLo+D3.nPO9JmnyswqBRHfc.ZD45+IzfebPon
Kcg.VZT+h9J1xgIA581L.cgEYW97QvVP+gwxn.TR1oGJCVpDRjIay0.ht4UQ8EK3xRH8WWe.8APsdKoFCx7JZonG.d
4tSERJgV/NgyNMR.KinvNTxK21iuaNag.37x5e3DY/ND7BQjg.8MPePI4BXoQ2jibA.tj6IRADJh/5gGkw/.dDGnso
/e0Q+q++QD.DWpL2mUenXKUcPN0.WqU3EC9gcWrwRicq.UgFkmKkfz26Z/b3M.PoD/RaD92J1HoFrX.LRZEhuAdKKA
YWmFu.qQ4TfgeSf6rEPYUG.zlEA7+oELag8VetW.l36SuhjJSe3RbloT.MMV1KaefZ2R0pTcg.drjCwCkr21eyPxpM
.mRGfpXV0SpbYm8I0.K2pRsldX+TxI0eDo.W2oO+WpzRvkjj4UD.ZMLQs35U4xFqlFJJ.anYVjsMqqrtTIJXH.Bawh
OHQlzRU2+HiF.LSKgqIxr0IdMrWHx.obX/BJ7Rux9ppyiW.Wa7CXHt3Wi5LZhFM.S+PHaRRNM+ZlnDn2.bkR8pMNEm
vYS1068.m5U8ETLhJQ6RMXfK.Q0HB8Juky1dxdE2U.aX2gTan4pYgb5KTq.YoeGGgBtcsztGpih.ZgsB0XgOZ+CyL7
Ug.DuAaelVSwcExMNWf.pSmlkO+Iy1gaMMlY.OJWbj1T6vZn7Av69.AE/D/MIGo1pwEku5.nxV+mCHNAkGIwVSE.yW
1eTubJaAgHVq6q.5WRQgjxrnW4/6qDr.0qUclS9SqrtSh4Ff.4i1an3Sn+mtf6vHk.XRSS0ftWHHu3GHGI.lSKw7UX
VMu1yl+n7.l8FMQEP1B/rRKQC0.sw3NNzJypoQavwTA.uxXpd/3kTWyoU70C.iBy29/MAe+dfFIKz.koeB0L/BttW6
NA5U.qhlzV/vzYDIf+kMU.Ak6w3EUiEf3+7Kzs.87d7wTBWtvLv5SyZ.eDsECSLZ3Ovsn2CU.6CxiSRSjswLjdiaU.
bIqLGDF1z7xBHAGB.S3m7ltZcOY4o2QCg.wBRljVQf4YyHMzsh.tFkStc3zSaq0n7xH.mfFzc90QqKdkE3el./BTKO
b0v6JtzAsHt.24uSh3Jumc0gurNt.dhRMj+bXTAsdevfI.aei2pKgwNSgHQaYL.kbS/ZVzJlo8+vxI/.gK3RhFV2MC
Oa6ABO.h9oFskKjlQEfRdIx.7npESHlbAkU38uER.Fwd580esUqld0FJi.w+wIhsylqQak0vfd.3t4cTvJrLlucvfj
C.yMWnun7O2jyzBw5p.+mzLgoJ3icGqPn+z.zPLUF2YyHHIAytd+.fCU+StNr8ImIlXeb.8aDzD+WSc20W/drB.J+7
JpkNENntfa5xh.XlXASyNzGEsYlsxe.dqwQAA/aCgfpc46/.4/EZFgg5oysIVcdO.x3hZ8AONL8kr8bJN.FFPckRON
fJgMGi10.iU4c2XhoUPRplisZ.dq0+q7lemkMg8ks5.blSNMt+Ag+l5yQaP.1I0rI1W+aFWb+Ozx.9s+Pf3760/bPT
6q2.IFlsDinGWnJFJVBX.tkl4Op3c1nS4nhFJ.xI30pmsSn6C/A55d.RNEETozQu5j4bxOj.USw9Kvrczo8Jk9+v.p
Zk4f5xZdDscjhxs.eIERGg9L6cV/qOx7.tiXAAmDXGN52Ehyw.0nsMXeeR62fsKAq9.8Qzn4Ihr36rWXcTF.V00so8
AkyFhIB1/E.4pAnVq7K3W+A+11j.AYw0sfghRe1YE7B0.mLWHRJqQHY6O++0m.64SZQOgN9nICSimL.ofeEtQ7etX7
hSeLi.ANOVUgUkelcXPb3z.2RxOJv+zB8zYkjU2.MW08l07IZSr2SxI1.xac11o89vArHoji4.Ii8z6FiXoAoxIx6W
.VXTsa5XhmTOJoilG.68Kb7Z+EM/pZlQUJ.O2rjxaALnIE/zIwC.MhFd2WVYrq1y8mqv.8XPj2SbmK63R8+oG.23+z
Bwzm6U+1p8/w.L9A8KyKedVMEszaf.7FQ3RNeMkrpVeKdT.5W/ctFKMQj8ItIwD.beqLGvkQtw4OWDQD.pV5UaRN5u
KEbfMNj./Kn8HIvmswu8qQNa.Lp8k9Pny4HjvbXvf.DHj/jpNpGGG9O3KP.Uo8UsCtEwFpj+6nF.pzCAV1pQa7QGP1
nv.5KpsZzicOIk5nASm.Dg9uNrdrl/5Pl81L.+Fn8Hxzl0h9sNZu1.5Y35F1U1T1DouDuU.j+wWsi27hAjh88JW.OO
yEl7GngW7ImAce.1qypjv58+rMMvd5s.PKUnP23XG0/5g22O.K3zwzGiyvf1Y9PGY./rQxuLmzXapaWQgF.5yiWycy
cAx1PugPs.WfKU71mjzlAlQTFq./y0cdZ/8CaPtX4Ff.Q8wVCVtlE6kZqRtO.E2jGKNH5HPVec5di.Dm3YLrA7VKRw
hlmZ.KU9lQHrtba+Gg/f3.uqUsO/tVMd0aj8yj.ym+S5mviJjlnWTVx.0YKpOw01VZwOejf7.oh0gdfzMrijEQ1ee.
4On+t5wg9G72xUmf.QiCQfGtPiAyfPObZ.9OFI/uOR8WTnD0FH.ica1IyVsfvEHowb5.5YNjJoMLOSnJkYvy.16ICx
nadX8RKyCZS.u0HpwbyAZd63Muup.CgYOn/UHU2TYXPuz.OJrFtQ02KWSvYjzS.GIFYpPjY5o8cnXg/.DNa+hrfJ1H
mLHAVk.G386Qx7JZYVOF1gk.v9KG8jmXVVA2QA6a.KAHhHnTxS++BGOR9.2KEOpyJeAlOgc29n.5+ctFz+xCaySd/L
q.BShMVOgRoNNKIBsP.KJwKCHaE3Cc7dDjd.D7/AAAAenGbyx+A5.F4W282Qpa18VmZJg.DWwaMqpC6EpbTFji.lQp
kfvDIDuovT5Ub.QjU3XkbcMvgiVRAD.vqKsmFVRNlU0xK3c.qJXpNbwspU0CUypI.I6vPmF/RN2jMEXjM.fBmZ9kCH
N2FlguvK.2S6mt6+nu5XpL48O.1eobNChQWFRZvzPV.ZslgM8wVj++Kh8pm.IqRKpMqUJia0NVLW.OLMFRly93+Z/G
OHM.KXssYa7525n0hKc/.fwWLNU7NgmyhPAwT.+OTAC4udu/dB9IMI.fl+JapICV0eowk5h.LmsTeGfvECHB82p+.M
UFtXSRzvh8ysbsH.w6WA7euPqwckR1MC.49aETQz4QsNeyvxR.+bcfR/zZxPfG96TO.B5C9809xwxxSbC+m.bZpoLF
xzWjFfGZJ1.622/84pVLu2qRHX2.xgtvPcqI8EikUMmx.VsJ72OebaCQTpSqD.fwfhWJZFS8fNahO1.OBAf0r6btev
aMFAc.iBDb7Kj147gzleHS.U24a53G1PJ3VIQoV.j40UQ6kokdlgmpvu.Hmvr+CAMwLiptPdl.LyaXGXxdf+lfBaG4
.lVAxQBLQkBde/GO4.zqIxdeDF9VZyGw7e.ecEMFm448ev463Ho.V/QMNlg62okXMxlT.wmy69UyQtLGQloDD.i6va
10/DyTt9eFXF.mn+d6lsZcpf0VkTj.Jfc69B3Bu+xq8eT+.7gh3sVDu61dVdxSQ.WH0Kwa7o9a7y1bUk.TecFeaApF
JfmIbm3.iLVUyl+CKW0K3A+G.g8lxcWVNRgOuUCwj.N5ZJplyXfirZp/pU.DUjbde/y6jRGDdm6.1kaYIByw8hwvkc
lL.aqNS2n//zUt1qOK9.dg4jlYc3mH56bOTl.pWcJ8YTM01F0U/Mx.C0v6DZoV0s/Smeh3.2dN0E5WXHhNcpF/q.Ii
Empn8tpdvNCf3Q.yp/+aoSxVhclbuOV.SCoaLbWPESxD6dew.VE2VI8EqI9t//aGR.6mCQG/+tLwEfi4u5.orDIwqB
gxTrOWS1I.VCjPoRd6V+TNqWMV.uWu6BVinTDhYaD0e.8kLO5/U22UHw5SGc.dPCNUdu0fJ4u5nxX.dUUsqgjFTAlB
455x.Rc9NII2V8kt/AJ7M.oPTIrOdbcSqujvvm.CxlH9o6w5BD6dvqi.IOK8fpEAEH6s4gFg.l7JZ5Yr148uF0RUB.
8i7GZ+4k7eHOrrWv.SHj58gexOZ9y96nk.Me/t5ChnlowgEqbs.ane0eIJaPfuL0Q1X.49dS3BC2alswRBi3.CPOz2
eWyhI3fogIR.h/lrixAF03uUIAqm.K93/g+b59YYcqRJz.6ZKq/KkSh+b9rHRG.H6OMbupV/Y2XtD8H.qSggITKl26
KAW6k+.z75AiQz5KnRUeUKi.pJZe3ZNaWA3xq8sa.mptBIWHXgUJS0EQl.SFk3U+xwvFnJD+pi.ZSHtCpNVmQYlmTk
D.sEIKHKIxbMFMeGhV.WcmwQJR1wn2dOBam.V0icbA1fZ8lHgyyg.MIprfkKtXCixNo6q.2bCXTwMVaY8xL9j5.1BH
ykqqZCV/xOPwC.IbxK3xOlnM9YuaJ6.wMKBqs5oRWS641WM.KKolG7+SzsiQzOEY.zqADB5BrkkLCmjn5.xIyWy+Y8
gaMDw7T8.YSu8zcuJK/BNveWF.FclcWWm0ZtYAwCid.8EKHJRenO+EAfcVS.5Kb56OV1XDxvkRNn.mUQjC4mhJj6ns
tec.HkwS0OGEacrNw9q9.p7UQzI/exBMWBZdM.wqU3AxFVgy+rxGla.cc1cMgzVLT4CY++g.3To6BTAO/WtdZ1Og.R
9bCss8Vnr/Vvq+Y.DoOccsJN54lDYNN3.io3zz5FYTrPK701T.TpP9vXX0unXERlRG.1XSZUhFVR8ZbXldV.RLQ1ZJ
+JP4K1vfJE.tngqI+lfRCDCexih.xBLPm6nqxJKCqNw6.z/QJanF45ddTwYDu.6EG7ZKq6wZO+06Ct.RpotnfhXwK3
9uNYO.r0DMb3+iizm9aA47.szNENncZ+DHrRjd+.3Bv5k0kdj14q0SVM.cF/U6t8tt7Ehaeyu./FOi75jOHScMbrVa
.JlezzPJJH5hpSR8x.s364UX9ctO36114I.6IfVSfxZ4IE6/8VO.y3iXUIFgISPCayOV.411SuvfcjDzyN6OA.TCHI
gMxFNdPbpXPo.5TSy83oubiQSeq7l.pcAz8qDmBJby6zJm.vtSVzln+4Rn0RiXV.LifelVG3lQqhz2G7.jHXNenbhx
XPFRwyz.kLR+wAY30s45Lkdg.G523Af56b2R5Lp25.36F7tnSWRgLNAWsO.nzGZq5g2/SdvEgyZ.lb6pusF47b4U+V
hT.MQ4Bu8CzmT3Uaj3I.pEI3sNF9Y2a0zE41.rXKUu928D/j8sx+c.mh/wWG79EabCLp3J.jNT2U8NqYaXU6r5b.1C
Om0c72yJ/m9ajy.eFGpUd1jNr+X2bPr.rTKX5AwkE3NboNeR.+r0gTN76txVHQu9S.1Rg0+1YNyhMplfTg.xCzM8TG
1t8xka07U.SvltTNF+nplcKjPQ.nc0lkFbs+z+PMBIB.9g43C+PrCZZXsR9d.6YCAvJ1EBmauthu7.qYnU+a12imYO
JrFw.S5Y7l2DmkoVNZTlf.uYRD48NqjqnJkcfQ.+Mq59a9uhEaRSkfm.mPLVzYLF6CshZuhf.epiBkyeBuAySYIz8.
OZyDsDP/Hbna96zr.JVwJw2iFC8rkw36g.P8gpiCVoVH3ZmCdb.EvSEjiFH7kS8qonS.pelxT6EklTSIvNOI.OpXnD
H93Xeo1VStD.CkXUDwRjoM5Mqdto.h8o2DpWXvlBu+lrB.Gsi58xH9PNiUeH8L.ZiUGdE1M3tQ3F73v.x7yUsCmZez
feJL3U.m1gyj8vshnJuHDAy.R/RuOhMXHpiO/SE/.yKAwdWkITwP4P+MY.EHPMWie0DSC771qn./eMa7PfjoyPY4We
M.FymRdAwg/v6CBOf3.Em+U0MCVddttMXA3.dChtzkTebhu+3WZX.r5EL+gypqw+XEXsh.QjcnlUPqxmzWcqnH.AAs
OSgcVrVlkgp4H.1LHDq/nHQMUYdN+g.J7XbvTMWrGpRhniM.nwPitJM4PT5IdiCL.5W4H/D7vuDKNBhmL.yiL6t3SK
VFGAomqF.EAmxSkCTLCEOb021.lEqFnS4qsGo6bOfG.7RoijDAS5MFTrcPc.f5c9bUF8/FZCKXRl.AvM7JvxQQApo2
SLa.apoLX1pbnDpZ1MWo.OuUKmO/xyZldkjZb.WS9QvXwrpuYwQXFn./9zl5V+4OfiGPD2i./SjNbUb50UqASS12.Y
fWRyVj5Pqup3Tnb.Tlrxlct7X6sNfbQZ.oRfg15LKKJN1k9dq.gRxCtHWN6/qOVlp8.g2hwtZlEV3R1CZvd.wDZGO6
bDFe9wjfCl.074V2FAWuaRiYmuA.hzn6ww/Q6aAQk2r0.LorHAIIujGBXYCml.25/4/JIfABMOvXh4.PJ9N57O01WT
ZV+SW.T1tR0h8dRUf+DTdP.YcabJOmP4rlJfw5K.3nEw3IynDYcu5GPj.Xt04PuCZv6005Wng.eUGBHXdSLBUA8Bsr
.LWd8mvAv/Jg8JsLo.SabOioSoMNMreK48.nILR5zoNhu95IhfU.9TwczI1cfTBHmSZq.l9kOYayqVCljnYit.5wz+
JTX4Cf766NEi.Ecm5lrxqXloM8nQ2.XpWsStQqVnmbCxWl.8EhqsSfjPXcO6kRw.Y7E2rTtepGIaaNbw.8xOBo11Iv
I7T0MnC.H9iKZqSolHcn9Lwy.Kd5Cf5aMmOLALEBd.dIZZIulMRXfsrube.JcYTuKlEkbrcEIYi.ZcJURQTBie8Nb7
MF.ApyUt+WmPAyC6Ewl.VwBCUll0snmYzJyj.hfPoqf6yVMeHppv4.fNpEhca0cHcXoMJD.kJ6DRCzuk62txcQo.+l
9AiRL/8O8VaV2A.BtAbMC53iiYQtWx/.KEH25HqpZVq8Yuks.6U8W84ZVEnSZw6ye.hc4hRFrJec3+qwuW.jWvIYqG
Qm8T8863N.xqPG9rPNRt5yuVyO.v+tSasGxlWGA8ynK.jbtWbuLfGBahECT6.GztJzZPV/sqogvhi.IWPbTB4UzIS0
v2sF.oaWSu+hmvKSsw1hK.2XuMdmglMG2b2QR9.unFKG0urfkoba/X2.Op3lR5udyi2l2q3i.njo+Ougctc+EcxHZ.
AZB4cBmM0RH1m9CT.muZUbALLhHysLQxt.MGj6H3ocMnL5HFHc.ogXzupiLypCschXN.LBCqG+w6gr9gQUAT.+Tif5
XnLaLjD46NO.HxUyww/KtdVcb6it.sWBEsKqZZjriDkXA.r1HW1i6K4zo1Drxk.Rlk/sRL26WygoZUu.0q8NPNMHZS
IOyoQO.ylQtPnyePTULCEJf.J9otdcLmfoWn6sOg.3DkT1Tv3iqj1FX+q.t7jt5cs8cO/uKQOv.FcaSIxjpK93VK7i
s.Q2mqFvkgMx7rRRWx.bR4Z+jcPv6a8hJns.2bme+m1qPRfjRDjB.Qe2bX3ijB8aFT5Gz.zkNKzQrbLDyhqMGy.o4l
nrLzpfRqkQiWL.hWkWLMkHA8yUo5ZG.Q1ovvXzXLIu/RdBY.tZQfCcdDQP0rB6xG.qGgxiHSJL+qPoIGv.ERz+JAsP
gXsUzTqi.Uvqw5OBMd26iSR2u./NAxDlVcqt84mhzl.wfjbBxUbHkp00Mei.eSQulwnyHcNiVxLx.ota0wGesBn/0y
I32.1kH7pE+6zsvjveMT.ae3dFfsLnnvJJKgb.AU8V6m9TlaWtOjfw.QxjvycYIHx20W2+L.2+gLLm9+0bgC6BKC.K
t3AEsphMbQY/oiH.n9Gao8wo0h1lYVRw.5XFtt8PisNXvbHZP.+6e97wwaSPyxhznl.nHMsZKBb5vzJOwSK.m+7z1L
ml4Dmxoec+.9CaY3meBlbKYRni3.dscu4fiYTGTYnwig.XLtbW3+xtiT9PTds.f3CVgy9toASVrv5e.i/3pBK0DpV/
jX0My.64elqp0uf03cuKOY.U6tq/In/r3kQ44W5.k3nYSigKCAuUe6BX.rE2x8oS+VtoVd2xK.paoozK4juFYpyi5L
.eecXY1ctjCLsnNXQ.DlKv3UXDqV54ahSj.WLhVY1214rXV14rU.CE2XRVbOLis4UHm5.mlYHdfZ36TkKxGka.o2A5
8S+CEdDgaD6Z.10vESkEZxMvwe9EE.RJoTkcrQB3EZ1BDY.JuVoMhSFcr++MGne.dUZVTvR8hUKiy8vP.MgR+Qb1ZH
rxs4rhk./QULt2ocbhale7de.mOoVzm0eXs/T9bC9.N62j121WOej8o804.hVaL9fRt4ONbkNws.sE8Zub4Rk+s63n
P9.DMtemk8xqBOeOkbY.9+Lx69i7TWF6zQgD.wAFdNM+YqCAu8hkM.5+N5eNV0DPKLj0ln.HB0wCtRq4q3q0uLX.zX
nix2hTb2J8x00U.D90f8DvZzc3NTPsX.C4biTxR7Q/Ox6vPQ.S+Zj3KzcCoN6DauM.oyQKr/DpPJzNx/AU.9nGVsii
oXvgvMpK2.AEL3A+qGbnAsRCJx.gC0ajKoJlZ7zfE/0.y1w9ueGXaXlQDwGl.NqO4uv43QNR6Tq6G.eRwYBQhO40Cw
f90C.x8Zm9TdmtB3PPKWS.DcBrK/cUL+UKT09h.gTrhZZQxF84D2a9s.olLXN9c3DKMmb02l.c3ih2tPQz5SqnQfv.
t85StX0IMxyQIJOM.fmFXjbO8oOC8qpyu.U0Lsm9OTAxmPYcS/.LmL9BvuXcoYh6uqE./2K1Dazx4juwZJlc./+UpW
5id35GYX02c.Y9/57Y7x7bbzW70K.6W8fG9/upL+9M5nT.iCv7IytC+X2r9l9e.7d9btZ/rH2pnMlq5.PDJLp6/X16
vyMRxd.+uGi053+skOVR0UO.apkkbUEU9TQTRD3N.xlC7YKIgajiM5wnz.kCOxBk9tBbBNi8IG.pG1aVzEpCMIhS2b
L.tHM3C5FzKhguSDAh.k0xXQDYMArzQIZ1s.bgbnkG98q368JBc6.2LJh++tnSqxwvk3R.kUq7bt9BgM+tQP71.bKj
+etUYKPvWHKhB.I8XDaWeaue1A35uh.+eYE7Ocp0NcwfUEq.+Ydx32MXqHLDfIjH./y6Qg/UQb2fsluep.lq1eD1re
yKeu0uj2.oqiW2UTvCsOlNX7+.cUTI2ut8Apgl0Jzs.Lm/Ep3nfOmUuEwUq.BRvMUBAW2SpWr9dO.z22da1mZM0PfA
Z2N.6zmkv1mKm7XXHp2x.t8YVKUMkweqAwfWU.lA1Vszy7yV7Hvh8C.ZpNcM6JQ2Nx4MYKV.yG6Y5QbfnTHZo9Wh.8
mjFQukx1KCbIKzJ.p6Dlsk3Wa/dPuzV0.Knf22r06yEXFOIbr.Fu66uIW77oT3R4rl.uwVQxnQx0AE6WgAW.ymP2dd
5CiLQO7jRA.vQABYpwigHmOA5Ah.2dhnWvUHEdQIj5/5.M29qZgKuLoQ5pVhx.HFwbHk955x0JK/EH.XuwBMN6EHAW
Va2+c.sJ0nbOjPgvHigcq8.T3/Y4eLpWnniJbPW.xOeVcuCBcND5SI0N.dMXBb1gdZOcJ/0N7.5hZ441IeImPD2xmT
.PKrbkoqOM6wKCy63.5uTu4B4zOjoL5W6V.FT/sc43kEN4Leizs.t1l/uoVU+m4t37aW.vgFu1viTrNDCkl6h.NKoM
1rkSoozr57i8.f8HAlHTWlLQe9778.BdreJbQ7eZSeulkO.Ki+3L0hIyYFh/g2n.x0JlV12OtpVA6lVj.V1d0GY57C
h2F3S5V.wYSyWxy4eO/0ba/d.+872iQx9lI0Mrv5d.Lgd34YxL/fiz+Awg.q4KrAx0O3rSorMIp.sSkRnyJQPM9TFK
3k.lfV5OA6jm3AdVqS6.0mw0eptiBXI/z2em.30ljN7EydQQZrI7b.fCU7W8Los2SXhpov.edPYRu5zS2yKzOea.wX
Oe7s1nUY1fAxri.lejBmHdUX83M8ne8.JcXpChOObY68iwCk.FRXCPvGugqaVlyCP.bu4y9rKD4JPPJtFV.0yr9+Wt
JWlk/GDZs.aPZrSYQgb2+xGib7.KW6VWtF2LhIsSLt5.1gBexHBeeuEPRhGL.Li+xzRSzJCSYJQHD.voG0LjFWpdb+
7A/m.mCuhG02CwS3jt5B4.6DtiwgkUIOIvP9LA.7Lc1GZAn0YfWdJHx.QCcBs3oAmaiU9iSh.YEcEaFr4/7//+//5.
XmVREPzmB3aMdW0C.kDJkXoWXcI7cBEM4.GATbUvH1haz7r4Rv.S9nTaekt+/7paWff.Nt9Tm/k8GBp2eUcv.aJlPU
RH6A2QAHTY2.iqbAK5UN1Xilb2CV.jLwmr2D2tROQbUSr.UyzkLdm+78WDEXC0.1C0NAxcMVzhhlc/P.nlYlToyrFJ
mWi9uY.mDVbUFa4Vre73+q3.ct8fHO+1DhY0chEU.j9X4wMtJTDk1f4Dv.CBBKSry8p3fH754+.XqWnNX2BxLiZy7O
+.KIynkxYZYkv25sPH.S1l3eBRMhqT1ybZ4.pQNLxvliM+J/Mfyy.9OPHZBAMf8zPD+ZP.ME+c0Djhsxh40E5O.IeF
Lgv7jpdNHD6Tt.Lot8Wcf0JTzxD6+I.XMBrTkcQdikFzgqc.jTXUoN5v1X72apet.2quzLzvbd1UrUZz2.s9T70QFy
sUw2yDun.zKgnGY9FXlNRvP74.Vf9d66StKYSl3xBp.7GwfRUPfbrV36vi+.umDN43Fm0YHIpjKb.lrNC/bjg1Qjqy
LVy.euo8JxE1rHd7nCbq.YsDAT/JKIPPu6//w.JnMRb2XUG+SPq8XW.0dm9OzOmXl/nR3cr.Vkx2ag6Kk1uawzyj.M
WiOf0/Vam7S8NyV.i46nrs73E+5+1U8h.n5x0GL7rHIGK1MPI.9KP2Aev1W/3TXpEe.vg2MIAs02H2MPOWL.G/aA8X
B4o0/mqFg5.S6OLCzfWyuGcubs0.wMOaQyt263s53YpZ.rtwhzPCeN7jK44SX.yRMfr571HUM0Bg1l.bgZiEHlOGnm
Z/ViJ.9Ckz6u+ER/qVBxc3.OoJRdHRxs3pHBtlX.SixlIiTN9csW6qyX.UtdMGvy+vQJad3kU.zZgZj4gFmtM7ATCQ
.MyZ7+Y5hMKVjzIsb.mgNFZ8pQSFYpsgWs.iEkLPlZRytZ8gg5z.HfuxycaTYMw6rAX6.t496ngCxmjupi5v0.rPRd
TPGTmRVsQ5pW.t7OPQQPwZ70zxKsm.5cp7OD5GWIQdx+Cv.xH1b0EmePt5sHL7c.wILMhy/N+cm8nDlA.2qPmEEQ1P
Q9rAzvn.Ec7NaYTzvFnAm4ea.hBgyMweucbumIWiC.7ry7l8P3zGn4Xt40.4E2BaSCtyQ24cCpi.2MxUpMpNkyHGRe
ZF.vobzED8qdoFQXpS8.zw1CI+dVSOl+02jF.S1+SjeZQOYcVNy8C.o3Yvn1Fmf75CBC2h.YODhnOHpDjnHO52W.Vq
JtIydhDvTjdDEs.Vmrt9TH0yMxtiOkl.ZMsqLxxsTaxzxD9a.PC/HWIsIfK3Mr8ZL.U35KJJQGAGU05Rn6.XnzROZq
VWKiMBV8R.lsZt1avGpWkj3oLA.NMyZtjAwzajzbuAk.P51cTrxRijq0+dbk.4M0vDUEhmax+G87E.hZnlfjeCYYwS
7K60.fSlQWnNYUnToOw4T.x/e59jvT9C8x5Rhu.X5ZjdgynP8uxd3JD./opJ9MuT4JMvKfn3.LN2R2jUyZ79J1N8i.
o72fTWdfMJW98poV.S2Rf3CEm8oyLZaBv.sjfBdXptEVGKzTMl.aziLRs5mcmhMo8g5.tMvLhHRHlmvt9BB0.xyp86
wLehB/USO1T.5VQpAVlkgzdueCgu.wc8RMWu64WFsixXB.ZO+/+47hBQoAVEAM.b7/77mwJiNJrnrkm.URA7mLSgvU
8Zg3j0.2jKcaB/PXb6rxjle.RZRwBxE5urzEeOJq.ThgARYug7XbXadLl.5IMN1Pl039gSbZvA.4XREpbDeWNaaZRE
g.yj4CDIT6y4R/6E2w.9PzAzljm/OBrw2de.yBOIXcmc0RSiyLuS./E0KtsDVNuPNZQMs.8c+5Yngd06gox92F.N/D
Y//t//l8YYMZT.Q0ptLpkPvRHmahdq.VHVh+EOKDUu/Q7Ug.jLVazXTVHURXoB4C.ROxpFd8tcz1bwpDy.eXCv2NOi
UlAKJKwI.5EA/ncFLAun3outr.4EuJ7QCEIcVa17hP.yXgAO3Fs/BnC9gmj.IX7Ce8DYFB6aUhsG.CQaBfQMnnw2dv
h5j.OsB+Xw9fFqJfadyp.N0/8lTx9qZ5yfH24.DMXv8mgnINadqh3g.Gu5TpjF2OgsmweyW.VRpbW38hzu4NZsiO.R
XiySNJLp+EGo6KQ.sK5jNovGfsgwHb13.BayR3xaiGSo7d5+a.oJy1Yb9AGfPQn42i.oevtKeflmeccYDKg.keyGeg
kl6eK56rux.f+nHfjig13L3lP4I.X+YC9+QesFVKhFZU.Wj1tGfesDqN/w/by.Np/Ut1hFem+P+qyx.Vd96ju7cp4+
fs89P.H1cp9aT/zr94G8w2.n+z8VN95yipv3/QP.DzbYJBj7wIcG46jK.9kZxdO1vNnYa9S38.H+t5l14ciE/+9Jb+
.p3hLv2eNum0fQ/Ko.kyOTVaK0Q/9COfRl.VCMcrDjSn77X/0V8.r9+z7bqQxeLbP72x.f3pjFV3s1FGGwCot.CehG
GB/j2tNAHW5m.uJAJ5vPYpby8uhLr.uKQeCnOPTkjFr4F9.1BMx99IG/IEJkegX.DAvCf/H8xX8/JlGY.x2PcS9iLY
sV2rMwq.rLbvJwM/JPErz933.ZCGHotn+j2RSj+ts.D2YKaroUf+A0Cie3.IERioUwmx/+x+sfG.Ehgm3zyUlIvixB
GD.oKSkrgdUK7MfoJir.+Uzs3XTC6dwsx+x/.noJGEcy4LKxjjtEo.Jpub8+FeUb26fwuq./70XRePA/5D82IT/.r9
QfSUt2YpquG2d2.FdgyyMqgK4x0ydXy.NZfHpd8nAxpLPXLX.SXGD2fzv354DdNXI.A4zUxNg10iB2K+//.G96dPbK
5qwFgdhKO.vI8CeuHldgxNI/NW.OUOaWFg46p3bhGaC.nPBv1kvrwDjXgXuu.P19PB8SbgBN+1dil.qwgTMJdsSnuB
+fRp.BKlXyRGfM0uhkh3Z.9yUth41QQqp513ik./uHK2S1l4mK3cr7n.We5uU1qlqqyIrBKE.VM5dvfBWKapDLxld.
RF48hPn/aw6wr+iE.+g/2Ojlu1hkuKNOt.lLd/cWnvH2Diqhad.dm7SLUmZNPJ3dpQs.doMoDTrfD/LU9IM0.ttyOk
AJOkBUcICs6.PxRqHc4P6fKw/Rvi.9pBIvElXp1KuBfnO.ci3k7XARdiO2o1FE.BTbV6dGu7ULf0Pmj.6N8N4bbb1e
Ms4gbp.WwNkgyI74lClPWDe.lRcLdkOFFPHOm8hT.9V2BlAgN+3L4KTf3.M2lMclov7rIfOHFF.ZmkpNuAlJI4uxRX
r.ulpRumIhN01f+DFF.AAH5DgMQYOcf5wGr.SGt18euNHFRi/0XN.1SqFhePsZSD7n7JL.jLbgUgQw3Thgpplf.ceG
VcntU9v1P/Sia.JOxVYxsT1qI1CrgB.iUjwJx8twV8dvgV8.7IB26a0uZW+0cnjw.h5tizJK1t/g7vbvo.b7GzczcO
fcOTgNTZ.63lIl0eJmq+9cO5N.8vwlRGIFKHmbHFo4.f5hKRp6UQBs2VGNC.+FXdlBLyZiHSUBBi.Nwd88QsmojDu6
I+G.Meln0pTZbx92P/je.OTw/L1ekKf81zPus.2Tzyb/C3CrDOSKTV.WD9ar9Z78wsuD1e2.Np5Vq9yEqhOSpG+r.G
syDG7D5FldFTPCE.4ilyF15P1Va1kwiY.nM/+2Tt5JYzaj9iV.P2N7k2g+vJx4IJ+c.nw8uzy+uGUeUOKOi.2R4Pc9
H2znV9YpV+.BNlPWwIxJU3Nu0Jh.BE+z8mnr1xIzTIXr.I6BZSs1fapHm1GSe.3jObqM5usJn/ebY5.nXgB/P7jpjW
A8f1x.HFwFoZMKc744IcN5.7CZcxQGsj9Mn7i4c.s+Z7dfrusu2tdW7I.lAUmfg1LFgqzpzoe.6vtMkVctYkenB/wU
.Ly2EEWWRzcQfbMa0.qOefk/jyb9AqGO6q.MN4lMkDosy3NEkwJ.U4BTzbu7ivuKpym/.9sOr0fxiHl7lcFMX.nKyC
UjffXhZM1ZXS.wohkL8MY/WVu24LC.60LDQpmA0gri4PLl.tf6TMCdHMRTS6+p/.cw8X7hRUSbEXU9WL.P4RC81Ij5
Iq5hQcR.GzQ1Avx8UXA7B0kp.YwhPodUFYdubId/X.s2OVMUgD4dU4CLEu.kB9fTAC62GQjVF8A.ZBrOI4IwqC65yu
kS.nl55kwneBf2aI0f5./nOoh/M5YNK43sYC.EoKeM1OXBkGRDh19.HFWfu05v1dA6nUpm.bNrLax6CZw6u/3ou.uf
AuNVXGBmV66YSf.oE95Vu7LrdaaBtoG.w4E2LTDhcApMyTTK.IK99GQ1FrkNTG/CT.gZCTdg0wYUbkZ66s.fwBtf/3
DBzjT1KMS.PSqtV62s6an8LUuP.j9wjJFW66WtPkfud.JF99mtD0VAe/GhTX.5HsyW6PKaC24gLE8.WbwsOa4yR9aT
dUe5.KyJTSR3ZWDm5rI92.TWwI1lvr30797GqU.1h1l28q8OFmBk06R.r5Gq35OVxUq1x6hz.w2FK/9zwCIg3/X73.
nF9Pav7lCw5xPoiG./h21+SdGIMk9Uqq9.pYelfAyI0R7x4WpD.0OVqoCljL7rVXQq2.R5ThzSizxBekojGo.5YRqS
jh4QT1g1Zy1.lAm9Qt1YKrqx5TBA.xSpdcBGJIjSfU+np.LOv535IqGmY+xH/7.YCGuAgo9qPNw8GSL.rqqu8w2IJk
w84ZcO.MXbQg7b/7fFv6Nvn.TDApPuCdycDJeajs.bgOK9J5EsJdF+NuJ.n1Aa6FyOyUqv2/0S.5znnuKwpIcqIhMO
+.6gQYik7bW1uLDtAD.BIJ547nWlEWeZUQv.XobQ/WHBRKVXu7TX.Cz/0YiAPro37n6dB.7C9NoWcATfjjphP9.oH4
AshsISZiSbYcm.kzmB9/2ZF0yaGlqi.89LSUOjf/zTnm24w.mLWveabyUkWm9hBH.bzrx40fKv6jR8xum.tYVvZq/i
6Lr2d9jU.KUx+rPvYN2cGxkjq.TTo74p0zJ0rLJAkr.S0fT6Dc/qZVyjR5o.zVClsB3L4/zLryWK.tCw18fyk3+6Ed
Dsp.sCe6GHrPStjjOR8i.rVuo0YyUIcYG8f+V.3iDlaIwQ+8NMvury.dYLapfhe9ZldNA7+.R7vtooXToMESYfwU.z
8pmAELhrs8lCEoy.ku1TvkEV6gzvE3Hn.5ovrYxFLaPgSbaJQ.gElYMvWg0lSD6bwP.Okdv2cv2yZtWr3Pw.nQxr41
aBYTDzri+8.EdWU9jnjMci0gkA6.hXAdt5xfyCfF2xD3.EbcECepoEhKWi/h3.S2OyaQCjZ9IwfZjZ.hLijZJ6a1qp
N/Xce.e/rjFQ3yHx9PURyC.M0Dku+GJJPk0AZ9K.4tFbyggE5OxbP0gZ.77g71buUUYPZlqtK.73ERPnGKbMIH4hPL
.xfHza5pbID/C2XJ+.JMFUPEnNN17IQlwb.A/rxJA6HgeFLGwZY.tAXJ56M3DIhIssh7.mP0ga5qb66mO+dg4.5kEl
AWFWNuEWczgC.yMhXX2b0TYckyPzI.qST8ZlbItBVkQS7I.u9VDkglqGZBsROn+.MeHIEprVEw5ZPeQE.IY+TfR7iv
XpVAYoQ.PysT7tMFBVYvKsAy.Kf9dhQWsVrq4ANYw.fNnae3vaTVUoGIbJ.OXLA+ZTHE5nJhRSU.rhRDiyLuKS9Z+6
Rz.9LrVbx01gZEEjFwI.sCeBDaILDv+6FHf+.zcyOVuLHBRw9zckZ.S/wRrNuVB6KDB2IV.I/sVnIiTuUcF5K6S.OS
wrnJBU0zT0Z6wi.fG+4E/0xnGzJImNV.bgZ5vr7qXijGvsbX.aRfNAVWwg1n/DY1o.IPCzX9o9yzYkvqN7.XfAu72L
XkjTq2dNo.S6cDTIcTGFUfzGoI.iUrM8HUlF6pCFaNw.3qFd5lVoxC8q6Whd.0K2pzDPGlBEwdvZG.UaxBtLpXkIJV
tsGR.1zer7iKsmMjX0Xgr.VeLZmKwl6jqPE9kx.wZSbmEakqeYdy+zC.+fCo3OVfcQFs9fzA.2WtdD5IeGIiWiuSs.
mqhlwXln92dluVz1.K5VmZsGHC/PCbKjM.KxtFU7sgHLr2fP64.VDsWBI6JD/9siZsP.DGTcZMwa28/EA+Eo.MuszW
x/qlss/FPLH.vZK5mP04M8IUDfGB.wxpEkFsuOItNLlZr.HTbhbywPyiVApXln.6kDNKTKB0RNJykGV.OYuFi8pipw
tUW80q.gxmPUuLDVJ012YNZ.vZPsjwZTZwXQ4iWS.K9yIh93JIr41kG/9.WbpccsHyZRI4/nny.DaBLA/bCHq9AUbL
s.b3ZVvfQ6LikOZ1gC.rNMgHd12j2i29dOp.yMAMzzntY2Zw41oW.J/7coL9VimWf6xQo.q1EABX1NRQHNzcvJ.PBm
B+OliJdms8EY2.cNglWoisY8J4LFjK.eJiWlu54pNeYWxDy.7R9pQfKUCt6g7UHJ.qSKQE5PI6pyyqduk.FZDJMJn4
jDkO5Uah.kkorJ4DNXkNVSlla.a/kjUsG6wbtvWlhH.bzkaW+jf4CWgVW6O.vqb6rnDewbcsc9PM.DIujOLnZCNbxa
uSO.9608YpFl7kHtcsXL.o/9bXgP9z8hyeNR+.pzIdHmG0TMVY/ir7.R6fFRMoiShLzB+Y/.TIedC/q7pNs6FbrF.P
PG98XfVP6PK/3eJ.Kk+vrLwDUTj/ToHA.8/+lEvAsikG3E/D8.zw5HJ0GNURKLgvHo.2i/N6URAago91XrR.oHVHSZ
qrEeyswFGU.Rh+7PkhhwCq8hUGu.D20eWJAdNa2jb5SG.KEMEF6AwD7HnKfxy.DsfF12vvzmow25jz.1pGGoFgKgmX
pBxan.HliUdmBpyoGHSTfw.1akGqjmE6E2BfZN4.S9LdBB1LFXGJH5ii.lHYWB1svzzew6MLw.A2cYsFxBy9RS2KAO
.15FxH3VBB2sLik3x.PLDpXX3tT7zJXNVg.WiWePVWH6mtyNvse.T6ZXbAd9MNKdLttN.rra5+8NqvFbNihcG.vZyT
Bp+TiVnkPjVy.7XFkaV4DMPJ++NSX.2bvcTJtXKrJz2FIg.uJcEdKJkrxFRPVmq.qfXzVqGaWqCCqew4.on4WVkzde
s7gXwxZ.eoy1s4IllbO2/0wC.8rvcrzeWy3mfPCty.5dnWeCZi3hv2bF8X.XNTCEt70+4L33HTl.pOt5OJhPRMkkSa
0r.ViLa88fsox8Ogcvp.a74B+iRBhEITkUqT.vW4nwVoHIC782Jt6.vPo1WpsKy1f3dvas.lMFPoHZxDce0L5gQ./h
KR3FSLs0opcEyV.2JSSdkErHgXIUW6/.3GCefEiyHQpvr30p.8QfTIJIJjGA1cYVN.XL+jLaL2Ss2w7xi2.nkXZIzs
hRZWqi2GJ.PwbJGM7XmRcCyVzE.cLb68d9U0cmmlcxu.UYTJPeI/ZEI8ZW60.TW5/TBiICdT9Q0FU.L27j4vFbtLfx
fILs.ahJdeBOMHhh6l3AI.fdMEg2jvqT3oD3QI.ynkXb5KzNyQDS02M.S8Awr2u8WWuUqmOf.Gri55p+rQP8iw79d.
5ODhoTw4fs1Kh/71.BVaAHRkKYyJkyE0E.DEFGucKQwxNhbbEN.nxummXK7x92wlh/Y.+EvlwNQmFkvfLCdL.xesfW
Pmo1ztkMYnY.+IWM9HD4PSiOZUBZ.KYQDtuz0j9zlKogC.W8gtHKujVpjr8WbB.1UfMDLwhVErQ3V2V.yt0emopKJm
DyE3KE.WM3N69FcKF718y5a.0H0sBIyf39MpYZRZ.Iz5RcHjTrczrQdsF.5wxKKdihnxCzVOhA.UU3ahrAMgNCPRM1
M.ETcqbHFAVGbIFC4c.4wtXcHSiHtPVyisR.n2OwMV4AOekXXhVu.loriW76oiOriS9qb.DdGkKDMXAvH20oXw.Vun
Lj+O8vs7h3Wr9.8TvTXBtkjRU/e3k7.o8+2Hj978tPTrcJf.t1Gkkz/7/qU3B4Xn.BHQTXK/CIPD2+yCD.3rInW1vW
8HiCuXmC.rNgyhK2v+IgSVzMl.ozUMBJzdp+nL/Vbn.1k9wbvXN2rnCRvlD.qgRq5b/aJ8c8k3ji.c0k/xdGq3+zUs
mr7.yu2dA+Y0mkxQ1CBl.ubFtasvkZztqH5yf.tFv7v+hIunK/3UMv.iIrUhJZD3xtSjBt/.RHF8+0CS1XprOBQn.R
QW6r1IxzXjWmsmv.Zcu1tZsRcs6K/pYU.b9V1Ac27DMQ3TSgQ.jmIzrL6YHBnzJMBC.iE/XTH+AcQdb6+aC.lcPHV/
7sPJiSE3Jp.EWznV/cv8rxCPWyj.6vXxSed156h1AKtl.ASxXMF3qOrPiVjih.LoItb0CJktZOfNHR.dw4CbygR5kR
Qqllx.DBkJ0nRaAAzOQEPP.XTYD+6/Apt9/2QJk.JWcibmP3SwPNW3yj.7H7ZvnPlL+S52AVl.bVg43RAoqKICARow
.RVTe5QftmthVtoLW.yREr9WXarmwxZeC2.MPhIb05WkcxTlDMW.O9sqVV8yOs8pVHwx.h8d7h/uMAhMYXlxm.aCZl
FCqcqlxM3RF/.6agaWwDnHG2roYMf.kpdH3TtzentYZW8W.Tx7tsTlFv/Cgac55.cDDBDvIxl8sMnmR2.ZqmUY3dbu
re/6f52.2KIedJ8v3OvL97s7.fPg/ZdPfeMGMV+ay.4ONnIGycUYYyE3/k.AScQe7bOXnswktgY.Y2+KSp730RPSr4
v+.U85blGps/2rrbb/z.6jtdcKOp0S/j/pv2.an1DFfsZnHliswJ3.UDJVpki13KX7Hbbf.Omgd2j7jhwev7Hu9.Px
2KX+NQzOaO7w3H.0KmROj7thDBx/qcb.4s860H9mHv+PyTz+.Z4LxPxOM/96cx0qy.TYMfcW+KnCuJUa8m.3hWoNvw
NF+ybIFUZ.VnEyhcqoFbLgk+A/.DC7mIGqZfk/yeSrh./qGOpz8whCWNUuua.BndhLrkC/T8vIsTQ.da24kDwHgZJB
QV6+.BoUwISSxzV6V365H.n7hlxlIEVJ6iaAuo.yw056bX7p10eVtqK.r+YY1ncQoEq+ifXj.u16S9Efx3Ois/g40.
Cowl/hzMKj9vbWE2.gJSbxKlu7gjbk72W.91vPVdd0lXXluSLv.vbaKTVkriz+GdTe1.oLDppl4CClRT4KeU.k5GD7
BRmfWdlCZkE.qLRJI8gmBgejYjeI.LjyebUGoNbr0d4gp.WCeKUhbGJRlEsiQ2.qYDFIXXFKh8tKhVD.GjmU113FwJ
r4GBox.q0Vi0HRq5NRGWitf.3GCJdn52PURcmyjv.jp3KGvbwu1Uy1Chj.b+6jBxj8zohC48Pz.9KILImrd18bTrEo
R.lrUKTqaEURpcy9fW.q6+PhLON+W5CWhwG.xyPgGs9soz4141b7.URDOeqPoJjSM+2hW.2ZfW/FxL/jO05GNT.7tQ
rYMY3+1UX/wUs.DjWWv39oUlU8bDVy.fViSTVn2EQdmYJn0.ZOQ4MRTSHW4Mffrq.lRV3BiasdoUp+/MS.PJRSvJhs
xiI2zRFa.NvFuQczbZNxiQZFm.G2w8CcZsXWRfX2eV.Bht7k4CMatV0/yQm.Soamq6oJOaAIdqvK.8I0SaVrcrFn83
6Z0.ZeS8k1R24F0QwjVt.UJihRRmWu4FvSjFV.wAOaMjGXAPJmHoy/.zAOhdra5Y39jL98x.QWNNht6JBQ6JDQW5.5
X9Y4CNzuiYkARbK.n8DlWlRF8TdnZV08.9mglbFalkvo3+bYv.pQLPiCpyCgJYMZKK.n1k+jrc27VFGYG86.4S4Ug3
CHfjKeRdNN.TrHk7viYiV4ToVMU.OmlFtPED+tuYa3+G.3a2LiI59O3UfpmFv.WTc/hZW2cjxN6N7n.N/Anlyk0A/P
AiQSd.VCqTEpaxCrmPVNBj.TpgpYm29WtKEJviR.dNybwY2Zk1dnoZMp.5iQ2cuL5M6cw5Ylq.6cStNB7SrDk+5mKl
.sMwNTplGSSgj+TKv.rC56E4lZ9Wv81mx8.50qq5uxDv8Y+zMZ3.VsinI9zzheyrcNkV.13r22ydvTl+eHr1m.x/3j
w1a/02MVnfRf.4TRHcnd2yTOU6bhR.ENmn3tgLNLnwrHec.amxiKWn/yrfaaVi4.hp0E6C1OkMzGoyB+.+MFsVvvmx
JE9Svx0.jgB1sHId1msftHut.DqvIy8DHr1519jqt.A/ZpOz97XKpvZzC0.qvtdrlhSB9+U6mxb.r6jDjU5zecINFR
Ot.rrO7fFAyB0pejPSC.KGk6HXLLnqcmpzkm.TS5NjasGfVMnguQL.xn3zWDT+te3cK5pI.jPJM8BxneoFkRoce.z7
XRILvfOjkYWeUV.uvr3eCBep/vp8SP4.z1NcGbWOR8dH1DZn.tRx5ICwZOxO+en95.VwVDm1YF5HAbrCdD.lHnVlFo
fg44ZstWo.F/zbz26arh+DIAe6.M4YtbLIuWjx7FMFd.AZmdeQmzkixUm8XW.n9kx1PYPMK8rw1Es.Tl/tL3YM8W4E
vWfG.SEkXqTEG/piJN7Im.OAaYgDwopOQNOApy.tsbi8SZ8d6TG89Ll.XuQZyzm1WcBm5RFV.aLk1YkzXgX9gbtOw.
LjRTeLi8sHU+3BA6.BSpoUswL5anVocbF.U/xZeQkcoaIMiDaY.sB04UtB8uOjOw0Le.6CoxhYzy7cQLrpmU.uT6iV
iYucassH82F.aUXtLldjubRV7rIn.2f8PO/CxBnRxAQA=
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
