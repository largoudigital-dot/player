import SwiftUI

struct IPTVMainView: View {
    @ObservedObject var manager = IPTVManager.shared
    
    var body: some View {
        NavigationView {
            if manager.isAuthenticated {
                ChannelsListView()
            } else {
                IPTVLoginView()
            }
        }
    }
}

#Preview {
    IPTVMainView()
}
