// A játék figurái: 18 alak, cellánként 64x64, 6 oszlop, 24 képkocka. A paletta a Pixelwright-projekté.
// 0-15 séta (egy kör: felnőtt 32, gyerek 21.33 képpont; a talpon lévő láb áll), 16-17 áll, 18-23 nyúl.
// Futtatás a game/ mappából: node tools/figurak.js /tmp/figurak.json && python3 tools/figura_lapok.py /tmp/figurak.json
const PAL = {'viz.2': '286e82', 'viz.3': '358a98', 'viz.4': '4aa4aa', 'viz.5': '6cbcb8', 'lomb.0': '2c4a3c', 'lomb.1': '3e5e44', 'lomb.2': '56744c', 'lomb.3': '7a8c5a', 'eg.0': '7a9c9a', 'eg.1': '93b2ae', 'eg.2': 'aec6c0', 'eg.3': 'c8dad2', 'ut.0': '2e4a4e', 'ut.1': '3c5c5e', 'ut.2': '4c6e6e', 'sovany.1': '1c3832', 'sovany.2': '26483e', 'sovany.3': '34584a', 'sovany.4': '4a6c5a', 'fek.1': 'a8202e', 'belso.0': '141618', 'belso.1': '1e2224', 'belso.2': '2a3032', 'belso.3': '383f40', 'kod.0': '8e9c98', 'kod.1': 'a1ada6', 'kod.2': 'b2bcb3', 'kod.4': 'd2d7cc', 'osz.0': '6e6450', 'osz.1': '86775a', 'osz.2': '9c8962', 'osz.3': 'b09c70', 'terem.0': '1c2224', 'terem.5': '5b6764', 'bkabat.0': '221e30', 'bkabat.1': '302a44', 'bkabat.2': '403858', 'bkabat.3': '52486c', 'kruha.0': '6e1a2c', 'kruha.1': '9c2438', 'kruha.2': 'c23446', 'kruha.3': 'dc5660', 'khaj.0': '8c7a52', 'khaj.1': 'b8a172', 'khaj.2': 'd8c596', 'khaj.3': 'ecdeb8', 'kbor.0': '9a644c', 'kbor.1': 'c08666', 'kbor.2': 'daa07c', 'kbor.3': 'e8b896', 'kcipo.0': '22283e', 'kcipo.1': '363f60', 'adzs.0': '2e4452', 'adzs.1': '3e5a6a', 'adzs.2': '527484', 'adzs.3': '6c8e9a', 'farmer.0': '222a3e', 'farmer.1': '2e3a54', 'farmer.2': '3e4c6a', 'farmer.3': '52628a', 'orz.0': '2a2a2c', 'orz.1': '3a3a3c', 'orz.2': '4c4b4a', 'orz.3': '625f5a', 'ohaj.0': '2c241e', 'ohaj.1': '43362a', 'ohaj.2': '5a4938', 'ules.0': '2e1e16', 'ules.1': '4a2e1e', 'ules.2': '6a4026', 'ules.3': '8a5632', 'ules.4': 'a46c3e', 'ap.0': '0d0b17', 'ap.1': '161328', 'am.0': '1e1520', 'am.1': '2e1f2c', 'am.2': '45303e', 'am.3': '644656', 'lsky.0': '1f3a5a', 'lsky.1': '2f5677', 'lsky.2': '4c7490', 'lsky.3': '7d8fa6', 'lbor.1': '4e3440', 'pg.0': '4a4e62', 'pg.1': '7c8094', 'pg.2': 'b2b2bc', 'pp.0': '2a2a30', 'pp.1': '3e3c40', 'pp.2': '58524e', 'sarga.0': '3a2e26', 'sarga.1': '5e4a36', 'sarga.2': '82684a', 'okabat.1': '33382a', 'okabat.2': '474e3a', 'okabat.3': '5e664c', 'okabat.4': '78805e', 'vhaj.0': '3a1610', 'vhaj.1': '5c2018', 'vhaj.2': '802c1e', 'vhaj.3': 'a44228', 'csizma.0': '16121a', 'csizma.1': '26222e', 'csizma.2': '38333f'};
const ki = [];
for (let n = 0; n < 24; n++) {
  const px = {};
  const k = { rect: (a, y, b, _y, c) => { if (!PAL[c]) throw Error('nincs ilyen szín: ' + c); for (let x = a; x <= b; x++) px[x + ',' + y] = PAL[c]; } };
  rajzol(k, { index: n });
  ki.push(px);
}
require('fs').writeFileSync(process.argv[2], JSON.stringify(ki));

function rajzol(k, f) {
const F=f.index,PI=Math.PI,cl=(v,a,b)=>Math.max(a,Math.min(b,v)),mix=(a,b,t)=>a+(b-a)*t;
let GND=59,B={},CI=0;const J=[0,1,1,-1,0,2,1,0,-1,-1,1,0,2],LEAN=[1,0,2.4,2.6,2.6,1,3.4,0,1,0,0,0,.6,2.6,1,.4,1.6,0];
const set=(x,y,c)=>{x=Math.round(x);y=Math.round(y);if(c&&x>=0&&y>=0&&x<64&&y<64)B[x+y*64]=c;};
const get=(x,y)=>B[Math.round(x)+Math.round(y)*64];
// végtag: vonal mentén vastagodó forma, három tónus (él, test, árnyék)
const limb=(P,W,R)=>{const xs=P.map(p=>p[0]),ys=P.map(p=>p[1]),X0=Math.floor(Math.min(...xs)-3),X1=Math.max(...xs)+3,Y1=Math.max(...ys)+3;for(let y=Math.floor(Math.min(...ys)-3);y<=Y1;y++)for(let x=X0;x<=X1;x++){let best=9,sd=0;for(let i=0;i<P.length-1;i++){const[ax,ay]=P[i],dx=P[i+1][0]-ax,dy=P[i+1][1]-ay,L=dx*dx+dy*dy||1,t=cl(((x-ax)*dx+(y-ay)*dy)/L,0,1),qx=x-ax-dx*t,qy=y-ay-dy*t,w=mix(W[i],W[i+1],t)/2,d=Math.sqrt(qx*qx+qy*qy)-w;if(d<best){best=d;sd=(qx*dy-qy*dx)/Math.sqrt(L)/w;}}
 if(best<=.02)set(x,y,R[sd<-.42?2:sd<.38?1:0]);}};
// törzs: soronként bal és jobb szél
const torso=(K,R,hem)=>{const y0=K[0][0],y1=K[K.length-1][0];for(let y=y0;y<=y1;y++){let i=0;while(i<K.length-2&&y>K[i+1][0])i++;const t=(y-K[i][0])/(K[i+1][0]-K[i][0]),a=Math.round(mix(K[i][1],K[i+1][1],t)),b=Math.round(mix(K[i][2],K[i+1][2],t));for(let x=a;x<=b;x++){const r=(x-a)/(b-a)+J[(y-y0+CI*5)%13]*.13;set(x,y,y>y1-hem?R[r<.25?1:0]:R[r<.16?3:r<.62?2:r<.9?1:0]);}}};
const grid=(G,x0,y0,M)=>G.forEach((r,j)=>[...r].forEach((c,i)=>{if(M[c])set(x0+i,y0+j,M[c]);}));
const ik=(hx,hy,ax,ay,l)=>{let dx=ax-hx,dy=ay-hy,d=Math.hypot(dx,dy);const m=2*l-.15;if(d>m){dx*=m/d;dy*=m/d;d=m;}const h=Math.sqrt(l*l-d*d/4);return[[hx,hy],[hx+dx/2+dy/d*h,hy+dy/2-dx/d*h],[hx+dx,hy+dy]];};
const shoe=(ax,ay,ang,s,R)=>{const c=Math.cos(ang),n=Math.sin(ang);for(let y=-9;y<9;y++)for(let x=-9;x<11;x++){const u=(x*c+y*n),v=(-x*n+y*c);const L=s?4.4:5.6,H=s?2.2:2.6,top=u<1.6?-1.6:mix(-.8,H-1.5,cl((u-1.6)/(L-2.4),0,1));if(u>=-2.4&&u<=L&&v>=top&&v<=H)if(ay+y<=GND)set(ax+x,ay+y,v>H-.9?R[0]:u<0?R[2]:R[1]);}};
const SK={"1":"kbor.0","2":"kbor.1","3":"kbor.2","4":"kbor.3",e:"kbor.2"};
const HD={
bob:["...bccc","..bcddcc",".abcddccc",".abcccc34",".abccc234",".abccb23e",".abcb22334",".abcb22333",".abcb1232","..abb1233","..aa.112"],
konty:["...bbcc","..bbccdc","..bbcccdc","aabbccc34","babbcc334","babb1c33e","aa.b123334","....122333","....11232",".....1233",".....112"],
sapka:["...bcccc","..bccccdc",".bbcccccc",".abbbbbbaaa",".oo233334",".oo12333e",".oo1233334","..o1223333","..1122ooo","...112333","....1122"],
kalap:["...bccd","..bbcccd","..bbcccd","aaaaaaaaaaa","..oo23334","..oo1333e","..oo123334","..o1122333","...112232","....11233",".....112"],
hossz:["...bccc","..bcdddc",".abcddccc",".abcddc34","aabcdc334","aabcdc33e","aabccb2334","aabccb2333","aabccb132","aabccb133","aabcc.12"],
goendor:["...cdc",".bcccdcc",".bcdccdcc","abccbccc4","abcdcb234","abccbb23e","abcccb2334",".abccb2333","..abb1232",".....1233",".....112"],
copf:["....bccc","...bcddcc","..bccddcc","..bcccc34",".rbccc334","brrcb233e","bc.b223334","cc..123333","bcb.11232",".cb..1233",".ab...12"],
fiu:["...bbccb","..bbcccdc",".abbccccd",".abbccc34",".abbcc334",".aab1233e",".aab123334","..a1123333","....11232",".....1233","......12"],
bozont:["..bcccdc",".bccdccdc","abccccdcc","abccccc34","abcdccb34","abcccb23e","abcccb2334",".abbcb2333",".aabb1232","..a..1233","......12"]};
const C=[
["bob","khaj",["adzs.0","adzs.1","adzs.2","adzs.3"],["farmer.1","farmer.2","farmer.3"],["kod.0","kod.2","kod.4"],35,0,1],
["konty","ohaj",["kod.0","kod.1","kod.2","kod.4"],["am.1","lbor.1","am.2"],["terem.0","belso.2","belso.3"],43,0,1],
["sapka","orz",["orz.0","orz.1","orz.2","orz.3"],["belso.0","belso.1","belso.2"],["ap.0","belso.0","belso.1"],35,0,0],
["hossz","vhaj",["okabat.1","okabat.2","okabat.3","okabat.4"],["farmer.1","farmer.2","farmer.3"],["csizma.0","csizma.1","csizma.2"],38,0,1],
["kalap","ohaj",["ules.1","ules.2","ules.3","ules.4"],["orz.0","orz.1","orz.2"],["ules.0","ules.1","ules.2"],41,0,0],
["bob","am",["sovany.1","sovany.2","sovany.3","sovany.4"],["am.1","am.2","am.3"],["ules.0","ules.2","ules.3"],36,0,1],
["goendor","pg",["bkabat.0","bkabat.1","bkabat.2","bkabat.3"],["am.1","lbor.1","am.2"],["ules.0","ules.1","ules.2"],42,0,1],
["copf","khaj",["kruha.0","kruha.1","kruha.2","kruha.3"],["farmer.1","farmer.2","farmer.3"],["kcipo.0","kcipo.1","farmer.3"],30,1,1],
["fiu","ohaj",["lomb.0","lomb.1","lomb.2","lomb.3"],["farmer.0","farmer.1","farmer.2"],["ules.0","ules.2","ules.3"],30,1,0],
["copf","ohaj",["farmer.0","farmer.1","farmer.2","farmer.3"],["ules.1","ules.2","ules.3"],["belso.1","belso.3","terem.5"],30,1,1],
["bozont","ules",["osz.0","osz.1","osz.2","osz.3"],["bkabat.1","bkabat.2","bkabat.3"],["ules.0","ules.1","ules.3"],30,1,0],
["hossz","vhaj",["okabat.1","okabat.2","okabat.3","okabat.4"],["farmer.1","farmer.2","farmer.3"],["csizma.0","csizma.1","csizma.2"],0,0,1],
["fiu","ohaj",["eg.0","eg.1","eg.2","eg.3"],["sarga.0","sarga.1","sarga.2"],["ules.0","ules.1","ules.2"],35,0,0],
["kalap","ohaj",["khaj.0","khaj.1","khaj.2","khaj.3"],["ut.0","ut.1","ut.2"],["ules.0","ules.1","ules.2"],36,0,0],
["goendor","pg",["lsky.0","lsky.1","lsky.2","lsky.3"],["kbor.0","kbor.1","kbor.2"],["ules.0","ules.1","ules.2"],48,0,2],
["bob","khaj",["viz.2","viz.3","viz.4","viz.5"],["kbor.0","kbor.1","kbor.2"],["kod.0","kod.2","kod.4"],45,0,1],
["bozont","ohaj",["osz.0","osz.1","osz.2","osz.3"],["farmer.0","farmer.1","farmer.2"],["belso.0","belso.2","belso.3"],35,0,0],
["konty","am",["ap.1","pp.0","pp.1","pp.2"],["belso.0","belso.1","belso.2"],["ap.0","belso.0","belso.1"],37,0,1]];
const hands=(x,y,far)=>{const S=far?["kbor.0","kbor.0","kbor.1"]:["kbor.1","kbor.2","kbor.3"];set(x,y,S[2]);set(x+1,y,S[1]);set(x,y+1,S[1]);set(x+1,y+1,S[0]);};
const dim=(R,n)=>{const q=[];for(let i=0;i<3;i++)q.push(R[Math.max(0,i-n)]);return q;};
C.forEach((c,ci)=>{B={};CI=ci;const[h,hr,K,L,S,hem,kid,no]=c,sit=ci==11;
 const M=Object.assign({a:hr+".0",b:hr+".1",c:hr+".2",d:hr+".3",r:"fek.1"},SK);
 if(hr=="ohaj"){M.d="sarga.1";}if(h=="sapka"){M.a="belso.0";M.b="orz.0";M.c="orz.1";M.d="orz.2";M.o="ohaj.0";}if(h=="kalap"){M.a="ules.0";M.b="ohaj.1";M.c="ules.1";M.d="ules.2";M.o="pg.1";}
 if(hr=="pg"){M.a="pg.0";M.b="pg.0";M.c="pg.1";M.d="pg.2";}if(hr=="ules"){M.a="ules.1";M.b="ules.2";M.c="ules.3";M.d="ules.4";}if(hr=="am"){M.a="am.0";M.b="am.1";M.c="am.2";M.d="am.3";}
 if(ci==9){M.a="ohaj.0";M.b="ohaj.0";M.c="ohaj.1";M.d="ohaj.2";}
 const X=kid?22:31,walk=F<16,p=F/16,st=kid?6.4:9.6,ln=kid?5.7:11.8,GR=kid?42.4:57.4;
 let hy=kid?walk?32.2:31.2:walk?35.3:33.9,by=0;GND=kid?44:59;if(walk){by=Math.round(.5-.75*Math.cos(4*PI*(p-.3)));}
 if(sit){if(F>2)return;by=8;}
 const foot=q=>{q=(q+1)%1;if(q<.6){const t=q/.6,e=cl((t-.68)/.32,0,1);return[mix(st,-st,t),-e*e*(kid?2:4),t<.1?-.35:e*.7];}const t=(q-.6)/.4,s=t*t*(3-2*t);return[mix(-st,st,s),-Math.sin(PI*Math.min(1,t*1.08))*(kid?3:4.6)-(1-t)*(1-t)*(kid?2:4),mix(.7,-.35,s)];};
 const leg=(q,far)=>{let J,ang=0;const hx=X-.3;if(sit){J=[[X+3,42.6],[X+13,42.4],[X+13+(far?1:0),57.4]];}else{let ft=walk?foot(q):[far?1.6:-.6,0,0];ang=ft[2];J=ik(hx,hy+by*.8,X+ft[0],GR+ft[1],ln);}
  const R=far?dim(L,1):L;limb(J,kid?[4.6,3.7,3.1]:[6,4.7,3.6],R);const a=J[2];shoe(Math.round(a[0]),Math.round(a[1]),ang,kid,far?dim(S,1):S);};
 const sy=kid?21.5:20.5,ua=kid?4.8:8.2,fa=kid?4.4:7.8;
 const arm=(sw,far,reach)=>{const sx=X-(kid?.2:.4)+(far?.6:0),y=sy+by;let a,b;if(reach!=null){a=mix(-.05,1.38,reach);b=mix(.15,1.5,reach);}else{a=sw;b=sw+(kid?.25:.22)+Math.max(0,sw)*.5;}
  if(sit){const po=far?[.45,1.5]:F==0?[.35,1.45]:F==1?[.5,2.05]:[.8,3];a=po[0];b=po[1];}
  const e=[sx+Math.sin(a)*ua,y+Math.cos(a)*ua],w=[e[0]+Math.sin(b)*fa,e[1]+Math.cos(b)*fa];
  const hx=w[0]+Math.sin(b)*1.6-.5,hyy=w[1]+Math.cos(b)*1.4-.3;hands(Math.round(hx),Math.round(hyy),far);
  // árnyék a ruhán a kar mögött
  if(!far&&reach==null&&!sit)for(const[P,Q]of[[[sx,y],e],[e,w]])for(let i=0;i<=8;i++){const x=Math.round(mix(P[0],Q[0],i/8)+(kid?1.9:2.4)),yy=Math.round(mix(P[1],Q[1],i/8));if(yy>y+3&&K.includes(get(x,yy)))set(x,yy,K[0]);}
  limb([[sx,y],e,w],kid?[3.6,3.1,2.7]:[4.7,4,3.2],far?[K[0],K[0],K[1]]:[K[1],K[2],K[3]]);};
 const sw=walk?-Math.cos(2*PI*(p-.02))*(kid?.5:.5):.03,rch=F>17?[.12,.4,.72,.95,1,1][F-18]:null;
 arm(-sw,1);leg(p+.5,1);
 leg(p,0);
 const y0=(kid?18:16)+by;
 // nyak a gallérba
 const nx=X-(kid?1:1);for(let y=y0-3;y<=y0+2;y++)for(let i=0;i<(kid?3:4);i++)set(nx+i,y,i==0?"kbor.0":y<y0-1?"kbor.0":"kbor.1");
 let T;if(kid)T=[[19,X-3,X+2],[20,X-4,X+3],[24,X-4,X+3],[hem,X-4,X+(no?4:3)]];
 else if(no)T=[[17,X-3,X+2],[18,X-4,X+3],[20,X-5,X+3],[23,X-5,X+4],[25,X-4,X+4],[28,X-4,X+3],[33,X-5,X+4],[hem,X-(hem>36?6:5),X+(hem>36?6:4)]];
 if(no==2)T=[[17,X-3,X+2],[18,X-5,X+3],[21,X-6,X+5],[24,X-6,X+8],[28,X-6,X+8],[31,X-6,X+5],[36,X-7,X+5],[hem,X-7,X+6]];
 else if(!kid&&!no)T=[[17,X-3,X+2],[18,X-5,X+3],[21,X-6,X+4],[25,X-5,X+4],[hem,X-5,X+(hem>38?5:4)]];
 if(sit)T=[[17,X-3,X+2],[18,X-4,X+3],[20,X-5,X+3],[23,X-5,X+4],[28,X-4,X+3],[33,X-5,X+5],[36,X-6,X+7]];
 torso(T.map(([y,a,b],i)=>[y+by,a,b]),K,ci==2||kid?2:1);
 // gallér: a nyak körül, elöl nyitva
 for(let i=-1;i<=(kid?3:4);i++)set(nx+i,y0+(i>2?2:1),i<2?K[3]:K[1]);
 if(!kid&&hem>36&&!sit)for(let y=y0+6;y<hem+by-1;y+=6)set(X+(no?3:3),y,K[0]);
 if(h=="sapka"){for(let i=-5;i<5;i++)set(X+i,hem+by-2,"belso.0");set(X+3,hem+by-2,"pg.1");set(X+2,y0+6,"pg.2");}
 // hosszú haj a háton, a kabátra simul
 if(h=="hossz"){const l=[5,5,5,5,5,5,5,4,4,4,3,2];l.forEach((n,j)=>{for(let i=0;i<n;i++)set(X-5+i+(walk&&j>6?Math.round(Math.sin(2*PI*p*2)*.6):0),y0-3+j,i<2?M.a:i==2?M.b:M.c);});}
 grid(HD[h],X-5,(kid?7:5)+by,M);
 arm(sw,0,rch);
 const ox=(ci%6)*64,oy=(ci/6|0)*64;const le=ci==2?-1:LEAN[ci];for(let y=0;y<64;y++){const d=y<34?Math.round(le*Math.pow((34-y)/28,1.5)):0;for(let x=0;x<64;x++){const c=B[x+y*64];if(!c)continue;let e=x;while(e<63&&B[e+1+y*64]==c)e++;k.rect(ox+x+d,oy+y+(sit?2:1),ox+e+d,oy+y+(sit?2:1),c,{filled:true});x=e;}}
});

}
