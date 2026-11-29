import SwiftUI

@main
struct CommerceApp: App {
    var body: some Scene {
        WindowGroup { CommerceScreen() }
    }
}

// Synthetic commerce state. No network, payment, or real credentials.
struct CommerceScreen: View {
    @State private var username = ""
    @State private var password = ""
    @State private var signedIn = false
    @State private var invalid = false
    @State private var quantity = 0
    @State private var ordered = false
    private enum Field: Hashable { case username, password }
    @FocusState private var editing: Field?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if signedIn {
                    Text("Catalog").font(.title).accessibilityIdentifier("catalog")
                    Text("Demo headphones").font(.headline)
                    Button("Add headphones") { quantity += 1; ordered = false }
                        .accessibilityIdentifier("add-item")
                    Text("Cart: \(quantity)").accessibilityIdentifier("cart-count")
                    Button("Remove item") { quantity = max(0, quantity - 1) }
                        .disabled(quantity == 0)
                        .accessibilityIdentifier("remove-item")
                    Button("Place demo order") { ordered = true; quantity = 0 }
                        .disabled(quantity == 0)
                        .accessibilityIdentifier("checkout")
                    if ordered {
                        Text("Demo order confirmed").accessibilityIdentifier("confirmation")
                    }
                    Button("Sign out") {
                        signedIn = false; quantity = 0; ordered = false
                        username = ""; password = ""; invalid = false
                    }
                    .accessibilityIdentifier("sign-out")
                } else {
                    Text("Commerce demo").font(.title).accessibilityIdentifier("login-title")
                    TextField("Username", text: $username)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("username")
                        .focused($editing, equals: .username)
                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("password")
                        .focused($editing, equals: .password)
                    Button("Sign in") {
                        editing = nil
                        signedIn = username == "demo" && password == "demo"
                        invalid = !signedIn
                    }
                    .accessibilityIdentifier("sign-in")
                    if invalid {
                        Text("Invalid demo credentials").foregroundStyle(.red)
                            .accessibilityIdentifier("login-error")
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}
