import SwiftUI

struct MediaGridView: View {
    @Environment(MockActionFeedback.self) private var feedback

    private let columns = [
        GridItem(.adaptive(minimum: 135, maximum: 170), spacing: 10)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Unorganized Media")
                    .font(.title2.bold())
                Text("3,412 items • Showing Oct 12 – Oct 24, 2026")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Button {
                            feedback.trigger("Select Event Group")
                        } label: {
                            Image(systemName: "checkmark.square.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Color.accentColor)
                        }
                        .buttonStyle(.plain)

                        Text(MockWorkspaceData.eventGroupTitle)
                            .font(.subheadline.weight(.semibold))

                        Spacer()

                        Button {
                            feedback.trigger("Toggle Event Group")
                        } label: {
                            Image(systemName: "chevron.down")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4)

                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(MockWorkspaceData.mediaItems) { item in
                            MediaThumbnailCard(item: item) {
                                feedback.trigger("Media Item: \(item.title)")
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
