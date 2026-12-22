(()=>{
const root=document.createElement('div')
root.id='lab'
document.body.appendChild(root)
const options=['1  12 米','2  9 米','V  回望','O  总览','M  春祭','C  街市']
root.innerHTML=`<style>
#lab{position:fixed;inset:0;z-index:5;pointer-events:none;font:14px "Microsoft YaHei",sans-serif;color:#fff3d4}
#lab section,#lab footer,#lab nav{display:flex;align-items:center;gap:9px;position:absolute;padding:7px 10px;background:#172e2cf0;border:1px solid #fff3c044;box-shadow:0 3px 8px #41230933;border-radius:9px}
#lab section{top:17px;left:20px;padding:11px 16px}
#lab strong{font:700 22px 'SimSun',serif;letter-spacing:3px}
#lab b{color:#f5ce85;font-weight:600}#lab footer{bottom:17px;left:50%;transform:translateX(-50%);gap:15px;white-space:nowrap;padding:11px 19px}
#lab nav{right:20px;top:17px;gap:3px}
#lab button{background:none;color:inherit;font:inherit;cursor:pointer;pointer-events:auto;padding:6px 10px;border:0;border-radius:6px;white-space:pre}
#lab button:hover{background:#335d54}#lab button.on{color:#193737;background:#ffda90}
@media(max-width:1080px){#lab{zoom:.75}}
</style>
<section><strong>日晷市街</strong><b>沿街至市场东口</b></section>
<nav>${options.map(s=>'<button tabindex="-1">'+s+'</button>').join('')}</nav>
<footer>${['WASD 移动','Shift 跑','空格 跳','0 俯览','T 登台','B 归驿','P 暂停','R 复位','H 隐藏'].map(s=>'<span><b>'+s.split(' ')[0]+'</b> '+s.split(' ')[1]+'</span>').join('')}</footer>`
window.pickLab=-1
let keys=[...root.querySelectorAll('button')]
keys.forEach((b,i)=>b.onclick=()=>{window.pickLab=options[i].charCodeAt(0);document.querySelector('canvas').focus()})
window.pathLabel=root.querySelector("section b")
window.setLab=(lens,view,hidden,rite,woods,crowd)=>{keys[5].textContent="C  "+["空场","街市 18","集会 18"][crowd];root.querySelector("strong").textContent=woods?"千鸟森":"日晷市街";root.style.display=hidden?'none':'block';keys.forEach((b,i)=>b.classList.toggle('on',[!lens&&view!==2,lens&&view!==2,view===1,view===2,rite,crowd>0][i]))}
})()
