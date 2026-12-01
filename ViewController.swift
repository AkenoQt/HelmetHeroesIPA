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

        // forMainFrameOnly: false para pumasok ang script sa loob ng itch.io game frame
        let script = WKUserScript(source: gamepadAndFullscreenJS, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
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

    let gamepadAndFullscreenJS = """
    (function() {
        // 1. Kung nasa Main Page (helmet-heroes.com), i-full screen ang game iframe at itago ang ads/widgets
        if (window.self === window.top) {
            let meta = document.querySelector('meta[name="viewport"]');
            if (!meta) {
                meta = document.createElement('meta');
                meta.name = 'viewport';
                document.head.appendChild(meta);
            }
            meta.content = 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover';

            const style = document.createElement('style');
            style.innerHTML = `
                html, body {
                    margin: 0 !important; padding: 0 !important;
                    width: 100vw !important; height: 100vh !important;
                    overflow: hidden !important; background: #000 !important;
                    touch-action: none !important; user-select: none !important;
                }
                iframe[src*="facebook"], .fb-page, .fb_iframe_widget,
                footer, .footer, header, nav {
                    display: none !important;
                }
                iframe:not([src*="facebook"]) {
                    width: 100vw !important; height: 100vh !important;
                    max-width: 100vw !important; max-height: 100vh !important;
                    position: fixed !important; top: 0 !important; left: 0 !important;
                    border: none !important; z-index: 1 !important;
                }
            `;
            document.head.appendChild(style);
            return;
        }

        // 2. Kung nasa loob ng Game Iframe (itch.io / game canvas), dito ilagay ang Gamepad para direktang gumana
        function initGamepad() {
            const canvas = document.querySelector('canvas');
            if (!canvas) {
                setTimeout(initGamepad, 500);
                return;
            }
            if (document.getElementById('hh-gamepad')) return;

            const style = document.createElement('style');
            style.innerHTML = `
                html, body {
                    margin: 0 !important; padding: 0 !important;
                    width: 100vw !important; height: 100vh !important;
                    overflow: hidden !important; background: #000 !important;
                    touch-action: none !important; user-select: none !important;
                }
                /* Itago ang itch.io bar sa baba */
                .footer, .itchio_bar, a[href*="itch.io"], button[title*="Fullscreen"] {
                    display: none !important;
                }
                canvas {
                    width: 100vw !important; height: 100vh !important;
                    max-width: 100vw !important; max-height: 100vh !important;
                    object-fit: fill !important; position: fixed !important;
                    top: 0 !important; left: 0 !important;
                }
                #hh-gamepad { position: fixed; inset: 0; pointer-events: none; z-index: 999999; font-family: sans-serif; }
                .hh-btn {
                    pointer-events: auto; position: fixed;
                    background: rgba(255, 255, 255, 0.25);
                    border: 2px solid rgba(255, 255, 255, 0.5);
                    color: white; font-weight: bold;
                    display: flex; align-items: center; justify-content: center;
                    border-radius: 50%; touch-action: none;
                }
                .hh-btn:active, .hh-btn.active { background: rgba(255, 255, 255, 0.6); transform: scale(0.94); }
                #btn-up    { width: 52px; height: 52px; left: 75px;  bottom: 135px; }
                #btn-down  { width: 52px; height: 52px; left: 75px;  bottom: 25px;  }
                #btn-left  { width: 52px; height: 52px; left: 20px;  bottom: 80px;  }
                #btn-right { width: 52px; height: 52px; left: 130px; bottom: 80px;  }
                #btn-space { width: 68px; height: 68px; right: 25px;  bottom: 30px;  font-size: 13px; background: rgba(255, 80, 80, 0.35); }
                #btn-1     { width: 50px; height: 50px; right: 105px; bottom: 30px;  }
                #btn-2     { width: 50px; height: 50px; right: 95px;  bottom: 95px;  }
                #btn-3     { width: 50px; height: 50px; right: 30px;  bottom: 110px; }
                #btn-toggle {
                    pointer-events: auto; position: fixed; top: 45px; right: 16px;
                    width: 36px; height: 36px; border-radius: 10px;
                    background: rgba(0,0,0,0.55); border: 1px solid rgba(255,255,255,0.4);
                    color: white; font-size: 16px; display: flex; align-items: center; justify-content: center;
                    z-index: 1000000;
                }
            `;
            document.head.appendChild(style);

            const pad = document.createElement('div');
            pad.id = 'hh-gamepad';
            pad.innerHTML = `
                <div id="btn-up" class="hh-btn">▲</div>
                <div id="btn-down" class="hh-btn">▼</div>
                <div id="btn-left" class="hh-btn">◀</div>
                <div id="btn-right" class="hh-btn">▶</div>
                <div id="btn-space" class="hh-btn">ATK</div>
                <div id="btn-1" class="hh-btn">1</div>
                <div id="btn-2" class="hh-btn">2</div>
                <div id="btn-3" class="hh-btn">3</div>
            `;
            document.body.appendChild(pad);

            const toggle = document.createElement('div');
            toggle.id = 'btn-toggle';
            toggle.innerText = '🎮';
            let visible = true;
            toggle.addEventListener('touchstart', (e) => {
                e.preventDefault();
                visible = !visible;
                pad.style.display = visible ? 'block' : 'none';
            });
            document.body.appendChild(toggle);

            function triggerKey(key, code, keyCode, type) {
                canvas.focus();
                const event = new KeyboardEvent(type, {
                    key: key, code: code, keyCode: keyCode, which: keyCode, bubbles: true, cancelable: true
                });
                canvas.dispatchEvent(event);
                document.dispatchEvent(event);
                window.dispatchEvent(event);
            }

            function bindDualButton(id, keys) {
                const el = document.getElementById(id);
                if (!el) return;
                el.addEventListener('touchstart', (e) => {
                    e.preventDefault();
                    el.classList.add('active');
                    keys.forEach(k => triggerKey(k.key, k.code, k.keyCode, 'keydown'));
                }, { passive: false });
                el.addEventListener('touchend', (e) => {
                    e.preventDefault();
                    el.classList.remove('active');
                    keys.forEach(k => triggerKey(k.key, k.code, k.keyCode, 'keyup'));
                }, { passive: false });
            }

            bindDualButton('btn-up',    [{key: 'ArrowUp', code: 'ArrowUp', keyCode: 38}, {key: 'w', code: 'KeyW', keyCode: 87}]);
            bindDualButton('btn-down',  [{key: 'ArrowDown', code: 'ArrowDown', keyCode: 40}, {key: 's', code: 'KeyS', keyCode: 83}]);
            bindDualButton('btn-left',  [{key: 'ArrowLeft', code: 'ArrowLeft', keyCode: 37}, {key: 'a', code: 'KeyA', keyCode: 65}]);
            bindDualButton('btn-right', [{key: 'ArrowRight', code: 'ArrowRight', keyCode: 39}, {key: 'd', code: 'KeyD', keyCode: 68}]);
            bindDualButton('btn-space', [{key: ' ', code: 'Space', keyCode: 32}]);
            bindDualButton('btn-1',     [{key: '1', code: 'Digit1', keyCode: 49}]);
            bindDualButton('btn-2',     [{key: '2', code: 'Digit2', keyCode: 50}]);
            bindDualButton('btn-3',     [{key: '3', code: 'Digit3', keyCode: 51}]);
        }

        initGamepad();
    })();
    """
}
