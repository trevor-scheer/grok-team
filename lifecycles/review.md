# Review lifecycle

```mermaid
flowchart TD
  A["Trevor: need a review on <PR URL>"] --> B[EA creates '<PR#> Review' in PR Reviews]
  B --> C[Bot reads PR, diff, threads, CI]
  C --> D[Frontend-platform-only, high-level feedback]
  D --> E[One ready_for_review item: verdict, ranked concerns, questions]
  E --> F[Bot tells EA, with item id]
  F --> G{Each morning}
  G -- "Trevor approved / merged / closed / ~3 days quiet" --> H[EA culls]
  G -- "new commits" --> I[Review only what changed; update item]
  I --> G
```

The bot never approves and never comments on GitHub.
