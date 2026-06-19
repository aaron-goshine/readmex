import Ink

struct MarkdownRenderer {
    static func render(markdown: String, theme: Theme) -> String {
        let parser = MarkdownParser()
        let body = parser.html(from: markdown)
        return HTMLTemplate.wrap(body: body, theme: theme)
    }
}
