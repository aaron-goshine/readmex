import AppKit
import WebKit

class MainWindowController: NSWindowController {

    var webView: WKWebView!
    private var currentURL: URL?

    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 900, height: 700),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "MarkVault"
        window.center()
        self.init(window: window)
        setupWebView()
    }

    private func setupWebView() {
        guard let contentView = window?.contentView else { return }
        let config = WKWebViewConfiguration()
        webView = WKWebView(frame: contentView.bounds, configuration: config)
        webView.autoresizingMask = [.width, .height]
        contentView.addSubview(webView)
    }

    func load(url: URL) {
        currentURL = url
        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return }
        let theme = ThemeManager.shared.activeTheme
        let html = MarkdownRenderer.render(markdown: content, theme: theme)
        webView.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
        window?.title = url.lastPathComponent
    }

    func reload() {
        guard let url = currentURL else { return }
        load(url: url)
    }
}
