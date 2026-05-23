# Graph Report - mario-pop  (2026-05-23)

## Corpus Check
- 24 files · ~351,190 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 193 nodes · 188 edges · 20 communities (19 shown, 1 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f8baf0b4`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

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
- [[_COMMUNITY_Community 13|Community 13]]
- [[_COMMUNITY_Community 14|Community 14]]
- [[_COMMUNITY_Community 15|Community 15]]
- [[_COMMUNITY_Community 16|Community 16]]
- [[_COMMUNITY_Community 17|Community 17]]
- [[_COMMUNITY_Community 18|Community 18]]
- [[_COMMUNITY_Community 19|Community 19]]

## God Nodes (most connected - your core abstractions)
1. `Terravolt MCP — Godot 4 addon` - 9 edges
2. `Impact Analysis with GitNexus` - 8 edges
3. `Debugging with GitNexus` - 7 edges
4. `Exploring Codebases with GitNexus` - 7 edges
5. `Refactoring with GitNexus` - 7 edges
6. `marioPopAsset()` - 6 edges
7. `Mario Pop` - 6 edges
8. `Commands` - 6 edges
9. `GitNexus Guide` - 6 edges
10. `main()` - 5 edges

## Surprising Connections (you probably didn't know these)
- `main()` --calls--> `marioPopAsset()`  [EXTRACTED]
  tools/mcp-enhance-mario-pop.mjs → tools/project_paths.mjs
- `main()` --calls--> `marioPopAsset()`  [EXTRACTED]
  tools/mcp-improve-mario-pop.mjs → tools/project_paths.mjs

## Communities (20 total, 1 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.15
Nodes (12): Automated tests, code:bash (npm run addon:link), code:bash (npm run addon:link -- --force), code:bash (npm run addon:unlink), Editor usage, Files, Headless driver notes, Link into a Godot dev project (+4 more)

### Community 1 - "Community 1"
Cohesion: 0.16
Nodes (17): call(), env, main(), projectRoot, readText(), unwrap(), writeCoinSfx(), call() (+9 more)

### Community 2 - "Community 2"
Cohesion: 0.18
Nodes (10): AI dev tooling, code:bash (graphify update .), code:bash (npx gitnexus analyze), GitNexus, Graphify, License, Mario Pop, Project layout (+2 more)

### Community 3 - "Community 3"
Cohesion: 0.10
Nodes (19): Checklists, code:block1 (1. gitnexus_impact({target: "X", direction: "upstream"})  → ), code:block2 (- [ ] gitnexus_rename({symbol_name: "oldName", new_name: "ne), code:block3 (- [ ] gitnexus_context({name: target}) — see all incoming/ou), code:block4 (- [ ] gitnexus_context({name: target}) — understand all call), code:block5 (gitnexus_rename({symbol_name: "validateUser", new_name: "aut), code:block6 (gitnexus_impact({target: "validateUser", direction: "upstrea), code:block7 (gitnexus_detect_changes({scope: "all"})) (+11 more)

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

### Community 13 - "Community 13"
Cohesion: 0.13
Nodes (14): After Indexing, analyze — Build or refresh the index, clean — Delete the index, code:bash (npx gitnexus analyze), code:bash (npx gitnexus status), code:bash (npx gitnexus clean), code:bash (npx gitnexus wiki), code:bash (npx gitnexus list) (+6 more)

### Community 14 - "Community 14"
Cohesion: 0.14
Nodes (13): Checklist, code:block1 (1. gitnexus_query({query: "<error or symptom>"})            ), code:block2 (- [ ] Understand the symptom (error message, unexpected beha), code:block3 (gitnexus_query({query: "payment validation error"})), code:block4 (gitnexus_context({name: "validatePayment"})), code:cypher (MATCH path = (a)-[:CodeRelation {type: 'CALLS'}*1..2]->(b:Fu), code:block6 (1. gitnexus_query({query: "payment error handling"})), Debugging Patterns (+5 more)

### Community 15 - "Community 15"
Cohesion: 0.14
Nodes (13): Checklist, code:block1 (1. gitnexus_impact({target: "X", direction: "upstream"})  → ), code:block2 (- [ ] gitnexus_impact({target, direction: "upstream"}) to fi), code:block3 (gitnexus_impact({), code:block4 (gitnexus_detect_changes({scope: "staged"})), code:block5 (1. gitnexus_impact({target: "validateUser", direction: "upst), Example: "What breaks if I change validateUser?", Impact Analysis with GitNexus (+5 more)

### Community 16 - "Community 16"
Cohesion: 0.15
Nodes (12): Checklist, code:block1 (1. READ gitnexus://repos                          → Discover), code:block2 (- [ ] READ gitnexus://repo/{name}/context), code:block3 (gitnexus_query({query: "payment processing"})), code:block4 (gitnexus_context({name: "validateUser"})), code:block5 (1. READ gitnexus://repo/my-app/context       → 918 symbols, ), Example: "How does payment processing work?", Exploring Codebases with GitNexus (+4 more)

### Community 17 - "Community 17"
Cohesion: 0.25
Nodes (7): Always Start Here, code:cypher (MATCH (caller)-[:CodeRelation {type: 'CALLS'}]->(f:Function ), GitNexus Guide, Graph Schema, Resources Reference, Skills, Tools Reference

### Community 18 - "Community 18"
Cohesion: 0.33
Nodes (5): Always Do, CLI, GitNexus — Code Intelligence, Never Do, Resources

### Community 19 - "Community 19"
Cohesion: 0.33
Nodes (5): Always Do, CLI, GitNexus — Code Intelligence, Never Do, Resources

## Knowledge Gaps
- **114 isolated node(s):** `root_type`, `layer`, `children`, `root_type`, `type` (+109 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **What connects `root_type`, `layer`, `children` to the rest of the system?**
  _114 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 3` be split into smaller, more focused modules?**
  _Cohesion score 0.1 - nodes in this community are weakly interconnected._
- **Should `Community 13` be split into smaller, more focused modules?**
  _Cohesion score 0.13333333333333333 - nodes in this community are weakly interconnected._
- **Should `Community 14` be split into smaller, more focused modules?**
  _Cohesion score 0.14285714285714285 - nodes in this community are weakly interconnected._
- **Should `Community 15` be split into smaller, more focused modules?**
  _Cohesion score 0.14285714285714285 - nodes in this community are weakly interconnected._