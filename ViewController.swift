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

        var c2 = "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;}"
        c2 += ".footer,.itchio_bar,a[href*=itch],button[title*=Fullscreen]{display:none!important;}"
        c2 += "input,textarea{font-size:16px!important;}"
        c2 += "canvas{width:100vw!important;height:100vh!important;max-width:100vw!important;max-height:100vh!important;object-fit:fill!important;position:fixed!important;top:0!important;left:0!important;transform:translate3d(0,0,0);will-change:transform;image-rendering:optimizeSpeed;}"
        c2 += "#hh-pad{position:fixed;inset:0;pointer-events:none;z-index:999999;font-family:sans-serif;}"
        c2 += "#joy-b{pointer-events:auto;position:fixed;left:36px;bottom:62px;width:124px;height:124px;border-radius:50%;background:rgba(255,255,255,0.18);border:2px solid rgba(255,255,255,0.45);touch-action:none;}"
        c2 += "#joy-k{position:absolute;left:37px;top:37px;width:50px;height:50px;border-radius:50%;background:rgba(255,255,255,0.62);border:2px solid #fff;pointer-events:none;will-change:transform;}"
        c2 += ".hb{pointer-events:auto;position:fixed;background:rgba(255,255,255,0.24);border:2px solid rgba(255,255,255,0.52);color:#fff;font-weight:bold;font-size:14px;display:flex;align-items:center;justify-content:center;border-radius:50%;touch-action:none;}"
        c2 += ".hb:active,.hb.on{background:rgba(255,255,255,0.65);transform:scale(0.92);}"
        c2 += "#b-atk{width:76px;height:76px;right:24px;bottom:56px;background:rgba(255,80,80,0.38);}#b-jmp{width:62px;height:62px;right:30px;bottom:146px;background:rgba(80,180,255,0.38);font-size:12px;}"
        c2 += "#b-1{width:52px;height:52px;right:112px;bottom:60px;}#b-2{width:52px;height:52px;right:104px;bottom:126px;}#b-3{width:50px;height:50px;right:168px;bottom:82px;}"
        c2 += "#b-pk{width:44px;height:44px;right:102px;bottom:190px;font-size:11px;}#b-tlk{width:44px;height:44px;right:156px;bottom:150px;background:rgba(255,220,70,0.38);font-size:11px;}"
        c2 += "#b-hp{width:46px;height:46px;left:38px;bottom:200px;background:rgba(70,220,100,0.4);font-size:12px;}#b-pet{width:46px;height:46px;left:96px;bottom:200px;background:rgba(255,165,50,0.4);font-size:11px;}#b-swp{width:46px;height:46px;left:154px;bottom:200px;background:rgba(180,100,255,0.4);font-size:10px;}"
        c2 += "#b-tog{pointer-events:auto;position:fixed;top:12px;left:calc(50% - 60px);width:54px;height:28px;border-radius:14px;background:rgba(0,0,0,0.65);border:2px solid rgba(255,255,255,0.55);color:#fff;font-weight:bold;font-size:11px;display:flex;align-items:center;justify-content:center;z-index:1000000;touch-action:none;}"
        c2 += "#b-cht{pointer-events:auto;position:fixed;top:12px;left:calc(50% + 6px);width:54px;height:28px;border-radius:14px;background:rgba(0,0,0,0.65);border:2px solid rgba(255,255,255,0.55);color:#fff;font-weight:bold;font-size:11px;display:flex;align-items:center;justify-content:center;z-index:1000000;touch-action:none;}"
        c2 += "#hh-cb{display:none;pointer-events:auto;position:fixed;top:48px;left:50%;transform:translateX(-50%);width:300px;height:40px;background:rgba(0,0,0,0.92);border:2px solid #fff;border-radius:20px;padding:0 8px 0 14px;z-index:1000001;align-items:center;gap:6px;}"
        c2 += "#hh-ci{flex:1;background:transparent;border:none;outline:none;color:#fff;font-size:16px;}"
        c2 += "#hh-cs{background:#2ecc71;color:#000;font-weight:bold;font-size:12px;border:none;border-radius:14px;padding:6px 12px;}"

        var h = "<div id=joy-b><div id=joy-k></div></div><div id=b-hp class=hb>HP</div><div id=b-pet class=hb>PET</div><div id=b-swp class=hb>SWAP</div>"
        h += "<div id=b-atk class=hb>ATK</div><div id=b-jmp class=hb>JUMP</div><div id=b-1 class=hb>1</div><div id=b-2 class=hb>2</div><div id=b-3 class=hb>3</div><div id=b-pk class=hb>PICK</div><div id=b-tlk class=hb>TALK</div>"

        var js = "(function(){function fixMain(){var m=document.querySelector('meta[name=viewport]');if(!m){m=document.createElement('meta');m.name='viewport';document.head.appendChild(m);}m.content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover';if(!document.getElementById('hh-css1')){var s=document.createElement('style');s.id='hh-css1';s.textContent='\(c1)';document.head.appendChild(s);}}"
        js += "if(window.self===window.top){fixMain();setInterval(fixMain,1000);return;}"
        js += "function startPad(){var c=document.querySelector('canvas');if(!c){setTimeout(startPad,500);return;}if(document.getElementById('hh-pad'))return;"
        js += "var s=document.createElement('style');s.textContent='\(c2)';document.head.appendChild(s);"
        js += "function fm(t,x,y){var o={bubbles:true,cancelable:true,view:window,clientX:x,clientY:y,screenX:x,screenY:y,button:0,buttons:t==='mouseup'?0:1};c.dispatchEvent(new MouseEvent(t,o));window.dispatchEvent(new MouseEvent(t,o));}"
        js += "c.addEventListener('touchstart',function(e){if(e.changedTouches.length>0){var x=e.changedTouches[0].clientX,y=e.changedTouches[0].clientY;fm('mousemove',x,y);setTimeout(function(){fm('mousedown',x,y);setTimeout(function(){fm('mouseup',x,y);fm('click',x,y);},40);},40);}},{passive:true});"
        js += "var p=document.createElement('div');p.id='hh-pad';p.innerHTML='\(h)';document.body.appendChild(p);"
        js += "var tog=document.createElement('div');tog.id='b-tog';tog.textContent='PAD';var vis=true;tog.addEventListener('touchstart',function(e){e.preventDefault();vis=!vis;p.style.display=vis?'block':'none';tog.style.opacity=vis?'1':'0.45';},{passive:false});document.body.appendChild(tog);"
        js += "var cht=document.createElement('div');cht.id='b-cht';cht.textContent='CHAT';document.body.appendChild(cht);"
        js += "var cb=document.createElement('div');cb.id='hh-cb';cb.innerHTML='<input id=hh-ci type=text placeholder=Type_message...><button id=hh-cs>SEND</button>';document.body.appendChild(cb);"
        js += "var ci=document.getElementById('hh-ci'),cs=document.getElementById('hh-cs');"
        js += "function key(el,k,cd,kc,tp){var ev=new KeyboardEvent(tp,{key:k,code:cd,keyCode:kc,which:kc,bubbles:true,cancelable:true});el.dispatchEvent(ev);document.dispatchEvent(ev);window.dispatchEvent(ev);}"
        js += "function sendChat(){var txt=ci.value;cb.style.display='none';ci.blur();window.scrollTo(0,0);if(!txt)return;"
        js += "var r=c.getBoundingClientRect(),cx=r.left+r.width*0.12,cy=r.top+r.height*0.95;"
        js += "fm('mousemove',cx,cy);fm('mousedown',cx,cy);fm('mouseup',cx,cy);fm('click',cx,cy);"
        js += "setTimeout(function(){var gi=Array.from(document.querySelectorAll('input,textarea')).find(function(el){return el.id!=='hh-ci';});"
        js += "if(gi){gi.focus();gi.value=txt;gi.dispatchEvent(new Event('input',{bubbles:true}));gi.dispatchEvent(new Event('change',{bubbles:true}));setTimeout(function(){key(gi,'Enter','Enter',13,'keydown');key(gi,'Enter','Enter',13,'keypress');key(gi,'Enter','Enter',13,'keyup');c.focus();},60);}"
        js += "else{c.focus();for(var i=0;i<txt.length;i++){var ch=txt[i],kc=ch.toUpperCase().charCodeAt(0);key(c,ch,'',kc,'keydown');key(c,ch,'',kc,'keypress');key(c,ch,'',kc,'keyup');}setTimeout(function(){key(c,'Enter','Enter',13,'keydown');key(c,'Enter','Enter',13,'keyup');},60);}"
        js += "},120);ci.value='';}"
        js += "ci.addEventListener('keydown',function(e){if(e.key==='Enter'){e.preventDefault();sendChat();}});"
        js += "cs.addEventListener('touchstart',function(e){e.preventDefault();sendChat();},{passive:false});"
        js += "ci.addEventListener('blur',function(){window.scrollTo(0,0);});"
        js += "cht.addEventListener('touchstart',function(e){e.preventDefault();if(cb.style.display==='flex'){cb.style.display='none';ci.blur();window.scrollTo(0,0);c.focus();}else{cb.style.display='flex';ci.focus();}},{passive:false});"
        js += "var jb=document.getElementById('joy-b'),jk=document.getElementById('joy-k'),tid=null,st={w:false,a:false,s:false,d:false};"
js += "function dir(id,on,k,cd,kc){if(st[id]===on)return;st[id]=on;c.focus();key(c,k,cd,kc,on?'keydown':'keyup');}"
js += "function mv(x,y){var r=jb.getBoundingClientRect(),dx=x-(r.left+r.width/2),dy=y-(r.top+r.height/2),d=Math.hypot(dx,dy);if(d>38){dx=(dx/d)*38;dy=(dy/d)*38;}jk.style.transform='translate3d('+dx+'px,'+dy+'px,0)';dir('a',dx<-14,'a','KeyA',65);dir('d',dx>14,'d','KeyD',68);dir('w',dy<-20,'w','KeyW',87);dir('s',dy>20,'s','KeyS',83);}"
js += "function stp(){tid=null;jk.style.transform='translate3d(0,0,0)';dir('a',false,'a','KeyA',65);dir('d',false,'d','KeyD',68);dir('w',false,'w','KeyW',87);dir('s',false,'s','KeyS',83);}"
js += "jb.addEventListener('touchstart',function(e){e.preventDefault();if(tid===null&&e.changedTouches.length>0){var t=e.changedTouches.item(0);tid=t.identifier;mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchmove',function(e){e.preventDefault();for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)mv(t.clientX,t.clientY);}},{passive:false});"
js += "jb.addEventListener('touchend',function(e){for(var i=0;i<e.changedTouches.length;i++){var t=e.changedTouches.item(i);if(t&&t.identifier===tid)stp();}},{passive:false});"
js += "jb.addEventListener('touchcancel',stp);"
js += "function btn(id,k,cd,kc){var el=document.getElementById(id);if(!el)return;el.addEventListener('touchstart',function(e){e.preventDefault();el.classList.add('on');c.focus();key(c,k,cd,kc,'keydown');},{passive:false});el.addEventListener('touchend',function(e){e.preventDefault();el.classList.remove('on');key(c,k,cd,kc,'keyup');},{passive:false});}"
js += "btn('b-atk',' ','Space',32);btn('b-jmp','w','KeyW',87);btn('b-1','n','KeyN',78);btn('b-2','m','KeyM',77);btn('b-3','b','KeyB',66);"
js += "btn('b-pk','e','KeyE',69);btn('b-tlk','v','KeyV',86);btn('b-hp',',','Comma',188);btn('b-pet','.','Period',190);btn('b-swp','q','KeyQ',81);"
js += "}startPad();})();"
return js
}
}
