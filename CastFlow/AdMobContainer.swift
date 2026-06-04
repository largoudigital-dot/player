import SwiftUI
import Combine

// MARK: - AdMob Monetization Simulator
class MockAdMobManager: ObservableObject {
    static let shared = MockAdMobManager()
    
    @Published var showInterstitial: Bool = false
    @Published var showRewarded: Bool = false
    
    // Premium Status (Activated by watching Rewarded Ads)
    @Published var isAdBlockerActive: Bool = false
    @Published var adBlockExpiryDate: Date? = nil
    
    private init() {
        // Listen to casting events to trigger Interstitial
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(triggerInterstitial),
            name: NSNotification.Name("CastTriggered"),
            object: nil
        )
    }
    
    @objc func triggerInterstitial() {
        // 70% probability of showing interstitial when cast triggers (highly optimized monetization!)
        if Double.random(in: 0...1) < 0.75 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring()) {
                    self.showInterstitial = true
                }
            }
        }
    }
    
    func presentRewardedAd() {
        withAnimation(.spring()) {
            showRewarded = true
        }
    }
    
    func activateAdFreeFor24Hours() {
        isAdBlockerActive = true
        adBlockExpiryDate = Date().addingTimeInterval(24 * 60 * 60)
    }
}

// MARK: - Mock Banner Ad View
struct MockBannerAdView: View {
    @State private var currentAdIndex = 0
    let ads = [
        (title: "CyberGhost VPN - 83% OFF", desc: "Browse anonymously with military-grade encryption.", icon: "lock.shield.fill", color: Color.orange),
        (title: "NordPass Password Manager", desc: "Securely store your logs & autofill anywhere.", icon: "key.fill", color: Color.blue),
        (title: "Skillshare: Learn SwiftUI", desc: "Unlock 30,000+ classes. First month free!", icon: "graduationcap.fill", color: Color.green)
    ]
    
    let timer = Timer.publish(every: 8.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: ads[currentAdIndex].icon)
                .font(.system(size: 20))
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(ads[currentAdIndex].color.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("Ad")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Color.yellow)
                        .cornerRadius(3)
                    
                    Text(ads[currentAdIndex].title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                Text(ads[currentAdIndex].desc)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
            }
            Spacer()
            
            Image(systemName: "arrow.up.right.square.fill")
                .font(.system(size: 18))
                .foregroundColor(Theme.accent)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassCard(cornerRadius: 12)
        .onReceive(timer) { _ in
            withAnimation(.easeInOut) {
                currentAdIndex = (currentAdIndex + 1) % ads.count
            }
        }
    }
}

// MARK: - Mock Interstitial Ad View
struct MockInterstitialAdView: View {
    @Binding var isPresented: Bool
    @State private var closeTimerCount = 5
    @State private var canClose = false
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            // Neon Background glowing effect
            RadialGradient(
                colors: [Theme.accent.opacity(0.25), Color.clear],
                center: .center,
                startRadius: 5,
                endRadius: 300
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                HStack {
                    Spacer()
                    Button(action: {
                        if canClose {
                            withAnimation {
                                isPresented = false
                            }
                        }
                    }) {
                        Text(canClose ? "Close ✕" : "Close in \(closeTimerCount)s")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(canClose ? .white : .white.opacity(0.5))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(20)
                    }
                    .disabled(!canClose)
                }
                .padding()
                
                Spacer()
                
                // Realistic Interstitial Ad banner content
                VStack(spacing: 16) {
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(Theme.brandGradient)
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .clipShape(Circle())
                    
                    Text("Call of Duty: Warzone Mobile")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Experience the next generation of mobile FPS battle royale. Drop in now, queue with friends, and dominate the map.")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    HStack {
                        ForEach(0..<5) { _ in
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                        }
                        Text("(4.8 Ratings)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    Button(action: {
                        // Simulating opening App Store
                        withAnimation {
                            isPresented = false
                        }
                    }) {
                        Text("INSTALL NOW")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 48)
                            .padding(.vertical, 14)
                            .background(Theme.brandGradient)
                            .cornerRadius(28)
                            .shadow(color: Theme.accent.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .padding(.top, 16)
                }
                
                Spacer()
            }
        }
        .onAppear {
            closeTimerCount = 5
            canClose = false
            Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
                if closeTimerCount > 1 {
                    closeTimerCount -= 1
                } else {
                    canClose = true
                    timer.invalidate()
                }
            }
        }
    }
}

// MARK: - Mock Rewarded Video Ad View
struct MockRewardedAdView: View {
    @Binding var isPresented: Bool
    @State private var closeTimerCount = 10
    @State private var videoEnded = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                HStack {
                    Text("Ad-Free Reward Video")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                    Spacer()
                    Text(videoEnded ? "Completed ✓" : "Reward in \(closeTimerCount)s")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.yellow)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(12)
                }
                .padding()
                
                Spacer()
                
                // Simulating dynamic playing video loader
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 6)
                            .frame(width: 100, height: 100)
                        
                        Circle()
                            .trim(from: 0.0, to: CGFloat(10 - closeTimerCount) / 10.0)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .frame(width: 100, height: 100)
                            .rotationEffect(.degrees(-90))
                        
                        Image(systemName: "shield.checkerboard")
                            .font(.system(size: 40))
                            .foregroundColor(.yellow)
                    }
                    
                    Text("Activating Cyber Ad-Blocker...")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Watch this video to filter all tracking cookies, adult banners, and aggressive popups from your browsing experience for 24h.")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
                
                if videoEnded {
                    Button(action: {
                        MockAdMobManager.shared.activateAdFreeFor24Hours()
                        withAnimation {
                            isPresented = false
                        }
                    }) {
                        Text("CLAIM 24H AD-FREE WEB BROWSER")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(Color.yellow)
                            .cornerRadius(24)
                            .shadow(color: Color.yellow.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            closeTimerCount = 10
            videoEnded = false
            Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
                if closeTimerCount > 1 {
                    closeTimerCount -= 1
                } else {
                    videoEnded = true
                    closeTimerCount = 0
                    timer.invalidate()
                }
            }
        }
    }
}
