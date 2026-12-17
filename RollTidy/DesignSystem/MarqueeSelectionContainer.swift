import AppKit
import SwiftUI

/// Preference key collecting card frames in `"MediaGridSpace"` keyed by item identifier.
struct MediaCardFramePreferenceKey: PreferenceKey {
    static var defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

extension View {
    /// Registers this view's frame in `"MediaGridSpace"` for marquee hit-testing.
    func marqueeSelectable(id: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(
                    key: MediaCardFramePreferenceKey.self,
                    value: [id: proxy.frame(in: .named("MediaGridSpace"))]
                )
            }
        }
    }
}

/// Container that enables rubber-band marquee selection across child views marked with `marqueeSelectable(id:)`.
struct MarqueeSelectionContainer<Content: View>: View {
    @Binding var selectedIDs: Set<String>
    private let content: Content

    @State private var itemFrames: [String: CGRect] = [:]
    @State private var dragStart: CGPoint?
    @State private var dragCurrent: CGPoint?
    @State private var baseSelection: Set<String>?

    init(selectedIDs: Binding<Set<String>>, @ViewBuilder content: () -> Content) {
        self._selectedIDs = selectedIDs
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())

            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .contentShape(Rectangle())
        .coordinateSpace(name: "MediaGridSpace")
            .onPreferenceChange(MediaCardFramePreferenceKey.self) { frames in
                itemFrames = frames
            }
            .simultaneousGesture(
                DragGesture(minimumDistance: 6, coordinateSpace: .named("MediaGridSpace"))
                    .onChanged { value in
                        let start: CGPoint
                        if let existingStart = dragStart {
                            start = existingStart
                        } else {
                            start = value.startLocation
                            dragStart = start
                            let modifiers = NSEvent.modifierFlags
                            if modifiers.contains(.command) || modifiers.contains(.shift) {
                                baseSelection = selectedIDs
                            } else {
                                baseSelection = []
                            }
                        }

                        dragCurrent = value.location
                        let rect = MarqueeSelectionMath.normalizedRect(from: start, to: value.location)
                        let hits = MarqueeSelectionMath.intersectingIDs(in: rect, framesByID: itemFrames)
                        selectedIDs = (baseSelection ?? []).union(hits)
                    }
                    .onEnded { _ in
                        dragStart = nil
                        dragCurrent = nil
                        baseSelection = nil
                    }
            )
            .overlay(alignment: .topLeading) {
                if let dragStart, let dragCurrent {
                    let rect = MarqueeSelectionMath.normalizedRect(from: dragStart, to: dragCurrent)
                    Rectangle()
                        .fill(Color.accentColor.opacity(0.16))
                        .overlay {
                            Rectangle()
                                .stroke(Color.accentColor.opacity(0.85), lineWidth: 1)
                        }
                        .frame(width: rect.width, height: rect.height)
                        .offset(x: rect.origin.x, y: rect.origin.y)
                        .allowsHitTesting(false)
                }
            }
    }
}
