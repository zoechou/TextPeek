---
title: 範例文件
tags: [demo, markdown]
draft: false
---

# TextPeek 範例

這是 **粗體**、*斜體*、~~刪除線~~ 與 `inline code`。網址自動連結：https://github.com

## 表格

| 格式 | 渲染 | 高亮 |
|------|:----:|-----:|
| Markdown | ✅ | — |
| YAML | — | ✅ |

## 待辦

- [x] Markdown render
- [ ] 更多語言

> 引用文字

```yaml
server:
  port: 8080   # comment
  hosts: ["a", 'b']
```

```python
def hello(name: str) -> None:
    print(f"hi {name}")  # greet
```

腳註[^1]

[^1]: 這是腳註。

<details><summary>展開</summary>隱藏內容</details>

## Mermaid

```mermaid
flowchart LR
    A[Finder] -->|Space| B(Quick Look)
    B --> C{TextPeek}
    C -->|.md| D[Markdown + Mermaid]
    C -->|.yaml / .toml| E[Highlighted source]
```

```mermaid
sequenceDiagram
    Finder->>TextPeek: preparePreviewOfFile
    TextPeek-->>Finder: HTML
```

## Math

Inline: $E = mc^2$, $a_1 * b_2 + \{x\}$, and prices stay text: $5 and $10.

$$
\int_0^\infty e^{-x^2}\,dx = \frac{\sqrt{\pi}}{2}
$$

```math
\begin{pmatrix} a & b \\ c & d \end{pmatrix}
```

Code is left alone: `$not_math$`

## Alerts

> [!NOTE]
> Useful information that users should know.

> [!TIP]
> Helpful advice for doing things better.

> [!IMPORTANT]
> Key information users need to know.

> [!WARNING]
> Urgent info that needs immediate attention.

> [!CAUTION]
> Advises about risks or negative outcomes.

> Regular quote, not an alert.
