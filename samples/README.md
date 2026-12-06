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
