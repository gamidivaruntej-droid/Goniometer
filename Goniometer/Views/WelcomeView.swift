import SwiftUI

struct WelcomeView: View {
    @State private var creating = false
    @State private var showForm = false

    var body: some View {
        GeometryReader { geo in
            let scale = min(0.82, geo.size.height * 0.36 / 250)
            ScrollView {
                VStack(spacing: 10) {
                    Image(systemName: "angle").font(.system(size: 44)).foregroundStyle(Theme.sand)
                    Text("Goniometer").font(.largeTitle)
                    Text("Measure · Improve · Progress").foregroundStyle(.secondary)
                    Spacer(minLength: 8)
                    BendingFigure().scaleEffect(scale)
                        .frame(width: 240 * scale, height: 250 * scale)
                    Spacer(minLength: 8)
                    Text("Track your flexibility with\nprecision and ease.")
                        .multilineTextAlignment(.center).foregroundStyle(.secondary)
                    Button("Sign In  →") { creating = false; showForm = true }
                        .buttonStyle(PillStyle())
                    Button("Create Account") { creating = true; showForm = true }.underline()
                }
                .padding(24)
                .frame(minHeight: geo.size.height)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .sheet(isPresented: $showForm) { AuthView(creating: creating) }
    }
}

struct AuthView: View {
    let creating: Bool
    @EnvironmentObject var app: AppViewModel
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?

    var body: some View {
        Form {
            if creating { TextField("Your name", text: $name) }
            TextField("Email", text: $email)
                .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
            SecureField("Password", text: $password)
            if let error { Text(error).foregroundStyle(.red) }
            Button(creating ? "Create Account" : "Sign In") {
                error = creating ? app.signUp(name: name, email: email, password: password)
                                 : app.signIn(email: email, password: password)
            }
        }
        .page()
    }
}

struct PillStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PillLabel(configuration: configuration)
    }
}

private struct PillLabel: View {
    let configuration: ButtonStyle.Configuration
    @Environment(\.isEnabled) private var enabled
    var body: some View {
        configuration.label.font(.headline).frame(maxWidth: .infinity).padding()
            .background(Theme.sand, in: Capsule()).foregroundStyle(Theme.background)
            .opacity(!enabled ? 0.4 : configuration.isPressed ? 0.7 : 1)
    }
}
