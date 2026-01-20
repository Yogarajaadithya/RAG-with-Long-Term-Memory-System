# Quick Start Guide - Windows

## Prerequisites
✅ Python 3.12.3 installed
✅ Azure OpenAI credentials configured

## Setup & Run (First Time)

### Option 1: Automated Setup
```powershell
# Run the setup script
.\setup.ps1

# Start the system
.\run.ps1
```

### Option 2: Manual Setup
```powershell
# 1. Create virtual environment
python -m venv venv

# 2. Activate virtual environment
.\venv\Scripts\Activate.ps1

# 3. Install dependencies
pip install -r requirements.txt

# 4. Start API server (Terminal 1)
python -m uvicorn src.api.main:app --reload --port 8000

# 5. Start Streamlit UI (Terminal 2)
streamlit run src\ui\streamlit_app.py --server.port 8501
```

## Access the Application

- **Web Interface**: http://localhost:8501
- **API Documentation**: http://localhost:8000/docs
- **API Health Check**: http://localhost:8000/health

## Configuration

Your Azure OpenAI settings in `.env`:
```
AZURE_OPENAI_API_KEY=your-azure-openai-api-key-here
AZURE_OPENAI_ENDPOINT=https://your-resource-name.openai.azure.com/
AZURE_OPENAI_API_VERSION=2025-01-01-preview
AZURE_OPENAI_DEPLOYMENT_NAME=gpt-4.1
```

## Troubleshooting

### PowerShell Execution Policy
If you get an error running `.ps1` scripts:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Port Already in Use
If port 8000 or 8501 is busy:
```powershell
# Find process using the port
Get-NetTCPConnection -LocalPort 8000 | Select-Object OwningProcess
# Kill the process
Stop-Process -Id <ProcessId> -Force
```

### Module Not Found Errors
Make sure virtual environment is activated:
```powershell
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

## Project Structure

```
rag_ltm-main/
├── .env                    # Azure OpenAI credentials
├── setup.ps1               # Setup script (Windows)
├── run.ps1                 # Run script (Windows)
├── requirements.txt        # Python dependencies
├── data/                   # Data storage
│   ├── documents/          # Uploaded documents
│   ├── memory/             # SQLite memory database
│   └── embeddings/         # Vector embeddings
├── src/
│   ├── api/                # FastAPI backend
│   ├── generation/         # LLM integration
│   ├── memory/             # Long-term memory system
│   ├── pipeline/           # RAG pipeline
│   ├── retrieval/          # Vector retrieval
│   └── ui/                 # Streamlit interface
└── configs/
    └── config.yaml         # System configuration
```

## Next Steps

1. **Upload Documents**: Use the web interface to upload PDF/TXT/MD files
2. **Ask Questions**: Query your documents with natural language
3. **View Memories**: Check the Memories tab to see stored interactions
4. **Add Facts**: Manually add important facts to semantic memory

## Features

- 📄 Document upload and indexing (PDF, TXT, MD)
- 💬 Conversational Q&A with source citations
- 🧠 Long-term memory with episodic and semantic types
- 📊 Memory analytics and visualization
- 🔍 Session-based conversation tracking
- ⚡ Real-time performance monitoring
