struct HTMLTemplate {
    static func wrap(body: String, theme: Theme) -> String {
        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
          :root {
            --bg:          \(theme.background);
            --text:        \(theme.text);
            --heading:     \(theme.heading);
            --link:        \(theme.link);
            --code-bg:     \(theme.codeBg);
            --code-text:   \(theme.codeText);
            --blockquote:  \(theme.blockquote);
            --border:      \(theme.border);
            --font-body:   \(theme.fontBody);
            --font-mono:   \(theme.fontMono);
            --font-size:   \(theme.fontSize)px;
            --line-height: \(theme.lineHeight);
            --max-width:   \(theme.maxWidth)px;
          }

          * { box-sizing: border-box; margin: 0; padding: 0; }

          body {
            background: var(--bg);
            color: var(--text);
            font-family: var(--font-body);
            font-size: var(--font-size);
            line-height: var(--line-height);
            padding: 48px 24px;
          }

          .content { max-width: var(--max-width); margin: 0 auto; }

          h1, h2, h3, h4, h5, h6 { color: var(--heading); margin: 1.5em 0 0.5em; }
          h1 { font-size: 2em; } h2 { font-size: 1.5em; } h3 { font-size: 1.25em; }

          p  { margin: 0.75em 0; }
          a  { color: var(--link); }

          code {
            background: var(--code-bg);
            color: var(--code-text);
            font-family: var(--font-mono);
            padding: 0.15em 0.4em;
            border-radius: 4px;
            font-size: 0.9em;
          }

          pre {
            background: var(--code-bg);
            border-radius: 8px;
            padding: 1em 1.25em;
            overflow-x: auto;
            margin: 1em 0;
          }
          pre code { background: none; padding: 0; }

          blockquote {
            border-left: 4px solid var(--blockquote);
            padding-left: 1em;
            color: var(--blockquote);
            margin: 1em 0;
          }

          table { border-collapse: collapse; width: 100%; margin: 1em 0; }
          th, td { border: 1px solid var(--border); padding: 0.5em 0.75em; text-align: left; }
          th { background: var(--code-bg); }

          hr { border: none; border-top: 1px solid var(--border); margin: 2em 0; }

          img { max-width: 100%; border-radius: 6px; }
        </style>
        </head>
        <body>
          <div class="content">
            \(body)
          </div>
        </body>
        </html>
        """
    }
}
