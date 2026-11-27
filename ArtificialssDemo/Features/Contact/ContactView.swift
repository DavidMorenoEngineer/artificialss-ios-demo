import ComposableArchitecture
import SwiftUI

/// "Request a demo / Contact the lab" sheet. Validation lives in `ContactFeature.State`;
/// the view only shows what the state says.
struct ContactView: View {
    @Bindable var store: StoreOf<ContactFeature>
    @FocusState private var focus: ContactFeature.State.Field?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Contact the lab").axLabelStyle()
                        Text(store.productName).font(.axDisplay(.title)).axDisplayTracking().foregroundStyle(AX.text)
                        Text("Tell us who you are and what you need. The lab answers every request personally.")
                            .font(.axBody()).foregroundStyle(AX.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Picker("Topic", selection: $store.topic) {
                        ForEach(ContactTopic.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("contact.topic")

                    field("Name", text: $store.name, error: store.state.error(for: .name), id: "contact.name")
                        .textContentType(.name)
                        .focused($focus, equals: .name)
                    field("Email", text: $store.email, error: store.state.error(for: .email), id: "contact.email")
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focus, equals: .email)
                    field("Organization (optional)", text: $store.organization, error: nil, id: "contact.organization")
                        .textContentType(.organizationName)
                        .focused($focus, equals: .organization)
                    messageField

                    if let error = store.sendError {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .font(.axBody(.footnote, weight: .medium)).foregroundStyle(AX.accent)
                            .accessibilityIdentifier("contact.sendError")
                    }

                    Button {
                        focus = nil
                        store.send(.submitTapped)
                    } label: {
                        HStack(spacing: 8) {
                            if store.isSending { ProgressView().tint(AX.primaryInk) }
                            Text(store.isSending ? "Sending…" : "Send request")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(store.isSending)
                    .accessibilityIdentifier("contact.submit")

                    Text("Demo only: nothing leaves the device. The request goes to a mocked client.")
                        .font(.axBody(.caption)).foregroundStyle(AX.dim)
                }
                .padding(20)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AX.bg)
            .navigationTitle("Request a demo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { store.send(.cancelTapped) }
                        .accessibilityIdentifier("contact.cancel")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focus = nil }
                        .accessibilityIdentifier("keyboard.done")
                }
            }
        }
        .tint(AX.primary)
        .presentationDetents([.large])
    }

    private func field(_ title: String, text: Binding<String>, error: String?, id: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.axBody(.footnote, weight: .semibold)).foregroundStyle(AX.textSoft)
            TextField("", text: text, prompt: Text(title).foregroundStyle(AX.dim))
                .font(.axBody(.body))
                .foregroundStyle(AX.text)
                .padding(.horizontal, 12).padding(.vertical, 11)
                .background(AX.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(error == nil ? AX.line : AX.accent, lineWidth: error == nil ? 1 : 1.5))
                .accessibilityIdentifier(id)
            if let error {
                Text(error).font(.axBody(.caption, weight: .medium)).foregroundStyle(AX.accent)
                    .accessibilityIdentifier("\(id).error")
            }
        }
    }

    private var messageField: some View {
        let error = store.state.error(for: .message)
        return VStack(alignment: .leading, spacing: 6) {
            Text("Message").font(.axBody(.footnote, weight: .semibold)).foregroundStyle(AX.textSoft)
            TextField("", text: $store.message,
                      prompt: Text("What would you like to see or build?").foregroundStyle(AX.dim),
                      axis: .vertical)
                .lineLimit(4...8)
                .font(.axBody(.body))
                .foregroundStyle(AX.text)
                .padding(.horizontal, 12).padding(.vertical, 11)
                .background(AX.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(error == nil ? AX.line : AX.accent, lineWidth: error == nil ? 1 : 1.5))
                .focused($focus, equals: .message)
                .accessibilityIdentifier("contact.message")
            if let error {
                Text(error).font(.axBody(.caption, weight: .medium)).foregroundStyle(AX.accent)
                    .accessibilityIdentifier("contact.message.error")
            }
        }
    }
}
