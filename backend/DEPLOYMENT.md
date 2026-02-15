# Backend Deployment Guide

## Updated for OpenAI v1.0+

The backend has been updated to use the new OpenAI API (v1.0+).

## Key Changes Made:

### 1. Updated `main.py`:
- Changed from `import openai` to `from openai import OpenAI, AuthenticationError, RateLimitError, APIError`
- Changed from `openai.api_key = ...` to `client = OpenAI(api_key=...)`
- Changed from `openai.ChatCompletion.create()` to `client.chat.completions.create()`
- Changed from `response['choices'][0]['message']['content']` to `response.choices[0].message.content`
- Updated exception handling from `openai.error.AuthenticationError` to `AuthenticationError`

### 2. Requirements:
The `requirements.txt` will install the latest OpenAI package (1.0+):
```
fastapi
uvicorn[standard]
pydantic
openai
python-multipart
```

## Local Testing:

1. **Install dependencies:**
   ```powershell
   pip install -r requirements.txt
   ```

2. **Set your OpenAI API key:**
   ```powershell
   $env:OPENAI_API_KEY="sk-your-key-here"
   ```

3. **Run the server:**
   ```powershell
   python main.py
   ```

4. **Test the endpoint:**
   ```powershell
   curl -X POST http://localhost:8000/assist -H "Content-Type: application/json" -d '{\"input\":\"Help! Someone is not breathing\",\"history\":[]}'
   ```

## Render Deployment:

### Environment Variables:
Make sure to set in Render dashboard:
- `OPENAI_API_KEY` = your OpenAI API key

### Build Command:
```
pip install -r requirements.txt
```

### Start Command:
```
uvicorn main:app --host 0.0.0.0 --port $PORT
```

## Endpoints:

- **GET /** - Health check
  - Returns: `{"status": "online", "service": "ResQNow Emergency Assistant"}`

- **POST /assist** - AI assistance
  - Request body:
    ```json
    {
      "input": "user message",
      "history": [
        {"role": "user", "content": "previous message"},
        {"role": "assistant", "content": "previous reply"}
      ]
    }
    ```
  - Response:
    ```json
    {
      "reply": "AI response text",
      "severity": "high|moderate|low"
    }
    ```

## Severity Classification:

- **high**: Keywords like "unconscious", "not breathing"
- **moderate**: Keywords like "fracture", "bleeding"
- **low**: Everything else

When severity is "high", the Flutter app automatically creates an SOS alert.

## Troubleshooting:

### Error: "OpenAI API key not configured"
- Set the `OPENAI_API_KEY` environment variable

### Error: "Invalid OpenAI API key"
- Check that your API key is correct and has credits

### Error: "Rate limit exceeded"
- You've exceeded your OpenAI API quota - wait or upgrade your plan

### 405 Method Not Allowed
- Make sure you're POSTing to `/assist` not `/`
