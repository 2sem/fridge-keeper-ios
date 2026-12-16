import Domain
import SwiftUI

public struct RootView: View {
    @Environment(AppViewModel.self) private var model
    @State private var location: StorageLocation = .fridge
    @State private var query = ""
    @State private var searching = false
    @FocusState private var searchFocused: Bool
    @State private var editing: EditorTarget?
    @State private var showsHistory = false
    @State private var showsSettings = false

    public init() {}

    public var body: some View {
        FridgeView(
            location: $location,
            query: searching ? query : "",
            editing: $editing,
            showsHistory: $showsHistory,
            showsSettings: $showsSettings
        )
        .safeAreaInset(edge: .bottom) { bottomBar }
        .storageErrorAlert(isActive: editing == nil && !showsHistory && !showsSettings)
        .sheet(item: $editing) { target in
            FoodEditorView(target: target)
        }
        .sheet(isPresented: $showsHistory) { HistoryView() }
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .environment(\.locale, Locale(identifier: "ko_KR"))
    }

    @ViewBuilder
    private var bottomBar: some View {
        HStack(spacing: 10) {
            if searching {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("식품 이름 검색", text: $query)
                        .focused($searchFocused)
                        .submitLabel(.search)
                        .accessibilityIdentifier("searchField")
                }
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(.regularMaterial, in: Capsule())
                Button("취소") {
                    query = ""
                    searchFocused = false
                    withAnimation(.snappy) { searching = false }
                }
                .font(.body.weight(.semibold))
            } else {
                Button {
                    var item = model.newItem()
                    item.location = location
                    editing = .new(item)
                } label: {
                    Label("식품 넣기", systemImage: "plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .shadow(color: Color.accentColor.opacity(0.35), radius: 8, y: 4)
                .accessibilityIdentifier("addFood")
                Button {
                    withAnimation(.snappy) { searching = true }
                    searchFocused = true
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.headline)
                        .frame(width: 50, height: 50)
                        .background(.regularMaterial, in: Circle())
                }
                .tint(.primary)
                .accessibilityLabel("검색")
                .accessibilityIdentifier("search")
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}

enum EditorTarget: Identifiable {
    case new(FoodItem)
    case edit(FoodItem)

    var id: UUID { item.id }

    var item: FoodItem {
        switch self {
        case .new(let item), .edit(let item): item
        }
    }

    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}
