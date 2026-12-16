import Domain
import SwiftUI

public struct RootView: View {
    @Environment(AppViewModel.self) private var model
    @State private var location: StorageLocation?
    @State private var query = ""
    @State private var editing: EditorTarget?
    @State private var showsHistory = false
    @State private var showsSettings = false

    public init() {}

    public var body: some View {
        NavigationStack {
            FridgeView(location: $location, query: query, editing: $editing)
                .navigationTitle("냉장고 지킴이")
                .searchable(text: $query, prompt: "식품 이름 검색")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { showsHistory = true } label: {
                            Label("기록", systemImage: "clock.arrow.circlepath")
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showsSettings = true } label: {
                            Label("설정", systemImage: "gearshape")
                        }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    Button {
                        var item = model.newItem()
                        if let location { item.location = location }
                        editing = .new(item)
                    } label: {
                        Label("식품 추가", systemImage: "plus")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                    .accessibilityIdentifier("addFood")
                }
        }
        .sheet(item: $editing) { target in
            FoodEditorView(target: target)
        }
        .sheet(isPresented: $showsHistory) { HistoryView() }
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .environment(\.locale, Locale(identifier: "ko_KR"))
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
