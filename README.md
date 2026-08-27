# OCR + RAG + LLM Pipeline (n8n)

A fully working, **100% free-tier** document intelligence pipeline built with [n8n](https://n8n.io). Upload any document or image, extract its text via OCR, and ask natural-language questions about it through a Retrieval-Augmented Generation (RAG) chat interface powered by an LLM.

No paid APIs, no credit card required. Built entirely on free tiers of OCR.space, Google Gemini, and Supabase.

---

## What it does

1. **Upload** a document or image through a web form
2. **Extract** readable text via OCR
3. **Chunk** the text into overlapping segments
4. **Embed** each chunk into a vector using Gemini's embedding model
5. **Store** chunks + vectors in a Postgres (Supabase) database with `pgvector`
6. **Chat** with your documents — ask a question, get an answer grounded in your uploaded content

---

## Architecture

### Workflow 1 — Ingestion

```mermaid
flowchart LR
    A[Upload form] --> B[OCR extraction]
    B --> C[Chunk text]
    C --> D[Generate embedding]
    D --> E[(Store in Supabase)]
```

### Workflow 2 — RAG Query

```mermaid
flowchart LR
    A[User question] --> B[Embed question]
    B --> C[Vector search]
    C --> D[Retrieve matching chunks]
    D --> E[LLM generates answer]
    E --> F[Clean answer returned to chat]
```

---

## Tech stack

| Layer | Tool | Why |
|---|---|---|
| Orchestration | [n8n](https://n8n.io) (self-hosted, Docker) | Free, visual workflow automation |
| OCR | [OCR.space](https://ocr.space/ocrapi) | Free tier, no card required |
| Embeddings | Google Gemini `gemini-embedding-001` | Free tier, 768-dim vectors |
| Vector database | [Supabase](https://supabase.com) (Postgres + pgvector) | Free tier, generous storage |
| LLM (answer generation) | Google Gemini (`gemini-3.6-flash-lite` recommended) | Free tier, fast, generous rate limits |

---

## Setup

### Prerequisites

- [Docker](https://www.docker.com/products/docker-desktop/) installed
- Free accounts on:
  - [OCR.space](https://ocr.space/ocrapi) — get a free API key
  - [Google AI Studio](https://aistudio.google.com/apikey) — get a free Gemini API key
  - [Supabase](https://supabase.com) — create a free project

### 1. Run n8n locally

```bash
docker run -d --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n
```

Open `http://localhost:5678` and complete the first-time account setup.

### 2. Set up the database

In your Supabase project, open the **SQL Editor** and run the script in [`docs/supabase-setup.sql`](docs/supabase-setup.sql). This creates:
- A `documents` table with a `vector(768)` column
- A `match_documents()` function for semantic similarity search

### 3. Import the workflows

In n8n, go to **Workflows → Import from File** and import both:
- [`workflows/1-ingestion-workflow.json`](workflows/1-ingestion-workflow.json)
- [`workflows/2-rag-query-workflow.json`](workflows/2-rag-query-workflow.json)

### 4. Add your credentials

Each workflow contains placeholder values that need to be replaced with your own keys:

| Placeholder | Where to get it |
|---|---|
| `YOUR_OCR_SPACE_API_KEY` | [ocr.space/ocrapi](https://ocr.space/ocrapi) |
| `YOUR_GEMINI_API_KEY` | [aistudio.google.com/apikey](https://aistudio.google.com/apikey) |
| `YOUR_PROJECT_REF` | Your Supabase project reference (from the project URL) |
| `YOUR_SUPABASE_ANON_KEY` | Supabase → Project Settings → API → publishable/anon key |

### 5. Publish and test

- Publish both workflows in n8n
- Open the **Production URL** on the "On Form Submission" node to upload a document
- Open the **Production URL** on the "On Chat Message" node to start asking questions

---

## Project structure

```
.
├── README.md
├── workflows/
│   ├── 1-ingestion-workflow.json    # OCR → chunk → embed → store
│   └── 2-rag-query-workflow.json    # question → search → answer
└── docs/
    └── supabase-setup.sql           # Database schema + search function
```

---

## Notes on free-tier limits

This project is designed to run entirely within free tiers, but keep in mind:

- **Gemini free tier** has short-term rate limits (requests per minute). `gemini-3.6-flash-lite` currently offers the most generous limits for the answer-generation step.
- **Supabase free projects** may pause after a period of inactivity — simply resume them from the dashboard.
- **OCR.space free tier** has a monthly request cap, more than sufficient for prototyping.

If deploying for others to use, consider adding request rate-limiting and authentication to avoid exhausting your own API quotas.

---

## Possible next steps

- Add authentication to the chat webhook before sharing publicly
- Combine multiple retrieved chunks into a single LLM prompt for more consistent answers across documents
- Deploy n8n to a persistent host (e.g. Hugging Face Spaces, Railway) connected to Supabase for 24/7 availability
- Track document metadata (real filenames, upload timestamps) instead of a static `source_file` label

---

## License

MIT

---

## Author

Vishal Kumar Singh 

IIT Madras
