import SwiftUI

struct PasswordManagementView: View {
    @Environment(AppState.self) private var appState
    @Binding var isPresented: Bool
    @State private var newPassword = ""
    @State private var revealedPasswords: Set<Int> = []

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                    Text("Back")
                        .font(.system(size: 13))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.tint)

                Spacer()

                Text("Passwords")
                    .font(.system(size: 15, weight: .semibold))

                Spacer()

                // Invisible spacer to balance the back button
                Text("Back")
                    .font(.system(size: 13))
                    .hidden()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)

            Divider()
                .padding(.horizontal, 16)

            // Add password field
            HStack(spacing: 8) {
                SecureField("Add a password...", text: $newPassword)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { addPassword() }
                Button {
                    addPassword()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(newPassword.isEmpty ? Color.secondary.opacity(0.4) : Color.accentColor)
                }
                .buttonStyle(.plain)
                .disabled(newPassword.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()
                .padding(.horizontal, 16)

            // Password list
            if appState.passwords.isEmpty {
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: "key")
                        .font(.system(size: 24))
                        .foregroundStyle(.quaternary)
                    Text("No passwords stored")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(appState.passwords.enumerated()), id: \.offset) { index, password in
                            VStack(spacing: 0) {
                                HStack(spacing: 10) {
                                    Group {
                                        if revealedPasswords.contains(index) {
                                            Text(password)
                                                .monospaced()
                                        } else {
                                            Text(String(repeating: "\u{2022}", count: min(password.count, 16)))
                                        }
                                    }
                                    .font(.system(size: 13))
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                    Button {
                                        withAnimation(.easeInOut(duration: 0.15)) {
                                            if revealedPasswords.contains(index) {
                                                revealedPasswords.remove(index)
                                            } else {
                                                revealedPasswords.insert(index)
                                            }
                                        }
                                    } label: {
                                        Image(systemName: revealedPasswords.contains(index) ? "eye.slash" : "eye")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                            .frame(width: 24, height: 24)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            revealedPasswords.remove(index)
                                            appState.removePassword(at: IndexSet(integer: index))
                                        }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: 14))
                                            .foregroundStyle(.red.opacity(0.8))
                                            .frame(width: 24, height: 24)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)

                                if index < appState.passwords.count - 1 {
                                    Divider()
                                        .padding(.leading, 16)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func addPassword() {
        guard !newPassword.isEmpty else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            appState.addPassword(newPassword)
        }
        newPassword = ""
    }
}
