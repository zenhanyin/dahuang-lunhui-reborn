(()=>{
const lab=document.createElement('div')
lab.id='lab';document.body.append(lab)
lab.innerHTML=`<style>
#lab,#rest{position:fixed;inset:0;z-index:6;pointer-events:none;color:#faf0d9;font:clamp(14px,1.18vw,20px)/1.7 "Microsoft YaHei",sans-serif}
#lab [hidden],#rest[hidden],body.reading #street-talk{display:none!important}
#lab section,#lab footer,#cue,#rest span{position:absolute;background:#142f2ef2;border:1px solid #d8b7788c;border-radius:7px;box-shadow:0 4px 16px #271b1038}
#lab section{left:1.7vw;top:2.9vh;padding:.26em .85em;font:600 1.24em/1.6 KaiTi,serif;letter-spacing:.13em}
#lab button,#lab footer,#soundBar{pointer-events:auto}
#lab button{background:none;border:none;cursor:pointer;color:#f7d698;font:inherit}
#lab section button{font:normal 13px "Microsoft YaHei";border-left:1px solid #cab28080;margin-left:13px;padding-left:13px}
#lab footer{top:12%;left:1.7vw;padding:1em 1.4em;font-size:.94em;line-height:2.05}
#lab footer small{color:#c9c5b0;font-size:.76em}
#lab em,#lab strong{font-style:normal;color:#fee1a2}
#rest{z-index:32;background:#0e1f22a6;pointer-events:auto}
#rest span,#cue{left:50%;transform:translate(-50%,-50%);padding:.45em 1.1em}
#rest span{top:50%}
#cue{top:92%;white-space:nowrap}
#paper{position:absolute;inset:0}

#woodcut{position:absolute;width:min(57vw,84vh);left:50%;top:34%;transform:translate(-50%,-50%);filter:drop-shadow(0 12px 24px #241e1670)}
#woodcut svg{display:block;width:100%}
#words{position:absolute;bottom:3.4%;left:50%;transform:translateX(-50%);width:min(65vw,830px);padding:.7em 1.65em .66em;background:linear-gradient(114deg,#122e2cf7,#1b3935f2);border:1px solid #d6b5799c;outline:1px solid #19322f82;outline-offset:3px;border-radius:7px;box-shadow:0 8px 31px #131c1c4d}
#voice{color:#f2c57c;font:600 1.24em/1.4 KaiTi,serif;letter-spacing:.14em}
#words p{margin:.1em 0;font:normal 1.3em/1.65 "KaiTi","Microsoft YaHei",serif;letter-spacing:.06em}
#words aside{display:flex;justify-content:space-between;align-items:center;color:#cbcfbc;font-size:.81em}
#words button{letter-spacing:.08em}




body:not(.guide) #soundBar{display:none!important}
body.guide #soundBar{top:3.1vh}

#aside{position:absolute;bottom:7%;left:50%;transform:translateX(-50%);color:#fff5d6;text-align:center;border-radius:7px;padding:.5em 1.4em;background:#132e2cee;font-size:1.08em;white-space:nowrap}
#aside em{margin-right:1.1em}
#hint{margin:.7em 0 0;max-width:20em;color:#fce6b1;border-top:1px solid #bda67680;padding-top:.6em;line-height:1.65}



@media(max-height:530px),(max-width:860px){
 #lab footer{top:16%;max-height:69vh;overflow:auto;line-height:1.62;font-size:12px}
 #lab section{font-size:14px;top:2%;padding:.2em .6em}
 #words{width:78vw;bottom:3%;font-size:12px}
 #words p{line-height:1.35}
 #aside{white-space:normal;font-size:13px;min-width:64vw}
 #woodcut{width:min(55vw,70vh);top:29%}
}

@media(max-height:600px){#words{font-size:13px;bottom:2%}#woodcut{width:min(55vw,74vh);top:32%}}
#lab footer{z-index:2}
body.guide #street-talk,body.guide #words,body.guide #cue,body.guide #aside,body.guide #woodcut{display:none!important}
#cue button+button{margin-left:.7em}
#lab #aside{bottom:15%}
body.whisper #aside{background:transparent;letter-spacing:.22em;text-shadow:0 0 5px #152016;animation:mist 1.22s both}
@keyframes mist{0%,48%{opacity:1}100%{opacity:0}}
</style>
<section><strong>羽部家巷</strong><button type="button">H 操作</button><b hidden></b></section>
<footer hidden><em>穷桑</em><br>WASD 行走　Shift 跑　空格 跳<br>E 搭话或略过　Q 换人　↑ ↓ 选句<br>回车 确认　Esc 收起对话<br>1 / 2 远近　V 回望　P 暂停<br>− 静音　H 收起<br><div id="hint"></div><small>刷新后重新开始</small></footer>
<div id="paper" hidden></div><div id="woodcut" hidden></div>
<div id="aside" hidden><em>阿姊</em>　</div><div id="cue" hidden></div>
<div id="words" hidden><div id="voice"></div><p></p><aside><span></span><button type="button">E　继续　›</button></aside></div>`
const get=q=>lab.querySelector(q)
const rest=document.createElement('div')
rest.id='rest';rest.hidden=true;rest.innerHTML='<span>已暂停　·　P 继续</span>';document.body.append(rest)
window.placeName=get('strong');window.pathLabel=get('b');window.pickLab=-1
function key(k){window.pickLab=k;document.querySelector('canvas').focus()}
get('section button').onclick=()=>key(72);get('#words button').onclick=()=>key(69)
window.setLab=(lens,view,hidden,rite,woods,crowd,swap,face,close,paused)=>{
 document.body.classList.toggle('woods',woods)
 get('section button').textContent=hidden?'H 操作':'H 收起';rest.hidden=!paused;get('footer').hidden=hidden;document.body.classList.toggle('guide',!hidden)
}
const range=n=>Array.from({length:n},(_,i)=>i)
function board(mode){
 const top=mode==='memory'||mode==='kept'?'':`<g stroke="#493122" stroke-width="6" stroke-linejoin="round" stroke-linecap="round" fill="none">
 <path d="M211 83Q272 -12 381 60Q397 82 357 104Q266 149 211 83L148 41L158 81L143 119Z M326 43Q301 79 328 112 M269 71L244 83L264 91 M351 71L355 72 M457 49L445 105 M497 48L487 104"/></g>`
 return `<svg viewBox="0 0 640 320"><defs><linearGradient id="wood" x2=".93" y2=".26"><stop stop-color="#bc824e"/><stop offset=".5" stop-color="#e6b97b"/><stop offset="1" stop-color="#c9975c"/></linearGradient></defs>
 <path fill="#71472e" d="M13 21L627 15L636 294L613 311H23L6 289Z"/>
 ${[0,1].map(i=>`<g transform="translate(0 ${i*142})"><path d="M12 14L623 11L626 145L13 150Z" fill="url(#wood)"/>
 ${range(21).map(j=>`<path d="M17 ${17+j*6}Q165 ${24+j*6+Math.sin(j)*7} 350 ${18+j*6}T622 ${15+j*6}" stroke="#8a582d" opacity=".22" stroke-width="${j%3}" fill="none"/>`).join('')}
 <circle cx="40" cy="81" r="8" fill="#89512e"/><circle cx="599" cy="81" r="8" fill="#89512e"/></g>`).join('')}
 ${top}${mode=='fish'?'':`<g fill="none" stroke="#463023" stroke-width="6" stroke-linecap="round" stroke-linejoin="round">
 <path d="M90 252L181 212L207 217L229 193L291 172L302 196L103 277Z M169 213L155 186L126 181 M166 205L177 183 M128 249L236 207"/>
 ${[367,476].map(x=>`<path transform="translate(${x} 0)" d="M0 276L1 176L81 190L58 212L76 235L0 221"/>`).join('')}</g>`}</svg>`
}
const air=document.createElement("div")
air.id="nearTalk"
air.hidden=true
air.innerHTML='<em></em><span></span>'
lab.append(air)
const css=document.createElement('style')
css.textContent=`
body #lab #nearTalk{position:absolute;box-sizing:border-box;color:#392919;background:linear-gradient(112deg,#fff8e3,#f9ebc6);border:1px solid #d3a365;box-shadow:0 2px 9px #30231047;border-radius:5px;width:max-content;max-width:min(76vw,29em);padding:.52em .91em;font:normal clamp(15px,min(1.54vw,2.79vh),26px)/1.54 KaiTi,"Microsoft YaHei",serif;text-shadow:none;letter-spacing:.035em;transform:translateY(calc(-100% - 16px));z-index:1;pointer-events:none}
body #lab #nearTalk em{color:#874223;border-right:1px solid #c59f67;margin-right:.62em;padding-right:.64em}
#nearTalk:after{content:"";position:absolute;bottom:-.41em;left:var(--point);width:.77em;height:.77em;background:#fbedcf;transform:translateX(-50%) rotate(45deg);border:solid #d3a365;border-width:0 1px 1px 0}
body.guide #lab #nearTalk{visibility:hidden}
`
document.head.append(css)
let anchored
function place(){
 if(!anchored||air.hidden)return
 const r=canvas.getBoundingClientRect()
 const x=r.x+r.width*anchored[0],y=r.y+r.height*anchored[1]
 const w=air.offsetWidth
 const left=Math.max(12,Math.min(innerWidth-w-12,x-w/2))
 air.style.left=left+'px'
 air.style.top=Math.max(air.offsetHeight+22,y)+'px'
 air.style.setProperty('--point',Math.max(15,Math.min(w-15,x-left))+'px')
}
const canvas=document.querySelector('canvas')
addEventListener('resize',()=>requestAnimationFrame(place))
let previous=''
window.playStory=m=>{
 const [speaker,line,art='']=m.line
 const whisper=m.aside==='过去吧。'
 document.body.classList.toggle('whisper',whisper)
 document.body.classList.toggle('reading',!!m.scene)
 document.body.classList.toggle('note',!!art)
 const aside=get('#aside')
 anchored=m.anchor
 air.hidden=!anchored
 if(anchored){
  air.firstChild.textContent=speaker||'阿姊'
  air.lastChild.textContent=line||m.aside
  place()
 }
 aside.hidden=!m.aside||!!anchored
 aside.querySelector('em').textContent=whisper?'':m.aside.startsWith('昨夜')?'少年':'阿姊'
 aside.lastChild.textContent=m.aside
  get('#hint').textContent=(m.back?'V 转回原视角。':'')+(m.woods?'溪两头都有落脚的地方。林子西边，两面蓝鸟旗挨着出林的小路。':m.homeward?'桑下驿在市场西边。沿驿站前的巷子往南走到井边，井西进院，沿石路进黄顶屋找阿姊。':'出屋下石阶，右转穿过院门。去千鸟森，井前左拐朝北走。过桑下驿右转，沿街走到东头的两面蓝鸟旗。鱼摊在市场南边。')
 get('#woodcut').hidden=!art
 if(previous!==art){get('#woodcut').innerHTML=art?board(art):'';previous=art}
 get('#words').hidden=!line||!!anchored
 get('#voice').textContent=speaker||''
 get('#words p').textContent=line||''
 get('#words span').textContent='Esc　收起'
 get('#words button').textContent=art?'E　放下':'E　略过'
 const cue=get('#cue')
 cue.hidden=!m.prompt
 cue.replaceChildren()
 for(const [code,text] of [[69,m.prompt],[81,m.alt]]){
  if(!text) continue
  const btn=document.createElement('button')
  btn.type='button';btn.textContent=String.fromCharCode(code)+'　'+text;btn.onclick=()=>key(code)
  cue.append(btn)
 }
}
})()
