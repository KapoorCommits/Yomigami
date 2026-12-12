// SPDX-License-Identifier: AGPL-3.0-or-later
import http from 'node:http';
import {spawn} from 'node:child_process';
import {mkdir,readFile,writeFile,rm} from 'node:fs/promises';
import {createHash,randomBytes,timingSafeEqual} from 'node:crypto';
import {homedir} from 'node:os';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const here=path.dirname(fileURLToPath(import.meta.url));
const port=Number(process.env.YOMIGAMI_REMOTE_PORT||18889);
const state=process.env.YOMIGAMI_REMOTE_STATE||path.join(homedir(),'Library/Application Support/Yomigami Remote Browser');
const executable=process.env.YOMIGAMI_REMOTE_EXECUTABLE||'/Applications/Helium.app/Contents/MacOS/Helium';
await mkdir(state,{recursive:true,mode:0o700});
const lock=path.join(state,'running');
try {await mkdir(lock);} catch {throw new Error('Remote browser is already running, or its running lock needs inspection.');}
const token=randomBytes(32).toString('hex');
const profile=path.join(state,'profile');await mkdir(profile,{recursive:true,mode:0o700});
await rm(path.join(profile,'DevToolsActivePort'),{force:true});
const browser=spawn(executable,[`--user-data-dir=${profile}`,'--remote-debugging-address=127.0.0.1','--remote-debugging-port=0','--no-first-run','--no-default-browser-check',`--window-size=800,950`,'about:blank'],{stdio:'ignore'});
let ws,server,closing=false;const pending=new Map();let seq=0,session;
async function close(){if(closing)return;closing=true;server?.close();ws?.close();browser.kill('SIGTERM');await rm(lock,{recursive:true,force:true});await rm(path.join(state,'connection.json'),{force:true});}
process.on('SIGINT',()=>close().then(()=>process.exit()));process.on('SIGTERM',()=>close().then(()=>process.exit()));
browser.on('error',e=>{console.error('Browser launch failed:',e.code);close().then(()=>process.exit(1));});
browser.on('exit',()=>{if(!closing)close().then(()=>process.exit());});
function call(method,params={},sid=session){return new Promise((resolve,reject)=>{const id=++seq;const timer=setTimeout(()=>{pending.delete(id);reject(new Error('Browser command timed out'));},12000);pending.set(id,{resolve,reject,timer});ws.send(JSON.stringify({id,method,params,...(sid?{sessionId:sid}:{})}));});}
try {
let endpoint;
for(let i=0;i<100;i++){try{const [p,uri]=(await readFile(path.join(profile,'DevToolsActivePort'),'utf8')).trim().split('\n');endpoint=`ws://127.0.0.1:${p}${uri}`;break;}catch{await new Promise(r=>setTimeout(r,100));}}
if(!endpoint)throw new Error('Browser debugging endpoint did not start');
ws=new WebSocket(endpoint);await new Promise((resolve,reject)=>{ws.addEventListener('open',resolve,{once:true});ws.addEventListener('error',reject,{once:true});});
ws.addEventListener('message',e=>{const m=JSON.parse(e.data);const p=pending.get(m.id);if(p){clearTimeout(p.timer);pending.delete(m.id);m.error?p.reject(new Error(m.error.message)):p.resolve(m.result);}});
const {targetId}=await call('Target.createTarget',{url:'about:blank'},null);
async function attach(id){({sessionId:session}=await call('Target.attachToTarget',{targetId:id,flatten:true},null));await call('Page.enable');await call('Emulation.setDeviceMetricsOverride',{width:636,height:700,deviceScaleFactor:2,mobile:false});}
await attach(targetId);
const origin=`http://127.0.0.1:${port}`;
function authorized(req){const supplied=Buffer.from((req.headers.authorization||'').replace(/^Bearer /,''));const expected=Buffer.from(token);return supplied.length===expected.length&&timingSafeEqual(supplied,expected);}
async function body(req){let data='';for await(const part of req){data+=part;if(data.length>16384)throw new Error('Request too large');}return JSON.parse(data);}
let busy=false,frameBusy=false;
server=http.createServer(async(req,res)=>{
 res.setHeader('Cache-Control','no-store');res.setHeader('Referrer-Policy','no-referrer');res.setHeader('X-Content-Type-Options','nosniff');
 res.setHeader('Content-Security-Policy',"default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' blob:; connect-src 'self'; frame-ancestors 'none'");
 if(req.headers.host!==`127.0.0.1:${port}`){res.writeHead(403).end();return;}
 const url=new URL(req.url,origin);
 try{
  if(req.method==='GET'&&['/','/client.js','/style.css'].includes(url.pathname)){const name=url.pathname==='/'?'index.html':url.pathname.slice(1);res.setHeader('Content-Type',name.endsWith('.js')?'text/javascript':name.endsWith('.css')?'text/css':'text/html');res.end(await readFile(path.join(here,name)));return;}
  if(req.method==='GET'&&url.pathname==='/demo'){res.setHeader('Content-Type','text/html');res.end('<!doctype html><meta name="viewport" content="width=device-width"><h1>Yomigami remote browser</h1><p>This page is rendered on your Mac.</p><label>Typing test <input id="test" autocomplete="off"></label><p><a href="https://en.wikipedia.org">Open Wikipedia</a></p>');return;}
  if(!authorized(req)){res.writeHead(401).end();return;}
  if(req.method==='GET'&&url.pathname==='/frame'){
   if(frameBusy){res.writeHead(429).end();return;}frameBusy=true;
   try{const {data}=await call('Page.captureScreenshot',{format:'jpeg',quality:75,fromSurface:true,captureBeyondViewport:false});const bytes=Buffer.from(data,'base64');
     const etag='"'+createHash('sha256').update(bytes).digest('hex')+'"';
     res.setHeader('ETag',etag);
     if(req.headers['if-none-match']===etag){res.writeHead(304).end();return;}
     res.setHeader('Content-Type','image/jpeg');res.end(bytes);}finally{frameBusy=false;}return;
  }
  if(req.method==='GET'&&url.pathname==='/tabs'){const {targetInfos}=await call('Target.getTargets',{},null);res.setHeader('Content-Type','application/json');res.end(JSON.stringify(targetInfos.filter(t=>t.type==='page').map(t=>({id:t.targetId,title:t.title}))));return;}
  if(req.method!=='POST'||url.pathname!=='/action'){res.writeHead(404).end();return;}
  if(req.headers.origin!==origin){res.writeHead(403).end();return;}
  if(busy){res.writeHead(429).end();return;}busy=true;
  try{
   const a=await body(req);
   switch(a.type){
    case 'navigate':{const u=new URL(a.url);if(!['http:','https:'].includes(u.protocol)||u.username||u.password)throw new Error('Use an HTTP or HTTPS address');await call('Page.navigate',{url:u.href});break;}
    case 'tap':{if(!Number.isFinite(a.x)||!Number.isFinite(a.y)||a.x<0||a.x>636||a.y<0||a.y>700)throw new Error('Invalid tap');for(const type of ['mousePressed','mouseReleased'])await call('Input.dispatchMouseEvent',{type,x:a.x,y:a.y,button:'left',clickCount:1});break;}
    case 'text':if(typeof a.text!=='string'||a.text.length>4096)throw new Error('Text too long');await call('Input.insertText',{text:a.text});break;
    case 'key':{const keys={Enter:13,Backspace:8,Tab:9,Escape:27};if(!keys[a.key])throw new Error('Unsupported key');for(const type of ['keyDown','keyUp'])await call('Input.dispatchKeyEvent',{type,key:a.key,code:a.key,windowsVirtualKeyCode:keys[a.key]});break;}
    case 'scroll':if(![-1,1].includes(a.direction))throw new Error('Invalid scroll');await call('Input.dispatchMouseEvent',{type:'mouseWheel',x:318,y:350,deltaX:0,deltaY:a.direction*530});break;
    case 'back':case 'forward':{const h=await call('Page.getNavigationHistory');const entry=h.entries[h.currentIndex+(a.type==='back'?-1:1)];if(entry)await call('Page.navigateToHistoryEntry',{entryId:entry.id});break;}
    case 'reload':await call('Page.reload');break;
    case 'tab':{const {targetInfos}=await call('Target.getTargets',{},null);if(!targetInfos.some(t=>t.targetId===a.id&&t.type==='page'))throw new Error('Tab not found');await attach(a.id);break;}
    default:throw new Error('Unknown action');
   }
   res.setHeader('Content-Type','application/json');res.end('{"ok":true}');
  }finally{busy=false;}
 }catch(e){if(!res.headersSent)res.writeHead(400,{'Content-Type':'application/json'});res.end(JSON.stringify({error:e.message}));}
});
await new Promise((resolve,reject)=>{server.once('error',reject);server.listen(port,'127.0.0.1',resolve);});
await writeFile(path.join(state,'connection.json'),JSON.stringify({url:`${origin}/#${token}`,port,profile,pid:process.pid}),{mode:0o600});
await call('Page.navigate',{url:origin+'/demo'});
console.log(`Remote browser ready on localhost:${port}. Private connection file: ${path.join(state,'connection.json')}`);
}catch(e){console.error(e.message);await close();process.exit(1);}
