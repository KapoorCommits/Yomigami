const $=s=>document.querySelector(s);const status=$('#status');
let token=location.hash.slice(1)||sessionStorage.getItem('yomigami-remote-token');
if(token){sessionStorage.setItem('yomigami-remote-token',token);history.replaceState(null,'',location.pathname);}
const headers={Authorization:'Bearer '+token};let pending=Promise.resolve(),frameURL,fetching=false,stopped=false;
async function api(route,options={}){const r=await fetch(route,{...options,headers:{...headers,...options.headers},cache:'no-store'});if(!r.ok&&r.status!==304)throw new Error(r.status===401?'Connection expired. Reopen Remote browser.':'Connection problem. Check Mac and Wi-Fi.');return r;}
function action(a){pending=pending.catch(()=>{}).then(async()=>{status.textContent='Working…';await api('/action',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(a)});status.textContent='Connected';requestFrame();}).catch(e=>status.textContent=e.message);return pending;}
let etag='',timer,activeUntil=0,again=false;
function requestFrame(){
  activeUntil=Date.now()+1700;
  if(fetching){again=true;return;}
  clearTimeout(timer);timer=setTimeout(frame,35);
}
async function frame(){
  if(fetching||stopped||document.hidden)return;
  fetching=true;
  try{
    const r=await api('/frame',{headers:etag?{'If-None-Match':etag}:{}});
    if(r.status!==304){
      const next=URL.createObjectURL(await r.blob());
      const image=new Image();image.src=next;
      try{await image.decode();}catch(e){URL.revokeObjectURL(next);throw e;}
      $('#screen').src=next;
      if(frameURL)URL.revokeObjectURL(frameURL);
      frameURL=next;etag=r.headers.get('ETag')||'';
    }
    if(status.textContent!=='Connected')status.textContent='Connected';
  }catch(e){status.textContent=e.message;}
  finally{
    fetching=false;clearTimeout(timer);
    if(!stopped&&!document.hidden)timer=setTimeout(frame,again?20:Date.now()<activeUntil?180:1500);
    again=false;
  }
}
document.addEventListener('visibilitychange',()=>{if(!document.hidden)requestFrame();});
requestFrame();
$('#screen').onclick=e=>{const r=e.target.getBoundingClientRect();action({type:'tap',x:(e.clientX-r.left)*636/r.width,y:(e.clientY-r.top)*700/r.height});};
$('#navigate').onsubmit=e=>{e.preventDefault();let url=$('#address').value.trim();if(!url)return;if(!/^https?:\/\//i.test(url))url=/\s/.test(url)||!url.includes('.')?'https://duckduckgo.com/?q='+encodeURIComponent(url):'https://'+url;action({type:'navigate',url});$('#address').blur();};
$('#typing').onsubmit=e=>{e.preventDefault();const text=$('#text').value;if(text){action({type:'text',text});$('#text').value='';}};
$('#show').onclick=()=>{$('#text').type=$('#text').type==='password'?'text':'password';$('#show').textContent=$('#text').type==='password'?'Show':'Hide';};
document.querySelectorAll('[data-action]').forEach(b=>b.onclick=()=>action({type:b.dataset.action}));
document.querySelectorAll('[data-scroll]').forEach(b=>b.onclick=()=>action({type:'scroll',direction:Number(b.dataset.scroll)}));
document.querySelectorAll('[data-key]').forEach(b=>b.onclick=()=>action({type:'key',key:b.dataset.key}));
$('#tabs').onclick=async()=>{try{const list=await(await api('/tabs')).json();const select=$('#tablist');select.replaceChildren(new Option('Choose a tab',''),...list.map(t=>new Option(t.title||'Untitled',t.id)));select.hidden=false;}catch(e){status.textContent=e.message;}};
$('#tablist').onchange=e=>{if(e.target.value)action({type:'tab',id:e.target.value});e.target.hidden=true;};
window.addEventListener('pagehide',()=>{stopped=true;});window.addEventListener('pageshow',()=>{stopped=false;requestFrame();});
