import SwiftUI

extension View {
    /// 저장 실패 알림. 시트가 떠 있으면 시트 쪽에서 보여주도록 `isActive`로 끌 수 있어요.
    func storageErrorAlert(isActive: Bool = true) -> some View {
        modifier(StorageErrorAlert(isActive: isActive))
    }
}

private struct StorageErrorAlert: ViewModifier {
    @Environment(AppViewModel.self) private var model
    let isActive: Bool

    func body(content: Content) -> some View {
        content.alert(
            "문제가 생겼어요",
            isPresented: Binding(
                get: { isActive && model.errorMessage != nil },
                set: { if !$0 { model.errorMessage = nil } }
            )
        ) {
            Button("확인", role: .cancel) {}
        } message: {
            Text(model.errorMessage ?? "")
        }
    }
}

/// 저장소를 열 수 없을 때 보여주는 화면. 임시 저장소로 바꾸지 않아 입력한 식품이 몰래 사라지지 않아요.
public struct StorageUnavailableView: View {
    public init() {}

    public var body: some View {
        ContentUnavailableView {
            Label("냉장고를 열 수 없어요", systemImage: "exclamationmark.triangle")
        } description: {
            Text("식품 저장소를 불러오지 못했어요. 저장된 식품은 지우지 않았어요.\n기기 저장 공간을 확인하고 앱을 완전히 닫았다가 다시 열어 주세요.")
        }
    }
}
