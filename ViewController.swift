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
        cfg.userContentController.addUserScript(WKUserScript(source: buildJS(), injectionTime: .atDocumentEnd, forMainFrameOnly: false))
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

    func buildJS() -> String {
        var c1 = "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;}"
        c1 += "iframe[src*=facebook],.fb-page,.fb_iframe_widget,footer,.footer,header,nav,.itchio_bar{display:none!important;}"
        c1 += "iframe:not([src*=facebook]){width:100vw!important;height:calc(100vh + 36px)!important;max-width:100vw!important;max-height:none!important;position:fixed!important;top:0!important;left:0!important;border:none!important;z-index:1!important;}"

        var c2 = "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;user-select:none;-webkit-user-select:none;}"
        c2 += ".footer,.itchio_bar,a[href*=itch],button[title*=Fullscreen]{display:none!important;}"
        c2 += "input,textarea{font-size:16px!important;}"
        c2 += "canvas{width:100vw!important;height:100vh!important;max-width:100vw!important;max-height:100vh!important;object-fit:fill!important;position:fixed!important;top:0!important;left:0!important;transform:translate3d(0,0,0);will-change:transform;image-rendering:optimizeSpeed;}"
        c2 += "#hh-pad{position:fixed;inset:0;pointer-events:none;z-index:999998;font-family:-apple-system,sans-serif;}"
        c2 += ".hh-btn{pointer-events:auto;position:fixed;border-radius:50%;background:rgba(18,18,22,0.58);border:2px solid rgba(255,255,255,0.45);color:#fff;font-weight:700;display:flex;flex-direction:column;align-items:center;justify-content:center;touch-action:none;box-shadow:0 2px 8px rgba(0,0,0,0.45);}"
        c2 += ".hh-btn:active,.hh-btn.on{background:rgba(255,255,255,0.42);border-color:#fff;transform:scale(0.93);}"
        c2 += ".hh-btn span{font-size:9px;font-weight:600;opacity:0.9;margin-top:1px;line-height:1;}"
        c2 += ".dp-k{pointer-events:auto;position:fixed;width:48px;height:48px;border-radius:14px;background:rgba(18,18,22,0.62);border:2px solid rgba(255,255,255,0.45);color:#fff;font-size:16px;display:flex;align-items:center;justify-content:center;touch-action:none;}"
        c2 += ".dp-k:active,.dp-k.on{background:rgba(255,255,255,0.45);transform:scale(0.93);}"
        c2 += "#joy-b{display:none;pointer-events:auto;position:fixed;left:42px;bottom:56px;width:130px;height:130px;border-radius:50%;background:rgba(18,18,22,0.48);border:2px solid rgba(255,255,255,0.45);touch-action:none;}"
        c2 += "#joy-k{position:absolute;left:40px;top:40px;width:50px;height:50px;border-radius:50%;background:rgba(255,255,255,0.7);border:2px solid #fff;pointer-events:none;will-change:transform;}"
        c2 += "#hh-top{pointer-events:none;position:fixed;top:10px;left:50%;transform:translateX(-50%);display:flex;gap:8px;z-index:1000000;}"
        c2 += ".t-btn{pointer-events:auto;height:28px;padding:0 12px;border-radius:14px;background:rgba(18,18,22,0.75);border:1.5px solid rgba(255,255,255,0.5);color:#fff;font-weight:700;font-size:11px;display:flex;align-items:center;justify-content:center;touch-action:none;}"
        c2 += "#hh-menu{display:none;pointer-events:auto;position:fixed;top:50%;left:50%;transform:translate(-50%,-50%);width:320px;background:rgba(22,22,26,0.95);border:2px solid rgba(255,255,255,0.28);border-radius:16px;padding:14px;color:#fff;z-index:1000002;box-shadow:0 10px 30px rgba(0,0,0,0.8);font-family:-apple-system,sans-serif;}"
        c2 += ".m-ttl{text-align:center;font-size:12px;color:#aaa;margin-bottom:10px;}"
        c2 += ".m-sub{text-align:center;font-size:12px;margin:6px 0;}"
        c2 += ".m-row{display:flex;gap:8px;margin-bottom:8px;}"
        c2 += ".m-row-end{display:flex;gap:8px;margin-top:8px;margin-bottom:0;}"
        c2 += ".m-btn{flex:1;background:rgba(255,255,255,0.1);border:1.5px solid rgba(255,255,255,0.25);border-radius:20px;padding:8px 10px;color:#fff;font-size:12px;font-weight:600;text-align:center;}"
        c2 += ".m-btn:active{background:rgba(255,255,255,0.28);}"
        c2 += ".m-cls{background:rgba(255,255,255,0.22);}"
        c2 += "#hh-cb{display:none;pointer-events:auto;position:fixed;top:46px;left:50%;transform:translateX(-50%);width:300px;height:40px;background:rgba(18,18,22,0.95);border:2px solid #fff;border-radius:20px;padding:0 8px 0 14px;z-index:1000001;align-items:center;gap:6px;}"
        c2 += "#hh-ci{flex:1;background:transparent;border:none;outline:none;color:#fff;font-size:16px;}"
        c2 += "#hh-cs{background:#2ecc71;color:#000;font-weight:bold;font-size:12px;border:none;border-radius:14px;padding:6px 12px;}"
        c2 += ".edit-mode .hh-btn,.edit-mode .dp-k,.edit-mode #joy-b{border-color:#f1c40f!important;box-shadow:0 0 10px #f1c40f!important;}"

        var js = "(function(){function fixMain(){var m=document.querySelector('meta[name=viewport]');if(!m){m=document.createElement('meta');m.name='viewport';document.head.appendChild(m);}m.content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover';if(!document.getElementById('hh-css1')){var s=document.createElement('style');s.id='hh-css1';s.textContent='\(c1)';document.head.appendChild(s);}}"
        js += "if(window.self===window.top){fixMain();setInterval(fixMain,1000);return;}"
        js += "function startPad(){var c=document.querySelector('canvas');if(!c){setTimeout(startPad,500);return;}if(document.getElementById('hh-pad'))return;"
        js += "var s=document.createElement('style');s.textContent='\(c2)';document.head.appendChild(s);"
        js += "function fm(t,x,y){var o={bubbles:true,cancelable:true,view:window,clientX:x,clientY:y,screenX:x,screenY:y,button:0,buttons:t==='mouseup'?0:1};c.dispatchEvent(new MouseEvent(t,o));window.dispatchEvent(new MouseEvent(t,o));}"
        js += "c.addEventListener('touchstart',function(e){if(e.changedTouches.length>0){var x=e.changedTouches[0].clientX,y=e.changedTouches[0].clientY;fm('mousemove',x,y);setTimeout(function(){fm('mousedown',x,y);setTimeout(function(){fm('mouseup',x,y);fm('click',x,y);},40);},40);}},{passive:true});"
        js += "var cfg=JSON.parse(localStorage.getItem('hh_cfg')||'{\"mode\":\"dpad\",\"jj\":true,\"jd\":true,\"off\":0,\"pos\":{}}');"
        js += "function saveCfg(){localStorage.setItem('hh_cfg',JSON.stringify(cfg));}"
        js += "var p=document.createElement('div');p.id='hh-pad';document.body.appendChild(p);"
        js += "var defs=["
        js += "{id:'dp-u',cls:'dp-k',txt:'▲',l:84,b:152,w:48,h:48,k:'w',cd:'KeyW',kc:87},"
        js += "{id:'dp-d',cls:'dp-k',txt:'▼',l:84,b:52,w:48,h:48,k:'s',cd:'KeyS',kc:83},"
        js += "{id:'dp-l',cls:'dp-k',txt:'◀',l:34,b:102,w:48,h:48,k:'a',cd:'KeyA',kc:65},"
        js += "{id:'dp-r',cls:'dp-k',txt:'▶',l:134,b:102,w:48,h:48,k:'d',cd:'KeyD',kc:68},"
        js += "{id:'b-em',cls:'hh-btn',txt:'😊<span>Emotes</span>',r:154,b:222,w:48,h:48,k:'v',cd:'KeyV',kc:86},"
        js += "{id:'b-hp',cls:'hh-btn',txt:'✚<span>Heal</span>',r:98,b:222,w:48,h:48,k:',',cd:'Comma',kc:188},"
        js += "{id:'b-pt',cls:'hh-btn',txt:'🐾<span>Pet</span>',r:42,b:222,w:48,h:48,k:'.',cd:'Period',kc:190},"
        js += "{id:'b-3',cls:'hh-btn',txt:'B',r:154,b:166,w:48,h:48,k:'b',cd:'KeyB',kc:66},"
        js += "{id:'b-1',cls:'hh-btn',txt:'N',r:98,b:166,w:48,h:48,k:'n',cd:'KeyN',kc:78},"
        js += "{id:'b-2',cls:'hh-btn',txt:'M',r:42,b:166,w:48,h:48,k:'m',cd:'KeyM',kc:77},"
        js += "{id:'b-lt',cls:'hh-btn',txt:'💰<span>Loot</span>',r:154,b:110,w:48,h:48,k:'e',cd:'KeyE',kc:69},"
        js += "{id:'b-in',cls:'hh-btn',txt:'💬<span>Talk</span>',r:98,b:110,w:48,h:48,k:'f',cd:'KeyF',kc:70},"
        js += "{id:'b-sw',cls:'hh-btn',txt:'⇄<span>Swap</span>',r:42,b:110,w:48,h:48,k:'q',cd:'KeyQ',kc:81},"
        js += "{id:'b-jp',cls:'hh-btn',txt:'🏃<span>Jump</span>',r:128,b:34,w:62,h:62,k:'w',cd:'KeyW',kc:87},"
        js += "{id:'b-ak',cls:'hh-btn',txt:'⚔️<span>Attack</span>',r:42,b:30,w:72,h:72,k:' ',cd:'Space',kc:32}"
        js += "];"
        js += "var editMode=false;"
        js += "function key(el,k,cd,kc,tp){var ev=new KeyboardEvent(tp,{key:k,code:cd,keyCode:kc,which:kc,bubbles:true,cancelable:true});el.dispatchEvent(ev);document.dispatchEvent(ev);window.dispatchEvent(ev);}"
js += "function applyLayout(){defs.forEach(function(d){var el=document.getElementById(d.id);if(!el)return;var sv=cfg.pos[d.id];el.style.width=d.w+'px';el.style.height=d.h+'px';if(sv){el.style.left=sv.x+'px';el.style.top=sv.y+'px';el.style.right='auto';el.style.bottom='auto';}else{el.style.top='auto';el.style.bottom=d.b+'px';if(d.l!==undefined){el.style.left=(d.l+cfg.off)+'px';el.style.right='auto';}else{el.style.right=(d.r+cfg.off)+'px';el.style.left='auto';}}if(d.id.startsWith('dp-'))el.style.display=(cfg.mode==='dpad'?'flex':'none');});var jb=document.getElementById('joy-b');if(jb){jb.style.display=(cfg.mode==='joy'?'block':'none');if(!cfg.pos['joy-b']){jb.style.left=(42+cfg.off)+'px';jb.style.bottom='56px';}}}"
js += "function makeDrag(el,id){var sx,sy,ox,oy,dr=false;el.addEventListener('touchstart',function(e){if(!editMode)return;e.preventDefault();e.stopPropagation();var t=e.changedTouches[0],r=el.getBoundingClientRect();sx=t.clientX;sy=t.clientY;ox=r.left;oy=r.top;dr=true;},{passive:false});el.addEventListener('touchmove',function(e){if(!editMode||!dr)return;e.preventDefault();var t=e.changedTouches[0],nx=ox+(t.clientX-sx),ny=oy+(t.clientY-sy);el.style.left=nx+'px';el.style.top=ny+'px';el.style.right='auto';el.style.bottom='auto';cfg.pos[id]={x:nx,y:ny};},{passive:false});el.addEventListener('touchend',function(){if(dr){dr=false;saveCfg();}});}"
js += "defs.forEach(function(d){var el=document.createElement('div');el.id=d.id;el.className=d.cls;el.innerHTML=d.txt;p.appendChild(el);makeDrag(el,d.id);el.addEventListener('touchstart',function(e){if(editMode)return;e.preventDefault();el.classList.add('on');c.focus();key(c,d.k,d.cd,d.kc,'keydown');},{passive:false});el.addEventListener('touchend',function(e){if(editMode)return;e.preventDefault();el.classList.remove('on');key(c,d.k,d.cd,d.kc,'keyup');},{passive:false});});"
js += "var jb=document.createElement('div');jb.id='joy-b';jb.innerHTML='';p.appendChild(jb);makeDrag(jb,'joy-b');"
js += "var jk=document.getElementById('joy-k'),tid=null,st={w:false,a:false,s:false,d:false};"
js += "function dir(id,on,k,cd,kc){if(st[id]===on)return;st[id]=on;c.focus();key(c,k,cd,kc,on?'keydown':'keyup');}"
js += "function mv(x,y){var r=jb.getBoundingClientRect(),dx=x-(r.left+r.width/2),dy=y-(r.top+r.height/2),d=Math.hypot(dx,dy);if(d>40){dx=(dx/d)40;dy=(dy/d)40;}jk.style.transform='translate3d('+dx+'px,'+dy+'px,0)';dir('a',dx<-14,'a','KeyA',65);dir('d',dx>14,'d','KeyD',68);dir('w',cfg.jj&&dy<-22,'w','KeyW',87);dir('s',cfg.jd&&dy>22,'s','KeyS',83);}"
js += "function stp(){tid=null;jk.style.transform='translate3d(0,0,0)';dir('a',false,'a','KeyA',65);dir('d',false,'d','KeyD',68);dir('w',false,'w','KeyW',87);dir('s',false,'s','KeyS',83);}"
js += "jb.addEventListener('touchstart',function(e){if(editMode)return;e.preventDefault();if(tid===null&&e.changedTouches.length>0){var t=e.changedTouches.item(0);tid=t.identifier;mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchmove',function(e){if(editMode)return;e.preventDefault();for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchend',function(e){for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)stp();}},{passive:false});"
js += "jb.addEventListener('touchcancel',stp);"
js += "var top=document.createElement('div');top.id='hh-top';top.innerHTML='⚙️ UIPADCHAT';document.body.appendChild(top);"
js += "var vis=true;document.getElementById('b-tog').addEventListener('touchstart',function(e){e.preventDefault();vis=!vis;p.style.display=vis?'block':'none';this.style.opacity=vis?'1':'0.45';},{passive:false});"
js += "var mn=document.createElement('div');mn.id='hh-menu';mn.innerHTML='Custom Mobile UI Controls✎ Customize LayoutSide Offset: 0px-+Reset<div id=m-cls class="m-btn m-cls">Close Menu';document.body.appendChild(mn);"
js += "function updMenu(){document.getElementById('m-mode').textContent='Current: '+(cfg.mode==='dpad'?'D-PAD':'JOYSTICK')+' (Tap to Change)';document.getElementById('m-jj').textContent='Joy Jump: '+(cfg.jj?'ON':'OFF');document.getElementById('m-jd').textContent='Joy Drop: '+(cfg.jd?'ON':'OFF');document.getElementById('m-offv').textContent=cfg.off;document.getElementById('m-edit').textContent=editMode?'✅ Done Moving Buttons':'✎ Customize Layout';}"
js += "document.getElementById('b-cfg').addEventListener('touchstart',function(e){e.preventDefault();updMenu();mn.style.display=(mn.style.display==='block'?'none':'block');},{passive:false});"
js += "document.getElementById('m-cls').addEventListener('touchstart',function(e){e.preventDefault();editMode=false;p.classList.remove('edit-mode');mn.style.display='none';},{passive:false});"
js += "document.getElementById('m-edit').addEventListener('touchstart',function(e){e.preventDefault();editMode=!editMode;p.classList.toggle('edit-mode',editMode);updMenu();if(editMode)mn.style.display='none';},{passive:false});"
js += "document.getElementById('m-mode').addEventListener('touchstart',function(e){e.preventDefault();cfg.mode=(cfg.mode==='dpad'?'joy':'dpad');saveCfg();applyLayout();updMenu();},{passive:false});"
js += "document.getElementById('m-jj').addEventListener('touchstart',function(e){e.preventDefault();cfg.jj=!cfg.jj;saveCfg();updMenu();},{passive:false});"
js += "document.getElementById('m-jd').addEventListener('touchstart',function(e){e.preventDefault();cfg.jd=!cfg.jd;saveCfg();updMenu();},{passive:false});"
js += "document.getElementById('m-om').addEventListener('touchstart',function(e){e.preventDefault();cfg.off=Math.max(-20,cfg.off-6);cfg.pos={};saveCfg();applyLayout();updMenu();},{passive:false});"
js += "document.getElementById('m-op').addEventListener('touchstart',function(e){e.preventDefault();cfg.off=Math.min(60,cfg.off+6);cfg.pos={};saveCfg();applyLayout();updMenu();},{passive:false});"
js += "document.getElementById('m-rst').addEventListener('touchstart',function(e){e.preventDefault();cfg={mode:'dpad',jj:true,jd:true,off:0,pos:{}};saveCfg();applyLayout();updMenu();},{passive:false});"
js += "var cb=document.createElement('div');cb.id='hh-cb';cb.innerHTML='SEND';document.body.appendChild(cb);"
js += "var ci=document.getElementById('hh-ci'),cs=document.getElementById('hh-cs');"
js += "function sendChat(){var txt=ci.value;cb.style.display='none';ci.blur();window.scrollTo(0,0);if(!txt)return;var r=c.getBoundingClientRect(),cx=r.left+r.width0.14,cy=r.top+r.height0.95;fm('mousemove',cx,cy);fm('mousedown',cx,cy);fm('mouseup',cx,cy);fm('click',cx,cy);setTimeout(function(){var gi=Array.from(document.querySelectorAll('input,textarea')).find(function(el){return el.id!=='hh-ci';});if(gi){gi.focus();gi.value=txt;try{document.execCommand('insertText',false,txt);}catch(err){}gi.dispatchEvent(new InputEvent('input',{data:txt,inputType:'insertText',bubbles:true}));setTimeout(function(){key(gi,'Enter','Enter',13,'keydown');key(gi,'Enter','Enter',13,'keyup');c.focus();},80);}else{c.focus();try{document.execCommand('insertText',false,txt);}catch(err){}c.dispatchEvent(new InputEvent('input',{data:txt,inputType:'insertText',bubbles:true}));setTimeout(function(){key(c,'Enter','Enter',13,'keydown');key(c,'Enter','Enter',13,'keyup');},80);}},150);ci.value='';}"
js += "ci.addEventListener('keydown',function(e){if(e.key==='Enter'){e.preventDefault();sendChat();}});"
js += "cs.addEventListener('touchstart',function(e){e.preventDefault();sendChat();},{passive:false});"
js += "ci.addEventListener('blur',function(){window.scrollTo(0,0);});"
js += "document.getElementById('b-cht').addEventListener('touchstart',function(e){e.preventDefault();if(cb.style.display==='flex'){cb.style.display='none';ci.blur();window.scrollTo(0,0);c.focus();}else{cb.style.display='flex';ci.focus();}},{passive:false});"
js += "applyLayout();}startPad();})();"
return js
}
}
