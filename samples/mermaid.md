# Mermaid diagram gallery

Every diagram type supported by the bundled Mermaid 11.17.2.

## flowchart

```mermaid
flowchart LR
  A-->B{ok?}
  B-->|yes|C
  B-->|no|A
```

## sequence

```mermaid
sequenceDiagram
  Alice->>Bob: hi
  Bob-->>Alice: hello
```

## state

```mermaid
stateDiagram-v2
  [*] --> Draft
  Draft --> Done
  Done --> [*]
```

## c4

```mermaid
C4Context
  title System
  Person(u, "User")
  System(s, "TextPeek")
  Rel(u, s, "uses")
```

## block

```mermaid
block-beta
  columns 3
  a b c
```

## architecture

```mermaid
architecture-beta
  group api(cloud)[API]
  service db(database)[DB] in api
  service server(server)[Server] in api
  db:L -- R:server
```

## class

```mermaid
classDiagram
  Animal <|-- Duck
  Animal : +int age
```

## er

```mermaid
erDiagram
  CUSTOMER ||--o{ ORDER : places
```

## requirement

```mermaid
requirementDiagram
  requirement r1 {
    id: 1
    text: must work
    risk: high
    verifymethod: test
  }
  element e1 {
    type: sim
  }
  e1 - satisfies -> r1
```

## packet

```mermaid
packet-beta
  0-15: "Source Port"
  16-31: "Destination Port"
```

## gantt

```mermaid
gantt
  dateFormat YYYY-MM-DD
  section A
  Task1 :a1, 2026-01-01, 3d
  Task2 :after a1, 2d
```

## timeline

```mermaid
timeline
  2024 : v1
  2025 : v2
```

## kanban

```mermaid
kanban
  Todo
    t1[Write docs]
  Done
    t2[Ship]
```

## journey

```mermaid
journey
  title Day
  section Work
    Code: 5: Me
```

## pie

```mermaid
pie title Pets
  "Dogs" : 40
  "Cats" : 60
```

## xychart

```mermaid
xychart-beta
  x-axis [a, b, c]
  y-axis 0 --> 10
  bar [3, 5, 8]
  line [2, 6, 7]
```

## quadrant

```mermaid
quadrantChart
  x-axis Low --> High
  y-axis Low --> High
  A: [0.3, 0.6]
```

## sankey

```mermaid
sankey-beta
A,B,10
A,C,5
```

## radar

```mermaid
radar-beta
  axis a, b, c
  curve x{1, 2, 3}
```

## treemap

```mermaid
treemap-beta
"Root"
    "A": 10
    "B": 20
```

## mindmap

```mermaid
mindmap
  root((Root))
    A
    B
```

## gitgraph

```mermaid
gitGraph
  commit
  branch dev
  commit
  checkout main
  merge dev
```

## venn

```mermaid
venn-beta
  set A
  set B
  union A,B
```

## ishikawa

```mermaid
ishikawa
  Problem
    Cause1
    Cause2
```

