# Clarity Canvas

Clarity Canvas is a Flask-based writing workspace that helps you explain concepts clearly. It combines a minimal drafting interface with AI-powered Socratic questioning, marginal insights, drafting constraints, and document organization.

## Features

- **Socratic mentor** - Generate probing follow-up questions and feedback for a concept explanation
- **Gemini or Ollama AI** - Choose Google's Gemini API or a local model served by Ollama
- **Drafting constraints** - Limit explanations to 3 sentences, 5 sentences, or no limit
- **Library and archive** - Save drafts to a personal library or move them to the archive
- **LaTeX support** - Render mathematical notation in AI responses with MathJax
- **Light and dark themes** - Switch between themes with a persistent browser preference
- **Per-user accounts** - Keep documents, settings, and API configuration isolated by user

## Tech Stack

- Python 3 and Flask
- SQLite
- Google Gemini API through `google-generativeai`
- Ollama local model API
- Jinja templates
- Tailwind CSS, Marked.js, and MathJax

## Getting Started

### Prerequisites

- Python 3.10 or newer
- `pip`
- A Gemini API key, or a running Ollama instance for local inference

### Installation

1. Clone the repository and enter the project directory:

   ```bash
   git clone https://github.com/Keshavparikh/Clarity-Canvas.git
   cd Clarity-Canvas
   ```

2. Create and activate a virtual environment:

   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   ```

   On Windows PowerShell:

   ```powershell
   py -m venv .venv
   .\.venv\Scripts\Activate.ps1
   ```

3. Install the dependencies:

   ```bash
   pip install -r requirements.txt
   ```

4. Configure the environment:

   ```bash
   export GEMINI_API_KEY="your-gemini-api-key"
   export FLASK_SECRET_KEY="a-long-random-secret"
   ```

   On Windows PowerShell:

   ```powershell
   $env:GEMINI_API_KEY="your-gemini-api-key"
   $env:FLASK_SECRET_KEY="a-long-random-secret"
   ```

   The app also accepts an API key and provider in **Settings** after sign-in.

5. Start the server:

   ```bash
   python app.py
   ```

6. Open <http://localhost:6741>, create an account, and sign in.

## AI Configuration

Open **Settings** to configure the AI provider.

### Gemini

Select **Gemini API**, enter your Gemini API key, and save the configuration.

### Ollama

1. Install and start [Ollama](https://ollama.com/).
2. Pull a model, for example:

   ```bash
   ollama pull gemma4:26b
   ```

3. In Clarity Canvas, select **Local Model (Ollama)** and enter the model name.

The app sends local requests to `http://localhost:11434`.

## How It Works

1. Register or sign in.
2. Enter a concept and an explanation.
3. Use **Analyze Understanding** to ask the Socratic mentor to challenge or clarify your explanation.
4. Submit revisions to continue the conversation.
5. Move drafts through the processing and review views, or save them to the Library or Archive.

## Data Storage

Clarity Canvas initializes a local SQLite database at `clarity_canvas.db`. The database stores users, documents, and AI insights.

> The repository may contain an existing database. Do not commit real user data or API keys.

## Routes

| Route | Purpose |
| --- | --- |
| `/register` | Create an account |
| `/login` | Sign in |
| `/` | Blank drafting workspace |
| `/active` | Open an existing draft |
| `/review` | Browse the document library |
| `/review/<doc_id>` | Review a document and its insights |
| `/archive` | Browse archived documents |
| `/settings` | Configure constraints and AI provider |

API routes include `/api/socratic-chat`, `/api/analyze`, and `/api/save`.

## Project Structure

```text
.
├── app.py                  # Flask application, routes, and AI integration
├── clarity_canvas.db       # Local SQLite database
├── requirements.txt        # Python dependencies
├── src/
│   ├── base.html           # Shared layout and browser assets
│   ├── home_blank_canvascode.html
│   ├── active_draftingcode.html
│   ├── review_marginaliacode.html
│   ├── processing_statecode.html
│   ├── archivecode.html
│   ├── settingscode.html
│   ├── logincode.html
│   └── registercode.html
├── test.js                 # Small Marked.js example
└── test_math.html          # Math rendering example
```

## Development Notes

- The development server uses debug mode and listens on `0.0.0.0:6741`.
- Front-end dependencies are loaded through CDNs, so an internet connection is required for Tailwind CSS, fonts, Marked.js, and MathJax unless replaced with local assets.
- Set `GEMINI_API_KEY` at runtime before starting the app to avoid relying on a fallback key.
- Ollama must be available at `localhost:11434` for local-provider requests.

## License

No license has been specified for this repository. All rights are retained by the project authors unless a license is added.
