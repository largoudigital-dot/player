import SwiftUI
import AVKit

// MARK: - Native AirPlay Routing Wrapper
struct AirPlayRoutePicker: UIViewRepresentable {
    var tintColor: Color = .white
    var activeTintColor: Color = Theme.cyberCyan
    var isInvisible: Bool = false
    var onTrigger: (() -> Void)? = nil
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        
        // Prioritize TV screens & projectors over pure audio speakers
        picker.prioritizesVideoDevices = true
        
        // Delegate to capture when presenting routes
        picker.delegate = context.coordinator
        
        // Styling integration
        if isInvisible {
            picker.tintColor = .clear
            picker.activeTintColor = .clear
        } else {
            picker.tintColor = UIColor(tintColor)
            picker.activeTintColor = UIColor(activeTintColor)
        }
        
        return picker
    }
    
    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {
        uiView.delegate = context.coordinator
        if isInvisible {
            uiView.tintColor = .clear
            uiView.activeTintColor = .clear
        } else {
            uiView.tintColor = UIColor(tintColor)
            uiView.activeTintColor = UIColor(activeTintColor)
        }
    }
    
    class Coordinator: NSObject, AVRoutePickerViewDelegate {
        var parent: AirPlayRoutePicker
        
        init(_ parent: AirPlayRoutePicker) {
            self.parent = parent
        }
        
        func routePickerViewWillBeginPresentingRoutes(_ routePickerView: AVRoutePickerView) {
            DispatchQueue.main.async { [weak self] in
                self?.parent.onTrigger?()
            }
        }
    }
}

// MARK: - Customizable Glassmorphic AirPlay Button wrapper
struct AirPlayButton: View {
    var size: CGFloat = 44
    var tintColor: Color = .white
    var activeTintColor: Color = Theme.cyberCyan
    
    var body: some View {
        ZStack {
            // Native picker sits on top, invisible except for tap detection, or styled directly
            AirPlayRoutePicker(tintColor: tintColor, activeTintColor: activeTintColor)
                .frame(width: size, height: size)
        }
    }
}

// MARK: - Programmatic AirPlay Activation Helper
func triggerAirPlayPanel() {
    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let window = windowScene.windows.first(where: { $0.isKeyWindow }) else {
        print("CastFlow [AirPlay]: Active UIWindow not found")
        return
    }
    
    // Recursive search for AVRoutePickerView
    func findRoutePickerView(in view: UIView) -> AVRoutePickerView? {
        if let picker = view as? AVRoutePickerView {
            return picker
        }
        for subview in view.subviews {
            if let picker = findRoutePickerView(in: subview) {
                return picker
            }
        }
        return nil
    }
    
    guard let picker = findRoutePickerView(in: window) else {
        print("CastFlow [AirPlay]: AVRoutePickerView not found in current window hierarchy.")
        return
    }
    
    // Recursive search for UIButton (or any UIControl) inside AVRoutePickerView to simulate tap
    func triggerButton(in view: UIView) -> Bool {
        if let button = view as? UIButton {
            button.sendActions(for: .touchUpInside)
            return true
        }
        for subview in view.subviews {
            if triggerButton(in: subview) {
                return true
            }
        }
        return false
    }
    
    let success = triggerButton(in: picker)
    if !success {
        // Fallback: search for any UIControl and trigger touchUpInside
        for subview in picker.subviews {
            if let control = subview as? UIControl {
                control.sendActions(for: .touchUpInside)
            }
        }
    }
    print("CastFlow [AirPlay]: Programmatic trigger executed (Success: \(success))")
}
