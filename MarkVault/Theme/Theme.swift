struct Theme: Codable {
    var id: String
    var name: String

    var background: String
    var text: String
    var heading: String
    var link: String
    var codeBg: String
    var codeText: String
    var blockquote: String
    var border: String

    var fontBody: String
    var fontMono: String
    var fontSize: Int
    var lineHeight: Double
    var maxWidth: Int

    static let light = Theme(
        id: "light", name: "Light",
        background: "#ffffff", text: "#1a1a1a", heading: "#111111",
        link: "#0066cc", codeBg: "#f5f5f5", codeText: "#d63384",
        blockquote: "#888888", border: "#e0e0e0",
        fontBody: "-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif",
        fontMono: "'SF Mono', Menlo, monospace",
        fontSize: 16, lineHeight: 1.7, maxWidth: 740
    )

    static let dark = Theme(
        id: "dark", name: "Dark",
        background: "#1c1c1e", text: "#e5e5e7", heading: "#ffffff",
        link: "#4da3ff", codeBg: "#2c2c2e", codeText: "#ff6b9d",
        blockquote: "#8e8e93", border: "#38383a",
        fontBody: "-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif",
        fontMono: "'SF Mono', Menlo, monospace",
        fontSize: 16, lineHeight: 1.7, maxWidth: 740
    )

    static let solarized = Theme(
        id: "solarized", name: "Solarized",
        background: "#fdf6e3", text: "#657b83", heading: "#586e75",
        link: "#268bd2", codeBg: "#eee8d5", codeText: "#d33682",
        blockquote: "#93a1a1", border: "#ddd6c1",
        fontBody: "Georgia, 'Times New Roman', serif",
        fontMono: "'SF Mono', Menlo, monospace",
        fontSize: 16, lineHeight: 1.75, maxWidth: 700
    )

    static let all: [Theme] = [.light, .dark, .solarized]
}
