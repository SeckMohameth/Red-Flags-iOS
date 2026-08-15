import SwiftUI
import UserNotifications
import UIKit

struct ReminderSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    @AppStorage(ReminderPreferences.enabledKey) private var isEnabled = false
    @AppStorage(ReminderPreferences.weekdayKey) private var weekday = ReminderPreferences.defaultWeekday
    @AppStorage(ReminderPreferences.hourKey) private var hour = ReminderPreferences.defaultHour
    @AppStorage(ReminderPreferences.minuteKey) private var minute = ReminderPreferences.defaultMinute

    @State private var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @State private var isWorking = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("A gentle weekly check-in", systemImage: "bell.badge.fill")
                            .font(.headline)
                            .foregroundStyle(.purple)
                        Text("Choose one time to revisit your notes. Notifications never include names or flag details.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }

                Section {
                    Toggle("Remind Me", isOn: reminderToggle)
                        .disabled(isWorking)

                    WeekdayPicker(selection: $weekday)
                    .disabled(!isEnabled)

                    DatePicker(
                        "Time",
                        selection: reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                    .disabled(!isEnabled)
                } header: {
                    Text("Weekly Reminder")
                } footer: {
                    Text("Red Flags schedules one repeating reminder on this device. You can turn it off anytime.")
                }

                if authorizationStatus == .denied {
                    Section {
                        Button("Open Notification Settings") {
                            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                            UIApplication.shared.open(url)
                        }
                    } footer: {
                        Text("Notifications are currently disabled for Red Flags in iOS Settings.")
                    }
                }
            }
            .navigationTitle("Weekly Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task { await refreshAuthorizationStatus() }
            .onChange(of: weekday) { _, _ in scheduleIfEnabled() }
            .onChange(of: scenePhase, handleScenePhaseChange)
            .alert("Reminder Unavailable", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Please try again.")
            }
        }
        .tint(.purple)
    }

    private var reminderToggle: Binding<Bool> {
        Binding(
            get: { isEnabled },
            set: { shouldEnable in
                if shouldEnable {
                    enableReminder()
                } else {
                    isEnabled = false
                    NotificationCoordinator.cancelWeekly()
                }
            }
        )
    }

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                components.hour = hour
                components.minute = minute
                return Calendar.current.date(from: components) ?? Date()
            },
            set: { date in
                let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                hour = components.hour ?? ReminderPreferences.defaultHour
                minute = components.minute ?? ReminderPreferences.defaultMinute
                scheduleIfEnabled()
            }
        )
    }

    private func enableReminder() {
        isWorking = true
        Task {
            do {
                var status = await NotificationCoordinator.authorizationStatus()
                if status == .notDetermined {
                    _ = try await NotificationCoordinator.requestAuthorization()
                    status = await NotificationCoordinator.authorizationStatus()
                }

                guard status == .authorized || status == .provisional else {
                    await MainActor.run {
                        authorizationStatus = status
                        isEnabled = false
                        isWorking = false
                    }
                    return
                }

                try await NotificationCoordinator.scheduleWeekly(
                    weekday: weekday,
                    hour: hour,
                    minute: minute
                )
                await MainActor.run {
                    authorizationStatus = status
                    isEnabled = true
                    isWorking = false
                }
            } catch {
                await MainActor.run {
                    isEnabled = false
                    isWorking = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func scheduleIfEnabled() {
        guard isEnabled else { return }
        Task {
            do {
                try await NotificationCoordinator.scheduleWeekly(
                    weekday: weekday,
                    hour: hour,
                    minute: minute
                )
            } catch {
                await MainActor.run { errorMessage = error.localizedDescription }
            }
        }
    }

    private func refreshAuthorizationStatus() async {
        let status = await NotificationCoordinator.authorizationStatus()
        await MainActor.run {
            authorizationStatus = status
            if status == .denied {
                isEnabled = false
                NotificationCoordinator.cancelWeekly()
            }
        }
    }

    private func handleScenePhaseChange(_ oldPhase: ScenePhase, _ newPhase: ScenePhase) {
        guard newPhase == ScenePhase.active else { return }
        Task { await refreshAuthorizationStatus() }
    }

}

private struct WeekdayPicker: View {
    @Binding var selection: Int

    var body: some View {
        Picker("Day", selection: $selection) {
            Text("Sunday").tag(1)
            Text("Monday").tag(2)
            Text("Tuesday").tag(3)
            Text("Wednesday").tag(4)
            Text("Thursday").tag(5)
            Text("Friday").tag(6)
            Text("Saturday").tag(7)
        }
    }
}
