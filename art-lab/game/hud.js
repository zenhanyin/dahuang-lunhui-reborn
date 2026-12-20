(()=>{
const pane=document.createElement('div');
document.body.appendChild(pane);
pane.id='lab';
pane.innerHTML=`<style>
#lab{font:14px "Microsoft YaHei",sans-serif;color:#fff5d9;position:fixed;inset:0;pointer-events:none;z-index:4}
#lab aside,#lab footer,#lab nav{position:absolute;display:flex;align-items:center;gap:6px;background:#152b2bea;border:1px solid #fff2c43d;border-radius:9px;padding:7px 11px;box-shadow:0 3px 8px #351b1029}
#lab aside{top:18px;left:20px;gap:13px;padding:11px 17px}#lab strong{font:700 21px 'SimSun',serif;letter-spacing:4px}
#lab i{font-style:normal;color:#ffd484;font-size:12px;letter-spacing:1px}
#lab nav{top:18px;right:20px}#lab footer{bottom:18px;left:50%;transform:translateX(-50%);white-space:nowrap;gap:17px;padding:10px 19px}
#lab b{color:#f4cb82;margin-right:4px}#lab button{pointer-events:auto;cursor:pointer;color:inherit;background:none;border:none;border-radius:5px;font:inherit;padding:6px 10px}
#lab button:hover{background:#39615b}#lab button.on{color:#182e2d;background:#ffdb90;font-weight:700}
#lab em{height:18px;width:1px;background:#fff4;margin:0 5px}
@media(max-width:950px){#lab{zoom:.76}}
</style>
<aside><strong>桑下驿</strong><i>穷桑　/　ART 01</i></aside>
<nav><i>视野</i>${['17.5 m','12 m','9 m','7 m','A','A+B','A+C','A+B+C'].map((s,i)=>(i===4?'<em></em><i>风格</i>':'')+'<button tabindex="-1">'+s+'</button>').join('')}</nav>
<footer>${['WASD 移动','Shift 跑','空格 试跳','1–4 视野','5–8 风格','T 巡游','R 复位','H 隐藏'].map(s=>'<span><b>'+s.split(' ')[0]+'</b>'+s.split(' ')[1]+'</span>').join('')}</footer>`;
const keys=[...pane.querySelectorAll('button')];
keys.forEach((b,i)=>b.onclick=()=>{window.pickLab=i;document.querySelector('canvas').focus()});
window.pickLab=-1;
window.setLab=(lens,style,hidden)=>{pane.style.display=hidden?'none':'block';keys.forEach((b,i)=>b.classList.toggle('on',i===lens||i===style+4))};
})()
