const {chromium}=require('playwright');(async()=>{const b=await chromium.launch({args:['--use-gl=swiftshader','--enable-unsafe-swiftshader']});
await Promise.all(process.argv.slice(2).map(async h=>{const p=await b.newPage({viewport:{width:960,height:540}});const e=[];p.on('console',m=>{if(/SCRIPT|SHADER|ERROR/i.test(m.text()))e.push(m.text().slice(0,200))});
await p.goto('http://localhost:8767/index.html#'+h);await p.waitForTimeout(30000);await p.screenshot({path:'/tmp/claude-0/s/137674499259/scratchpad/nz_w'+h+'_0.png'});console.log(h,e.slice(0,3));await p.close()}));await b.close()})()
