enum Theme {
    static let css = """
    :root {
      --bg: #ffffff; --fg: #1f2328; --muted: #59636e; --border: #d1d9e0; --subtle: #f6f8fa;
      --link: #0969da; --accent: #0969da; --gutter-fg: #8c959f;
      --c-comment: #6e7781; --c-string: #0a3069; --c-number: #0550ae; --c-keyword: #cf222e;
      --c-key: #116329; --c-section: #8250df; --c-literal: #0550ae; --c-tag: #116329; --c-attr: #953800;
      --c-func: #8250df; --c-punct: #6e7781; --c-anchor: #953800;
    }
    @media (prefers-color-scheme: dark) {
      :root {
        --bg: #0d1117; --fg: #e6edf3; --muted: #9198a1; --border: #3d444d; --subtle: #151b23;
        --link: #4493f8; --accent: #4493f8; --gutter-fg: #656c76;
        --c-comment: #8b949e; --c-string: #a5d6ff; --c-number: #79c0ff; --c-keyword: #ff7b72;
        --c-key: #7ee787; --c-section: #d2a8ff; --c-literal: #79c0ff; --c-tag: #7ee787; --c-attr: #ffa657;
        --c-func: #d2a8ff; --c-punct: #8b949e; --c-anchor: #ffa657;
      }
    }
    * { box-sizing: border-box; }
    html, body { margin: 0; padding: 0; background: var(--bg); color: var(--fg); }
    body {
      font: 15px/1.6 -apple-system, BlinkMacSystemFont, "Helvetica Neue", "PingFang TC", "PingFang SC", sans-serif;
      -webkit-font-smoothing: antialiased;
    }
    code, pre, kbd, samp { font-family: ui-monospace, "SF Mono", Menlo, Monaco, monospace; }

    /* ---------- Markdown ---------- */
    .markdown-body { max-width: 900px; margin: 0 auto; padding: 32px 40px 64px; word-wrap: break-word; }
    .markdown-body > *:first-child { margin-top: 0 !important; }
    .markdown-body h1, .markdown-body h2, .markdown-body h3,
    .markdown-body h4, .markdown-body h5, .markdown-body h6 { margin: 24px 0 16px; font-weight: 600; line-height: 1.25; }
    .markdown-body h1 { font-size: 2em; padding-bottom: .3em; border-bottom: 1px solid var(--border); }
    .markdown-body h2 { font-size: 1.5em; padding-bottom: .3em; border-bottom: 1px solid var(--border); }
    .markdown-body h3 { font-size: 1.25em; }
    .markdown-body h4 { font-size: 1em; }
    .markdown-body h5 { font-size: .875em; }
    .markdown-body h6 { font-size: .85em; color: var(--muted); }
    .markdown-body p, .markdown-body blockquote, .markdown-body ul, .markdown-body ol,
    .markdown-body dl, .markdown-body table, .markdown-body pre, .markdown-body details { margin: 0 0 16px; }
    .markdown-body a { color: var(--link); text-decoration: none; }
    .markdown-body a:hover { text-decoration: underline; }
    .markdown-body ul, .markdown-body ol { padding-left: 2em; }
    .markdown-body li + li { margin-top: .25em; }
    .markdown-body li > p { margin-top: 16px; }
    .markdown-body ul.contains-task-list { list-style: none; padding-left: 1.2em; }
    .markdown-body li:has(> input[type=checkbox]) { list-style: none; }
    .markdown-body li > input[type=checkbox] { margin: 0 .4em .2em -1.4em; vertical-align: middle; }
    .markdown-body .task-list-item input { margin: 0 .4em .2em -1.2em; vertical-align: middle; }
    .markdown-body blockquote { padding: 0 1em; color: var(--muted); border-left: .25em solid var(--border); }
    .markdown-body hr { height: .25em; margin: 24px 0; padding: 0; background: var(--border); border: 0; }
    .markdown-body img { max-width: 100%; background: transparent; }
    .markdown-body code {
      padding: .2em .4em; font-size: 85%; white-space: break-spaces;
      background: color-mix(in srgb, var(--muted) 18%, transparent); border-radius: 6px;
    }
    .markdown-body pre {
      padding: 16px; overflow: auto; font-size: 85%; line-height: 1.45;
      background: var(--subtle); border-radius: 6px; border: 1px solid var(--border);
    }
    .markdown-body pre code { padding: 0; font-size: 100%; background: transparent; white-space: pre; border-radius: 0; }
    .markdown-body table { border-spacing: 0; border-collapse: collapse; display: block; width: max-content; max-width: 100%; overflow: auto; }
    .markdown-body th { font-weight: 600; }
    .markdown-body th, .markdown-body td { padding: 6px 13px; border: 1px solid var(--border); }
    .markdown-body tr:nth-child(2n) { background: var(--subtle); }
    .markdown-body kbd {
      display: inline-block; padding: 3px 5px; font-size: 11px; line-height: 10px; vertical-align: middle;
      background: var(--subtle); border: 1px solid var(--border); border-radius: 6px; box-shadow: inset 0 -1px 0 var(--border);
    }
    .markdown-body del { color: var(--muted); }
    .markdown-body .footnotes { font-size: 12px; color: var(--muted); border-top: 1px solid var(--border); margin-top: 32px; }
    .markdown-body details summary { cursor: pointer; }
    .markdown-body pre.mermaid { background: transparent; border: 0; padding: 0; text-align: center; white-space: pre; }
    .markdown-body pre.mermaid:not([data-processed]) { text-align: left; padding: 16px; background: var(--subtle); border: 1px solid var(--border); }
    .markdown-body .math-display { display: block; margin: 0 0 16px; overflow-x: auto; overflow-y: hidden; text-align: center; }
    .markdown-body .math-display:not(.katex-rendered), .markdown-body .math-inline:not(.katex-rendered) { font-family: ui-monospace, "SF Mono", Menlo, monospace; font-size: 85%; }

    .markdown-alert { padding: 8px 16px; margin: 0 0 16px; border-left: .25em solid var(--alert); }
    .markdown-alert > :last-child { margin-bottom: 0; }
    .markdown-alert-title { display: flex; align-items: center; gap: 8px; font-weight: 500; color: var(--alert); margin-bottom: 4px !important; }
    .markdown-alert-title svg { flex: none; }
    .markdown-alert-note      { --alert: #0969da; }
    .markdown-alert-tip       { --alert: #1a7f37; }
    .markdown-alert-important { --alert: #8250df; }
    .markdown-alert-warning   { --alert: #9a6700; }
    .markdown-alert-caution   { --alert: #d1242f; }
    @media (prefers-color-scheme: dark) {
      .markdown-alert-note      { --alert: #4493f8; }
      .markdown-alert-tip       { --alert: #3fb950; }
      .markdown-alert-important { --alert: #ab7df8; }
      .markdown-alert-warning   { --alert: #d29922; }
      .markdown-alert-caution   { --alert: #f85149; }
    }
    .front-matter { border: 1px solid var(--border); border-radius: 6px; padding: 8px 12px; background: var(--subtle); }
    .front-matter summary { color: var(--muted); font-size: 12px; text-transform: uppercase; letter-spacing: .04em; }
    .front-matter pre { margin: 8px 0 0 !important; border: 0 !important; padding: 0 !important; }

    /* ---------- Source / plain text ---------- */
    .file-header {
      position: sticky; top: 0; z-index: 1;
      display: flex; gap: 12px; align-items: baseline; justify-content: space-between;
      padding: 8px 16px; font-size: 12px; background: var(--subtle); border-bottom: 1px solid var(--border);
    }
    .file-header .name { font-weight: 600; }
    .file-header .meta { color: var(--muted); white-space: nowrap; }
    .notice { margin: 12px 16px; padding: 8px 12px; font-size: 12px; border-radius: 6px;
              border: 1px solid #d4a72c; background: color-mix(in srgb, #d4a72c 15%, transparent); }
    pre.code { margin: 0; padding: 12px 0 24px; font-size: 12.5px; line-height: 1.55; counter-reset: line; }
    pre.code code { display: block; white-space: pre-wrap; word-break: break-word; }
    pre.code .line { display: block; padding: 0 16px 0 calc(var(--gutter) + 32px); text-indent: calc(-1 * (var(--gutter) + 16px)); min-height: 1.55em; }
    pre.code .line::before {
      counter-increment: line; content: counter(line);
      display: inline-block; width: var(--gutter); margin-right: 16px; text-align: right; text-indent: 0;
      color: var(--gutter-fg); -webkit-user-select: none; user-select: none;
    }
    pre.code .line:hover { background: var(--subtle); }

    /* ---------- Tokens ---------- */
    .hl .comment { color: var(--c-comment); font-style: italic; }
    .hl .string  { color: var(--c-string); }
    .hl .number  { color: var(--c-number); }
    .hl .keyword { color: var(--c-keyword); }
    .hl .key     { color: var(--c-key); }
    .hl .section { color: var(--c-section); font-weight: 600; }
    .hl .literal { color: var(--c-literal); }
    .hl .tag     { color: var(--c-tag); }
    .hl .attr    { color: var(--c-attr); }
    .hl .func    { color: var(--c-func); }
    .hl .punct   { color: var(--c-punct); }
    .hl .anchor  { color: var(--c-anchor); }
    """
}
