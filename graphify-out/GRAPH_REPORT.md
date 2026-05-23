# Graph Report - mario-pop  (2026-05-23)

## Corpus Check
- 16 files · ~347,897 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 97 nodes · 100 edges · 13 communities (12 shown, 1 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_Community 0|Community 0]]
- [[_COMMUNITY_Community 1|Community 1]]
- [[_COMMUNITY_Community 2|Community 2]]
- [[_COMMUNITY_Community 3|Community 3]]
- [[_COMMUNITY_Community 4|Community 4]]
- [[_COMMUNITY_Community 5|Community 5]]
- [[_COMMUNITY_Community 6|Community 6]]
- [[_COMMUNITY_Community 7|Community 7]]
- [[_COMMUNITY_Community 8|Community 8]]
- [[_COMMUNITY_Community 9|Community 9]]
- [[_COMMUNITY_Community 10|Community 10]]
- [[_COMMUNITY_Community 11|Community 11]]
- [[_COMMUNITY_Community 12|Community 12]]

## God Nodes (most connected - your core abstractions)
1. `Terravolt MCP — Godot 4 addon` - 9 edges
2. `marioPopAsset()` - 6 edges
3. `Mario Pop` - 6 edges
4. `main()` - 5 edges
5. `resolveMarioPopProject()` - 5 edges
6. `main()` - 4 edges
7. `Link into a Godot dev project` - 4 edges
8. `call()` - 3 edges
9. `call()` - 3 edges
10. `AI dev tooling` - 3 edges

## Surprising Connections (you probably didn't know these)
- `main()` --calls--> `marioPopAsset()`  [EXTRACTED]
  tools/mcp-enhance-mario-pop.mjs → tools/project_paths.mjs
- `main()` --calls--> `marioPopAsset()`  [EXTRACTED]
  tools/mcp-improve-mario-pop.mjs → tools/project_paths.mjs

## Communities (13 total, 1 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.15
Nodes (12): Automated tests, code:bash (npm run addon:link), code:bash (npm run addon:link -- --force), code:bash (npm run addon:unlink), Editor usage, Files, Headless driver notes, Link into a Godot dev project (+4 more)

### Community 1 - "Community 1"
Cohesion: 0.26
Nodes (10): call(), env, main(), projectRoot, readText(), unwrap(), CANDIDATES, hasProjectGodot() (+2 more)

### Community 2 - "Community 2"
Cohesion: 0.18
Nodes (10): AI dev tooling, code:bash (graphify update .), code:bash (npx gitnexus analyze), GitNexus, Graphify, License, Mario Pop, Project layout (+2 more)

### Community 3 - "Community 3"
Cohesion: 0.33
Nodes (7): call(), env, main(), projectRoot, readText(), unwrap(), writeCoinSfx()

### Community 4 - "Community 4"
Cohesion: 0.33
Nodes (5): anchors, children, name, root_type, type

### Community 5 - "Community 5"
Cohesion: 0.33
Nodes (5): anchors, children, name, root_type, type

### Community 6 - "Community 6"
Cohesion: 0.33
Nodes (5): anchors, children, name, root_type, type

### Community 7 - "Community 7"
Cohesion: 0.33
Nodes (5): anchors, children, name, root_type, type

### Community 8 - "Community 8"
Cohesion: 0.33
Nodes (5): anchors, children, name, root_type, type

### Community 9 - "Community 9"
Cohesion: 0.33
Nodes (5): anchors, children, name, root_type, type

### Community 10 - "Community 10"
Cohesion: 0.33
Nodes (5): anchors, children, name, root_type, type

### Community 12 - "Community 12"
Cohesion: 0.50
Nodes (3): children, layer, root_type

## Knowledge Gaps
- **60 isolated node(s):** `root_type`, `layer`, `children`, `root_type`, `type` (+55 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `marioPopAsset()` connect `Community 1` to `Community 3`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **What connects `root_type`, `layer`, `children` to the rest of the system?**
  _60 weakly-connected nodes found - possible documentation gaps or missing edges._