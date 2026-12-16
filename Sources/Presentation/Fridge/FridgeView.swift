import Domain
import SwiftUI

struct FridgeView: View {
    @Environment(AppViewModel.self) private var model
    @Binding var location: StorageLocation?
    let query: String
    @Binding var editing: EditorTarget?

    var body: some View {
        let sections = model.sections(location: location, query: query)
        List {
            if !model.storedItems.isEmpty {
                Section {
                    SummaryCard()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                Section {
                    Picker("보관 위치", selection: $location) {
                        Text("전체").tag(StorageLocation?.none)
                        ForEach(StorageLocation.allCases) { location in
                            Text(location.title).tag(StorageLocation?.some(location))
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
            ForEach(sections) { section in
                Section {
                    ForEach(section.entries) { entry in
                        Button { editing = .edit(entry.item) } label: {
                            FoodRow(entry: entry, status: section.status)
                        }
                        .tint(.primary)
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button { model.consume(entry.item) } label: {
                                Label("다 먹음", systemImage: "checkmark")
                            }
                            .tint(.green)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) { model.discard(entry.item) } label: {
                                Label("버림", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    Label("\(section.status.title) \(section.entries.count)", systemImage: section.status.symbol)
                        .foregroundStyle(section.status.color)
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .listSectionSpacing(.compact)
        .overlay {
            if model.storedItems.isEmpty {
                ContentUnavailableView {
                    Label("냉장고가 비어 있어요", systemImage: "refrigerator")
                } description: {
                    Text("식품을 넣어 두면 소비기한이 다가올 때 알려드려요.")
                }
            } else if sections.isEmpty {
                if query.isEmpty {
                    ContentUnavailableView("여기에 보관 중인 식품이 없어요", systemImage: location?.symbol ?? "refrigerator")
                } else {
                    ContentUnavailableView.search(text: query)
                }
            }
        }
    }
}

struct SummaryCard: View {
    @Environment(AppViewModel.self) private var model

    var body: some View {
        let urgent = model.count(.today) + model.count(.soon)
        let expired = model.count(.expired)
        HStack(spacing: 12) {
            tile("보관 중", model.storedItems.count, .accentColor)
            tile("곧 끝나요", urgent, ExpiryStatus.soon.color)
            tile("지났어요", expired, ExpiryStatus.expired.color)
        }
        .accessibilityElement(children: .combine)
    }

    private func tile(_ title: String, _ count: Int, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(verbatim: "\(count)")
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundStyle(count == 0 ? Color.secondary : color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct FoodRow: View {
    let entry: FridgeSection.Entry
    let status: ExpiryStatus

    var body: some View {
        let item = entry.item
        HStack(spacing: 12) {
            Text(item.category.emoji)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(status.color.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.body.weight(.semibold))
                    .lineLimit(1)
                Text(verbatim: subtitle(item))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                DDayBadge(daysLeft: entry.daysLeft, status: status)
                Text(verbatim: Expiry.phrase(entry.daysLeft))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }

    private func subtitle(_ item: FoodItem) -> String {
        var parts = [item.location.title, item.expiryDate.shortKorean]
        if item.quantity > 1 { parts.insert("\(item.quantity)개", at: 1) }
        if !item.memo.isEmpty { parts.append(item.memo) }
        return parts.joined(separator: " · ")
    }
}
