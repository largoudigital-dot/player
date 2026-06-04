import SwiftUI
import AVKit

struct ChannelsListView: View {
    @ObservedObject var manager = IPTVManager.shared
    @State private var selectedChannel: IPTVChannel? = nil
    @State private var expandedCategory: String? = nil
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Your Playlist")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: {
                        manager.logout()
                    }) {
                        Text("Logout")
                            .font(.subheadline.bold())
                            .foregroundColor(.red)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.15))
                            .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color.black.opacity(0.3))
                
                // Categories and Channels List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(manager.categories) { category in
                            VStack(spacing: 0) {
                                // Category Header
                                Button(action: {
                                    withAnimation {
                                        if expandedCategory == category.id {
                                            expandedCategory = nil
                                        } else {
                                            expandedCategory = category.id
                                        }
                                    }
                                }) {
                                    HStack {
                                        Text(category.name)
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Image(systemName: expandedCategory == category.id ? "chevron.up" : "chevron.down")
                                            .foregroundColor(Theme.cyberCyan)
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(expandedCategory == category.id ? 0 : 10)
                                }
                                
                                // Channels in Category
                                if expandedCategory == category.id {
                                    VStack(spacing: 0) {
                                        ForEach(category.channels) { channel in
                                            Button(action: {
                                                selectedChannel = channel
                                            }) {
                                                HStack {
                                                    ZStack {
                                                        Rectangle()
                                                            .fill(Color.white.opacity(0.1))
                                                            .frame(width: 40, height: 40)
                                                            .cornerRadius(6)
                                                        
                                                        if let logo = channel.logoURL {
                                                            AsyncImage(url: logo) { image in
                                                                image.resizable().aspectRatio(contentMode: .fit)
                                                            } placeholder: {
                                                                Image(systemName: "tv")
                                                                    .foregroundColor(.gray)
                                                            }
                                                            .frame(width: 32, height: 32)
                                                        } else {
                                                            Image(systemName: "tv")
                                                                .foregroundColor(.gray)
                                                        }
                                                    }
                                                    
                                                    Text(channel.name)
                                                        .font(.subheadline)
                                                        .foregroundColor(.white)
                                                        .multilineTextAlignment(.leading)
                                                    
                                                    Spacer()
                                                    
                                                    Image(systemName: "play.circle.fill")
                                                        .foregroundColor(Theme.cyberCyan)
                                                }
                                                .padding(.horizontal)
                                                .padding(.vertical, 10)
                                                .background(Color.black.opacity(0.2))
                                            }
                                            Divider().background(Color.white.opacity(0.1))
                                        }
                                    }
                                    .background(Color.white.opacity(0.02))
                                    .cornerRadius(10, corners: [.bottomLeft, .bottomRight])
                                }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
            }
        }
        .fullScreenCover(item: $selectedChannel) { channel in
            IPTVPlayerView(channel: channel)
        }
    }
}

// Extension to round specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
