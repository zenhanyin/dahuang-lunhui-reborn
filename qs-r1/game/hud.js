(()=>{
const lab=document.createElement('div')
lab.id='lab'
document.body.append(lab)
lab.innerHTML=`<style>
#lab,#rest{position:fixed;inset:0;z-index:5;pointer-events:none;color:#fff1d1;font:clamp(13px,1.15vw,18px)/1.65 "Microsoft YaHei",sans-serif}
#lab section,#lab footer,#rest span{position:absolute;background:#10332fed;border:1px solid #e7c58678;box-shadow:0 4px 12px #21140833;border-radius:9px;padding:9px 16px}
#lab section{top:16px;left:18px}#lab strong{font:700 21px KaiTi,serif;letter-spacing:3px}
#lab section b{display:none}
#lab footer{bottom:3.5%;left:50%;transform:translateX(-50%);width:max-content;max-width:90vw;text-align:center}
#lab em{color:#ffda90;font-style:normal}#lab button,#lab a{font:inherit;pointer-events:auto;background:none;border:0;padding:0;color:#ffda90;cursor:pointer;text-decoration:underline;text-underline-offset:3px}
#lab section button{margin-left:13px;font-size:13px}#lab small{font-size:12px;color:#dfd7bc}
#rest{z-index:11;background:#081c2244;pointer-events:auto}
#rest span{left:50%;top:43%;transform:translate(-50%,-50%);font-size:18px}
#rest[hidden],#lab footer[hidden],#lab [hidden],#lab:after{display:none!important}
body.study #lab,body.study #street-talk,body.study #soundBar{display:none!important}
</style><section><strong>桑下驿</strong><b></b><button tabindex="-1">H 操作</button></section>
<footer><em>大荒轮回录 2.0　·　穷桑</em>　<small>P0-QS-OPT-01-R1</small><br>
<em>WASD</em> 行走　<em>Shift</em> 跑　<em>空格</em> 跳　<em>E</em> 搭话　<em>P</em> 暂停<br>
<span id="route">从驿站北行右转去市场，南行到井再往西回家。按 H 查看操作。</span>
<div hidden><em>Q</em> 换人　<em>↑ ↓</em> 选句　<em>回车</em> 确认　<em>Esc</em> 告辞<br>
<em>1 / 2</em> 切换视野　<em>V</em> 回望　<em>−</em> 静音　<em>H</em> 收起<br>
<small>请使用电脑键盘　·　刷新后重新开始　·　<a href="https://godotengine.org/license/" target="_blank" rel="noopener">Godot Engine</a>　·　<a id="credits" target="_blank" rel="noopener">制作与授权</a></small></div></footer>`
const rest=document.createElement('div')
rest.id='rest';rest.hidden=true;rest.innerHTML='<span>已暂停　·　按 P 继续</span>'
document.body.append(rest)
const footer=lab.querySelector('footer'),more=footer.querySelector('div')
const credits=lab.querySelector('#credits')
if(location.protocol==='file:')credits.hidden=true
else credits.href='credits.txt'
window.placeName=lab.querySelector('strong')
window.pathLabel=lab.querySelector('b')
window.pickLab=-1
let initial=true
lab.querySelector('button').onclick=()=>{window.pickLab=72;document.querySelector('canvas').focus()}
addEventListener('keydown',e=>{
 if(initial&&!e.repeat&&['KeyW','KeyA','KeyS','KeyD'].includes(e.code)&&rest.hidden){
  initial=false;footer.hidden=true
 }
},true)
window.setLab=(lens,view,hidden,rite,woods,crowd,swap,face,close,paused)=>{
 rest.hidden=!paused
 if(!hidden)initial=false
 footer.hidden=hidden&&!initial
 more.hidden=hidden
 lab.querySelector('#route').hidden=!initial
 document.body.classList.toggle('woods',woods)
}
})()
