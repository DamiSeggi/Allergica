import SwiftUI

/// Settings sheet: preferences, legal documents, app information and account deletion.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(NetworkMonitor.self) private var network
    @AppStorage(StorageKey.appearanceMode) private var appearance: AppearanceMode = .system
    @AppStorage(StorageKey.appLanguage) private var language: AppLanguage = .system
    @State private var isShowingRestartNotice = false

    var body: some View {
        NavigationStack {
            List {
                sessionSection
                preferencesSection
                legalSection
                aboutSection
                criticalSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.Palette.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: language) { _, newValue in
                newValue.persist()
                isShowingRestartNotice = true
            }
            .alert("Restart Allergica", isPresented: $isShowingRestartNotice) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Close and reopen the app to use the new language.")
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .offlineNotice()
    }

    // MARK: - Sections

    private var sessionSection: some View {
        Section("Session") {
            RowLabel("Guest session", systemImage: "person.crop.circle")
            Text("""
            You're using Allergica as a guest. Your allergies, favorites and history are linked to this session \
            and can't be restored on another device.
            """)
            .font(.footnote)
            .foregroundStyle(Theme.Palette.secondaryText)
        }
    }

    private var preferencesSection: some View {
        Section("Preferences") {
            Picker(selection: $appearance) {
                ForEach(AppearanceMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            } label: {
                RowLabel("Appearance", systemImage: "circle.lefthalf.filled")
            }

            Picker(selection: $language) {
                ForEach(AppLanguage.allCases) { option in
                    if let name = option.nativeName {
                        Text(verbatim: name).tag(option)
                    } else {
                        Text("System").tag(option)
                    }
                }
            } label: {
                RowLabel("Language", systemImage: "globe")
            }
        }
    }

    private var legalSection: some View {
        Section("Legal") {
            ForEach(LegalContent.documents) { document in
                NavigationLink {
                    LegalDocumentView(document: document)
                } label: {
                    RowLabel(verbatim: document.title, systemImage: document.systemImage)
                }
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            NavigationLink {
                LegalDocumentView(document: LegalContent.dataSources)
            } label: {
                RowLabel(verbatim: LegalContent.dataSources.title, systemImage: LegalContent.dataSources.systemImage)
            }
            LabeledContent {
                Text(versionText)
            } label: {
                RowLabel("Version", systemImage: "info.circle")
            }
        }
    }

    private var criticalSection: some View {
        Section("Account") {
            NavigationLink {
                DeleteAccountView()
            } label: {
                RowLabel("Delete account and data", systemImage: "trash")
            }
            .disabled(!network.isOnline)
        }
    }

    private var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

/// Icon and title of a settings row.
private struct RowLabel: View {
    private let title: Text
    private let systemImage: String

    init(_ title: LocalizedStringKey, systemImage: String) {
        self.title = Text(title)
        self.systemImage = systemImage
    }

    init(verbatim title: String, systemImage: String) {
        self.title = Text(verbatim: title)
        self.systemImage = systemImage
    }

    var body: some View {
        Label {
            title
        } icon: {
            Image(systemName: systemImage)
        }
        .foregroundStyle(Theme.Palette.navy)
    }
}

#Preview {
    SettingsView()
        .environment(NetworkMonitor())
}
