import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate {
    var webView: WKWebView!
    let gameURL = "https://helmet-heroes.com"

    override var prefersStatusBarHidden: Bool { return true }
    override var prefersHomeIndicatorAutoHidden: Bool { return true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.userContentController.addUserScript(WKUserScript(source: screenJS(), injectionTime: .atDocumentEnd, forMainFrameOnly: false))
        cfg.userContentController.addUserScript(WKUserScript(source: uiJS(), injectionTime: .atDocumentEnd, forMainFrameOnly: false))
        webView = WKWebView(frame: view.bounds, configuration: cfg)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.navigationDelegate = self
        view.addSubview(webView)
        if let u = URL(string: gameURL) { webView.load(URLRequest(url: u)) }
    }

    func screenJS() -> String {
        var c1 = "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;}"
        c1 += "iframe[src*=facebook],.fb-page,.fb_iframe_widget,footer,.footer,header,nav,.itchio_bar{display:none!important;}"
        c1 += "iframe:not([src*=facebook]){width:100vw!important;height:calc(100vh + 36px)!important;max-width:100vw!important;max-height:none!important;position:fixed!important;top:0!important;left:0!important;border:none!important;z-index:1!important;}"

        var c2 = "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;user-select:none;-webkit-user-select:none;}"
        c2 += ".footer,.itchio_bar,a[href*=itch],button[title*=Fullscreen]{display:none!important;}"
        c2 += "input,textarea{font-size:16px!important;}"
        c2 += "canvas{width:100vw!important;height:100vh!important;max-width:100vw!important;max-height:100vh!important;object-fit:fill!important;position:fixed!important;top:0!important;left:0!important;transform:translate3d(0,0,0);will-change:transform;image-rendering:optimizeSpeed;}"

        var js = "(function(){function fixMain(){var m=document.querySelector('meta[name=viewport]');if(!m){m=document.createElement('meta');m.name='viewport';document.head.appendChild(m);}m.content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover';if(!document.getElementById('hh-css1')){var s=document.createElement('style');s.id='hh-css1';s.textContent='\(c1)';document.head.appendChild(s);}}"
        js += "if(window.self===window.top){fixMain();setInterval(fixMain,1000);return;}"
        js += "function fixCanvas(){var c=document.querySelector('canvas');if(!c){setTimeout(fixCanvas,500);return;}if(!document.getElementById('hh-css2')){var s=document.createElement('style');s.id='hh-css2';s.textContent='\(c2)';document.head.appendChild(s);}}"
        js += "fixCanvas();})();"
        return js
    }

    func uiJS() -> String {
        var css = "#hh-pad{position:fixed;inset:0;pointer-events:none;z-index:999999;font-family:-apple-system,sans-serif;}"
        css += ".hb{pointer-events:auto;position:fixed;background:rgba(18,18,22,0.58);border:2px solid rgba(255,255,255,0.48);color:#fff;font-weight:bold;font-size:12px;display:flex;align-items:center;justify-content:center;border-radius:50%;touch-action:none;text-align:center;line-height:1.1;}"
        css += ".hb:active,.hb.on{background:rgba(255,255,255,0.45);border-color:#fff;transform:scale(0.92);}"
        css += ".dp{pointer-events:auto;position:fixed;width:48px;height:48px;border-radius:14px;background:rgba(18,18,22,0.62);border:2px solid rgba(255,255,255,0.48);color:#fff;font-size:14px;font-weight:bold;display:flex;align-items:center;justify-content:center;touch-action:none;}"
        css += ".dp:active,.dp.on{background:rgba(255,255,255,0.45);transform:scale(0.92);}"
        css += "#joy-b{display:none;pointer-events:auto;position:fixed;left:42px;bottom:56px;width:128px;height:128px;border-radius:50%;background:rgba(18,18,22,0.48);border:2px solid rgba(255,255,255,0.48);touch-action:none;}"
        css += "#joy-k{position:absolute;left:39px;top:39px;width:50px;height:50px;border-radius:50%;background:rgba(255,255,255,0.68);border:2px solid #fff;pointer-events:none;will-change:transform;}"
        css += "#b-cfg,#b-tog,#b-cht{pointer-events:auto;position:fixed;top:10px;height:28px;padding:0 12px;border-radius:14px;background:rgba(18,18,22,0.75);border:1.5px solid rgba(255,255,255,0.55);color:#fff;font-weight:bold;font-size:11px;display:flex;align-items:center;justify-content:center;z-index:1000000;touch-action:none;}"
        css += "#b-cfg{left:calc(50% - 102px);}#b-tog{left:calc(50% - 26px);}#b-cht{left:calc(50% + 42px);}"
        css += "#hh-menu{display:none;pointer-events:auto;position:fixed;top:50%;left:50%;transform:translate(-50%,-50%);width:310px;background:rgba(20,20,24,0.95);border:2px solid rgba(255,255,255,0.3);border-radius:16px;padding:14px;color:#fff;z-index:1000002;font-family:-apple-system,sans-serif;}"
        css += ".mt{text-align:center;font-size:12px;color:#aaa;margin-bottom:10px;}.ms{text-align:center;font-size:12px;margin:6px 0;}.mr{display:flex;gap:8px;margin-bottom:8px;}"
        css += ".mb{flex:1;background:rgba(255,255,255,0.12);border:1.5px solid rgba(255,255,255,0.28);border-radius:18px;padding:8px;color:#fff;font-size:12px;font-weight:600;text-align:center;}.mb:active{background:rgba(255,255,255,0.3);}"
        css += "#hh-cb{display:none;pointer-events:auto;position:fixed;top:46px;left:50%;transform:translateX(-50%);width:300px;height:40px;background:rgba(0,0,0,0.92);border:2px solid #fff;border-radius:20px;padding:0 8px 0 14px;z-index:1000001;align-items:center;gap:6px;}"
        css += "#hh-ci{flex:1;background:transparent;border:none;outline:none;color:#fff;font-size:16px;}#hh-cs{background:#2ecc71;color:#000;font-weight:bold;font-size:12px;border:none;border-radius:14px;padding:6px 12px;}"
        css += ".ed .hb,.ed .dp,.ed #joy-b{border-color:#f1c40f!important;box-shadow:0 0 10px #f1c40f!important;}"

        var js = "(function(){if(window.self===window.top)return;"
        js += "function boot(){var c=document.querySelector('canvas');if(!c){setTimeout(boot,500);return;}if(document.getElementById('hh-pad'))return;"
        js += "var st=document.createElement('style');st.textContent='\(css)';document.head.appendChild(st);"
        js += "function fm(t,x,y){var o={bubbles:true,cancelable:true,view:window,clientX:x,clientY:y,screenX:x,screenY:y,button:0,buttons:t==='mouseup'?0:1};c.dispatchEvent(new MouseEvent(t,o));window.dispatchEvent(new MouseEvent(t,o));}"
        js += "c.addEventListener('touchstart',function(e){if(e.changedTouches.length>0){var x=e.changedTouches[0].clientX,y=e.changedTouches[0].clientY;fm('mousemove',x,y);setTimeout(function(){fm('mousedown',x,y);setTimeout(function(){fm('mouseup',x,y);fm('click',x,y);},40);},40);}},{passive:true});"
        js += "var cfg={md:'dpad',jj:true,jd:true,off:0,pos:{}};"
        js += "function ld(){try{var raw=window.localStorage.getItem('hh_cfg');if(raw){var p2=JSON.parse(raw);if(p2&&p2.md)cfg=p2;}}catch(e){}}"
        js += "function sv(){try{window.localStorage.setItem('hh_cfg',JSON.stringify(cfg));}catch(e){}}"
        js += "ld();"
        js += "function mk(tag,id,cls,txt,pr){var el=document.createElement(tag);if(id)el.id=id;if(cls)el.className=cls;if(txt!==null)el.textContent=txt;if(pr)pr.appendChild(el);return el;}"
        js += "var p=mk('div','hh-pad',null,null,document.body);"
        js += "var btns=["
        js += "{id:'dp-u',cls:'dp',txt:'UP',l:84,b:152,w:48,h:48,k:'w',cd:'KeyW',kc:87},"
        js += "{id:'dp-d',cls:'dp',txt:'DN',l:84,b:52,w:48,h:48,k:'s',cd:'KeyS',kc:83},"
        js += "{id:'dp-l',cls:'dp',txt:'LT',l:34,b:102,w:48,h:48,k:'a',cd:'KeyA',kc:65},"
        js += "{id:'dp-r',cls:'dp',txt:'RT',l:134,b:102,w:48,h:48,k:'d',cd:'KeyD',kc:68},"
        js += "{id:'b-em',cls:'hb',txt:'EMO',r:154,b:222,w:48,h:48,k:'v',cd:'KeyV',kc:86},"
        js += "{id:'b-hp',cls:'hb',txt:'HEAL',r:98,b:222,w:48,h:48,k:',',cd:'Comma',kc:188},"
        js += "{id:'b-pt',cls:'hb',txt:'PET',r:42,b:222,w:48,h:48,k:'.',cd:'Period',kc:190},"
        js += "{id:'b-3',cls:'hb',txt:'B',r:154,b:166,w:48,h:48,k:'b',cd:'KeyB',kc:66},"
        js += "{id:'b-1',cls:'hb',txt:'N',r:98,b:166,w:48,h:48,k:'n',cd:'KeyN',kc:78},"
        js += "{id:'b-2',cls:'hb',txt:'M',r:42,b:166,w:48,h:48,k:'m',cd:'KeyM',kc:77},"
        js += "{id:'b-lt',cls:'hb',txt:'LOOT',r:154,b:110,w:48,h:48,k:'e',cd:'KeyE',kc:69},"
        js += "{id:'b-in',cls:'hb',txt:'TALK',r:98,b:110,w:48,h:48,k:'f',cd:'KeyF',kc:70},"
        js += "{id:'b-sw',cls:'hb',txt:'SWAP',r:42,b:110,w:48,h:48,k:'q',cd:'KeyQ',kc:81},"
        js += "{id:'b-jp',cls:'hb',txt:'JUMP',r:128,b:34,w:62,h:62,k:'w',cd:'KeyW',kc:87},"
        js += "{id:'b-ak',cls:'hb',txt:'ATK',r:42,b:30,w:72,h:72,k:' ',cd:'Space',kc:32}"
        js += "];var ed=false;"
        js += "function key(el,k,cd,kc,tp){var ev=new KeyboardEvent(tp,{key:k,code:cd,keyCode:kc,which:kc,bubbles:true,cancelable:true});el.dispatchEvent(ev);document.dispatchEvent(ev);window.dispatchEvent(ev);}"
js += "function lay(){btns.forEach(function(d){var el=document.getElementById(d.id);if(!el)return;var ps=cfg.pos[d.id];el.style.width=d.w+'px';el.style.height=d.h+'px';if(ps){el.style.left=ps.x+'px';el.style.top=ps.y+'px';el.style.right='auto';el.style.bottom='auto';}else{el.style.top='auto';el.style.bottom=d.b+'px';if(d.l!==undefined){el.style.left=(d.l+cfg.off)+'px';el.style.right='auto';}else{el.style.right=(d.r+cfg.off)+'px';el.style.left='auto';}}if(d.id.indexOf('dp-')===0)el.style.display=(cfg.md==='dpad'?'flex':'none');});var jb=document.getElementById('joy-b');if(jb){jb.style.display=(cfg.md==='joy'?'block':'none');if(!cfg.pos['joy-b']){jb.style.left=(42+cfg.off)+'px';jb.style.bottom='56px';}}}"
js += "function drg(el,id){var sx,sy,ox,oy,on=false;el.addEventListener('touchstart',function(e){if(!ed)return;e.preventDefault();e.stopPropagation();var t=e.changedTouches[0],r=el.getBoundingClientRect();sx=t.clientX;sy=t.clientY;ox=r.left;oy=r.top;on=true;},{passive:false});el.addEventListener('touchmove',function(e){if(!ed||!on)return;e.preventDefault();var t=e.changedTouches[0],nx=ox+(t.clientX-sx),ny=oy+(t.clientY-sy);el.style.left=nx+'px';el.style.top=ny+'px';el.style.right='auto';el.style.bottom='auto';cfg.pos[id]={x:nx,y:ny};},{passive:false});el.addEventListener('touchend',function(){if(on){on=false;sv();}});}"
js += "btns.forEach(function(d){var el=mk('div',d.id,d.cls,d.txt,p);drg(el,d.id);el.addEventListener('touchstart',function(e){if(ed)return;e.preventDefault();el.classList.add('on');c.focus();key(c,d.k,d.cd,d.kc,'keydown');},{passive:false});el.addEventListener('touchend',function(e){if(ed)return;e.preventDefault();el.classList.remove('on');key(c,d.k,d.cd,d.kc,'keyup');},{passive:false});});"
js += "var jb=mk('div','joy-b',null,null,p),jk=mk('div','joy-k',null,null,jb),tid=null,st={w:false,a:false,s:false,d:false};drg(jb,'joy-b');"
js += "function dir(id,on,k,cd,kc){if(st[id]===on)return;st[id]=on;c.focus();key(c,k,cd,kc,on?'keydown':'keyup');}"
js += "function mv(x,y){var r=jb.getBoundingClientRect(),dx=x-(r.left+r.width/2),dy=y-(r.top+r.height/2),d=Math.hypot(dx,dy);if(d>40){dx=(dx/d)40;dy=(dy/d)40;}jk.style.transform='translate3d('+dx+'px,'+dy+'px,0)';dir('a',dx<-14,'a','KeyA',65);dir('d',dx>14,'d','KeyD',68);dir('w',cfg.jj&&dy<-22,'w','KeyW',87);dir('s',cfg.jd&&dy>22,'s','KeyS',83);}"
js += "function stp(){tid=null;jk.style.transform='translate3d(0,0,0)';dir('a',false,'a','KeyA',65);dir('d',false,'d','KeyD',68);dir('w',false,'w','KeyW',87);dir('s',false,'s','KeyS',83);}"
js += "jb.addEventListener('touchstart',function(e){if(ed)return;e.preventDefault();if(tid===null&&e.changedTouches.length>0){var t=e.changedTouches.item(0);tid=t.identifier;mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchmove',function(e){if(ed)return;e.preventDefault();for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchend',function(e){for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)stp();}},{passive:false});"
js += "jb.addEventListener('touchcancel',stp);"
js += "var bcfg=mk('div','b-cfg',null,'UI',document.body);"
js += "var tog=mk('div','b-tog',null,'PAD',document.body);var vis=true;tog.addEventListener('touchstart',function(e){e.preventDefault();vis=!vis;p.style.display=vis?'block':'none';tog.style.opacity=vis?'1':'0.45';},{passive:false});"
js += "var cht=mk('div','b-cht',null,'CHAT',document.body);"
js += "var mn=mk('div','hh-menu',null,null,document.body);mk('div',null,'mt','Custom Mobile UI Controls',mn);"
js += "var r1=mk('div',null,'mr',null,mn),med=mk('div','m-ed','mb','Customize Layout',r1);"
js += "var r2=mk('div',null,'mr',null,mn),mmd=mk('div','m-md','mb','',r2);"
js += "var r3=mk('div',null,'mr',null,mn),mjj=mk('div','m-jj','mb','',r3),mjd=mk('div','m-jd','mb','',r3);"
js += "var ms=mk('div',null,'ms','Side Offset: 0px',mn);"
js += "var r4=mk('div',null,'mr',null,mn),mom=mk('div','m-om','mb','-',r4),mop=mk('div','m-op','mb','+',r4),mrs=mk('div','m-rs','mb','Reset',r4);"
js += "var r5=mk('div',null,'mr',null,mn);r5.style.marginBottom='0';var mcl=mk('div','m-cl','mb','Close Menu',r5);"
js += "function um(){mmd.textContent='Current: '+(cfg.md==='dpad'?'D-PAD':'JOYSTICK')+' (Tap to Change)';mjj.textContent='Joy Jump: '+(cfg.jj?'ON':'OFF');mjd.textContent='Joy Drop: '+(cfg.jd?'ON':'OFF');ms.textContent='Side Offset: '+cfg.off+'px';med.textContent=ed?'Done Moving Buttons':'Customize Layout';}"
js += "bcfg.addEventListener('touchstart',function(e){e.preventDefault();um();mn.style.display=(mn.style.display==='block'?'none':'block');},{passive:false});"
js += "mcl.addEventListener('touchstart',function(e){e.preventDefault();ed=false;p.classList.remove('ed');mn.style.display='none';},{passive:false});"
js += "med.addEventListener('touchstart',function(e){e.preventDefault();ed=!ed;p.classList.toggle('ed',ed);um();if(ed)mn.style.display='none';},{passive:false});"
js += "mmd.addEventListener('touchstart',function(e){e.preventDefault();cfg.md=(cfg.md==='dpad'?'joy':'dpad');sv();lay();um();},{passive:false});"
js += "mjj.addEventListener('touchstart',function(e){e.preventDefault();cfg.jj=!cfg.jj;sv();um();},{passive:false});"
js += "mjd.addEventListener('touchstart',function(e){e.preventDefault();cfg.jd=!cfg.jd;sv();um();},{passive:false});"
js += "mom.addEventListener('touchstart',function(e){e.preventDefault();cfg.off=Math.max(-20,cfg.off-6);cfg.pos={};sv();lay();um();},{passive:false});"
js += "mop.addEventListener('touchstart',function(e){e.preventDefault();cfg.off=Math.min(60,cfg.off+6);cfg.pos={};sv();lay();um();},{passive:false});"
js += "mrs.addEventListener('touchstart',function(e){e.preventDefault();cfg={md:'dpad',jj:true,jd:true,off:0,pos:{}};sv();lay();um();},{passive:false});"
js += "var cb=mk('div','hh-cb',null,null,document.body),ci=mk('input','hh-ci',null,null,cb),cs=mk('button','hh-cs',null,'SEND',cb);ci.type='text';ci.placeholder='Type message...';"
js += "function sendChat(){var txt=ci.value;cb.style.display='none';ci.blur();window.scrollTo(0,0);if(!txt)return;var r=c.getBoundingClientRect(),cx=r.left+r.width0.14,cy=r.top+r.height0.95;fm('mousemove',cx,cy);fm('mousedown',cx,cy);fm('mouseup',cx,cy);fm('click',cx,cy);setTimeout(function(){var gi=Array.from(document.querySelectorAll('input,textarea')).find(function(el){return el.id!=='hh-ci';});if(gi){gi.focus();gi.value=txt;try{document.execCommand('insertText',false,txt);}catch(err){}gi.dispatchEvent(new InputEvent('input',{data:txt,inputType:'insertText',bubbles:true}));setTimeout(function(){key(gi,'Enter','Enter',13,'keydown');key(gi,'Enter','Enter',13,'keyup');c.focus();},80);}else{c.focus();try{document.execCommand('insertText',false,txt);}catch(err){}c.dispatchEvent(new InputEvent('input',{data:txt,inputType:'insertText',bubbles:true}));setTimeout(function(){key(c,'Enter','Enter',13,'keydown');key(c,'Enter','Enter',13,'keyup');},80);}},150);ci.value='';}"
js += "ci.addEventListener('keydown',function(e){if(e.key==='Enter'){e.preventDefault();sendChat();}});"
js += "cs.addEventListener('touchstart',function(e){e.preventDefault();sendChat();},{passive:false});"
js += "ci.addEventListener('blur',function(){window.scrollTo(0,0);});"
js += "cht.addEventListener('touchstart',function(e){e.preventDefault();if(cb.style.display==='flex'){cb.style.display='none';ci.blur();window.scrollTo(0,0);c.focus();}else{cb.style.display='flex';ci.focus();}},{passive:false});"
js += "lay();}setInterval(boot,1000);})();"
return js
}
}
