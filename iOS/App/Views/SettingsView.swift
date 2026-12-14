import SwiftUI
import LimitCore

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                SyncStatusRow(state: model.syncState, retry: model.retrySync)
            }
            Section {
                Toggle("Show on Lock Screen", isOn: $model.settings.showOnLockScreen)
                Toggle("Show my speed on the Lock Screen", isOn: $model.settings.showSpeedOnLockScreen)
                ToleranceStepper(settings: $model.settings)
            } header: {
                Text("While driving")
            } footer: {
                VStack(alignment: .leading, spacing: 8) {
                    Text("The Lock Screen shows the zone name. Your speed on this screen stays live.")
                    Text(ToleranceStepper.footnote)
                }
            }
            Section {
                Toggle("Chime when the limit drops", isOn: $model.settings.alertChime)
                Toggle("Buzz when the limit drops", isOn: $model.settings.alertHaptic)
            } header: {
                Text("Limit changes")
            } footer: {
                Text("Sounds once when the limit drops and you are over the new limit. Never for your speed alone. A buzz is only felt while Limit is open on screen.")
            }
            Section {
                Toggle("Suggest ending my drive", isOn: $model.settings.suggestEndingDrive)
            } footer: {
                Text("When you get out and walk off, Limit asks whether the drive is over. After 15 minutes without moving it ends the drive by itself, so location isn’t left on.")
            }
            Section {
                NavigationLink("About the data") { AboutView() }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
        }
    }
}
