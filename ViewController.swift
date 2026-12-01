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

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let script = WKUserScript(source: buildJS(), injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        config.userContentController.addUserScript(script)

        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.backgroundColor = .black
        webView.navigationDelegate = self

        view.addSubview(webView)

        if let url = URL(string: gameURL) {
            webView.load(URLRequest(url: url))
        }
    }

    func buildJS() -> String {
        let css1 = [
            "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;}",
            "iframe[src*='facebook'],.fb-page,.fb_iframe_widget,footer,.footer,header,nav,.itchio_bar{display:none!important;}",
            "iframe:not([src*='facebook']){width:100vw!important;height:calc(100vh + 36px)!important;max-width:100vw!important;max-height:none!important;position:fixed!important;top:0!important;left:0!important;border:none!important;z-index:1!important;}"
        ].joined()

        let css2 = [
            "html,body{margin:0!important;padding:0!important;width:100vw!important;height:100vh!important;overflow:hidden!important;background:#000!important;}",
            ".footer,.itchio_bar,a[href*='itch.io'],button[title*='Fullscreen']{display:none!important;}",
            "canvas{width:100vw!important;height:100vh!important;max-width:100vw!important;max-height:100vh!important;object-fit:fill!important;position:fixed!important;top:0!important;left:0!important;}",
            "#hh-pad{position:fixed;inset:0;pointer-events:none;z-index:999999;font-family:sans-serif;}",
            "#joy-b{pointer-events:auto;position:fixed;left:36px;bottom:34px;width:124px;height:124px;border-radius:50%;background:rgba(255,255,255,0.18);border:2px solid rgba(255,255,255,0.45);touch-action:none;}",
            "#joy-k{position:absolute;left:37px;top:37px;width:50px;height:50px;border-radius:50%;background:rgba(255,255,255,0.62);border:2px solid #fff;pointer-events:none;}",
            ".hb{pointer-events:auto;position:fixed;background:rgba(255,255,255,0.24);border:2px solid rgba(255,255,255,0.52);color:#fff;font-weight:bold;font-size:14px;display:flex;align-items:center;justify-content:center;border-radius:50%;touch-action:none;}",
            ".hb:active,.hb.on{background:rgba(255,255,255,0.65);transform:scale(0.92);}",
            "#b-atk{width:76px;height:76px;right:24px;bottom:28px;background:rgba(255,80,80,0.38);}",
            "#b-jmp{width:62px;height:62px;right:30px;bottom:118px;background:rgba(80,180,255,0.38);font-size:12px;}",
            "#b-1{width:52px;height:52px;right:112px;bottom:32px;}",
            "#b-2{width:52px;height:52px;right:104px;bottom:98px;}",
            "#b-3{width:50px;height:50px;right:168px;bottom:54px;}",
            "#b-pk{width:44px;height:44px;right:102px;bottom:162px;font-size:11px;}",
            "#b-tlk{width:44px;height:44px;right:156px;bottom:122px;background:rgba(255,220,70,0.38);font-size:11px;}",
            "#b-hp{width:46px;height:46px;left:38px;bottom:172px;background:rgba(70,220,100,0.4);font-size:12px;}",
            "#b-pet{width:46px;height:46px;left:96px;bottom:172px;background:rgba(255,165,50,0.4);font-size:11px;}",
            "#b-swp{width:46px;height:46px;left:154px;bottom:172px;background:rgba(180,100,255,0.4);font-size:10px;}",
            "#b-cht{width:58px;height:30px;top:14px;left:50%;margin-left:-29px;border-radius:14px;background:rgba(0,0,0,0.5);font-size:11px;}",
            "#b-tog{pointer-events:auto;position:fixed;top:14px;right:18px;width:54px;height:30px;border-radius:14px;background:rgba(0,0,0,0.6);border:2px solid rgba(255,255,255,0.55);color:#fff;font-weight:bold;font-size:11px;display:flex;align-items:center;justify-content:center;z-index:1000000;touch-action:none;}"
        ].joined()

        let htmlPad = [
            "<div id='joy-b'><div id='joy-k'></div></div>",
            "<div id='b-hp' class='hb'>HP</div>",
            "<div id='b-pet' class='hb'>PET</div>",
            "<div id='b-swp' class='hb'>SWAP</div>",
            "<div id='b-cht' class='hb'>CHAT</div>",
            "<div id='b-atk' class='hb'>ATK</div>",
            "<div id='b-jmp' class='hb'>JUMP</div>",
            "<div id='b-1' class='hb'>1</div>",
            "<div id='b-2' class='hb'>2</div>",
            "<div id='b-3' class='hb'>3</div>",
            "<div id='b-pk' class='hb'>PICK</div>",
            "<div id='b-tlk' class='hb'>TALK</div>"
        ].joined()

        let jsLines = [
            "(function() {",
            "  function fixMain() {",
            "    var m = document.querySelector('meta[name=\"viewport\"]');",
            "    if (!m) { m = document.createElement('meta'); m.name = 'viewport'; document.head.appendChild(m); }",
            "    m.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover';",
            "    if (!document.getElementById('hh-css1')) {",
            "      var s = document.createElement('style'); s.id = 'hh-css1'; s.textContent = \"\(css1)\"; document.head.appendChild(s);",
            "    }",
            "  }",
            "  if (window.self === window.top) { fixMain(); setInterval(fixMain, 1000); return; }",
            "  function startPad() {",
            "    var c = document.querySelector('canvas');",
            "    if (!c) { setTimeout(startPad, 500); return; }",
            "    if (document.getElementById('hh-pad')) return;",
            "    var s = document.createElement('style'); s.textContent = \"\(css2)\"; document.head.appendChild(s);",
            "    function fireMouse(type, x, y) {",
            "      var opts = { bubbles: true, cancelable: true, view: window, clientX: x, clientY: y, screenX: x, screenY: y, button: 0, buttons: type === 'mouseup' ? 0 : 1 };",
            "      c.dispatchEvent(new MouseEvent(type, opts)); window.dispatchEvent(new MouseEvent(type, opts));",
            "    }",
            "    c.addEventListener('touchstart', function(e) {",
            "      if (e.changedTouches.length > 0) {",
            "        var x = e.changedTouches[0].clientX, y = e.changedTouches[0].clientY;",
            "        fireMouse('mousemove', x, y);",
            "        setTimeout(function() { fireMouse('mousedown', x, y); setTimeout(function() { fireMouse('mouseup', x, y); fireMouse('click', x, y); }, 40); }, 40);",
            "      }",
            "    }, { passive: true });",
            "    var p = document.createElement('div'); p.id = 'hh-pad'; p.innerHTML = \"\(htmlPad)\"; document.body.appendChild(p);",
            "    var tog = document.createElement('div'); tog.id = 'b-tog'; tog.textContent = 'PAD'; var vis = true;",
            "    tog.addEventListener('touchstart', function(e) { e.preventDefault(); vis = !vis; p.style.display = vis ? 'block' : 'none'; tog.style.opacity = vis ? '1' : '0.45'; }, { passive: false });",
            "    document.body.appendChild(tog);",
            "    function key(k, cd, kc, tp) {",
            "      c.focus();",
            "      var ev = new KeyboardEvent(tp, { key: k, code: cd, keyCode: kc, which: kc, bubbles: true, cancelable: true });",
            "      c.dispatchEvent(ev); document.dispatchEvent(ev); window.dispatchEvent(ev);",
            "    }",
            "    var jb = document.getElementById('joy-b'), jk = document.getElementById('joy-k'), tid = null;",
            "    var st = { w: false, a: false, s: false, d: false };",
            "    function dir(id, on, k, cd, kc) { if (st[id] === on) return; st[id] = on; key(k, cd, kc, on ? 'keydown' : 'keyup'); }",
            "    function move(x, y) {",
            "      var r = jb.getBoundingClientRect();",
            "      var dx = x - (r.left + r.width / 2), dy = y - (r.top + r.height / 2);",
            "      var dist = Math.hypot(dx, dy);",
            "      if (dist > 38) { dx = (dx / dist) * 38; dy = (dy / dist) * 38; }",
            "      jk.style.transform = 'translate(' + dx + 'px,' + dy + 'px)';",
            "      dir('a', dx < -14, 'a', 'KeyA', 65);",
            "      dir('d', dx > 14,  'd', 'KeyD', 68);",
            "      dir('w', dy < -20, 'w', 'KeyW', 87);",
            "      dir('s', dy > 20,  's', 'KeyS', 83);",
            "    }",
            "    function stop() {",
            "      tid = null; jk.style.transform = 'translate(0px,0px)';",
            "      dir('a', false, 'a', 'KeyA', 65); dir('d', false, 'd', 'KeyD', 68); dir('w', false, 'w', 'KeyW', 87); dir('s', false, 's', 'KeyS', 83);",
            "    }",
            "    jb.addEventListener('touchstart', function(e) { e.preventDefault(); if (tid === null && e.changedTouches.length > 0) { var t = e.changedTouches.item(0); tid = t.identifier; move(t.clientX, t.clientY); } }, { passive: false });",
            "    jb.addEventListener('touchmove', function(e) { e.preventDefault(); for (var i = 0; i < e.changedTouches.length; i++) { var t = e.changedTouches.item(i); if (t && t.identifier === tid) move(t.clientX, t.clientY); } }, { passive: false });",
