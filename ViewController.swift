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
        // 1. Main Page (helmet-heroes.com): Full screen ang game iframe at itago ang ads/widgets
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
                footer, .footer, header, nav, .itchio_bar {
                    display: none !important;
                }
                iframe:not([src*="facebook"]) {
                    width: 100vw !important; height: calc(100vh + 36px) !important;
                    max-width: 100vw !important; max-height: none !important;
                    position: fixed !important; top: 0 !important; left: 0 !important;
                    border: none !important; z-index: 1 !important;
                }
            `;
            document.head.appendChild(style);
            return;
        }

        // 2. Game Frame: Analog Joystick + Jump + N/M/B Skills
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
                
                /* Virtual Analog Joystick (Kaliwa) */
                #joy-base {
                    pointer-events: auto; position: fixed;
                    left: 35px; bottom: 35px;
                    width: 120px; height: 120px;
                    border-radius: 50%;
                    background: rgba(255, 255, 255, 0.16);
                    border: 2px solid rgba(255, 255, 255, 0.4);
                    touch-action: none;
                }
                #joy-stick {
                    position: absolute;
                    left: 35px; top: 35px;
                    width: 50px; height: 50px;
                    border-radius: 50%;
                    background: rgba(255, 255, 255, 0.55);
                    border: 2px solid rgba(255, 255, 255, 0.85);
                    pointer-events: none;
                    transition: transform 0.04s linear;
                }

                /* Action & Skill Buttons (Kanan) */
                .hh-btn {
                    pointer-events: auto; position: fixed;
                    background: rgba(255, 255, 255, 0.24);
                    border: 2px solid rgba(255, 255, 255, 0.5);
                    color: white; font-weight: bold; font-size: 13px;
                    display: flex; align-items: center; justify-content: center;
                    border-radius: 50%; touch-action: none;
                }
                .hh-btn:active, .hh-btn.active { background: rgba(255, 255, 255, 0.6); transform: scale(0.93); }
                
                #btn-atk   { width: 68px; height: 68px; right: 24px;  bottom: 28px;  background: rgba(255, 80, 80, 0.38); }
                #btn-jump  { width: 58px; height: 58px; right: 28px;  bottom: 112px; background: rgba(80, 180, 255, 0.35); font-size: 12px; }
                #btn-sp1   { width: 50px; height: 50px; right: 106px; bottom: 32px;  } /* N - Special 1 / Bomba */
                #btn-sp2   { width: 50px; height: 50px; right: 100px; bottom: 96px;  } /* M - Special 2 */
                #btn-sp3   { width: 48px; height: 48px; right: 162px; bottom: 52px;  } /* B - Special 3 */
                #btn-pick  { width: 42px; height: 42px; right: 98px;  bottom: 158px; font-size: 11px; } /* E - Pickup */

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
                <div id="joy-base"><div id="joy-stick"></div></div>
                <div id="btn-atk"  class="hh-btn">ATK</div>
                <div id="btn-jump" class="hh-btn">JUMP</div>
                <div id="btn-sp1"  class="hh-btn">SP1</div>
                <div id="btn-sp2"  class="hh-btn">SP2</div>
                <div id="btn-sp3"  class="hh-btn">SP3</div>
                <div id="btn-pick" class="hh-btn">PICK</div>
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

            // Virtual Joystick Logic (A = Left, D = Right, S = Crouch)
            const joyBase = document.getElementById('joy-base');
            const joyStick = document.getElementById('joy-stick');
            let joyTouchId = null;
            const state = { left: false, right: false, down: false };

            function setDir(dir, active, keys) {
                if (state[dir] === active) return;
                state[dir] = active;
                const type = active ? 'keydown' : 'keyup';
                keys.forEach(k => triggerKey(k.key, k.code, k.keyCode, type));
            }

            function updateJoystick(clientX, clientY) {
                const rect = joyBase.getBoundingClientRect();
                const centerX = rect.left + rect.width / 2;
                const centerY = rect.top + rect.height / 2;
                let dx = clientX - centerX;
                let dy = clientY - centerY;
                const maxDist = 38;
                const dist = Math.hypot(dx, dy);
                if (dist > maxDist) {
                    dx = (dx / dist) * maxDist;
                    dy = (dy / dist) * maxDist;
                }
                joyStick.style.transform = translate(${dx}px, ${dy}px);

                const deadzone = 14;
                setDir('left',  dx < -deadzone, [{key: 'a', code: 'KeyA', keyCode: 65}, {key: 'ArrowLeft', code: 'ArrowLeft', keyCode: 37}]);
