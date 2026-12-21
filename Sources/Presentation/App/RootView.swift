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
        // 검색 중에 자석을 눌러 칸을 옮기면 검색을 닫고 그 칸을 보여 줘요.
        .onChange(of: location) {
            guard searching else { return }
            query = ""
            searchFocused = false
            withAnimation(.snappy) { searching = false }
        }
        .storageErrorAlert(isActive: editing == nil && !showsHistory && !showsSettings)
        .sheet(item: $editing) { target in
            FoodEditorView(target: target)
        }
        .sheet(isPresented: $showsHistory) { HistoryView() }
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .environment(\.locale, Locale(identifier: "ko_KR"))
        // 냉장고 그림은 밝은 색이라, 시트까지 앱 전체를 밝은 모드로 맞춰요.
        .preferredColorScheme(.light)
    }

    private var bottomBar: some View {
        VStack(spacing: 10) {
            if let closed = model.recentlyClosed, editing == nil {
                undoToast(closed)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            actions
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .animation(.snappy, value: model.recentlyClosed?.id)
        .task(id: model.recentlyClosed?.id) {
            guard model.recentlyClosed != nil, (try? await Task.sleep(for: .seconds(5))) != nil else { return }
            model.dismissUndo()
        }
    }

    /// 다 먹음·버림 직후 잠깐 보여 주는 되돌리기.
    private func undoToast(_ item: FoodItem) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: "\(item.name) · \(item.state == .consumed ? "다 먹음" : "버림")으로 옮겼어요")
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            Spacer(minLength: 0)
            Button("되돌리기") { model.undoClose() }
                .font(.subheadline.weight(.bold))
                .accessibilityIdentifier("undoClose")
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 46)
        .background(.regularMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var actions: some View {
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
