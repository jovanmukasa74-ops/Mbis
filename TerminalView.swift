import SwiftUI
import WebKit

/// The Trade tab: charts, orders, strategies and backtester, bundled in terminal.html.
struct TradeView: View {
    var body: some View {
        TerminalWebView().background(Color(.systemBackground))
    }
}

/// Serves the bundled pages from a fixed address so the account stays saved.
final class BundleLoader: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url,
              let file = Bundle.main.url(forResource: url.deletingPathExtension().lastPathComponent, withExtension: "html"),
              let data = try? Data(contentsOf: file) else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        task.didReceive(URLResponse(url: url, mimeType: "text/html", expectedContentLength: data.count, textEncodingName: "utf-8"))
        task.didReceive(data)
        task.didFinish()
    }
    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}

private struct TerminalWebView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(BundleLoader(), forURLScheme: "nector")
        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .systemBackground
        web.scrollView.keyboardDismissMode = .interactive
        web.load(URLRequest(url: URL(string: "nector://app/terminal.html")!))
        return web
    }
    func updateUIView(_ web: WKWebView, context: Context) {}
}
