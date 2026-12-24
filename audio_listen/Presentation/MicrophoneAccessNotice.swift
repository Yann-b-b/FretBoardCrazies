import SwiftUI

struct MicrophoneAccessNotice: View {
    var body: some View {
        HStack(spacing: Spacing.medium) {
            Image(systemName: "mic.slash.fill")
                .font(Typeface.screenTitle)
                .foregroundStyle(Palette.accent)
            Text(MicrophonePermissionCopy.denied)
                .font(Typeface.body)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
            Button("Open Settings", action: openSystemSettings)
                .buttonStyle(.sticker)
        }
        .padding(Spacing.medium)
        .paperPanel()
    }

    private func openSystemSettings() {
        #if os(iOS)
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
        #else
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") else { return }
        NSWorkspace.shared.open(url)
        #endif
    }
}
