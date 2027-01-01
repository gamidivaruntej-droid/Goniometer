import SwiftUI
import CryptoKit

final class AppViewModel: ObservableObject {
    @Published var accounts: [String: Account] = [:] { didSet { save() } }
    @Published var email: String? { didSet { UserDefaults.standard.set(email, forKey: "email") } }
    @AppStorage("dark") var darkMode = true

    var account: Account? { email.flatMap { accounts[$0] } }
    var sessions: [Session] { account?.sessions ?? [] }

    init() {
        if let d = UserDefaults.standard.data(forKey: "accounts"),
           let a = try? JSONDecoder().decode([String: Account].self, from: d) { accounts = a }
        email = UserDefaults.standard.string(forKey: "email")
        for (key, a) in accounts {   // move old hashes out of UserDefaults
            if let old = a.passwordHash, Keychain.set(":" + old, for: key) { accounts[key]?.passwordHash = nil }
        }
        save()
    }
    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(accounts), forKey: "accounts")
    }
    // Local demo sign-in only. Use a real auth service before release.
    private func hash(_ s: String) -> String {
        SHA256.hash(data: Data(s.utf8)).map { String(format: "%02x", $0) }.joined()
    }
    func signUp(name: String, email e: String, password: String) -> String? {
        let key = e.lowercased()
        guard !name.isEmpty, key.contains("@"), password.count >= 4 else {
            return "Enter a name, a valid email and 4+ password characters."
        }
        guard accounts[key] == nil else { return "That email already has an account." }
        let salt = UUID().uuidString
        guard Keychain.set(salt + ":" + hash(salt + password), for: key) else { return "Couldn’t save your password securely." }
        accounts[key] = Account(name: name, email: key)
        email = key
        return nil
    }
    func signIn(email e: String, password: String) -> String? {
        let key = e.lowercased()
        let parts = Keychain.get(key)?.split(separator: ":", omittingEmptySubsequences: false).map(String.init) ?? []
        guard accounts[key] != nil, parts.count == 2, hash(parts[0] + password) == parts[1] else { return "Email or password doesn’t match." }
        email = key
        return nil
    }
    func signOut() { email = nil }
    func add(_ s: Session) { if let e = email { accounts[e]?.sessions.append(s) } }
    func delete(_ id: UUID) { if let e = email { accounts[e]?.sessions.removeAll { $0.id == id } } }
    func clear() { if let e = email { accounts[e]?.sessions = [] } }
    func rename(_ n: String) { if let e = email, !n.isEmpty { accounts[e]?.name = n } }
}
