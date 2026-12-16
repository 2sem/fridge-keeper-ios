import Domain
import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(AppViewModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section {
                    Toggle("소비기한 알림", isOn: Binding(
                        get: { model.settings.isEnabled },
                        set: { enabled in Task { await model.setRemindersEnabled(enabled) } }
                    ))
                    .disabled(!model.canSchedule)
                } footer: {
                    if model.remindersDenied {
                        Button("알림이 꺼져 있어요. 설정 앱에서 허용해 주세요.") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .font(.footnote)
                    } else {
                        Text("같은 날 알릴 식품은 알림 하나로 묶어서 보내요.")
                    }
                }

                if model.settings.isEnabled {
                    Section("알림 시점") {
                        ForEach(ReminderSettings.availableDaysBefore, id: \.self) { days in
                            Toggle(ReminderSettings.label(daysBefore: days), isOn: Binding(
                                get: { model.settings.daysBefore.contains(days) },
                                set: { on in
                                    if on { model.settings.daysBefore.insert(days) } else { model.settings.daysBefore.remove(days) }
                                }
                            ))
                        }
                    }
                    Section {
                        DatePicker("알림 시각", selection: timeBinding, displayedComponents: .hourAndMinute)
                    }
                }

                Section {
                    Stepper(value: $model.settings.soonDays, in: 1...7) {
                        Text(verbatim: "\(model.settings.soonDays)일 이내면 '곧 끝나요'")
                    }
                } header: {
                    Text("목록")
                }

                Section {
                    LabeledContent("버전", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-")
                } header: {
                    Text("앱 정보")
                } footer: {
                    Text("식품 정보는 이 기기에만 저장되고 어디에도 보내지 않아요.")
                }
            }
            .navigationTitle("설정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("닫기") { dismiss() }
                }
            }
        }
    }

    private var timeBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(bySettingHour: model.settings.hour, minute: model.settings.minute, second: 0, of: model.now) ?? model.now
            },
            set: { date in
                let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                model.settings.hour = components.hour ?? 9
                model.settings.minute = components.minute ?? 0
            }
        )
    }
}
