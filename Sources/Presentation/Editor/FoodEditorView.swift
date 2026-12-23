import Domain
import PhotosUI
import SwiftUI
import UIKit

struct FoodEditorView: View {
    @Environment(AppViewModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var draft: FoodItem
    /// 다 먹음·버림은 고치기 전 원본으로 처리해요.
    private let original: FoodItem
    @State private var appliedPreset: String?
    @State private var confirmsDelete = false
    @FocusState private var nameFocused: Bool
    @State private var showsCamera = false
    @State private var showsPhotoPicker = false
    @State private var photoItem: PhotosPickerItem?
    @State private var isReadingPackage = false
    @State private var packageResult: PackageResult?
    private let isNew: Bool

    init(target: EditorTarget) {
        _draft = State(initialValue: target.item)
        original = target.item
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
                if !isNew {
                    // 식품을 누르면 가장 많이 하는 일인 다 먹음·버림을 맨 위에 둬요.
                    Section {
                        HStack(spacing: 12) {
                            closeButton("다 먹었어요", systemImage: "checkmark.circle.fill", tint: .green) { model.consume(original) }
                            closeButton("버렸어요", systemImage: "trash.fill", tint: .orange) { model.discard(original) }
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                }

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
                    if model.canReadPackage {
                        packageReader
                    }
                    HStack {
                        ForEach(QuickExpiry.all, id: \.label) { quick in
                            Button { setExpiry(quick) } label: {
                                Text(verbatim: quick.label)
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
            .alert("이 식품을 삭제할까요?", isPresented: $confirmsDelete) {
                Button("취소", role: .cancel) {}
                Button("삭제", role: .destructive) { finish { model.delete(original) } }
            } message: {
                Text("다 먹음·버림 기록에도 남지 않아요.")
            }
            .storageErrorAlert()
            .photosPicker(isPresented: $showsPhotoPicker, selection: $photoItem, matching: .images)
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                photoItem = nil
                Task { await readPackage { try? await item.loadTransferable(type: Data.self) } }
            }
            .fullScreenCover(isPresented: $showsCamera) {
                CameraPicker { data in Task { await readPackage { data } } }
                    .ignoresSafeArea()
            }
            .onAppear { if isNew { nameFocused = true } }
        }
    }

    @ViewBuilder
    private var packageReader: some View {
        Menu {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button { showsCamera = true } label: { Label("사진 찍기", systemImage: "camera") }
            }
            Button { showsPhotoPicker = true } label: { Label("사진 보관함에서 고르기", systemImage: "photo.on.rectangle") }
        } label: {
            HStack {
                Label(isReadingPackage ? "날짜 읽는 중…" : "포장지 사진으로 날짜 읽기", systemImage: "text.viewfinder")
                if isReadingPackage {
                    Spacer()
                    ProgressView()
                }
            }
        }
        .disabled(isReadingPackage)
        .accessibilityIdentifier("readPackageDate")
        switch packageResult {
        case let .found(date)?:
            Text("사진에서 \(date, format: .dateTime.year().month().day())을 읽었어요. 포장과 같은지 확인해 주세요.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        case .notFound?:
            Text("날짜를 찾지 못했어요. 날짜가 잘 보이게 가까이 찍거나 직접 골라 주세요.")
                .font(.footnote)
                .foregroundStyle(.orange)
        case nil:
            EmptyView()
        }
    }

    private func readPackage(_ load: () async -> Data?) async {
        isReadingPackage = true
        defer { isReadingPackage = false }
        guard let data = await load(), let date = await model.readExpiryDate(from: data) else {
            packageResult = .notFound
            return
        }
        draft.expiryDate = date
        packageResult = .found(date)
    }

    private func closeButton(
        _ title: LocalizedStringKey, systemImage: String, tint: Color, action: @escaping () -> Bool
    ) -> some View {
        Button { finish(action) } label: {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                Text(title)
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .tint(tint)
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

    private func setExpiry(_ quick: QuickExpiry) {
        let today = Calendar.current.startOfDay(for: model.now)
        draft.expiryDate = Calendar.current.date(byAdding: quick.component, value: quick.value, to: today) ?? today
    }

    /// 저장에 성공했을 때만 닫아요. 실패하면 알림을 띄우고 입력한 내용을 남겨 둬요.
    private func finish(_ action: () -> Bool) {
        if action() { dismiss() }
    }
}

private enum PackageResult {
    case found(Date)
    case notFound
}

/// 소비기한 빠른 입력. 한 달은 30일이 아니라 달력 기준(1월 31일 → 2월 28일).
private struct QuickExpiry {
    let label: String
    let component: Calendar.Component
    let value: Int

    static let all = [
        QuickExpiry(label: "+3일", component: .day, value: 3),
        QuickExpiry(label: "+1주", component: .day, value: 7),
        QuickExpiry(label: "+2주", component: .day, value: 14),
        QuickExpiry(label: "+1달", component: .month, value: 1),
    ]
}
