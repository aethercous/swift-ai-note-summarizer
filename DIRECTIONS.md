# Directions — swift-ai-note-summarizer

## What this is
Swift (macOS) CLI that summarizes a text file with OpenAI.

## Setup
1. Install Swift toolchain (Xcode or Swift.org)
2. `cp .env.example .env` and set `OPENAI_API_KEY`
3. `export $(grep -v '^#' .env | xargs)` or keep `.env` in the project root (auto-loaded)

## Run
```bash
swift run NoteSummarizer notes.txt
```

## API keys
| Variable | Required | Source |
|----------|----------|--------|
| OPENAI_API_KEY | Yes | https://platform.openai.com/api-keys |
| OPENAI_MODEL | No | default gpt-4o-mini |
