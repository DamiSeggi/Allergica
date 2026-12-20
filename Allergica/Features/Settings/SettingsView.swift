import SwiftUI

/// Settings sheet: preferences, legal documents, app information and account deletion.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                sessionSection
                legalSection
                aboutSection
                criticalSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.Palette.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Sections

    private var sessionSection: some View {
        Section("Session") {
            RowLabel(title: "Guest session", systemImage: "person.crop.circle")
            Text("You're using Allergica as a guest. Your allergies and history are linked to this session "
                + "and can't be restored on another device.")
                .font(.footnote)
                .foregroundStyle(Theme.Palette.secondaryText)
        }
    }

    private var legalSection: some View {
        Section("Legal") {
            ForEach(LegalContent.documents) { document in
                NavigationLink {
                    LegalDocumentView(document: document)
                } label: {
                    RowLabel(title: document.title, systemImage: document.systemImage)
                }
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            NavigationLink {
                LegalDocumentView(document: LegalContent.dataSources)
            } label: {
                RowLabel(title: LegalContent.dataSources.title, systemImage: LegalContent.dataSources.systemImage)
            }
            LabeledContent {
                Text(versionText)
            } label: {
                RowLabel(title: "Version", systemImage: "info.circle")
            }
        }
        .listSectionSpacing(.custom(Theme.Spacing.xl + Theme.Spacing.md))
    }

    private var criticalSection: some View {
        Section("Critical") {
            NavigationLink {
                DeleteAccountView()
            } label: {
                RowLabel(title: "Delete account and data", systemImage: "trash")
            }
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
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .foregroundStyle(Theme.Palette.navy)
    }
}

#Preview {
    SettingsView()
}
