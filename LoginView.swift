import SwiftUI
import WebKit
import CryptoKit
import Security

/// One account, kept on this phone only. The password is stored salted and hashed in the Keychain.
final class Auth: ObservableObject {
    @Published var signedIn = UserDefaults.standard.bool(forKey: "remember")

    private struct Account: Codable { let user: String; let salt: Data; let hash: Data }
    private let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                        kSecAttrService as String: "nector.account"]

    private var account: Account? {
        var q = query
        q[kSecReturnData as String] = true
        var out: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return nil }
        return try? JSONDecoder().decode(Account.self, from: data)
    }

    private func hash(_ pass: String, _ salt: Data) -> Data {
        Data(SHA256.hash(data: salt + Data(pass.utf8)))
    }

    /// Returns "" on success, otherwise the message to show.
    func signUp(_ user: String, _ pass: String, remember: Bool) -> String {
        if account != nil { return "This phone already has an account. Sign in instead." }
        let salt = Data((0..<16).map { _ in UInt8.random(in: .min ... .max) })
        guard let data = try? JSONEncoder().encode(Account(user: user, salt: salt, hash: hash(pass, salt))) else {
            return "Could not create the account."
        }
        var q = query
        q[kSecValueData as String] = data
        guard SecItemAdd(q as CFDictionary, nil) == errSecSuccess else { return "Could not save the account." }
        return enter(remember)
    }

    func signIn(_ user: String, _ pass: String, remember: Bool) -> String {
        guard let a = account else { return "No account yet. Tap Sign Up." }
        guard a.user == user, a.hash == hash(pass, a.salt) else { return "Wrong username or password." }
        return enter(remember)
    }

    private func enter(_ remember: Bool) -> String {
        UserDefaults.standard.set(remember, forKey: "remember")
        signedIn = true
        return ""
    }

    func signOut() {
        UserDefaults.standard.set(false, forKey: "remember")
        signedIn = false
    }

    func deleteAccount() { SecItemDelete(query as CFDictionary) }
}

struct LoginView: UIViewRepresentable {
    let auth: Auth

    func makeCoordinator() -> Coordinator { Coordinator(auth: auth) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(BundleLoader(), forURLScheme: "nector")
        config.userContentController.addScriptMessageHandler(context.coordinator, contentWorld: .page, name: "auth")
        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.08, green: 0.09, blue: 0.09, alpha: 1)
        web.scrollView.keyboardDismissMode = .interactive
        web.load(URLRequest(url: URL(string: "nector://app/login.html")!))
        return web
    }
    func updateUIView(_ web: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandlerWithReply {
        let auth: Auth
        init(auth: Auth) { self.auth = auth }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage,
                                   replyHandler: @escaping (Any?, String?) -> Void) {
            guard let m = message.body as? [String: Any], let action = m["action"] as? String else {
                return replyHandler("Something went wrong.", nil)
            }
            if action == "forgot" {
                // No server, so the only recovery is to remove the account and sign up again.
                auth.deleteAccount()
                return replyHandler("Account removed. Tap Sign Up to make a new one.", nil)
            }
            let user = m["user"] as? String ?? ""
            let pass = m["pass"] as? String ?? ""
            let remember = m["remember"] as? Bool ?? false
            replyHandler(action == "signup" ? auth.signUp(user, pass, remember: remember)
                                            : auth.signIn(user, pass, remember: remember), nil)
        }
    }
}
