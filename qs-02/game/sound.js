(function (encoded) {
  // One persistent mix for both Godot areas. All recordings are inside the PCK.
  const test = new URLSearchParams(location.search).get('qa')==='1'
  const bar=document.createElement('div')
  bar.id='soundBar'
  bar.innerHTML=`<style>
  #soundBar{position:fixed;top:clamp(61px,9.6vh,92px);right:1.5%;display:flex;gap:4px;align-items:center;z-index:6;color:#fff1ce;font:clamp(12px,1.05vw,16px) "Microsoft YaHei",sans-serif}
  #soundBar button,#soundBar span{color:inherit;background:#12342be8;font:inherit;border:1px solid #d3ae705e;border-radius:6px;padding:.4em .72em}
  #soundBar button{cursor:pointer}#soundBar button:hover{background:#306354}
  #soundBar button[aria-pressed=false]{color:#dbcfad;text-decoration:line-through;background:#192925d9}
  #soundBar button[data-id=ring]{color:#ffd98f}
  body.talking #soundBar,#soundBar [hidden]{display:none}
  @media(max-width:800px){body:not(.clean) #soundBar{top:115px}#soundBar{max-width:90%;flex-wrap:wrap;justify-content:flex-end}}
  </style><span>按键或点击启声</span>`
  document.body.appendChild(bar)
  let ctx,master,music,amb,fx,started=false,ready=false,paused=false,ring=false
  let state=[0,0,0,0,false,false,false],lastChime=-99,lastStep=-99,sleepTimer,latestStep
  const enabled={all:true,music:true,amb:true,fx:true}, buttons={}, gains={}, buf={}, hist=[], counts={}
  const loops=['market','forest','crowd','brook','wind']
  const tip=bar.querySelector('span')
  const now=()=>ctx?.currentTime||0
  const status={enabled,counts,hist,levels:{},starts:0}
  if(test)window.mixCheck=status
  function draw(){
    tip.hidden=started && ready && !paused
    tip.textContent=paused?'暂停':started?'声音载入中':'按键或点击启声'
    for(const id in enabled)buttons[id].setAttribute('aria-pressed',enabled[id])
    buttons.all.textContent=!started?'静音试玩':enabled.all?'有声':'已静音'
    buttons.ring.hidden=!ring || paused
  }
  function ramp(g,v,t=.035){g.gain.setTargetAtTime(v,now(),t)}
  function bus(parent){
    const node=ctx.createGain()
    node.gain.value=0
    node.connect(parent)
    return node
  }
  function mix(){
    if(!ready || !status.starts)return
    const [edge,river,breeze,city,talk,,,theme=1]=state
    const blend=edge*edge*(3-2*edge)
    const duck=talk ? .49 : 1
    const levels={
      market:.39*Math.cos(blend*Math.PI/2)*duck,forest:.39*Math.sin(blend*Math.PI/2)*duck*theme,
      crowd:.0984*city*(talk ? .54 : 1),brook:.31*river,wind:.205*breeze
    }
    for(const id of loops){
      const v=levels[id]<.0001?0:levels[id]
      if(status.levels[id]!==v)ramp(gains[id],v,id==='market'||id==='forest'?(talk ? .14 : .65):.42)
      status.levels[id]=v
    }
    ramp(master,enabled.all&&!paused&&started&&!document.hidden ? .93 : 0,.016)
    ramp(music,enabled.music?1:0,.045)
    ramp(amb,enabled.amb?1:0)
    ramp(fx,enabled.fx?1:0)
  }
  function transport(){
    clearTimeout(sleepTimer)
    const inactive=paused||document.hidden
    if(ctx && started){
      if(inactive)sleepTimer=setTimeout(()=>{if(paused||document.hidden)ctx.suspend()},145)
      else {
        if(ctx.state!=='running')ctx.resume().catch(fail)
        if(ready && !status.starts)playBeds()
      }
    }
    mix();draw()
  }
  function fail(err){
    console.error('Audio',err)
    tip.hidden=false;tip.textContent='声音未就绪，可静音继续'
  }
  function start(){
    if(!ctx||started)return
    started=true
    transport()
  }
  const hotkeys={Minus:'all',Equal:'music',BracketLeft:'amb',BracketRight:'fx'}
  function toggle(id){
    if(id==='ring'){start();window.pickLab=59;return}
    enabled[id]=!enabled[id]
    start();mix();draw()
  }
  for(const [id,label,key] of [['ring','试敲磬',';'],['all','静音试玩','-'],['music','乐','='],['amb','景','['],['fx','效',']']]){
    const b=document.createElement('button')
    b.tabIndex=-1;b.dataset.id=id;b.textContent=label
    b.title=({all:'总开关',music:'背景音乐',amb:'环境声',fx:'动作及交互声',ring:'仅在观象台边试敲'})[id]+'  '+key
    b.onclick=()=>{toggle(id);document.querySelector('canvas').focus()}
    bar.append(b);buttons[id]=b
  }
  buttons.music.textContent='音乐';buttons.amb.textContent='环境';buttons.fx.textContent='音效'
  draw()
  addEventListener('pointerdown',e=>{if(!e.target.closest('#soundBar button'))start()},true)
  addEventListener('keydown',e=>{
    if(e.repeat||e.altKey||e.ctrlKey||e.metaKey)return
    if(hotkeys[e.code])toggle(hotkeys[e.code])
    else start()
  },true)
  document.addEventListener('visibilitychange',transport)
  const level={
    white0:.139,white1:.139,tail0:.109,tail1:.109,finch0:.143,finch1:.143,young:.158,
    flap0:.49,flap1:.64,settle:.21,tap:.14,grass0:.26,grass1:.27,bark:.34,leaf:.33,
    lift:.29,land:.48,heavy:.57,sort:.63,take:.63,pass:.61,place:.71,open:.155,pick:.24,ok:.225,chime:.59}
  function one(id,volume=1,pan=0){
    const natural=/^(white|tail|finch|young)/.test(id)
    if(!ready||!status.starts||!started||paused||document.hidden||!enabled.all||!(natural?enabled.amb:enabled.fx)||!buf[id])return
    const t=now()
    if(id==='chime'){
      if(!ring||t-lastChime<buf.chime.duration)return
      lastChime=t
    }
    const step=/^(wood|stone|earth|leaf|bark)/.test(id)
    if(step && t-lastStep<.118)return
    if(step)lastStep=t
    const source=ctx.createBufferSource(),g=ctx.createGain()
    source.buffer=buf[id]
    g.gain.value=(level[id]??.34)*volume
    if(pan){
      const p=ctx.createStereoPanner();p.pan.value=pan
      source.connect(p).connect(g)
    }else source.connect(g)
    g.connect(natural?amb:fx)
    source.onended=()=>{source.disconnect();g.disconnect()}
    source.start()
    if(step){if(latestStep)ramp(latestStep,0,.012);latestStep=g}
    if(test){
      counts[id]=(counts[id]||0)+1
      hist.push([+t.toFixed(3),id,+g.gain.value.toFixed(4),+pan.toFixed(3)])
      if(hist.length>600)hist.shift()
    }
  }
  window.soundscape={
    one,
    quiet(){if(latestStep){ramp(latestStep,0,.012);latestStep=null}},
    update(edge,river,breeze,city,talk,freeze,near,theme){
      state=[edge,river,breeze,city,talk,freeze,near,theme]
      if(test)status.state=state
      if(freeze!==paused||near!==ring){
        paused=freeze;ring=near;transport()
      }else mix()
    }
  }
  async function load(){
    ctx=new AudioContext({latencyHint:'interactive'})
    master=bus(ctx.destination)
    music=bus(master);amb=bus(master);fx=bus(master)
    for(const id of Object.keys(encoded)){
      const bytes=Uint8Array.fromBase64?Uint8Array.fromBase64(encoded[id]):Uint8Array.from(atob(encoded[id]),c=>c.charCodeAt(0))
      buf[id]=await ctx.decodeAudioData(bytes.buffer)
      // Smooth only the encoder boundary, after decoding at the device's sample rate.
      if(loops.includes(id)){
        const b=buf[id],n=Math.round(b.sampleRate*.0015)
        for(let j=0;j<b.numberOfChannels;j++){
          const a=b.getChannelData(j),last=a.length-1,d=(a[0]-a[last])*.5
          for(let i=0;i<n;i++){
            const fix=d*(1-i/n)**2
            a[i]-=fix;a[last-i]+=fix
          }
        }
      }
      delete encoded[id]
    }
    ready=true;transport()
  }
  function playBeds(){
    for(const id of loops){
      const s=ctx.createBufferSource()
      s.buffer=buf[id];s.loop=true
      gains[id]=bus(id==='market'||id==='forest'?music:amb)
      s.connect(gains[id]);s.start()
      status.starts++
    }
    if(test){
      status.read=()=>({time:now(),state:ctx.state,channels:[master,music,amb,fx].map(g=>g.gain.value),
        levels:loops.map(id=>gains[id].gain.value),duration:loops.map(id=>buf[id].duration),n:Object.keys(buf).length})
    }
  }
  load().catch(fail)
})

