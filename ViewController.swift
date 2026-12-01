import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate {
    var webView: WKWebView!
    
    // PALITAN ITO NG EKSakTONG URL NG HELMET HEROES NA NILALARO MO
    let gameURL = "https://helmetheroes.com"

    override var prefersStatusBarHidden: Bool { return true }
    override var prefersHomeIndicatorAutoHidden: Bool { return true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        let script = WKUserScript(source: gamepadAndFullscreenJS, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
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

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let alert = UIAlertController(title: "Load Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    let gamepadAndFullscreenJS = """
    (function() {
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
            canvas, #game, iframe {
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
                pointer-events: auto; position: fixed; top: 12px; right: 16px;
                width: 38px; height: 38px; border-radius: 10px;
                background: rgba(0,0,0,0.5); border: 1px solid rgba(255,255,255,0.4);
                color: white; font-size: 18px; display: flex; align-items: center; justify-content: center;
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
            const target = document.querySelector('canvas') || document.activeElement || document;
            const event = new KeyboardEvent(type, {
                key: key, code: code, keyCode: keyCode, which: keyCode, bubbles: true, cancelable: true
            });
            target.dispatchEvent(event);
            window.dispatchEvent(event);
        }

        function bindButton(id, key, code, keyCode) {
            const el = document.getElementById(id);
            if (!el) return;
            el.addEventListener('touchstart', (e) => {
                e.preventDefault();
                el.classList.add('active');
                triggerKey(key, code, keyCode, 'keydown');
            }, { passive: false });
            el.addEventListener('touchend', (e) => {
                e.preventDefault();
                el.classList.remove('active');
                triggerKey(key, code, keyCode, 'keyup');
            }, { passive: false });
        }

        bindButton('btn-up',    'w', 'KeyW', 87);
        bindButton('btn-down',  's', 'KeyS', 83);
        bindButton('btn-left',  'a', 'KeyA', 65);
        bindButton('btn-right', 'd', 'KeyD', 68);
        bindButton('btn-space', ' ', 'Space', 32);
        bindButton('btn-1',     '1', 'Digit1', 49);
        bindButton('btn-2',     '2', 'Digit2', 50);
        bindButton('btn-3',     '3', 'Digit3', 51);
    })();
    """
}
