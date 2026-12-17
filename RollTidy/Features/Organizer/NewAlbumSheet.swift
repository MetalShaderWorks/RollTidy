import SwiftUI

struct NewAlbumSheet: View {
    let selectedCount: Int
    let onCreate: (String) -> Void
    let onCancel: () -> Void

    @State private var albumName: String
    @FocusState private var isTextFieldFocused: Bool

    init(
        initialTitle: String = "",
        selectedCount: Int,
        onCreate: @escaping (String) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.selectedCount = selectedCount
        self.onCreate = onCreate
        self.onCancel = onCancel
        _albumName = State(initialValue: initialTitle)
    }

    private var trimmedName: String {
        albumName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var subtitleText: String {
        if selectedCount > 0 {
            return "Create an album and add \(selectedCount) selected item(s)."
        }
        return "Create an album in Apple Photos."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("New Apple Photos Album")
                    .font(.headline)

                Text(subtitleText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            TextField("Album Name", text: $albumName)
                .textFieldStyle(.roundedBorder)
                .focused($isTextFieldFocused)
                .onSubmit(submitIfValid)

            HStack {
                Spacer()

                Button("Cancel", action: onCancel)
                    .keyboardShortcut(.cancelAction)

                Button("Create", action: submitIfValid)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .disabled(trimmedName.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 360)
        .onAppear {
            isTextFieldFocused = true
        }
    }

    private func submitIfValid() {
        let name = trimmedName
        guard !name.isEmpty else { return }
        onCreate(name)
    }
}

#Preview {
    NewAlbumSheet(
        selectedCount: 3,
        onCreate: { _ in },
        onCancel: {}
    )
}
