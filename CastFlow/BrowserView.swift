import SwiftUI
import WebKit

// MARK: - WKWebView Bridge Wrapper
struct WebViewBridge: UIViewRepresentable {
    let url: URL
    @Binding var currentURL: String
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    
    let onMediaDetected: (URL, String) -> Void
    
    // WebKit commands helper trigger
    class WebViewAction {
        var goBack: (() -> Void)?
        var goForward: (() -> Void)?
        var reload: (() -> Void)?
        var loadURL: ((URL) -> Void)?
    }
    
    let action: WebViewAction
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        // 1. Script to intercept video links & block popups
        let jsSource = """
        (function() {
            // Hijack window.open to prevent ads popups
            window.open = function(url) {
                console.log('Blocked popup window to: ' + url);
                return null;
            };
            
            // AdBlocker (if active)
            var adBlockActive = \(MockAdMobManager.shared.isAdBlockerActive ? "true" : "false");
            if (adBlockActive) {
                var style = document.createElement('style');
                style.innerHTML = '.ads, .adsbygoogle, iframe[src*="doubleclick"], iframe[src*="adsystem"], div[id*="ad-"], .popup-ad, a[href*="betting"] { display: none !important; pointer-events: none !important; }';
                document.head.appendChild(style);
            }

            // Periodically scan document for video sources (dynamic injection)
            setInterval(function() {
                var videos = document.getElementsByTagName('video');
                for (var i = 0; i < videos.length; i++) {
                    var v = videos[i];
                    var src = v.src || '';
                    if (!src) {
                        var sources = v.getElementsByTagName('source');
                        if (sources.length > 0) {
                            src = sources[0].src;
                        }
                    }
                    if (src && !src.startsWith('blob:') && !v.dataset.extracted) {
                        v.dataset.extracted = "true";
                        window.webkit.messageHandlers.mediaExtractor.postMessage({
                            url: src,
                            title: document.title || "Stream Video Player"
                        });
                    }
                }
                
                // Intercept anchor tags ending in media formats
                var anchors = document.getElementsByTagName('a');
                for (var j = 0; j < anchors.length; j++) {
                    var a = anchors[j];
                    var href = a.href || '';
                    if (href.match(/\\.(m3u8|mp4|mp3|mkv)/i) && !a.dataset.extracted) {
                        a.dataset.extracted = "true";
                        window.webkit.messageHandlers.mediaExtractor.postMessage({
                            url: href,
                            title: a.innerText || document.title
                        });
                    }
                }
            }, 2000);
        })();
        """
        
        let userScript = WKUserScript(source: jsSource, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        configuration.userContentController.addUserScript(userScript)
        
        // Register script message handler
        configuration.userContentController.add(context.coordinator, name: "mediaExtractor")
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        
        // Spoof user-agent to look like desktop Safari for platforms that hide video streams from mobile
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.4 Safari/605.1.15"
        
        webView.load(URLRequest(url: url))
        
        // Wire actions
        action.goBack = { webView.goBack() }
        action.goForward = { webView.goForward() }
        action.reload = { webView.reload() }
        action.loadURL = { newURL in webView.load(URLRequest(url: newURL)) }
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    // MARK: - Coordinator implementation
    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: WebViewBridge
        
        init(_ parent: WebViewBridge) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.parent.currentURL = webView.url?.absoluteString ?? ""
                self.parent.canGoBack = webView.canGoBack
                self.parent.canGoForward = webView.canGoForward
            }
        }
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == "mediaExtractor",
                  let body = message.body as? [String: Any],
                  let urlString = body["url"] as? String,
                  let mediaURL = URL(string: urlString) else { return }
            
            let title = body["title"] as? String ?? "Web Stream Video"
            
            // Dispatch back on main thread
            DispatchQueue.main.async {
                self.parent.onMediaDetected(mediaURL, title)
            }
        }
    }
}

// MARK: - Main Browser SwiftUI View
struct BrowserView: View {
    let initialURL: URL
    @Environment(\.presentationMode) var presentationMode
    
    @State private var currentURLString: String = ""
    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var inputURL: String = ""
    
    // Dynamic Extracted Media states
    @State private var detectedVideoURL: URL? = nil
    @State private var detectedVideoTitle: String = ""
    @State private var showExtractionSheet = false
    
    // Bridge action callbacks
    @State private var webViewAction = WebViewBridge.WebViewAction()
    
    @ObservedObject var castingManager = CastingManager.shared
    @ObservedObject var adManager = MockAdMobManager.shared
    
    var body: some View {
        ZStack {
            // Space gradient underlay
            Theme.backgroundGradient.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // MARK: - Custom Address Bar Header
                HStack(spacing: 8) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    // URL Field
                    HStack {
                        Image(systemName: "safari.fill")
                            .foregroundColor(adManager.isAdBlockerActive ? .yellow : .white.opacity(0.4))
                        
                        TextField("Search or enter URL", text: $inputURL, onCommit: {
                            loadRequestedURL()
                            hideKeyboard()
                        })
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                        
                        if adManager.isAdBlockerActive {
                            Text("SHIELD ACTIVE")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.yellow)
                                .cornerRadius(4)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .glassCard(cornerRadius: 12)
                    
                    // Refresh button
                    Button(action: {
                        webViewAction.reload?()
                    }) {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding()
                
                // MARK: - WKWebView container
                ZStack {
                    WebViewBridge(
                        url: initialURL,
                        currentURL: $currentURLString,
                        canGoBack: $canGoBack,
                        canGoForward: $canGoForward,
                        onMediaDetected: { mediaURL, title in
                            // Play subtle haptic feedback
                            let generator = UINotificationFeedbackGenerator()
                            generator.notificationOccurred(.success)
                            
                            self.detectedVideoURL = mediaURL
                            self.detectedVideoTitle = title
                            withAnimation(.spring()) {
                                self.showExtractionSheet = true
                            }
                        },
                        action: webViewAction
                    )
                    .cornerRadius(16)
                    .padding(.horizontal, 8)
                    
                    // MARK: - Floating Extracted Video Banner
                    if showExtractionSheet, let videoURL = detectedVideoURL {
                        VStack {
                            Spacer()
                            
                            VStack(spacing: 14) {
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(Theme.brandGradient)
                                            .frame(width: 44, height: 44)
                                        
                                        Image(systemName: "play.fill")
                                            .foregroundColor(.white)
                                            .font(.title3)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Playable Media Extracted!")
                                            .font(.caption)
                                            .foregroundColor(Theme.cyberCyan)
                                            .fontWeight(.bold)
                                        
                                        Text(detectedVideoTitle.isEmpty ? "Web Stream File" : detectedVideoTitle)
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(.white)
                                            .lineLimit(2)
                                    }
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        withAnimation {
                                            showExtractionSheet = false
                                        }
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.white.opacity(0.3))
                                            .font(.title3)
                                    }
                                }
                                
                                ZStack {
                                    HStack {
                                        Image(systemName: "airplayvideo")
                                            .font(.system(size: 15))
                                        Text("Cast to Smart TV (AirPlay)")
                                            .fontWeight(.bold)
                                    }
                                    .font(.system(size: 13))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Theme.brandGradient)
                                    .cornerRadius(12)
                                    .shadow(color: Theme.accent.opacity(0.35), radius: 6, x: 0, y: 3)
                                    
                                    AirPlayRoutePicker(isInvisible: true) {
                                        if let videoURL = detectedVideoURL {
                                            castingManager.castVideo(url: videoURL, title: detectedVideoTitle)
                                        }
                                        withAnimation {
                                            showExtractionSheet = false
                                        }
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                            }
                            .padding(16)
                            .glassCard(cornerRadius: 20)
                            .shadow(color: Color.black.opacity(0.5), radius: 15, x: 0, y: 8)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 24)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
                
                // MARK: - Bottom navigation toolbar
                HStack {
                    Button(action: {
                        webViewAction.goBack?()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(canGoBack ? .white : .white.opacity(0.3))
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(!canGoBack)
                    
                    Button(action: {
                        webViewAction.goForward?()
                    }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(canGoForward ? .white : .white.opacity(0.3))
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(!canGoForward)
                    
                    Button(action: {
                        webViewAction.loadURL?(URL(string: "https://www.google.com")!)
                    }) {
                        Image(systemName: "house.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white.opacity(0.8))
                            .frame(maxWidth: .infinity)
                    }
                    
                    // AdBlock Toggle
                    Button(action: {
                        if !adManager.isAdBlockerActive {
                            adManager.presentRewardedAd()
                        }
                    }) {
                        VStack(spacing: 2) {
                            Image(systemName: adManager.isAdBlockerActive ? "shield.fill" : "shield.slash.fill")
                                .font(.system(size: 20))
                                .foregroundColor(adManager.isAdBlockerActive ? .yellow : .white.opacity(0.4))
                            
                            Text("AD-BLOCK")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(adManager.isAdBlockerActive ? .yellow : .white.opacity(0.4))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 12)
                .background(Color(hex: "0C0B1B"))
            }
        }
        .onAppear {
            inputURL = initialURL.absoluteString
        }
        .onChange(of: currentURLString) { newValue in
            inputURL = newValue
        }
    }
    
    private func loadRequestedURL() {
        var finalURLString = inputURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if !finalURLString.lowercased().hasPrefix("http://") && !finalURLString.lowercased().hasPrefix("https://") {
            if finalURLString.contains(".") && !finalURLString.contains(" ") {
                finalURLString = "https://" + finalURLString
            } else {
                // Search Google
                let query = finalURLString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                finalURLString = "https://www.google.com/search?q=" + query
            }
        }
        
        if let targetURL = URL(string: finalURLString) {
            webViewAction.loadURL?(targetURL)
        }
    }
}
