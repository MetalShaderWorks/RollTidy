import AppKit
import SwiftUI

/// Onboarding and permission gate prompting for System Photo Library access.
struct PhotosPermissionView: View {
    let state: PhotoAuthorizationState
    let onRequestAccess: () -> Void
    let onOpenSystemSettings: () -> Void

    init(
        state: PhotoAuthorizationState,
        onRequestAccess: @escaping () -> Void,
        onOpenSystemSettings: @escaping () -> Void = {
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Photos") {
                NSWorkspace.shared.open(url)
            }
        }
    ) {
        self.state = state
        self.onRequestAccess = onRequestAccess
        self.onOpenSystemSettings = onOpenSystemSettings
    }

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 48, weight: .regular))
                .foregroundStyle(.tint)
                .symbolRenderingMode(.hierarchical)

            VStack(spacing: 8) {
                Text(titleText)
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)

                Text(descriptionText)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 420)
            }

            actionButton
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var titleText: String {
        switch state {
        case .notDetermined:
            return "Access Your Apple Photos Library"
        case .denied:
            return "Photos Access Denied"
        case .restricted:
            return "Photos Access Restricted"
        case .authorized, .limited:
            return "Photos Access Enabled"
        }
    }

    private var descriptionText: String {
        switch state {
        case .notDetermined:
            return "RollTidy only operates on your Apple Photos library to help you review and organize unfiled photos. Your library stays private on your Mac."
        case .denied:
            return "RollTidy needs read and write access to your Apple Photos library to organize your photos. Enable access in System Settings under Privacy & Security."
        case .restricted:
            return "Access to your Apple Photos library is currently restricted on this Mac. Check Privacy & Security in System Settings or your device management profile."
        case .authorized, .limited:
            return "RollTidy only operates on your Apple Photos library."
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        switch state {
        case .notDetermined:
            Button("Allow Photos Access", action: onRequestAccess)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        case .denied, .restricted:
            Button("Open System Settings", action: onOpenSystemSettings)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        case .authorized, .limited:
            EmptyView()
        }
    }
}
