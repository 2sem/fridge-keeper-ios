import Domain
import SwiftUI

/// 냉장고 그림 화면: 문(요약 자석) → 칸 탭 → 선반.
struct FridgeView: View {
    @Environment(AppViewModel.self) private var model
    @Binding var location: StorageLocation
    let query: String
    @Binding var editing: EditorTarget?
    @Binding var showsHistory: Bool
    @Binding var showsSettings: Bool

    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        let shelves = model.shelves(location: isSearching ? nil : location, query: query)
        ScrollView {
            VStack(spacing: 0) {
                FridgeDoor(location: $location, showsHistory: $showsHistory, showsSettings: $showsSettings)
                if isSearching {
                    Text("모든 칸에서 찾았어요")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .padding(.top, 12)
                } else {
                    CompartmentTabs(location: $location)
                        .padding(.top, 12)
                }
                FridgeInterior(theme: location.theme) {
                    if shelves.isEmpty {
                        emptyState
                    } else {
                        ForEach(shelves) { shelf in
                            ShelfView(shelf: shelf, theme: location.theme, showsLocation: isSearching, editing: $editing)
                        }
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(FridgeTheme.wall.ignoresSafeArea())
        // 스크롤한 내용이 시계·배터리 밑으로 비치지 않게 가려요.
        .overlay(alignment: .top) {
            Color.clear
                .frame(height: 0)
                .background(FridgeTheme.wall.opacity(0.96).ignoresSafeArea(edges: .top))
        }
        // 선반 그림은 칸 크기가 정해져 있어서 아주 큰 글자에서는 더 키우지 않아요.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .animation(.snappy, value: location)
    }

    private var emptyState: some View {
        Group {
            if model.storedItems.isEmpty {
                ContentUnavailableView {
                    Label("냉장고가 비어 있어요", systemImage: "refrigerator")
                } description: {
                    Text("식품을 넣어 두면 소비기한이 다가올 때 알려드려요.")
                }
            } else if isSearching {
                ContentUnavailableView.search(text: query)
            } else {
                ContentUnavailableView("\(location.compartmentTitle)이 비어 있어요", systemImage: location.symbol)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 380)
    }
}

// MARK: - 문

struct FridgeDoor: View {
    @Binding var location: StorageLocation
    @Binding var showsHistory: Bool
    @Binding var showsSettings: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                circleButton("clock.arrow.circlepath", "기록") { showsHistory = true }
                Spacer()
                circleButton("gearshape", "설정") { showsSettings = true }
            }
            Text("냉장고 지킴이")
                .font(.system(.largeTitle, weight: .heavy))
                .accessibilityAddTraits(.isHeader)
            MagnetNotes(location: $location)
                .padding(.top, 6)
                .padding(.trailing, 18)
        }
        .padding(16)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 26, bottomLeadingRadius: 18, bottomTrailingRadius: 18, topTrailingRadius: 26)
                .fill(LinearGradient(colors: FridgeTheme.door, startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: FridgeTheme.shadow.opacity(0.15), radius: 5, y: 2)
        }
        .overlay(alignment: .topTrailing) {
            Capsule()
                .fill(LinearGradient(colors: FridgeTheme.handle, startPoint: .leading, endPoint: .trailing))
                .frame(width: 8, height: 86)
                .padding(.top, 66)
                .padding(.trailing, 10)
                .accessibilityHidden(true)
        }
    }

    private func circleButton(_ symbol: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(width: 40, height: 40)
                .background(FridgeTheme.chip, in: Circle())
                .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
        }
        .tint(.primary)
        .accessibilityLabel(title)
    }
}

/// 문에 붙인 메모 자석 요약. 누르면 그 식품이 있는 칸을 열어요.
struct MagnetNotes: View {
    @Environment(AppViewModel.self) private var model
    @Binding var location: StorageLocation

    var body: some View {
        HStack(spacing: 10) {
            note("보관 중", model.storedItems.count, FridgeTheme.storedMagnet, angle: -2)
                .accessibilityElement(children: .combine)
            jump(to: [.today, .soon]) {
                note("곧 끝나요", model.count(.today) + model.count(.soon), FridgeTheme.soonMagnet, angle: 1.5)
            }
            jump(to: [.expired]) {
                note("지났어요", model.count(.expired), FridgeTheme.expiredMagnet, angle: -1)
            }
        }
    }

    private func jump<Content: View>(to statuses: Set<ExpiryStatus>, @ViewBuilder label: () -> Content) -> some View {
        let target = model.location(of: statuses)
        return Button {
            if let target { location = target }
        } label: {
            label()
        }
        .buttonStyle(.plain)
        .disabled(target == nil)
        .accessibilityElement(children: .combine)
        .accessibilityHint(target.map { "\($0.compartmentTitle)을 열어요" } ?? "")
    }

    private func note(_ title: String, _ count: Int, _ style: MagnetStyle, angle: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.primary.opacity(0.7))
            Text(verbatim: "\(count)")
                .font(.title2.weight(.heavy).monospacedDigit())
                .foregroundStyle(count == 0 ? Color.primary.opacity(0.35) : style.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(style.paper)
        .overlay(alignment: .top) {
            Circle()
                .fill(style.pin)
                .frame(width: 14, height: 14)
                .shadow(color: .black.opacity(0.25), radius: 1, y: 2)
                .offset(y: -6)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.14), radius: 3, y: 3)
        .rotationEffect(.degrees(angle))
    }
}

// MARK: - 칸

struct CompartmentTabs: View {
    @Environment(AppViewModel.self) private var model
    @Binding var location: StorageLocation

    var body: some View {
        HStack(spacing: 6) {
            ForEach(StorageLocation.allCases) { place in
                let selected = place == location
                let count = model.storedItems.filter { $0.location == place }.count
                let urgent = model.hasUrgent(in: place)
                Button { location = place } label: {
                    HStack(spacing: 4) {
                        Image(systemName: place.symbol)
                        Text(place.compartmentTitle)
                            .fixedSize()
                        if count > 0 {
                            Text(verbatim: "\(count)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(selected ? Color.accentColor : Color.secondary)
                        }
                    }
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 4)
                    .foregroundStyle(selected ? Color.primary : Color.secondary)
                    .frame(maxWidth: .infinity, minHeight: 42)
                    .background(
                        selected ? place.theme.top : FridgeTheme.tab,
                        in: UnevenRoundedRectangle(topLeadingRadius: 12, topTrailingRadius: 12)
                    )
                    .overlay(alignment: .top) {
                        if selected {
                            Capsule()
                                .fill(place.theme.light)
                                .frame(height: 3)
                                .padding(.horizontal, 14)
                        }
                    }
                    // 다른 칸에 지났거나 오늘까지인 식품이 있으면 빨간 점으로 알려요.
                    .overlay(alignment: .topTrailing) {
                        if urgent {
                            Circle()
                                .fill(ExpiryStatus.expired.color)
                                .frame(width: 9, height: 9)
                                .padding(6)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityValue(urgent ? "급한 식품 있음" : "")
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier("tab.\(place.rawValue)")
            }
        }
    }
}

struct FridgeInterior<Content: View>: View {
    let theme: CompartmentTheme
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            content
        }
        .padding(.top, 20)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, minHeight: 460, alignment: .top)
        .background(alignment: .top) {
            ZStack(alignment: .top) {
                UnevenRoundedRectangle(bottomLeadingRadius: 22, bottomTrailingRadius: 22)
                    .fill(LinearGradient(colors: [theme.top, theme.bottom], startPoint: .top, endPoint: .bottom))
                    .shadow(color: FridgeTheme.shadow.opacity(0.12), radius: 4, y: 2)
                // 천장 조명
                UnevenRoundedRectangle(bottomLeadingRadius: 6, bottomTrailingRadius: 6)
                    .fill(theme.light)
                    .frame(height: 6)
                    .padding(.horizontal, 30)
                    .shadow(color: theme.light, radius: 12, y: 4)
            }
        }
    }
}

// MARK: - 선반

struct ShelfView: View {
    @Environment(AppViewModel.self) private var model
    let shelf: FridgeShelf
    let theme: CompartmentTheme
    var showsLocation = false
    @Binding var editing: EditorTarget?
    private static let perRow = 4

    var body: some View {
        switch shelf.kind {
        case .expired, .today:
            // 급한 칸은 숨기지 않고 줄을 바꿔 모두 보여 줘요.
            VStack(alignment: .leading, spacing: 4) {
                header.padding(.horizontal, 16)
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(row) { tile($0).frame(maxWidth: .infinity) }
                        ForEach(row.count..<Self.perRow, id: \.self) { _ in
                            Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                        }
                    }
                    .padding(.horizontal, 14)
                    ShelfBoard(theme: theme)
                }
            }
        case .soon, .fresh:
            VStack(alignment: .leading, spacing: 4) {
                header.padding(.horizontal, 16)
                scrollingRow
                ShelfBoard(theme: theme)
            }
        case .crisper:
            VStack(alignment: .leading, spacing: 2) {
                header.padding(.horizontal, 16)
                scrollingRow
            }
            .padding(.top, 14)
            .padding(.bottom, 8)
            .background(theme.crisper, in: RoundedRectangle(cornerRadius: 16))
            .overlay { RoundedRectangle(cornerRadius: 16).stroke(Color(light: .white.opacity(0.9), dark: .white.opacity(0.15)), lineWidth: 2) }
            .overlay(alignment: .top) {
                Capsule()
                    .fill(FridgeShelf.Kind.crisper.color.opacity(0.3))
                    .frame(width: 80, height: 6)
                    .padding(.top, 6)
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(shelf.kind.color)
                .frame(width: 8, height: 8)
            Text(shelf.kind.title)
                .font(.subheadline.weight(.bold))
            Text(verbatim: "\(shelf.entries.count)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// 한 화면에 4개 반이 보여서 옆에 더 있다는 걸 알 수 있어요.
    private var scrollingRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(shelf.entries) { entry in
                    tile(entry)
                        .containerRelativeFrame(.horizontal, count: 9, span: 2, spacing: 8)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 14, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
    }

    private var rows: [[FridgeSection.Entry]] {
        stride(from: 0, to: shelf.entries.count, by: Self.perRow).map {
            Array(shelf.entries[$0..<min($0 + Self.perRow, shelf.entries.count)])
        }
    }

    private func tile(_ entry: FridgeSection.Entry) -> some View {
        FoodTile(entry: entry, status: model.status(daysLeft: entry.daysLeft), showsLocation: showsLocation) {
            editing = .edit(entry.item)
        }
    }
}

struct ShelfBoard: View {
    let theme: CompartmentTheme

    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(LinearGradient(colors: theme.board, startPoint: .top, endPoint: .bottom))
            .frame(height: 10)
            .overlay(alignment: .bottom) {
                Rectangle().fill(theme.boardEdge).frame(height: 2)
            }
            .shadow(color: FridgeTheme.shadow.opacity(0.22), radius: 4, y: 4)
            .padding(.horizontal, 10)
            .accessibilityHidden(true)
    }
}

/// 선반 위 식품 하나. 누르면 수정, 길게 누르면 다 먹음/버림.
struct FoodTile: View {
    @Environment(AppViewModel.self) private var model
    let entry: FridgeSection.Entry
    let status: ExpiryStatus
    var showsLocation = false
    let onTap: () -> Void

    private var accessibilityText: String {
        let item = entry.item
        var parts = [item.name]
        if item.quantity > 1 { parts.append("\(item.quantity)개") }
        if showsLocation { parts.append(item.location.compartmentTitle) }
        parts += [Expiry.dDay(entry.daysLeft), Expiry.phrase(entry.daysLeft)]
        return parts.joined(separator: ", ")
    }

    var body: some View {
        let item = entry.item
        Button(action: onTap) {
            VStack(spacing: 2) {
                Text(verbatim: item.category.emoji)
                    .font(.system(size: 40))
                    .shadow(color: .black.opacity(0.18), radius: 1.5, y: 2)
                    .frame(height: 50)
                Text(verbatim: item.name)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                if showsLocation {
                    Label(item.location.compartmentTitle, systemImage: item.location.symbol)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.top, 14)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .topTrailing) {
                PriceTag(daysLeft: entry.daysLeft, status: status)
            }
            .overlay(alignment: .topLeading) {
                if item.quantity > 1 {
                    Text(verbatim: "×\(item.quantity)")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(FridgeTheme.chip, in: Capsule())
                        .padding(.top, 16)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button { model.consume(item) } label: {
                Label("다 먹음", systemImage: "checkmark")
            }
            Button(action: onTap) {
                Label("수정", systemImage: "pencil")
            }
            Button(role: .destructive) { model.discard(item) } label: {
                Label("버림", systemImage: "trash")
            }
        }
        .accessibilityLabel(Text(verbatim: accessibilityText))
        .accessibilityAction(named: "다 먹음") { model.consume(item) }
        .accessibilityAction(named: "버림") { model.discard(item) }
        .accessibilityIdentifier("food.\(item.name)")
    }
}

/// 식품에 붙인 D-day 가격표.
struct PriceTag: View {
    let daysLeft: Int
    let status: ExpiryStatus

    var body: some View {
        Text(verbatim: Expiry.dDay(daysLeft))
            .font(.caption2.weight(.heavy).monospacedDigit())
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(status.color, in: RoundedRectangle(cornerRadius: 7))
            .rotationEffect(.degrees(6))
            .shadow(color: .black.opacity(0.2), radius: 1, y: 1)
    }
}
