import SwiftUI

/// Centralized placeholder feedback state for Stage 1 Step 1.
/// Every interactive control triggers a transient "Not implemented yet" message.
@Observable
final class MockActionFeedback {
    private(set) var message: String?
    private var dismissTask: Task<Void, Never>?

    @MainActor
    func trigger(_ controlName: String) {
        dismissTask?.cancel()
        withAnimation(.snappy(duration: 0.2)) {
            message = "\(controlName) — Not implemented yet"
        }
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.2)) {
                    self?.message = nil
                }
            }
        }
    }

    @MainActor
    func dismiss() {
        dismissTask?.cancel()
        withAnimation(.easeOut(duration: 0.15)) {
            message = nil
        }
    }
}

struct NotImplementedBannerOverlay: ViewModifier {
    @Environment(MockActionFeedback.self) private var feedback

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let message = feedback.message {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(.blue)
                    Text(message)
                        .font(.callout.weight(.medium))
                    Button {
                        feedback.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(.regularMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(.quaternary, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.14), radius: 10, y: 4)
                .padding(.bottom, 42)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

extension View {
    func notImplementedBanner() -> some View {
        modifier(NotImplementedBannerOverlay())
    }
}
