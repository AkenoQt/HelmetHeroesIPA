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

        let s1 = WKUserScript(source: mainPageJS, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        let s2 = WKUserScript(source: gamepadJS, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        config.userContentController.addUserScript(s1)
        config.userContentController.addUserScript(s2)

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

    let mainPageJS = #"""
    function fixMain() {
        var meta = document.querySelector('meta[name="viewport"]');
        if (!meta) {
            meta = document.createElement('meta');
            meta.name = 'viewport';
            document.head.appendChild(meta);
        }
        meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover';
        if (!document.getElementById('hh-main-css')) {
            var s = document.createElement('style');
            s.id = 'hh-main-css';
            s.textContent = `
                html, body { margin:0!important; padding:0!important; width:100vw!important; height:100vh!important; overflow:hidden!important; background:#000!important; touch-action:none!important; user-select:none!important; }
                iframe[src*="facebook"], .fb-page, .fb_iframe_widget, footer, .footer, header, nav, .itchio_bar { display:none!important; }
                iframe:not([src*="facebook"]) { width:100vw!important; height:calc(100vh + 36px)!important; max-width:100vw!important; max-height:none!important; position:fixed!important; top:0!important; left:0!important; border:none!important; z-index:1!important; }
            `;
            document.head.appendChild(s);
        }
    }
    fixMain();
    setInterval(fixMain, 1000);
    """#

    let gamepadJS = #"""
    function startPad() {
        if (window.self === window.top) return;
        var canvas = document.querySelector('canvas');
        if (!canvas) { setTimeout(startPad, 500); return; }
        if (document.getElementById('hh-gamepad')) return;

        var style = document.createElement('style');
        style.textContent = `
            html, body { margin:0!important; padding:0!important; width:100vw!important; height:100vh!important; overflow:hidden!important; background:#000!important; touch-action:none!important; user-select:none!important; }
            .footer, .itchio_bar, a[href*="itch.io"], button[title*="Fullscreen"] { display:none!important; }
            canvas { width:100vw!important; height:100vh!important; max-width:100vw!important; max-height:100vh!important; object-fit:fill!important; position:fixed!important; top:0!important; left:0!important; }
            #hh-gamepad { position:fixed; inset:0; pointer-events:none; z-index:999999; font-family:sans-serif; }
            #joy-base { pointer-events:auto; position:fixed; left:35px; bottom:35px; width:120px; height:120px; border-radius:50%; background:rgba(255,255,255,0.16); border:2px solid rgba(255,255,255,0.4); touch-action:none; }
            #joy-stick { position:absolute; left:35px; top:35px; width:50px; height:50px; border-radius:50%; background:rgba(255,255,255,0.55); border:2px solid rgba(255,255,255,0.85); pointer-events:none; }
            .hh-btn { pointer-events:auto; position:fixed; background:rgba(255,255,255,0.24); border:2px solid rgba(255,255,255,0.5); color:white; font-weight:bold; font-size:13px; display:flex; align-items:center; justify-content:center; border-radius:50%; touch-action:none; }
            .hh-btn:active, .hh-btn.active { background:rgba(255,255,255,0.6); transform:scale(0.93); }
            #btn-atk { width:68px; height:68px; right:24px; bottom:28px; background:rgba(255,80,80,0.38); }
            #btn-jump { width:58px; height:58px; right:28px; bottom:112px; background:rgba(80,180,255,0.35); font-size:12px; }
            #btn-sp1 { width:50px; height:50px; right:106px; bottom:32px; }
            #btn-sp2 { width:50px; height:50px; right:100px; bottom:96px; }
            #btn-sp3 { width:48px; height:48px; right:162px; bottom:52px; }
            #btn-pick { width:42px; height:42px; right:98px; bottom:158px; font-size:11px; }
            #btn-toggle { pointer-events:auto; position:fixed; top:45px; right:16px; width:36px; height:36px; border-radius:10px; background:rgba(0,0,0,0.55); border:1px solid rgba(255,255,255,0.4); color:white; font-size:14px; font-weight:bold; display:flex; align-items:center; justify-content:center; z-index:1000000; }
        `;
        document.head.appendChild(style);

        var pad = document.createElement('div');
        pad.id = 'hh-gamepad';
        pad.innerHTML = `
            <div id="joy-base"><div id="joy-stick"></div></div>
            <div id="btn-atk" class="hh-btn">ATK</div>
            <div id="btn-jump" class="hh-btn">JUMP</div>
            <div id="btn-sp1" class="hh-btn">SP1</div>
            <div id="btn-sp2" class="hh-btn">SP2</div>
            <div id="btn-sp3" class="hh-btn">SP3</div>
            <div id="btn-pick" class="hh-btn">PICK</div>
        `;
        document.body.appendChild(pad);

        var toggle = document.createElement('div');
        toggle.id = 'btn-toggle';
        toggle.textContent = 'PAD';
        var visible = true;
        toggle.addEventListener('touchstart', function(e) {
            e.preventDefault();
            visible = !visible;
            pad.style.display = visible ? 'block' : 'none';
        }, { passive: false });
        document.body.appendChild(toggle);

        function sendKey(key, code, keyCode, type) {
            canvas.focus();
            var ev = new KeyboardEvent(type, { key: key, code: code, keyCode: keyCode, which: keyCode, bubbles: true, cancelable: true });
            canvas.dispatchEvent(ev);
            document.dispatchEvent(ev);
            window.dispatchEvent(ev);
        }

        var joyBase = document.getElementById('joy-base');
        var joyStick = document.getElementById('joy-stick');
        var joyTouchId = null;
        var state = { left: false, right: false, down: false };

        function setDir(dir, active, keys) {
            if (state[dir] === active) return;
            state[dir] = active;
            var type = active ? 'keydown' : 'keyup';
            for (var i = 0; i < keys.length; i++) sendKey(keys[i].key, keys[i].code, keys[i].keyCode, type);
        }

        function moveJoy(clientX, clientY) {
            var rect = joyBase.getBoundingClientRect();
            var dx = clientX - (rect.left + rect.width / 2);
            var dy = clientY - (rect.top + rect.height / 2);
            var dist = Math.hypot(dx, dy);
            if (dist > 38) { dx = (dx / dist) * 38; dy = (dy / dist) * 38; }
            joyStick.style.transform = 'translate(' + dx + 'px, ' + dy + 'px)';
            setDir('left', dx < -14, [{key: 'a', code: 'KeyA', keyCode: 65}, {key: 'ArrowLeft', code: 'ArrowLeft', keyCode: 37}]);
            setDir('right', dx > 14, [{key: 'd', code: 'KeyD', keyCode: 68}, {key: 'ArrowRight', code: 'ArrowRight', keyCode: 39}]);
            setDir('down', dy > 24, [{key: 's', code: 'KeyS', keyCode: 83}, {key: 'ArrowDown', code: 'ArrowDown', keyCode: 40}]);
        }

        function resetJoy() {
            joyTouchId = null;
            joyStick.style.transform = 'translate(0px, 0px)';
            setDir('left', false, [{key: 'a', code: 'KeyA', keyCode: 65}, {key: 'ArrowLeft', code: 'ArrowLeft', keyCode: 37}]);
            setDir('right', false, [{key: 'd', code: 'KeyD', keyCode: 68}, {key: 'ArrowRight', code: 'ArrowRight', keyCode: 39}]);
            setDir('down', false, [{key: 's', code: 'KeyS', keyCode: 83}, {key: 'ArrowDown', code: 'ArrowDown', keyCode: 40}]);
        }

        joyBase.addEventListener('touchstart', function(e) {
            e.preventDefault();
            if (joyTouchId === null && e.changedTouches.length > 0) {
                var t = e.changedTouches.item(0);
                joyTouchId = t.identifier;
                moveJoy(t.clientX, t.clientY);
            }
        }, { passive: false });

        joyBase.addEventListener('touchmove', function(e) {
            e.preventDefault();
            for (var i = 0; i < e.changedTouches.length; i++) {
                var t = e.changedTouches.item(i);
                if (t && t.identifier === joyTouchId) moveJoy(t.clientX, t.clientY);
            }
        }, { passive: false });

        joyBase.addEventListener('touchend', function(e) {
            for (var i = 0; i < e.changedTouches.length; i++) {
                var t = e.changedTouches.item(i);
                if (t && t.identifier === joyTouchId) resetJoy();
            }
        }, { passive: false });

        joyBase.addEventListener('touchcancel', resetJoy);

        function bindBtn(id, keys) {
            var el = document.getElementById(id);
            if (!el) return;
            el.addEventListener('touchstart', function(e) {
                e.preventDefault();
                el.classList.add('active');
