(()=>{
const root=document.createElement('aside')
root.id='street-talk'
document.body.appendChild(root)
root.innerHTML=`<style>
#street-talk{position:fixed;inset:0;z-index:7;pointer-events:none;color:#fff3d6;--em:clamp(16px,2.72vh,26px);font:400 var(--em)/1.4 "KaiTi","STKaiti","SimSun",serif;letter-spacing:.035em;-webkit-text-stroke:.025em}
#street-talk [hidden]{display:none!important}
#street-talk .float{position:absolute;width:max-content;max-width:80vw;box-sizing:border-box;box-shadow:0 3px 9px #34211255}
#overhear{color:#302b21;background:linear-gradient(110deg,#fff9e5,#fbeac1);border:1px solid #e6bb72;padding:.5em .86em;border-radius:.77em}
#overhear:after{content:"";position:absolute;top:100%;left:var(--tail);transform:translate(-50%,-53%) rotate(45deg);width:.71em;height:.71em;background:#fcedc9;border:solid #e6bb72;border-width:0 1px 1px 0}
#approach,#answers{background:linear-gradient(125deg,#123c34ee,#132e25dc);border:1px solid #cfb88080;color:#ffefd1;border-radius:.55em}
#approach{padding:.32em .7em;font-size:.93em;cursor:pointer;pointer-events:auto;white-space:nowrap}
#street-talk kbd{display:inline-block;border:1px solid #e4ca95;color:#ffdf9c;border-radius:.25em;padding:0 .28em;font:500 .88em/1.22 Georgia,serif;vertical-align:.05em;margin-right:.45em}
#approach small{font:400 .75em "Microsoft YaHei";margin-left:.8em;color:#ffe2a1}
#exchange{position:absolute;inset:0;background:linear-gradient(0deg,#06281ff5 0%,#0e3029dc 10%,#12342999 17%,transparent 25%);text-align:center;text-shadow:0 2px 5px #08180e}
#answers{position:absolute;right:12.4%;bottom:24.5%;padding:.28em .56em;box-shadow:0 .22em .9em #29170633;min-width:15.2em;pointer-events:auto}
#answers button{font:inherit;color:inherit;display:block;position:relative;border:none;width:100%;background:none;padding:.38em .5em .38em 2.25em;text-align:left;cursor:pointer;letter-spacing:inherit}
#answers button:hover{background:#ffffff10;border-radius:.3em}
#answers button[aria-pressed=true]{color:#ffcf6c}
#answers button[aria-pressed=true]:before{content:"";position:absolute;left:.35em;top:50%;width:1.36em;height:1.36em;transform:translateY(-50%);background:radial-gradient(circle,#ffd47a 0 22%,#6c5228 23% 26%,#fac360 27% 31%,transparent 32%),repeating-conic-gradient(from -6deg,#ffd375 0deg 11deg,transparent 12deg 30deg);clip-path:polygon(50% 0,56% 24%,75% 7%,70% 30%,94% 25%,76% 44%,100% 50%,76% 56%,94% 75%,70% 70%,75% 94%,56% 76%,50% 100%,44% 76%,25% 94%,30% 70%,6% 75%,24% 56%,0 50%,24% 44%,6% 25%,30% 30%,25% 6%,44% 24%)}
#exchange header{position:absolute;bottom:5.7%;width:100%;font-size:1.42em}
#exchange strong{display:block;color:#ffd47e;font-size:.86em;letter-spacing:.18em;margin-bottom:.14em}
#exchange .guide{position:absolute;bottom:1.55%;width:100%;color:#eadfc7b8;font:400 .64em "Microsoft YaHei",sans-serif;letter-spacing:.08em}
#street-talk .tag{position:absolute;top:2.3%;left:1.5%;background:#11372edf;padding:.36em .78em;border:1px solid #cbb47c66;border-radius:.55em;letter-spacing:.1em}
body.talking #lab,body.clean #lab nav,body.clean #lab footer,body.clean #lab section b{display:none}
#lab section b{font:400 14px "Microsoft YaHei"}
#lab section{background:#123931eb!important}
#lab strong{font-family:KaiTi,SimSun,serif!important}
@media(max-width:850px){#answers{right:3%;min-width:12em}#exchange header{font-size:1.1em}}
#focus-arc{position:absolute;border-radius:50%;transform:translate(-50%,-56%);border-bottom:3px solid #ffe49b;box-shadow:0 2px 1px #573c23aa}
#overhear:not([data-voice=""]):before{content:attr(data-voice);color:#775128;font-size:.86em;border-right:1px solid #b48c56;margin-right:.5em;padding-right:.5em}
#approach span{color:#fff1cc}
#answers{right:auto;bottom:auto;box-sizing:border-box;min-width:0;width:min(15.4em,39vw);max-height:70vh;overflow-y:auto}
#exchange.sample #answers{width:min(20em,38vw);font-size:.94em}
#answers button{text-wrap:balance;white-space:normal;overflow-wrap:anywhere;line-height:1.38}
#exchange header{box-sizing:border-box;padding:0 3vw;line-height:1.28;font-size:min(1.36em,2.28vw)}
#exchange header div{white-space:pre-line;overflow-wrap:anywhere}
#exchange.sample header{font-size:min(1.24em,2.15vw)}
#exchange.sample{background:linear-gradient(0deg,#06281ffa 0%,#0e3029e8 14%,#1234299e 21%,transparent 29%)}
#exchange header strong{font-weight:500;letter-spacing:.12em}
@media(max-height:610px){#exchange.sample #answers{font-size:2.5vh}#answers button{padding-block:.28em}}
</style><div id="focus-arc" hidden></div>
<div id="overhear" class="float" hidden></div><div id="approach" class="float" hidden><kbd>E</kbd><span></span><small>Q 换人</small></div>
<div id="exchange" hidden><div class="tag">日晷市场</div><div id="answers"></div>
<header><strong></strong><div></div></header><div class="guide">↑ ↓ 选择　 E 确认　 Esc 告辞　 走远结束交谈</div></div>`
const $=s=>root.querySelector(s)
const bubble=$('#overhear'),prompt=$('#approach'),box=$('#exchange'),menu=$('#answers')
function key(k){window.pickLab=k;document.querySelector('canvas').focus()}
prompt.onclick=()=>key(69)
let last={},choices='',slot=null,session=''
const clamp=(x,a,b)=>Math.max(a,Math.min(x,b))
const rect=(x,y,w,h)=>({left:x,top:y,right:x+w,bottom:y+h})
const overlaps=(a,b)=>a.left<b.right&&b.left<a.right&&a.top<b.bottom&&b.top<a.bottom
const position=(node,r)=>{
 node.style.left=Math.round(r.left)+'px'
 node.style.top=Math.round(r.top)+'px'
}
function geometry(m){
 const px=([x,y])=>[x*innerWidth,y*innerHeight]
 const heads=m.anchors.map(px),feet=m.feet.map(px)
 const bodies=feet.map(([x,y],i)=>{
  const [hx,hy]=heads[i],r=Math.max(18,(y-hy)*.36)
  return rect(hx-r,hy-5,2*r,y-hy+13)
 })
 const [x,y]=heads.at(-1),r=(feet[0][1]-heads[0][1])*.32
 const bowl=rect(x-r,y-5,2*r,r*1.62)
 return {heads,feet,bodies,bowl}
}
function arrangeMenu(m,g){
 const id=[m.talker,m.sample,innerWidth,innerHeight].join('/')
 if(id!==session){session=id;slot=null}
 const w=menu.offsetWidth,h=menu.offsetHeight
 // Reserve two lines even during the short answers. A single conversation
 // keeps its chosen corner until a protected subject actually enters it.
 const margin=Math.max(14,innerWidth*.023)
 const x=innerWidth-margin-w
 const y=Math.min(innerHeight*(m.sample ? .718 : .755),$('header').getBoundingClientRect().top-14)-h
 const top=Math.max(12,Math.min(innerHeight*.126,y))
 const places=[rect(x,y,w,h),rect(x,top,w,h),rect(margin,y,w,h),rect(margin,top,w,h)]
 const protect=[g.bodies.at(-1),g.bodies[m.talker]]
 if(m.inPlay)protect.push(g.bowl)
 const free=r=>!protect.some(b=>overlaps(r,b))
 if(slot===null||!free(places[slot])){
  const next=places.findIndex(free)
  if(next>=0)slot=next
  else if(slot===null)slot=0
 }
 position(menu,places[slot])
 menu.dataset.slot=String(slot)
}
function arrangeLabels(m,g){
 const avoid=[...g.bodies,g.bowl]
 const title=document.querySelector('#lab section')
 if(title.offsetWidth)avoid.push(title.getBoundingClientRect())
 for(const e of document.querySelectorAll('#lab nav,#lab footer,#destinations')){
  if(e.offsetWidth)avoid.push(e.getBoundingClientRect())
 }
 function place(el,i,gap){
  const [cx,cy]=g.heads[i],w=el.offsetWidth,h=el.offsetHeight
  const left=clamp(cx-w/2,10,innerWidth-w-10)
  const above=cy-h-gap
  const candidates=[]
  function add(x,y){
   x=clamp(x,10,innerWidth-w-10)
   y=clamp(y,10,innerHeight-h-16)
   const r=rect(x,y,w,h+9)
   candidates.push({r,penalty:avoid.filter(b=>overlaps(r,b)).length*10000+Math.abs(y-above)+Math.abs(x-left)*1.6})
  }
  add(left,above)
  for(const b of avoid){
   add(left,b.top-h-gap)
   add(b.left-w-12,above)
   add(b.right+12,above)
  }
  // In a crowd the target and speaker can have matching screen coordinates.
  // Prefer a second row above both before crossing their portraits.
  const r=candidates.sort((a,b)=>a.penalty-b.penalty)[0].r
  position(el,r)
  el.style.setProperty('--tail',clamp(cx-r.left,20,w-20)+'px')
  avoid.push(rect(r.left-6,r.top-4,w+12,h+16))
 }
 if(!bubble.hidden){
  const title=m.both?m.voice:''
  if(bubble.dataset.voice!==title)bubble.dataset.voice=title
  if(bubble.textContent!==m.bubble)bubble.textContent=m.bubble
  place(bubble,m.speaker,19)
 }
 if(!prompt.hidden){
  const title='与'+m.name+'交谈'
  if($('span').textContent!==title)$('span').textContent=title
  $('small').hidden=!m.both
  place(prompt,m.target,13)
  if(m.both){
   const [x,y]=g.feet[m.target]
   const width=g.bodies[m.target].right-g.bodies[m.target].left
   const arc=$('#focus-arc')
   arc.style.width=width*.93+'px'
   arc.style.height=width*.44+'px'
   arc.style.left=x+'px';arc.style.top=y+'px'
   arc.hidden=false
  }
 }
}
function render(m){
 last=m
 box.hidden=!m.speech
 document.body.classList.toggle('talking',!!m.speech)
 prompt.hidden=m.target==null||m.target<0
 bubble.hidden=!m.bubble
 $('#focus-arc').hidden=true
 if(!m.speech)session=''
 if(!m.anchors)return
 const g=geometry(m)
 if(m.speech){
  box.classList.toggle('sample',m.sample)
  $('header strong').textContent=m.name
  $('header div').textContent=m.speech
  $('.guide').textContent='↑ ↓ 选择　 E 确认　 Esc 告辞　 走远结束交谈'
  const signature=JSON.stringify(m.options)
  if(choices!==signature){
   choices=signature
   menu.replaceChildren(...m.options.map((text,i)=>{
    const b=document.createElement('button')
    b.textContent=text;b.tabIndex=-1
    b.onclick=()=>key(600+i)
    return b
   }))
  }
  for(const [i,b] of [...menu.children].entries())b.setAttribute('aria-pressed',i===m.selected)
  arrangeMenu(m,g)
 }else arrangeLabels(m,g)
}
if(location.search.includes('qa=1'))window.inspectTalk=()=>last.anchors?{...geometry(last),state:last}:null
window.marketSpeech=render
window.addEventListener('resize',()=>render(last))
})()
