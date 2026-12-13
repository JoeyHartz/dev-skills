# Diagrams

Read this when drawing the design.

- **Draw once the design settles,** after the decisions are written. A box drawn early becomes a commitment nobody justified.
- **Text or Mermaid, inside the design document,** so the diagram is diffed and reviewed with the words and reads offline. Not an HTML page that loads scripts from a content network: it breaks offline and adds code nobody reviews.
- **8 to 15 boxes for the overview.** With more, draw one subsystem as its own diagram.
- **Each box is one component with its kind** (client, service, worker, database, queue, cache, outside service), named as the design document names it, so the two read as one.
- **Number the arrows of the main request in order** and label each with what it carries. Dashed arrows for async work, replication and fallback paths, so the request's own path stands out. Draw region or trust boundaries as boxes around their parts.
- **One diagram per question:** the overview, the main request's path, the failure path. Use a sequence diagram when the question is the order of calls.

```mermaid
flowchart LR
  client[Client] -->|1. place order| api[API service]
  api -->|2. write order| db[(Database)]
  api -->|3. enqueue event| q[[Queue]]
  q -.->|4. deliver| worker[Worker]
  worker -.->|5. send webhook| partner[Partner endpoint]
```
