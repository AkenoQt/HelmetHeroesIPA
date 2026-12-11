import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate, UITextFieldDelegate {
    var webView: WKWebView!
    let gameURL = "https://helmet-heroes.com"

    var padView: PassthroughView!
    var joyBase: JoystickControl!
    var joyKnob: UIView!
    var menuView: UIView!
    var editBar: UIView!
    var lblSelectedBtn: UILabel!
    var chatBar: UIView!
    var chatField: UITextField!

    var btnRun: UIButton!
    var btnEdit: UIButton!
    var btnMode: UIButton!
    var btnQuality: UIButton!
    var btnFPS: UIButton!
    var btnJoyJump: UIButton!
    var btnJoyDrop: UIButton!
    var lblOffset: UILabel!
    var btnTog: UIButton!
    var btnChatTop: UIButton!

    var dpadButtons: [GamePadButton] = []
    var allControls: [String: UIView] = [:]
    var allDragGestures: [UIPanGestureRecognizer] = []
    var allSelectGestures: [UITapGestureRecognizer] = []
    var defaultFrames: [String: CGRect] = [:]
    var customOrigins: [String: CGPoint] = [:]
    var customScales: [String: CGFloat] = [:]
    var selectedControlId: String = "atk"

    var isDpad = true
    var autoRun = false
    var joyJump = true
    var joyDrop = true
    // 0 = Low, 1 = Medium, 2 = High
    var graphicsQuality: Int = 1
    // false = 60 FPS, true = 120 MAX
    var isMaxFPS: Bool = false
    var isEditingLayout = false
    var padVisible = true
    var sideOffset: CGFloat = 0
    var joyStates: [String: Bool] = ["w": false, "a": false, "s": false, "d": false]
    var didSetupUI = false

    override var prefersStatusBarHidden: Bool { return true }
    override var prefersHomeIndicatorAutoHidden: Bool { return true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        UIApplication.shared.isIdleTimerDisabled = true

        let ud = UserDefaults.standard
        if ud.object(forKey: "hh_graphicsQuality") != nil {
            graphicsQuality = ud.integer(forKey: "hh_graphicsQuality")
        } else if ud.bool(forKey: "hh_liteMode") {
            graphicsQuality = 0
        }
        isMaxFPS = ud.bool(forKey: "hh_isMaxFPS")

        switch graphicsQuality {
        case 0:
            URLCache.shared.memoryCapacity = 1 * 1024 * 1024
            URLCache.shared.diskCapacity = 4 * 1024 * 1024
        case 1:
            URLCache.shared.memoryCapacity = 3 * 1024 * 1024
            URLCache.shared.diskCapacity = 12 * 1024 * 1024
        default:
            URLCache.shared.memoryCapacity = 6 * 1024 * 1024
            URLCache.shared.diskCapacity = 24 * 1024 * 1024
        }

        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.processPool = WKProcessPool()

        cfg.userContentController.addUserScript(
            WKUserScript(source: graphicsAndFPSJS(quality: graphicsQuality, maxFPS: isMaxFPS), injectionTime: .atDocumentStart, forMainFrameOnly: false)
        )
        cfg.userContentController.addUserScript(
            WKUserScript(source: fullScreenAndBridgeJS(), injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        )

        webView = WKWebView(frame: view.bounds, configuration: cfg)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.navigationDelegate = self
        view.addSubview(webView)

        loadGame()
    }

    func loadGame() {
        if let u = URL(string: gameURL) {
            var req = URLRequest(url: u)
            req.cachePolicy = .reloadRevalidatingCacheData
            webView.load(req)
        }
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        URLCache.shared.removeAllCachedResponses()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.loadGame()
        }
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        URLCache.shared.removeAllCachedResponses()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if !didSetupUI && view.bounds.width > 0 {
            didSetupUI = true
            setupNativeControllers()
            loadSavedLayout()
        }
    }

    func graphicsAndFPSJS(quality: Int, maxFPS: Bool) -> String {
        let dpr: String
        let antialias: String
        let powerPref: String
        let imgRender: String

        switch quality {
        case 0: // Low
            dpr = "0.85"
            antialias = "false"
            powerPref = "'low-power'"
            imgRender = "pixelated"
        case 1: // Medium
            dpr = "1.15"
            antialias = "false"
            powerPref = "'default'"
            imgRender = "optimizeSpeed"
        default: // High
            dpr = "1.5"
            antialias = "true"
            powerPref = "'high-performance'"
            imgRender = "auto"
        }

        var js = "(function(){"
        js += "window.__hhMaxFPS=\(maxFPS ? "true" : "false");"
        js += "try{Object.defineProperty(window,'devicePixelRatio',{get:function(){return \(dpr);}});}catch(e){}"
        js += "var origCtx=HTMLCanvasElement.prototype.getContext;"
        js += "HTMLCanvasElement.prototype.getContext=function(t,a){"
        js += "if(t==='webgl'||t==='webgl2'||t==='experimental-webgl'){"
        js += "a=Object.assign({},a,{antialias:\(antialias),powerPreference:\(powerPref),preserveDrawingBuffer:false,depth:false,stencil:false});"
        js += "}"
        js += "this.style.imageRendering='\(imgRender)';"
        js += "return origCtx.call(this,t,a);"
        js += "};"
        // Frame rate limiter when 60 FPS mode is active (120 MAX runs native unthrottled rAF)
        js += "var origRAF=window.requestAnimationFrame;"
        js += "var lastFrame=0;"
        js += "window.requestAnimationFrame=function(cb){"
        js += "if(window.__hhMaxFPS){return origRAF.call(window,cb);}"
        js += "return origRAF.call(window,function(ts){"
        js += "if(ts-lastFrame<15.5){window.requestAnimationFrame(cb);return;}"
        js += "lastFrame=ts;cb(ts);"
        js += "});"
        js += "};"
        js += "})();"
        return js
    }

    func fullScreenAndBridgeJS() -> String {
        var c1 = "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;}"
        c1 += "iframe[src*=facebook],.fb-page,.fb_iframe_widget,footer,.footer,header,nav,.itchio_bar,#header,#footer,.navbar,.banner{display:none!important;}"
        c1 += "iframe:not([src*=facebook]){width:100vw!important;height:100vh!important;max-width:100vw!important;max-height:100vh!important;position:fixed!important;top:0!important;left:0!important;right:0!important;bottom:0!important;border:none!important;z-index:1!important;}"

        var c2 = "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;user-select:none;-webkit-user-select:none;}"
        c2 += ".footer,.itchio_bar,a[href*=itch],button[title*=Fullscreen]{display:none!important;}"
        c2 += "input,textarea{font-size:16px!important;-webkit-user-select:text!important;user-select:text!important;}"
        c2 += "canvas{width:100vw!important;height:100vh!important;max-width:100vw!important;max-height:100vh!important;object-fit:fill!important;position:fixed!important;top:0!important;left:0!important;right:0!important;bottom:0!important;}"

        var js = "(function(){function fixMain(){var m=document.querySelector('meta[name=viewport]');if(!m){m=document.createElement('meta');m.name='viewport';document.head.appendChild(m);}m.content='width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover';if(!document.getElementById('hh-css1')){var s=document.createElement('style');s.id='hh-css1';s.textContent='\(c1)';document.head.appendChild(s);}}"
        js += "if(window.self===window.top){fixMain();setTimeout(fixMain,1000);setTimeout(fixMain,3000);return;}"
        js += "function fixCanvas(){var c=document.querySelector('canvas');if(!c){setTimeout(fixCanvas,500);return;}if(!document.getElementById('hh-css2')){var s=document.createElement('style');s.id='hh-css2';s.textContent='\(c2)';document.head.appendChild(s);}"
        js += "if(!window.hhBound){window.hhBound=true;window.hhT1=null;window.hhT2=null;window.hhHeld={};window.hhWasMoving=false;"
        js += "function clearRun(){if(window.hhT1){clearTimeout(window.hhT1);window.hhT1=null;}if(window.hhT2){clearTimeout(window.hhT2);window.hhT2=null;}}"
        js += "function fm(t,x,y){var o={bubbles:true,cancelable:true,view:window,clientX:x,clientY:y,screenX:x,screenY:y,button:0,buttons:t==='mouseup'?0:1};c.dispatchEvent(new MouseEvent(t,o));window.dispatchEvent(new MouseEvent(t,o));}"
        js += "function fk(k,cd,kc,tp,tgt){var el=tgt||c;var cc=(tp==='keypress')?kc:0;var ev=new KeyboardEvent(tp,{key:k,code:cd,keyCode:kc,charCode:cc,which:kc,bubbles:true,cancelable:true});el.dispatchEvent(ev);if(el!==document)document.dispatchEvent(ev);if(el!==window)window.dispatchEvent(ev);}"
        js += "setInterval(function(){if(!window.hhHeld['a']&&!window.hhHeld['d']&&window.hhWasMoving){window.hhWasMoving=false;clearRun();fk('a','KeyA',65,'keyup');fk('d','KeyD',68,'keyup');}},250);"
        js += "window.addEventListener('message',function(e){var d=e.data;if(!d||!d.hh)return;"
        js += "if(d.hh==='fps'){window.__hhMaxFPS=!!d.max;}"
js += "if(d.hh==='key'){if(d.tp==='keydown'){window.hhHeld[d.k]=true;if(d.k==='a'||d.k==='d')window.hhWasMoving=true;c.focus();fk(d.k,d.cd,d.kc,'keydown');}else{window.hhHeld[d.k]=false;if(d.k==='a'||d.k==='d')clearRun();fk(d.k,d.cd,d.kc,'keyup');}}"
js += "if(d.hh==='run'){clearRun();window.hhHeld[d.k]=true;window.hhWasMoving=true;c.focus();fk(d.k,d.cd,d.kc,'keydown');window.hhT1=setTimeout(function(){if(!window.hhHeld[d.k]){fk(d.k,d.cd,d.kc,'keyup');return;}fk(d.k,d.cd,d.kc,'keyup');window.hhT2=setTimeout(function(){if(window.hhHeld[d.k])fk(d.k,d.cd,d.kc,'keydown');},32);},32);}"
js += "if(d.hh==='stopall'){clearRun();window.hhHeld={};window.hhWasMoving=false;fk('a','KeyA',65,'keyup');fk('d','KeyD',68,'keyup');fk('w','KeyW',87,'keyup');fk('s','KeyS',83,'keyup');}"
js += "if(d.hh==='chat'&&d.msg){c.focus();fk('Enter','Enter',13,'keydown',c);fk('Enter','Enter',13,'keypress',c);fk('Enter','Enter',13,'keyup',c);var gi=document.activeElement;if(!gi||(gi.tagName!=='INPUT'&&gi.tagName!=='TEXTAREA'&&!gi.isContentEditable)){gi=document.querySelector('input,textarea,[contenteditable=true]');}if(!gi){var r=c.getBoundingClientRect(),cx=r.left+r.width0.14,cy=r.top+r.height0.95;fm('mousemove',cx,cy);fm('mousedown',cx,cy);fm('mouseup',cx,cy);fm('click',cx,cy);}setTimeout(function(){var inp=document.activeElement;if(!inp||(inp.tagName!=='INPUT'&&inp.tagName!=='TEXTAREA'&&!inp.isContentEditable)){inp=document.querySelector('input,textarea,[contenteditable=true]');}var tgt=inp||c;if(tgt.focus)tgt.focus();if(inp&&(inp.tagName==='INPUT'||inp.tagName==='TEXTAREA')){var setter=Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype,'value').set;if(setter&&inp.tagName==='INPUT')setter.call(inp,d.msg);else inp.value=d.msg;}else if(inp&&inp.isContentEditable){inp.textContent=d.msg;}for(var i=0;i<d.msg.length;i++){var ch=d.msg[i],cc=ch.charCodeAt(0),uc=ch.toUpperCase().charCodeAt(0);fk(ch,'Key'+ch.toUpperCase(),uc,'keydown',tgt);fk(ch,'Key'+ch.toUpperCase(),cc,'keypress',tgt);fk(ch,'Key'+ch.toUpperCase(),uc,'keyup',tgt);}try{tgt.dispatchEvent(new Event('input',{bubbles:true}));tgt.dispatchEvent(new Event('change',{bubbles:true}));}catch(err){}setTimeout(function(){fk('Enter','Enter',13,'keydown',tgt);fk('Enter','Enter',13,'keypress',tgt);fk('Enter','Enter',13,'keyup',tgt);c.focus();},150);},220);}"
js += "});}}"
js += "fixCanvas();})();"
return js
}
func postToAllFrames(jsonPayload: String) {
let js = "(function(){var p=(jsonPayload);function b(w){try{w.postMessage(p,'*');}catch(e){}for(var i=0;i<w.frames.length;i++){try{b(w.frames[i]);}catch(e){}}}b(window);})();"
webView.evaluateJavaScript(js, completionHandler: nil)
}
func sendGameKey(key: String, code: String, keyCode: Int, isDown: Bool) {
let dict: [String: Any] = [
"hh": "key",
"k": key,
"cd": code,
"kc": keyCode,
"tp": isDown ? "keydown" : "keyup"
]
if let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
let json = String(data: data, encoding: .utf8) {
postToAllFrames(jsonPayload: json)
}
}
func sendGameRun(key: String, code: String, keyCode: Int) {
let dict: [String: Any] = [
"hh": "run",
"k": key,
"cd": code,
"kc": keyCode
]
if let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
let json = String(data: data, encoding: .utf8) {
postToAllFrames(jsonPayload: json)
}
}
func sendStopAllDirections() {
let dict: [String: Any] = ["hh": "stopall"]
if let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
let json = String(data: data, encoding: .utf8) {
postToAllFrames(jsonPayload: json)
}
}
func saveLayout() {
let ud = UserDefaults.standard
ud.set(isDpad, forKey: "hh_isDpad")
ud.set(joyJump, forKey: "hh_joyJump")
ud.set(joyDrop, forKey: "hh_joyDrop")
ud.set(graphicsQuality, forKey: "hh_graphicsQuality")
ud.set(isMaxFPS, forKey: "hh_isMaxFPS")
ud.set(Double(sideOffset), forKey: "hh_sideOffset")
var savedPoints: [String: [Double]] = [:]
for (id, pt) in customOrigins {
savedPoints[id] = [Double(pt.x), Double(pt.y)]
}
ud.set(savedPoints, forKey: "hh_customOrigins")
var savedScales: [String: Double] = [:]
for (id, sc) in customScales {
savedScales[id] = Double(sc)
}
ud.set(savedScales, forKey: "hh_customScales")
}
func loadSavedLayout() {
let ud = UserDefaults.standard
if ud.object(forKey: "hh_isDpad") != nil {
isDpad = ud.bool(forKey: "hh_isDpad")
btnMode.setTitle(isDpad ? "Mode: D-PAD (Tap to Switch)" : "Mode: JOYSTICK (Tap to Switch)", for: .normal)
for b in dpadButtons { b.isHidden = !isDpad }
joyBase.isHidden = isDpad
}
if ud.object(forKey: "hh_joyJump") != nil {
joyJump = ud.bool(forKey: "hh_joyJump")
btnJoyJump.setTitle(joyJump ? "Joy Jump: ON" : "Joy Jump: OFF", for: .normal)
}
if ud.object(forKey: "hh_joyDrop") != nil {
joyDrop = ud.bool(forKey: "hh_joyDrop")
btnJoyDrop.setTitle(joyDrop ? "Joy Drop: ON" : "Joy Drop: OFF", for: .normal)
}
updateQualityAndFPSUI()
if ud.object(forKey: "hh_sideOffset") != nil {
sideOffset = CGFloat(ud.double(forKey: "hh_sideOffset"))
}
if let savedScales = ud.dictionary(forKey: "hh_customScales") as? [String: Double] {
for (id, sc) in savedScales {
customScales[id] = CGFloat(sc)
}
}
applyOffsetsAndScales()
if let savedPoints = ud.dictionary(forKey: "hh_customOrigins") as? [String: [Double]] {
for (id, arr) in savedPoints {
if arr.count == 2, let v = allControls[id] {
let pt = CGPoint(x: arr[0], y: arr[1])
customOrigins[id] = pt
var f = v.frame
f.origin = pt
v.frame = f
}
}
}
}
func attachEditGestures(to view: UIView) {
let pan = UIPanGestureRecognizer(target: self, action: #selector(handleDrag))
pan.isEnabled = false
view.addGestureRecognizer(pan)
allDragGestures.append(pan)
let tap = UITapGestureRecognizer(target: self, action: #selector(handleSelectControl))
tap.isEnabled = false
view.addGestureRecognizer(tap)
allSelectGestures.append(tap)
}
func setupNativeControllers() {
let w = view.bounds.width
let h = view.bounds.height
padView = PassthroughView(frame: view.bounds)
padView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
view.addSubview(padView)
let specs: [(id: String, title: String, rect: CGRect, bg: UIColor, round: Bool, isDp: Bool, k: String, cd: String, kc: Int)] = [
("dp_u", "UP", CGRect(x: 84, y: h - 200, width: 48, height: 48), UIColor(white: 0.1, alpha: 0.55), false, true, "w", "KeyW", 87),
("dp_d", "DN", CGRect(x: 84, y: h - 100, width: 48, height: 48), UIColor(white: 0.1, alpha: 0.55), false, true, "s", "KeyS", 83),
("dp_l", "LT", CGRect(x: 34, y: h - 150, width: 48, height: 48), UIColor(white: 0.1, alpha: 0.55), false, true, "a", "KeyA", 65),
("dp_r", "RT", CGRect(x: 134, y: h - 150, width: 48, height: 48), UIColor(white: 0.1, alpha: 0.55), false, true, "d", "KeyD", 68),
("hp", "HP", CGRect(x: 38, y: h - 262, width: 46, height: 46), UIColor(red: 0.2, green: 0.75, blue: 0.35, alpha: 0.48), true, false, ",", "Comma", 188),
("pet", "PET", CGRect(x: 94, y: h - 262, width: 46, height: 46), UIColor(red: 0.9, green: 0.55, blue: 0.15, alpha: 0.48), true, false, ".", "Period", 190),
("swp", "SWAP", CGRect(x: 150, y: h - 262, width: 46, height: 46), UIColor(red: 0.65, green: 0.35, blue: 0.9, alpha: 0.48), true, false, "q", "KeyQ", 81),
("emo", "EMO", CGRect(x: 206, y: h - 262, width: 46, height: 46), UIColor(white: 0.12, alpha: 0.52), true, false, "v", "KeyV", 86),
("atk", "ATK", CGRect(x: w - 100, y: h - 132, width: 76, height: 76), UIColor(red: 0.9, green: 0.25, blue: 0.25, alpha: 0.48), true, false, " ", "Space", 32),
("jmp", "JUMP", CGRect(x: w - 92, y: h - 208, width: 62, height: 62), UIColor(red: 0.25, green: 0.65, blue: 0.95, alpha: 0.48), true, false, "w", "KeyW", 87),
("b1", "1", CGRect(x: w - 164, y: h - 112, width: 52, height: 52), UIColor(white: 0.12, alpha: 0.52), true, false, "n", "KeyN", 78),
("b2", "2", CGRect(x: w - 156, y: h - 178, width: 52, height: 52), UIColor(white: 0.12, alpha: 0.52), true, false, "m", "KeyM", 77),
("b3", "3", CGRect(x: w - 218, y: h - 132, width: 50, height: 50), UIColor(white: 0.12, alpha: 0.52), true, false, "b", "KeyB", 66),
("loot", "LOOT", CGRect(x: w - 148, y: h - 236, width: 46, height: 46), UIColor(white: 0.12, alpha: 0.52), true, false, "e", "KeyE", 69),
("talk", "TALK", CGRect(x: w - 202, y: h - 196, width: 46, height: 46), UIColor(red: 0.9, green: 0.78, blue: 0.2, alpha: 0.48), true, false, "f", "KeyF", 70)
]
for sp in specs {
let btn = GamePadButton(frame: sp.rect)
btn.setTitle(sp.title, for: .normal)
btn.setTitleColor(.white, for: .normal)
btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: sp.title.count > 2 ? 11 : 14)
btn.backgroundColor = sp.bg
btn.isRound = sp.round
btn.layer.cornerRadius = sp.round ? sp.rect.width / 2 : 14
btn.layer.borderWidth = 2
btn.layer.borderColor = UIColor.white.withAlphaComponent(0.55).cgColor
btn.keyChar = sp.k
btn.keyCodeStr = sp.cd
btn.keyCodeInt = sp.kc
btn.addTarget(self, action: #selector(btnDown), for: .touchDown)
btn.addTarget(self, action: #selector(btnUp), for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])
btn.accessibilityIdentifier = sp.id
attachEditGestures(to: btn)
padView.addSubview(btn)
allControls[sp.id] = btn
defaultFrames[sp.id] = sp.rect
if sp.isDp { dpadButtons.append(btn) }
}
let runRect = CGRect(x: w - 92, y: h - 266, width: 54, height: 44)
btnRun = UIButton(frame: runRect)
btnRun.setTitle("RUN", for: .normal)
btnRun.setTitleColor(.white, for: .normal)
btnRun.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11)
btnRun.backgroundColor = UIColor(white: 0.12, alpha: 0.55)
btnRun.layer.cornerRadius = 22
btnRun.layer.borderWidth = 2
btnRun.layer.borderColor = UIColor.white.withAlphaComponent(0.55).cgColor
btnRun.accessibilityIdentifier = "run"
btnRun.addTarget(self, action: #selector(toggleAutoRun), for: .touchUpInside)
attachEditGestures(to: btnRun)
padView.addSubview(btnRun)
allControls["run"] = btnRun
defaultFrames["run"] = runRect
let jbRect = CGRect(x: 40, y: h - 186, width: 124, height: 124)
joyBase = JoystickControl(frame: jbRect)
joyBase.backgroundColor = UIColor(white: 0.1, alpha: 0.45)
joyBase.layer.cornerRadius = 62
joyBase.layer.borderWidth = 2
joyBase.layer.borderColor = UIColor.white.withAlphaComponent(0.55).cgColor
joyBase.isHidden = true
joyBase.accessibilityIdentifier = "joy"
joyBase.onUpdate = { [weak self] loc, active in
self?.updateJoystick(loc: loc, active: active)
}
attachEditGestures(to: joyBase)
padView.addSubview(joyBase)
allControls["joy"] = joyBase
defaultFrames["joy"] = jbRect
joyKnob = UIView(frame: CGRect(x: 37, y: 37, width: 50, height: 50))
joyKnob.backgroundColor = UIColor.white.withAlphaComponent(0.68)
joyKnob.layer.cornerRadius = 25
joyKnob.layer.borderWidth = 2
joyKnob.layer.borderColor = UIColor.white.cgColor
joyKnob.isUserInteractionEnabled = false
joyBase.addSubview(joyKnob)
let btnUI = makeTopPill(title: "UI", x: w / 2 - 92)
btnUI.addTarget(self, action: #selector(toggleMenu), for: .touchUpInside)
view.addSubview(btnUI)
btnTog = makeTopPill(title: "PAD", x: w / 2 - 27)
btnTog.addTarget(self, action: #selector(togglePad), for: .touchUpInside)
view.addSubview(btnTog)
btnChatTop = makeTopPill(title: "CHAT", x: w / 2 + 38)
btnChatTop.addTarget(self, action: #selector(toggleChat), for: .touchUpInside)
view.addSubview(btnChatTop)
setupEditBar(w: w)
setupMenu(w: w, h: h)
setupChatBar(w: w)
}
func setupEditBar(w: CGFloat) {
editBar = UIView(frame: CGRect(x: (w - 340) / 2, y: 46, width: 340, height: 42))
editBar.backgroundColor = UIColor.black.withAlphaComponent(0.92)
editBar.layer.cornerRadius = 21
editBar.layer.borderWidth = 2
editBar.layer.borderColor = UIColor.systemYellow.cgColor
editBar.isHidden = true
view.addSubview(editBar)
lblSelectedBtn = UILabel(frame: CGRect(x: 12, y: 4, width: 156, height: 34))
lblSelectedBtn.text = "Tap button: ATK 100%"
lblSelectedBtn.textColor = .white
lblSelectedBtn.font = UIFont.boldSystemFont(ofSize: 11)
lblSelectedBtn.adjustsFontSizeToFitWidth = true
editBar.addSubview(lblSelectedBtn)
let btnMinus = UIButton(frame: CGRect(x: 172, y: 6, width: 42, height: 30))
btnMinus.setTitle("-", for: .normal)
btnMinus.setTitleColor(.white, for: .normal)
btnMinus.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
btnMinus.backgroundColor = UIColor.white.withAlphaComponent(0.18)
btnMinus.layer.cornerRadius = 15
btnMinus.addTarget(self, action: #selector(selectedScaleMinus), for: .touchUpInside)
editBar.addSubview(btnMinus)
let btnPlus = UIButton(frame: CGRect(x: 220, y: 6, width: 42, height: 30))
btnPlus.setTitle("+", for: .normal)
btnPlus.setTitleColor(.white, for: .normal)
btnPlus.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
btnPlus.backgroundColor = UIColor.white.withAlphaComponent(0.18)
btnPlus.layer.cornerRadius = 15
btnPlus.addTarget(self, action: #selector(selectedScalePlus), for: .touchUpInside)
editBar.addSubview(btnPlus)
let btnDone = UIButton(frame: CGRect(x: 268, y: 6, width: 64, height: 30))
btnDone.setTitle("DONE", for: .normal)
btnDone.setTitleColor(.black, for: .normal)
btnDone.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11)
btnDone.backgroundColor = UIColor(red: 0.18, green: 0.85, blue: 0.45, alpha: 1.0)
btnDone.layer.cornerRadius = 15
btnDone.addTarget(self, action: #selector(finishEditLayout), for: .touchUpInside)
editBar.addSubview(btnDone)
}
func displayName(for id: String) -> String {
if id == "joy" { return "JOYSTICK" }
if id == "run" { return "RUN" }
if let btn = allControls[id] as? UIButton, let t = btn.title(for: .normal) {
return t
}
return id.uppercased()
}
func updateSelectedLabel() {
let sc = customScales[selectedControlId] ?? 1.0
lblSelectedBtn.text = "Selected: (displayName(for: selectedControlId)) ((Int(round(sc * 100)))%)"
}
func updateEditVisuals() {
updateSelectedLabel()
for (id, v) in allControls {
if isEditingLayout {
v.layer.borderColor = (id == selectedControlId)
? UIColor.systemYellow.cgColor
: UIColor.cyan.withAlphaComponent(0.8).cgColor
} else {
if id == "run" && autoRun {
v.layer.borderColor = UIColor.systemYellow.cgColor
} else {
v.layer.borderColor = UIColor.white.withAlphaComponent(0.55).cgColor
}
}
}
}
@objc func handleSelectControl(_ g: UITapGestureRecognizer) {
guard isEditingLayout, let id = g.view?.accessibilityIdentifier else { return }
selectedControlId = id
updateEditVisuals()
}
@objc func handleDrag(_ g: UIPanGestureRecognizer) {
guard isEditingLayout, let target = g.view, let id = target.accessibilityIdentifier else { return }
if g.state == .began {
selectedControlId = id
updateEditVisuals()
}
let tr = g.translation(in: padView)
var center = CGPoint(x: target.center.x + tr.x, y: target.center.y + tr.y)
let halfW = target.bounds.width / 2
let halfH = target.bounds.height / 2
center.x = max(halfW, min(padView.bounds.width - halfW, center.x))
center.y = max(halfH, min(padView.bounds.height - halfH, center.y))
target.center = center
g.setTranslation(.zero, in: padView)
customOrigins[id] = target.frame.origin
if g.state == .ended || g.state == .cancelled {
saveLayout()
}
}
@objc func selectedScaleMinus() {
let cur = customScales[selectedControlId] ?? 1.0
let next = max(0.6, ((cur - 0.1) * 10).rounded() / 10)
customScales[selectedControlId] = next
applyScale(to: selectedControlId)
updateSelectedLabel()
saveLayout()
}
@objc func selectedScalePlus() {
let cur = customScales[selectedControlId] ?? 1.0
let next = min(1.8, ((cur + 0.1) * 10).rounded() / 10)
customScales[selectedControlId] = next
applyScale(to: selectedControlId)
updateSelectedLabel()
saveLayout()
}
func applyScale(to id: String) {
guard let v = allControls[id], let def = defaultFrames[id] else { return }
let sc = customScales[id] ?? 1.0
let newW = def.width * sc
let newH = def.height * sc
let center = v.center
v.frame = CGRect(x: center.x - newW / 2, y: center.y - newH / 2, width: newW, height: newH)
if customOrigins[id] != nil {
customOrigins[id] = v.frame.origin
}
if let gb = v as? GamePadButton {
gb.layer.cornerRadius = gb.isRound ? newW / 2 : 14 * sc
let baseFont: CGFloat = (gb.title(for: .normal)?.count ?? 0) > 2 ? 11 : 14
gb.titleLabel?.font = UIFont.boldSystemFont(ofSize: baseFont * sc)
} else if id == "run", let rb = v as? UIButton {
rb.layer.cornerRadius = newH / 2
rb.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11 * sc)
} else if id == "joy" {
joyBase.layer.cornerRadius = newW / 2
let knobSize = 50 * sc
joyKnob.frame = CGRect(x: (newW - knobSize) / 2, y: (newH - knobSize) / 2, width: knobSize, height: knobSize)
joyKnob.layer.cornerRadius = knobSize / 2
}
}
func applyOffsetsAndScales() {
let midX = view.bounds.width / 2
for (id, def) in defaultFrames {
guard let v = allControls[id] else { continue }
var f = def
if def.midX < midX {
f.origin.x += sideOffset
} else {
f.origin.x -= sideOffset
}
v.frame = f
applyScale(to: id)
}
lblOffset.text = "Side Offset: (Int(sideOffset))px"
}
@objc func toggleAutoRun() {
guard !isEditingLayout else {
selectedControlId = "run"
updateEditVisuals()
return
}
autoRun.toggle()
btnRun.backgroundColor = autoRun ? UIColor(red: 0.95, green: 0.65, blue: 0.1, alpha: 0.85) : UIColor(white: 0.12, alpha: 0.55)
btnRun.layer.borderColor = autoRun ? UIColor.systemYellow.cgColor : UIColor.white.withAlphaComponent(0.55).cgColor
btnRun.setTitle(autoRun ? "RUN:ON" : "RUN", for: .normal)
}
@objc func btnDown(_ sender: GamePadButton) {
if isEditingLayout {
if let id = sender.accessibilityIdentifier {
selectedControlId = id
updateEditVisuals()
}
return
}
sender.alpha = 0.65
if autoRun && (sender.keyChar == "a" || sender.keyChar == "d") {
sendGameRun(key: sender.keyChar, code: sender.keyCodeStr, keyCode: sender.keyCodeInt)
return
}
sendGameKey(key: sender.keyChar, code: sender.keyCodeStr, keyCode: sender.keyCodeInt, isDown: true)
}
@objc func btnUp(_ sender: GamePadButton) {
sender.alpha = 1.0
guard !isEditingLayout else { return }
sendGameKey(key: sender.keyChar, code: sender.keyCodeStr, keyCode: sender.keyCodeInt, isDown: false)
}
func updateJoystick(loc: CGPoint, active: Bool) {
let radius = joyBase.bounds.width / 2
let center = CGPoint(x: radius, y: radius)
if !active {
joyKnob.center = center
setJoyKey("w", code: "KeyW", kc: 87, down: false)
setJoyKey("a", code: "KeyA", kc: 65, down: false)
setJoyKey("s", code: "KeyS", kc: 83, down: false)
setJoyKey("d", code: "KeyD", kc: 68, down: false)
return
}
var dx = loc.x - center.x
var dy = loc.y - center.y
let dist = hypot(dx, dy)
let maxR = radius - joyKnob.bounds.width / 2
if dist > maxR && dist > 0 {
dx = dx / dist * maxR
dy = dy / dist * maxR
}
joyKnob.center = CGPoint(x: center.x + dx, y: center.y + dy)
let deadzone = radius * 0.28
let wantL = dx < -deadzone
let wantR = dx > deadzone
let wantU = joyJump && (dy < -radius * 0.45)
let wantD = joyDrop && (dy > radius * 0.45)
setJoyKey("a", code: "KeyA", kc: 65, down: wantL)
setJoyKey("d", code: "KeyD", kc: 68, down: wantR)
setJoyKey("w", code: "KeyW", kc: 87, down: wantU)
setJoyKey("s", code: "KeyS", kc: 83, down: wantD)
}
func setJoyKey(_ k: String, code: String, kc: Int, down: Bool) {
if joyStates[k] == down { return }
joyStates[k] = down
if down && autoRun && (k == "a" || k == "d") {
sendGameRun(key: k, code: code, keyCode: kc)
} else {
sendGameKey(key: k, code: code, keyCode: kc, isDown: down)
}
}
func makeTopPill(title: String, x: CGFloat) -> UIButton {
let b = UIButton(frame: CGRect(x: x, y: 12, width: 54, height: 28))
b.setTitle(title, for: .normal)
b.setTitleColor(.white, for: .normal)
b.titleLabel?.font = UIFont.boldSystemFont(ofSize: 11)
b.backgroundColor = UIColor.black.withAlphaComponent(0.68)
b.layer.cornerRadius = 14
b.layer.borderWidth = 1.5
b.layer.borderColor = UIColor.white.withAlphaComponent(0.6).cgColor
return b
}
func setupMenu(w: CGFloat, h: CGFloat) {
menuView = UIView(frame: CGRect(x: (w - 300) / 2, y: (h - 284) / 2, width: 300, height: 284))
menuView.backgroundColor = UIColor(white: 0.08, alpha: 0.94)
menuView.layer.cornerRadius = 16
menuView.layer.borderWidth = 2
menuView.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
menuView.isHidden = true
view.addSubview(menuView)
let title = UILabel(frame: CGRect(x: 12, y: 10, width: 276, height: 18))
title.text = "Custom Mobile UI (Auto-Saved)"
title.textColor = .lightGray
title.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
title.textAlignment = .center
menuView.addSubview(title)
btnEdit = makeMenuBtn(title: "Customize Size & Position", frame: CGRect(x: 14, y: 34, width: 272, height: 32))
btnEdit.addTarget(self, action: #selector(toggleEditLayout), for: .touchUpInside)
menuView.addSubview(btnEdit)
btnMode = makeMenuBtn(title: "Mode: D-PAD (Tap to Switch)", frame: CGRect(x: 14, y: 72, width: 272, height: 32))
btnMode.addTarget(self, action: #selector(switchMode), for: .touchUpInside)
menuView.addSubview(btnMode)
btnJoyJump = makeMenuBtn(title: "Joy Jump: ON", frame: CGRect(x: 14, y: 110, width: 132, height: 32))
btnJoyJump.addTarget(self, action: #selector(toggleJoyJump), for: .touchUpInside)
menuView.addSubview(btnJoyJump)
btnJoyDrop = makeMenuBtn(title: "Joy Drop: ON", frame: CGRect(x: 154, y: 110, width: 132, height: 32))
btnJoyDrop.addTarget(self, action: #selector(toggleJoyDrop), for: .touchUpInside)
menuView.addSubview(btnJoyDrop)
btnQuality = makeMenuBtn(title: "Quality: MEDIUM", frame: CGRect(x: 14, y: 148, width: 148, height: 32))
btnQuality.addTarget(self, action: #selector(cycleGraphicsQuality), for: .touchUpInside)
menuView.addSubview(btnQuality)
btnFPS = makeMenuBtn(title: "FPS: 60", frame: CGRect(x: 168, y: 148, width: 118, height: 32))
btnFPS.addTarget(self, action: #selector(toggleFPSMode), for: .touchUpInside)
menuView.addSubview(btnFPS)
lblOffset = UILabel(frame: CGRect(x: 14, y: 186, width: 272, height: 16))
lblOffset.text = "Side Offset: 0px"
lblOffset.textColor = .white
lblOffset.font = UIFont.systemFont(ofSize: 11)
lblOffset.textAlignment = .center
menuView.addSubview(lblOffset)
let btnMinus = makeMenuBtn(title: "-", frame: CGRect(x: 14, y: 204, width: 84, height: 28))
btnMinus.addTarget(self, action: #selector(offsetMinus), for: .touchUpInside)
menuView.addSubview(btnMinus)
let btnPlus = makeMenuBtn(title: "+", frame: CGRect(x: 108, y: 204, width: 84, height: 28))
btnPlus.addTarget(self, action: #selector(offsetPlus), for: .touchUpInside)
menuView.addSubview(btnPlus)
let btnReset = makeMenuBtn(title: "Reset All", frame: CGRect(x: 202, y: 204, width: 84, height: 28))
btnReset.addTarget(self, action: #selector(resetLayout), for: .touchUpInside)
menuView.addSubview(btnReset)
let btnClose = makeMenuBtn(title: "Close Menu", frame: CGRect(x: 14, y: 240, width: 272, height: 28))
btnClose.addTarget(self, action: #selector(closeMenu), for: .touchUpInside)
menuView.addSubview(btnClose)
}
func updateQualityAndFPSUI() {
switch graphicsQuality {
case 0:
btnQuality.setTitle("Quality: LOW", for: .normal)
btnQuality.backgroundColor = UIColor(red: 0.18, green: 0.72, blue: 0.4, alpha: 0.45)
case 1:
btnQuality.setTitle("Quality: MEDIUM", for: .normal)
btnQuality.backgroundColor = UIColor(red: 0.2, green: 0.55, blue: 0.9, alpha: 0.45)
default:
btnQuality.setTitle("Quality: HIGH", for: .normal)
btnQuality.backgroundColor = UIColor(red: 0.9, green: 0.45, blue: 0.15, alpha: 0.45)
}
btnFPS.setTitle(isMaxFPS ? "FPS: 120 MAX" : "FPS: 60", for: .normal)
btnFPS.backgroundColor = isMaxFPS ? UIColor(red: 0.65, green: 0.35, blue: 0.9, alpha: 0.45) : UIColor.white.withAlphaComponent(0.14)
}
@objc func cycleGraphicsQuality() {
graphicsQuality = (graphicsQuality + 1) % 3
saveLayout()
updateQualityAndFPSUI()
let label = graphicsQuality == 0 ? "LOW (Anti-Crash)" : (graphicsQuality == 1 ? "MEDIUM (Balanced)" : "HIGH")
let alert = UIAlertController(
title: "Graphics Quality: (label)",
message: "Force-close and reopen the app once so the new WebGL resolution and RAM settings take full effect.",
preferredStyle: .alert
)
alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
self?.menuView.isHidden = true
})
present(alert, animated: true)
}
@objc func toggleFPSMode() {
isMaxFPS.toggle()
saveLayout()
updateQualityAndFPSUI()
let dict: [String: Any] = ["hh": "fps", "max": isMaxFPS]
if let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
let json = String(data: data, encoding: .utf8) {
postToAllFrames(jsonPayload: json)
}
}
func makeMenuBtn(title: String, frame: CGRect) -> UIButton {
let b = UIButton(frame: frame)
b.setTitle(title, for: .normal)
b.setTitleColor(.white, for: .normal)
b.titleLabel?.font = UIFont.boldSystemFont(ofSize: 12)
b.backgroundColor = UIColor.white.withAlphaComponent(0.14)
b.layer.cornerRadius = 14
b.layer.borderWidth = 1
b.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
return b
}
func setupChatBar(w: CGFloat) {
chatBar = UIView(frame: CGRect(x: (w - 300) / 2, y: 46, width: 300, height: 40))
chatBar.backgroundColor = UIColor.black.withAlphaComponent(0.92)
chatBar.layer.cornerRadius = 20
chatBar.layer.borderWidth = 2
chatBar.layer.borderColor = UIColor.white.cgColor
chatBar.isHidden = true
view.addSubview(chatBar)
chatField = UITextField(frame: CGRect(x: 14, y: 4, width: 212, height: 32))
chatField.textColor = .white
chatField.font = UIFont.systemFont(ofSize: 16)
chatField.attributedPlaceholder = NSAttributedString(string: "Type message...", attributes: [.foregroundColor: UIColor.lightGray])
chatField.returnKeyType = .send
chatField.delegate = self
chatBar.addSubview(chatField)
let btnSend = UIButton(frame: CGRect(x: 230, y: 6, width: 62, height: 28))
btnSend.setTitle("SEND", for: .normal)
btnSend.setTitleColor(.black, for: .normal)
btnSend.titleLabel?.font = UIFont.boldSystemFont(ofSize: 12)
btnSend.backgroundColor = UIColor(red: 0.18, green: 0.8, blue: 0.44, alpha: 1.0)
btnSend.layer.cornerRadius = 14
btnSend.addTarget(self, action: #selector(sendChatAction), for: .touchUpInside)
chatBar.addSubview(btnSend)
}
@objc func toggleMenu() {
chatBar.isHidden = true
chatField.resignFirstResponder()
menuView.isHidden.toggle()
}
@objc func closeMenu() {
menuView.isHidden = true
}
@objc func togglePad() {
padVisible.toggle()
padView.isHidden = !padVisible
btnTog.alpha = padVisible ? 1.0 : 0.55
if !padVisible {
sendStopAllDirections()
}
}
@objc func toggleChat() {
menuView.isHidden = true
chatBar.isHidden.toggle()
if !chatBar.isHidden {
chatField.becomeFirstResponder()
} else {
chatField.resignFirstResponder()
}
}
@objc func sendChatAction() {
let msg = (chatField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
chatField.text = ""
chatField.resignFirstResponder()
chatBar.isHidden = true
guard !msg.isEmpty else { return }
let dict: [String: Any] = ["hh": "chat", "msg": msg]
if let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
let json = String(data: data, encoding: .utf8) {
postToAllFrames(jsonPayload: json)
}
}
func textFieldShouldReturn(_ textField: UITextField) -> Bool {
sendChatAction()
return true
}
@objc func toggleEditLayout() {
isEditingLayout = true
menuView.isHidden = true
padView.isHidden = false
padVisible = true
editBar.isHidden = false
for g in allDragGestures { g.isEnabled = true }
for g in allSelectGestures { g.isEnabled = true }
updateEditVisuals()
}
@objc func finishEditLayout() {
isEditingLayout = false
editBar.isHidden = true
for g in allDragGestures { g.isEnabled = false }
for g in allSelectGestures { g.isEnabled = false }
updateEditVisuals()
saveLayout()
}
@objc func switchMode() {
sendStopAllDirections()
isDpad.toggle()
btnMode.setTitle(isDpad ? "Mode: D-PAD (Tap to Switch)" : "Mode: JOYSTICK (Tap to Switch)", for: .normal)
for b in dpadButtons { b.isHidden = !isDpad }
joyBase.isHidden = isDpad
saveLayout()
}
@objc func toggleJoyJump() {
joyJump.toggle()
btnJoyJump.setTitle(joyJump ? "Joy Jump: ON" : "Joy Jump: OFF", for: .normal)
saveLayout()
}
@objc func toggleJoyDrop() {
joyDrop.toggle()
btnJoyDrop.setTitle(joyDrop ? "Joy Drop: ON" : "Joy Drop: OFF", for: .normal)
saveLayout()
}
@objc func offsetMinus() {
sideOffset = max(-20, sideOffset - 8)
customOrigins.removeAll()
applyOffsetsAndScales()
saveLayout()
}
@objc func offsetPlus() {
sideOffset = min(80, sideOffset + 8)
customOrigins.removeAll()
applyOffsetsAndScales()
saveLayout()
}
@objc func resetLayout() {
sideOffset = 0
customOrigins.removeAll()
customScales.removeAll()
applyOffsetsAndScales()
saveLayout()
}
}
class PassthroughView: UIView {
override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
let hit = super.hitTest(point, with: event)
return hit === self ? nil : hit
}
}
class GamePadButton: UIButton {
var keyChar: String = ""
var keyCodeStr: String = ""
var keyCodeInt: Int = 0
var isRound: Bool = true
}
class JoystickControl: UIView {
var onUpdate: ((CGPoint, Bool) -> Void)?
override func touchesBegan(_ touches: Set, with event: UIEvent?) {
guard let t = touches.first else { return }
onUpdate?(t.location(in: self), true)
}
override func touchesMoved(_ touches: Set, with event: UIEvent?) {
guard let t = touches.first else { return }
onUpdate?(t.location(in: self), true)
}
override func touchesEnded(_ touches: Set, with event: UIEvent?) {
onUpdate?(.zero, false)
}
override func touchesCancelled(_ touches: Set, with event: UIEvent?) {
onUpdate?(.zero, false)
}
}
