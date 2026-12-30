(()=>{
const style=document.createElement('style')
style.textContent=`
body #street-talk #overhear,body #street-talk #approach{
 position:absolute;left:50%;transform:translateX(-50%);width:max-content;max-width:96vw;box-sizing:border-box;text-align:center;
 border:0;box-shadow:none;letter-spacing:.04em;border-radius:0;color:#fff3da;
 background:linear-gradient(90deg,transparent,#102925da 14%,#102421e8 50%,#102925da 86%,transparent);
 text-shadow:0 1px 2px #18201d;font:normal clamp(15px,min(1.62vw,3.12vh),29px)/1.5 var(--qs-text);
 padding:.35em 2.65em;bottom:4.2vh}
body #street-talk #overhear{bottom:calc(4.2vh + clamp(36px,6.7vh,72px))}
body #street-talk #overhear:before,body #street-talk #overhear:after{display:none}
#overhear em{font:inherit;color:#f6d694;font-size:.92em;white-space:nowrap;padding-right:.74em;margin-right:.74em;border-right:1px solid #e8ca8f96}
body #street-talk #approach,body #lab #cue{bottom:3vh;font:normal clamp(14px,min(1.35vw,2.5vh),23px)/1.5 var(--qs-text);padding:.36em 2.25em}
body #street-talk #approach small{font-size:.87em}
#speaker-tip{position:absolute;left:0;top:0;width:clamp(13px,2.15vh,24px);height:clamp(9px,1.55vh,17px);will-change:transform;pointer-events:none;
 background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 11'%3E%3Cpath d='M1 1L8 2.6 15 1 8 10Z' fill='%23ffe3a5' stroke='%233b2413' stroke-linejoin='round' stroke-width='1.45'/%3E%3C/svg%3E") center/contain no-repeat}
body:not(.whisper):has(#approach:not([hidden])) #lab #aside:has(+ #cue[hidden]){bottom:calc(4.2vh + clamp(36px,6.7vh,72px));padding:.3em 1.5em;font-size:clamp(14px,2.75vh,25px)}
body.guide #lab{display:block!important}
body #street-talk #overhear{line-height:1.45;text-wrap:balance}
body.guide #street-talk,body:has(#rest:not([hidden])) #speaker-tip{display:none!important}
body #lab #words{padding-top:5.8vh}
body #lab #words p,body #exchange header div{text-wrap:balance}
@media(max-height:520px),(max-width:760px){
 body #street-talk #overhear{padding:.38em 1.35em;font-size:14px}
 body #street-talk #approach,body #lab #cue{font-size:13px;padding:.3em 1.5em}
 body #lab #words,body #exchange header{font-size:clamp(14px,3.55vh,18px);padding-inline:2%;bottom:0}
 body #exchange header{bottom:7.25vh}
 body #street-talk #exchange .guide{font-size:11px}
 body #street-talk #answers{font-size:13px;max-height:61vh}
}

/* One fixed listening line. Keep actions in a separate, reserved corner. */
body #street-talk #overhear{
 bottom:2.2vh;max-width:59vw;font-size:clamp(14px,min(1.57vw,2.92vh),29px);
 padding:.27em 1.8em;line-height:1.4;pointer-events:none}
body #street-talk #approach, body #lab #cue{
 left:auto;right:max(1.2vw,calc(50vw - 88vh));bottom:2.2vh;top:auto;transform:none;
 padding:.35em 1.15em;max-width:19vw;white-space:normal;box-sizing:border-box;
 /* Keep the original five-stop paint shared with the listening line. */}
body #street-talk #approach small:not([hidden]){white-space:nowrap}
body #lab #cue button{white-space:nowrap}
body #lab #cue{max-width:unset}
body #lab #cue.family{left:50%;right:auto;transform:translateX(-50%);bottom:3vh;padding-inline:2em}
body:has(#cue.family:not([hidden])) #street-talk #overhear{bottom:calc(4.6vh + clamp(34px,6.7vh,72px));max-width:92vw}
body:has(#rest:not([hidden])) #street-talk,body:has(#rest:not([hidden])) #lab{visibility:hidden}
@media(max-height:520px),(max-width:760px){
 body #street-talk #overhear{padding:.26em 1em;font-size:14px;max-width:55vw}
 body #street-talk #approach,body #lab #cue{font-size:13px;padding:.35em .72em}
 body #street-talk #approach{white-space:nowrap;max-width:20vw} body #street-talk #approach small:not([hidden]){display:block;margin:0}
 body #street-talk #answers button{min-height:2.12em}
}
`
document.body.append(style)
})()
