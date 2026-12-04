# Investigation lifecycle

```mermaid
flowchart TD
  A[Trevor: spin up an investigation into X] --> B[EA brief: question, leads, related bots, finished-when]
  B --> C[Bot gathers evidence via connectors: GitHub, Buildkite, Datadog, Glean]
  C --> D[Ask standing bots for context]
  D --> E[ready_for_review: root cause + evidence + recommended fix]
  E --> F{Fix clear and low-risk?}
  F -- yes --> G[Implementation flow; rename '<PR#> <descriptor>']
  G --> H[PR merged]
  F -- no --> I[Trevor decides]
  H --> J[Message EA to be culled]
  I --> J
```

**Scouts** follow the same shape but deliver a plan (for example a slice-plans file on the box) to EA, who spins up one implementation bot per item. A scout is finished when the plan is delivered.

Investigators never change production or shared state (manual schema publishes, key rotation) without Trevor's explicit OK.
