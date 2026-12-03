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
        var c = "#hh-pad{position:fixed;inset:0;pointer-events:none;z-index:2147483647;font-family:sans-serif;}"
        c += "#joy-b{display:none;pointer-events:auto;position:fixed;left:36px;bottom:62px;width:124px;height:124px;border-radius:50%;background:rgba(255,255,255,0.18);border:2px solid rgba(255,255,255,0.45);touch-action:none;}"
        c += "#joy-k{position:absolute;left:37px;top:37px;width:50px;height:50px;border-radius:50%;background:rgba(255,255,255,0.62);border:2px solid #fff;pointer-events:none;will-change:transform;}"
        c += ".dp{pointer-events:auto;position:fixed;width:48px;height:48px;border-radius:14px;background:rgba(255,255,255,0.22);border:2px solid rgba(255,255,255,0.52);color:#fff;font-weight:bold;font-size:14px;display:flex;align-items:center;justify-content:center;touch-action:none;}"
        c += ".dp:active,.dp.on{background:rgba(255,255,255,0.65);transform:scale(0.92);}"
        c += ".hb{pointer-events:auto;position:fixed;background:rgba(255,255,255,0.24);border:2px solid rgba(255,255,255,0.52);color:#fff;font-weight:bold;font-size:12px;display:flex;align-items:center;justify-content:center;border-radius:50%;touch-action:none;}"
        c += ".hb:active,.hb.on{background:rgba(255,255,255,0.65);transform:scale(0.92);}"
        c += "#b-atk{width:76px;height:76px;right:24px;bottom:56px;background:rgba(255,80,80,0.38);}#b-jmp{width:62px;height:62px;right:30px;bottom:146px;background:rgba(80,180,255,0.38);}"
        c += "#b-1{width:52px;height:52px;right:112px;bottom:60px;}#b-2{width:52px;height:52px;right:104px;bottom:126px;}#b-3{width:50px;height:50px;right:168px;bottom:82px;}"
        c += "#b-pk{width:46px;height:46px;right:102px;bottom:190px;font-size:11px;}#b-tlk{width:46px;height:46px;right:156px;bottom:150px;background:rgba(255,220,70,0.38);font-size:11px;}"
        c += "#b-hp{width:46px;height:46px;left:38px;bottom:215px;background:rgba(70,220,100,0.4);font-size:11px;}#b-pet{width:46px;height:46px;left:94px;bottom:215px;background:rgba(255,165,50,0.4);font-size:11px;}#b-swp{width:46px;height:46px;left:150px;bottom:215px;background:rgba(180,100,255,0.4);font-size:10px;}#b-emo{width:46px;height:46px;left:206px;bottom:215px;font-size:10px;}"
        c += "#b-cfg,#b-tog,#b-cht{pointer-events:auto;position:fixed;top:12px;width:54px;height:28px;border-radius:14px;background:rgba(0,0,0,0.65);border:2px solid rgba(255,255,255,0.55);color:#fff;font-weight:bold;font-size:11px;display:flex;align-items:center;justify-content:center;z-index:2147483647;touch-action:none;}"
        c += "#b-cfg{left:calc(50% - 92px);}#b-tog{left:calc(50% - 27px);}#b-cht{left:calc(50% + 38px);}"
        c += "#hh-mn{display:none;pointer-events:auto;position:fixed;top:50%;left:50%;transform:translate(-50%,-50%);width:300px;background:rgba(0,0,0,0.92);border:2px solid #fff;border-radius:16px;padding:14px;color:#fff;z-index:2147483647;font-family:sans-serif;text-align:center;}"
        c += ".mr{display:flex;gap:8px;margin-top:8px;}.mb{flex:1;background:rgba(255,255,255,0.16);border:1.5px solid rgba(255,255,255,0.45);border-radius:16px;padding:8px;color:#fff;font-weight:bold;font-size:12px;}"
        c += "#hh-cb{display:none;pointer-events:auto;position:fixed;top:48px;left:50%;transform:translateX(-50%);width:300px;height:40px;background:rgba(0,0,0,0.92);border:2px solid #fff;border-radius:20px;padding:0 8px 0 14px;z-index:2147483647;align-items:center;gap:6px;}"
        c += "#hh-ci{flex:1;background:transparent;border:none;outline:none;color:#fff;font-size:16px;}#hh-cs{background:#2ecc71;color:#000;font-weight:bold;font-size:12px;border:none;border-radius:14px;padding:6px 12px;}"
        c += ".ed .hb,.ed .dp,.ed #joy-b{border-color:#f1c40f!important;box-shadow:0 0 10px #f1c40f!important;}"

        var h = "<div id=dp-u class=dp style=left:84px;bottom:152px>UP</div><div id=dp-d class=dp style=left:84px;bottom:52px>DN</div><div id=dp-l class=dp style=left:34px;bottom:102px>LT</div><div id=dp-r class=dp style=left:134px;bottom:102px>RT</div>"
        h += "<div id=joy-b><div id=joy-k></div></div><div id=b-hp class=hb>HP</div><div id=b-pet class=hb>PET</div><div id=b-swp class=hb>SWAP</div><div id=b-emo class=hb>EMO</div>"
        h += "<div id=b-atk class=hb>ATK</div><div id=b-jmp class=hb>JUMP</div><div id=b-1 class=hb>1</div><div id=b-2 class=hb>2</div><div id=b-3 class=hb>3</div><div id=b-pk class=hb>LOOT</div><div id=b-tlk class=hb>TALK</div>"

        var js = "(function(){function initPad(){if(!document.body||document.getElementById('hh-pad'))return;var hasFrame=document.querySelector('iframe:not([src*=facebook])');var c=document.querySelector('canvas');if(hasFrame&&!c)return;"
        js += "var s=document.createElement('style');s.textContent='\(c)';document.head.appendChild(s);"
        js += "function targetEl(){return document.querySelector('canvas')||document.body;}"
        js += "function fm(t,x,y){var el=targetEl();var o={bubbles:true,cancelable:true,view:window,clientX:x,clientY:y,screenX:x,screenY:y,button:0,buttons:t==='mouseup'?0:1};el.dispatchEvent(new MouseEvent(t,o));window.dispatchEvent(new MouseEvent(t,o));}"
        js += "if(c){c.addEventListener('touchstart',function(e){if(e.changedTouches.length>0){var x=e.changedTouches[0].clientX,y=e.changedTouches[0].clientY;fm('mousemove',x,y);setTimeout(function(){fm('mousedown',x,y);setTimeout(function(){fm('mouseup',x,y);fm('click',x,y);},40);},40);}},{passive:true});}"
        js += "var p=document.createElement('div');p.id='hh-pad';p.innerHTML='\(h)';document.body.appendChild(p);"
        js += "var cfg=document.createElement('div');cfg.id='b-cfg';cfg.textContent='UI';document.body.appendChild(cfg);"
        js += "var tog=document.createElement('div');tog.id='b-tog';tog.textContent='PAD';var vis=true;tog.addEventListener('touchstart',function(e){e.preventDefault();vis=!vis;p.style.display=vis?'block':'none';tog.style.opacity=vis?'1':'0.45';},{passive:false});document.body.appendChild(tog);"
        js += "var cht=document.createElement('div');cht.id='b-cht';cht.textContent='CHAT';document.body.appendChild(cht);"
js += "var mn=document.createElement('div');mn.id='hh-mn';mn.innerHTML='Custom Mobile UICustomize LayoutMode: D-PADJoy Jump: ONJoy Drop: ONClose Menu';document.body.appendChild(mn);"
js += "var md='dpad',jj=true,jd=true,ed=false;"
js += "function drg(el){var sx,sy,ox,oy,on=false;el.addEventListener('touchstart',function(e){if(!ed)return;e.preventDefault();e.stopPropagation();var t=e.changedTouches[0],r=el.getBoundingClientRect();sx=t.clientX;sy=t.clientY;ox=r.left;oy=r.top;on=true;},{passive:false});el.addEventListener('touchmove',function(e){if(!ed||!on)return;e.preventDefault();var t=e.changedTouches[0];el.style.left=(ox+t.clientX-sx)+'px';el.style.top=(oy+t.clientY-sy)+'px';el.style.right='auto';el.style.bottom='auto';},{passive:false});el.addEventListener('touchend',function(){on=false;});}"
js += "Array.from(p.children).forEach(drg);"
js += "cfg.addEventListener('touchstart',function(e){e.preventDefault();mn.style.display=(mn.style.display==='block'?'none':'block');},{passive:false});"
js += "document.getElementById('m-cl').addEventListener('touchstart',function(e){e.preventDefault();ed=false;p.classList.remove('ed');mn.style.display='none';},{passive:false});"
js += "document.getElementById('m-ed').addEventListener('touchstart',function(e){e.preventDefault();ed=!ed;p.classList.toggle('ed',ed);document.getElementById('m-ed').textContent=ed?'Done Moving':'Customize Layout';if(ed)mn.style.display='none';},{passive:false});"
js += "document.getElementById('m-md').addEventListener('touchstart',function(e){e.preventDefault();md=(md==='dpad'?'joy':'dpad');document.getElementById('m-md').textContent='Mode: '+(md==='dpad'?'D-PAD':'JOYSTICK');['dp-u','dp-d','dp-l','dp-r'].forEach(function(id){document.getElementById(id).style.display=(md==='dpad'?'flex':'none');});document.getElementById('joy-b').style.display=(md==='joy'?'block':'none');},{passive:false});"
js += "document.getElementById('m-jj').addEventListener('touchstart',function(e){e.preventDefault();jj=!jj;document.getElementById('m-jj').textContent='Joy Jump: '+(jj?'ON':'OFF');},{passive:false});"
js += "document.getElementById('m-jd').addEventListener('touchstart',function(e){e.preventDefault();jd=!jd;document.getElementById('m-jd').textContent='Joy Drop: '+(jd?'ON':'OFF');},{passive:false});"
js += "var cb=document.createElement('div');cb.id='hh-cb';cb.innerHTML='SEND';document.body.appendChild(cb);"
js += "var ci=document.getElementById('hh-ci'),cs=document.getElementById('hh-cs');"
js += "function key(el,k,cd,kc,tp){var ev=new KeyboardEvent(tp,{key:k,code:cd,keyCode:kc,which:kc,bubbles:true,cancelable:true});el.dispatchEvent(ev);document.dispatchEvent(ev);window.dispatchEvent(ev);}"
js += "function sendChat(){var txt=ci.value;cb.style.display='none';ci.blur();window.scrollTo(0,0);if(!txt)return;var el=targetEl(),r=el.getBoundingClientRect(),cx=r.left+r.width0.14,cy=r.top+r.height0.95;fm('mousemove',cx,cy);fm('mousedown',cx,cy);fm('mouseup',cx,cy);fm('click',cx,cy);setTimeout(function(){var gi=Array.from(document.querySelectorAll('input,textarea')).find(function(x){return x.id!=='hh-ci';});if(gi){gi.focus();gi.value=txt;try{document.execCommand('insertText',false,txt);}catch(err){}gi.dispatchEvent(new InputEvent('input',{data:txt,inputType:'insertText',bubbles:true}));setTimeout(function(){key(gi,'Enter','Enter',13,'keydown');key(gi,'Enter','Enter',13,'keyup');el.focus();},80);}else{el.focus();try{document.execCommand('insertText',false,txt);}catch(err){}el.dispatchEvent(new InputEvent('input',{data:txt,inputType:'insertText',bubbles:true}));setTimeout(function(){key(el,'Enter','Enter',13,'keydown');key(el,'Enter','Enter',13,'keyup');},80);}},150);ci.value='';}"
js += "ci.addEventListener('keydown',function(e){if(e.key==='Enter'){e.preventDefault();sendChat();}});"
js += "cs.addEventListener('touchstart',function(e){e.preventDefault();sendChat();},{passive:false});"
js += "ci.addEventListener('blur',function(){window.scrollTo(0,0);});"
js += "cht.addEventListener('touchstart',function(e){e.preventDefault();if(cb.style.display==='flex'){cb.style.display='none';ci.blur();window.scrollTo(0,0);targetEl().focus();}else{cb.style.display='flex';ci.focus();}},{passive:false});"
js += "function bind(id,k,cd,kc){var b=document.getElementById(id);if(!b)return;b.addEventListener('touchstart',function(e){if(ed)return;e.preventDefault();b.classList.add('on');var el=targetEl();el.focus();key(el,k,cd,kc,'keydown');},{passive:false});b.addEventListener('touchend',function(e){if(ed)return;e.preventDefault();b.classList.remove('on');key(targetEl(),k,cd,kc,'keyup');},{passive:false});}"
js += "bind('dp-u','w','KeyW',87);bind('dp-d','s','KeyS',83);bind('dp-l','a','KeyA',65);bind('dp-r','d','KeyD',68);"
js += "bind('b-atk',' ','Space',32);bind('b-jmp','w','KeyW',87);bind('b-1','n','KeyN',78);bind('b-2','m','KeyM',77);bind('b-3','b','KeyB',66);bind('b-pk','e','KeyE',69);bind('b-tlk','f','KeyF',70);bind('b-hp',',','Comma',188);bind('b-pet','.','Period',190);bind('b-swp','q','KeyQ',81);bind('b-emo','v','KeyV',86);"
js += "var jb=document.getElementById('joy-b'),jk=document.getElementById('joy-k'),tid=null,st={w:false,a:false,s:false,d:false};"
js += "function dir(id,on,k,cd,kc){if(st[id]===on)return;st[id]=on;var el=targetEl();el.focus();key(el,k,cd,kc,on?'keydown':'keyup');}"
js += "function mv(x,y){var r=jb.getBoundingClientRect(),dx=x-(r.left+r.width/2),dy=y-(r.top+r.height/2),d=Math.hypot(dx,dy);if(d>38){dx=(dx/d)*38;dy=(dy/d)*38;}jk.style.transform='translate3d('+dx+'px,'+dy+'px,0)';dir('a',dx<-14,'a','KeyA',65);dir('d',dx>14,'d','KeyD',68);dir('w',jj&&dy<-22,'w','KeyW',87);dir('s',jd&&dy>22,'s','KeyS',83);}"
js += "function stp(){tid=null;jk.style.transform='translate3d(0,0,0)';dir('a',false,'a','KeyA',65);dir('d',false,'d','KeyD',68);dir('w',false,'w','KeyW',87);dir('s',false,'s','KeyS',83);}"
js += "jb.addEventListener('touchstart',function(e){if(ed)return;e.preventDefault();if(tid===null&&e.changedTouches.length>0){var t=e.changedTouches.item(0);tid=t.identifier;mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchmove',function(e){if(ed)return;e.preventDefault();for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchend',function(e){for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)stp();}},{passive:false});"
js += "jb.addEventListener('touchcancel',stp);}setInterval(initPad,500);})();"
return js
}
}
