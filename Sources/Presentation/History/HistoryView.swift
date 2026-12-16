import Domain
import SwiftUI

struct HistoryView: View {
    @Environment(AppViewModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if model.stats.total > 0 {
                    Section {
                        StatsCard(stats: model.stats)
                    } header: {
                        Text("최근 30일")
                    }
                }
                Section {
                    ForEach(model.history) { item in
                        HStack(spacing: 12) {
                            Image(systemName: item.state == .consumed ? "checkmark.circle.fill" : "trash.circle.fill")
                                .font(.title2)
                                .foregroundStyle(item.state == .consumed ? .green : .orange)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: "\(item.category.emoji) \(item.name)")
                                Text(verbatim: "\(item.state == .consumed ? "다 먹음" : "버림") · \((item.closedAt ?? item.addedAt).shortKorean)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button { model.restore(item) } label: {
                                Label("되돌리기", systemImage: "arrow.uturn.backward")
                            }
                            .tint(.blue)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { model.delete(item) } label: {
                                Label("삭제", systemImage: "xmark.bin")
                            }
                        }
                    }
                } footer: {
                    if !model.history.isEmpty {
                        Text("잘못 정리했다면 오른쪽으로 밀어서 냉장고로 되돌릴 수 있어요.")
                    }
                }
            }
            .overlay {
                if model.history.isEmpty {
                    ContentUnavailableView {
                        Label("아직 기록이 없어요", systemImage: "clock.arrow.circlepath")
                    } description: {
                        Text("냉장고에서 식품을 길게 눌러 다 먹음·버림으로 정리하면 여기에 남아요.")
                    }
                }
            }
            .storageErrorAlert()
            .navigationTitle("기록")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("닫기") { dismiss() }
                }
            }
        }
    }
}

struct StatsCard: View {
    let stats: FoodStats

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let rate = stats.eatenRate {
                Text(verbatim: "다 먹은 비율 \(Int((rate * 100).rounded()))%")
                    .font(.title3.weight(.bold))
                ProgressView(value: rate)
                    .tint(.green)
            }
            HStack {
                Label {
                    Text(verbatim: "다 먹음 \(stats.consumed)")
                } icon: {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                }
                Spacer()
                Label {
                    Text(verbatim: "버림 \(stats.discarded)")
                } icon: {
                    Image(systemName: "trash.circle.fill").foregroundStyle(.orange)
                }
            }
            .font(.subheadline)
        }
        .padding(.vertical, 4)
    }
}
