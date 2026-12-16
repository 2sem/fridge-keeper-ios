import Domain
import SwiftUI

struct FoodEditorView: View {
    @Environment(AppViewModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var draft: FoodItem
    @State private var appliedPreset: String?
    @State private var confirmsDelete = false
    @FocusState private var nameFocused: Bool
    private let isNew: Bool

    init(target: EditorTarget) {
        _draft = State(initialValue: target.item)
        isNew = target.isNew
    }

    private var suggestions: [ShelfLifePreset] {
        guard isNew, appliedPreset != draft.name else { return [] }
        return ShelfLifePreset.matching(draft.name)
    }

    private var canSave: Bool {
        !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("예: 우유, 두부, 김치", text: $draft.name)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .accessibilityIdentifier("foodName")
                    if !suggestions.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(suggestions) { preset in
                                    Button { apply(preset) } label: {
                                        Text(verbatim: "\(preset.category.emoji) \(preset.name) · \(preset.location.title) \(preset.days)일")
                                            .font(.footnote)
                                    }
                                    .buttonStyle(.bordered)
                                    .buttonBorderShape(.capsule)
                                }
                            }
                        }
                    }
                } header: {
                    Text("이름")
                } footer: {
                    if !suggestions.isEmpty {
                        Text("추천을 누르면 분류·보관 위치·소비기한을 채워 드려요.")
                    }
                }

                Section("보관") {
                    Picker("보관 위치", selection: $draft.location) {
                        ForEach(StorageLocation.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Picker("분류", selection: $draft.category) {
                        ForEach(FoodCategory.allCases) { category in
                            Text(verbatim: "\(category.emoji) \(category.title)").tag(category)
                        }
                    }
                }

                Section {
                    DatePicker("소비기한", selection: $draft.expiryDate, displayedComponents: .date)
                    HStack {
                        ForEach([3, 7, 14, 30], id: \.self) { days in
                            Button { setExpiry(daysFromToday: days) } label: {
                                Text(verbatim: days == 30 ? "+1달" : days == 14 ? "+2주" : days == 7 ? "+1주" : "+\(days)일")
                                    .font(.footnote)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    let daysLeft = model.daysLeft(draft)
                    LabeledContent("남은 기간") {
                        Text(verbatim: "\(Expiry.dDay(daysLeft)) · \(Expiry.phrase(daysLeft))")
                            .foregroundStyle(model.status(draft).color)
                    }
                } header: {
                    Text("소비기한")
                } footer: {
                    Text("포장에 적힌 소비기한(또는 유통기한)을 넣어 주세요. 추천 기한은 대략적인 값이에요.")
                }

                Section {
                    Stepper(value: $draft.quantity, in: 1...99) {
                        Text(verbatim: "수량 \(draft.quantity)개")
                    }
                    TextField("메모 (예: 반쯤 남음, 개봉함)", text: $draft.memo, axis: .vertical)
                }

                if !isNew {
                    Section {
                        Button { finish { model.consume(draft) } } label: {
                            Label("다 먹었어요", systemImage: "checkmark.circle")
                        }
                        Button { finish { model.discard(draft) } } label: {
                            Label("버렸어요", systemImage: "trash")
                        }
                        .tint(.orange)
                        Button(role: .destructive) { confirmsDelete = true } label: {
                            Label("기록 없이 삭제", systemImage: "xmark.bin")
                        }
                    }
                }
            }
            .navigationTitle(isNew ? "식품 추가" : "식품 수정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") { finish { model.save(draft) } }
                        .disabled(!canSave)
                        .accessibilityIdentifier("saveFood")
                }
            }
            .confirmationDialog("이 식품을 삭제할까요?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("삭제", role: .destructive) { finish { model.delete(draft) } }
            } message: {
                Text("다 먹음·버림 기록에도 남지 않아요.")
            }
            .onAppear { if isNew { nameFocused = true } }
        }
    }

    private func apply(_ preset: ShelfLifePreset) {
        if preset.name.hasPrefix(draft.name.trimmingCharacters(in: .whitespaces)) {
            draft.name = preset.name
        }
        draft.category = preset.category
        draft.location = preset.location
        draft.expiryDate = preset.expiryDate(from: model.now)
        appliedPreset = draft.name
    }

    private func setExpiry(daysFromToday days: Int) {
        let today = Calendar.current.startOfDay(for: model.now)
        draft.expiryDate = Calendar.current.date(byAdding: .day, value: days, to: today) ?? today
    }

    private func finish(_ action: () -> Void) {
        action()
        dismiss()
    }
}
