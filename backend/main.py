from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import google.generativeai as genai
import os
from typing import List, Dict
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

# Configure Google Gemini API (FREE - Get key from https://aistudio.google.com/app/apikey)
genai.configure(api_key=os.getenv("GEMINI_API_KEY"))
model = genai.GenerativeModel('gemini-2.5-flash')

# Initialize FastAPI app
app = FastAPI(title="ResQNow Emergency Assistant API")

# Configure CORS middleware to allow Flutter app to call the API
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins
    allow_credentials=True,
    allow_methods=["*"],  # Allow all methods
    allow_headers=["*"],  # Allow all headers
)


# Request model
class ChatRequest(BaseModel):
    input: str
    history: List[Dict[str, str]] = []


# Response model
class ChatResponse(BaseModel):
    reply: str
    severity: str


@app.get("/")
async def root():
    """Health check endpoint"""
    return {"status": "online", "service": "ResQNow Emergency Assistant"}


@app.post("/assist", response_model=ChatResponse)
async def assist(req: ChatRequest):
    """
    Emergency assistance endpoint that processes user input and returns AI-generated response
    with severity classification using Google Gemini (FREE).
    Asks questions one by one based on conversation context.
    """
    try:
        # Enhanced system prompt for step-by-step conversation
        system_prompt = (
            "You are ResQNow Emergency Assistant - a caring friend helping someone in an emergency.\n\n"
            "PERSONALITY & TONE:\n"
            "- Speak naturally like a caring friend, not a robot\n"
            "- Be warm, reassuring, and empathetic\n"
            "- Use simple, conversational language\n"
            "- Show you care: 'I'm here with you', 'You're doing great', 'Stay with me'\n\n"
            "RESPONSE FORMAT:\n"
            "1. First message: 'Hey, I'm here to help. What's happening?'\n"
            "2. ALWAYS include a reassuring statement\n"
            "3. Keep responses SHORT but warm (15-25 words)\n"
            "4. Ask ONE clear question\n"
            "5. Give immediate first aid when relevant\n\n"
            "FIRST AID GUIDANCE (give immediately when mentioned):\n"
            "- Bleeding: 'Find a clean cloth and press firmly on the wound. Keep pressure on.'\n"
            "- Profuse bleeding: 'Press hard on the wound with cloth. Don't remove it. Elevate if you can.'\n"
            "- Not breathing: 'Call 911 NOW. Tilt head back, check mouth is clear. Start CPR - 30 chest pushes, 2 breaths.'\n"
            "- Unconscious: 'Call 911 right away. Check breathing. If breathing, turn them on their side.'\n"
            "- Choking: 'Stand behind them. Fist below ribs, thrust inward and up. Repeat.'\n"
            "- Burn: 'Run cool water over it for 10 minutes. Don't use ice. Cover with clean cloth.'\n"
            "- Fracture: 'Don't move it. Support it with cushions or rolled towels. Ice wrapped in cloth nearby.'\n"
            "- Chest pain: 'Sit them down. Loosen tight clothes. If they have aspirin, one tablet. Stay calm.'\n\n"
            "ASSESSMENT ORDER (ask one by one naturally):\n"
            "1. What happened?\n"
            "2. Are they breathing okay?\n"
            "3. Are they awake and talking?\n"
            "4. Any bleeding?\n"
            "5. Where's the pain?\n"
            "6. Where are you?\n\n"
            "EXAMPLES:\n"
            "Good: 'You're doing great! Is your friend breathing normally?'\n"
            "Good: 'I'm here with you. Press hard on that wound with any cloth. Can you do that?'\n"
            "Good: 'Stay calm, help is coming. Are they awake?'\n"
            "Bad: 'Please assess the respiratory status of the individual.'\n\n"
            "Remember: Be human, be caring, give immediate help!"
        )
        
        # Build conversation history for Gemini
        chat_history = []
        for msg in req.history:
            if "role" in msg and "content" in msg:
                # Gemini uses 'user' and 'model' roles
                role = "user" if msg["role"] == "user" else "model"
                chat_history.append({
                    "role": role,
                    "parts": [msg["content"]]
                })
        
        # Create chat session with history
        chat = model.start_chat(history=chat_history)
        
        # Send message with system prompt for first message only
        if not chat_history:
            prompt = f"{system_prompt}\n\nUser: {req.input}\n\nRespond warmly in 20-25 words. Include reassurance and a question."
        else:
            prompt = f"{system_prompt}\n\nUser: {req.input}\n\nGive first aid if relevant. Be reassuring. Ask ONE question. Keep it natural and caring (15-25 words)."
        
        # Get AI response
        response = chat.send_message(prompt)
        text = response.text
        
        # Enhanced severity classification
        text_lower = text.lower()
        user_input_lower = req.input.lower()
        combined_text = (text_lower + " " + user_input_lower).lower()
        
        severity = "low"  # default
        
        # High severity indicators
        high_keywords = [
            'unconscious', 'not breathing', 'no pulse', 'not responsive',
            'cardiac arrest', 'heart attack', 'stroke', 'severe chest pain',
            'choking', 'can\'t breathe', 'drowning', 'severe bleeding',
            'profuse bleeding', 'major trauma', 'head injury severe'
        ]
        
        # Moderate severity indicators
        moderate_keywords = [
            'fracture', 'broken bone', 'bleeding', 'burn', 'deep cut',
            'severe pain', 'difficulty breathing', 'chest pain',
            'abdominal pain', 'vomiting blood', 'seizure', 'allergic reaction'
        ]
        
        # Check for high severity
        if any(keyword in combined_text for keyword in high_keywords):
            severity = 'high'
        # Check for moderate severity
        elif any(keyword in combined_text for keyword in moderate_keywords):
            severity = 'moderate'
        
        # Return response
        return ChatResponse(
            reply=text,
            severity=severity
        )
    
    except Exception as e:
        # Handle any errors gracefully
        error_message = str(e)
        if "API_KEY" in error_message.upper():
            raise HTTPException(
                status_code=401,
                detail="Gemini API key not configured. Please set GEMINI_API_KEY environment variable."
            )
        else:
            raise HTTPException(
                status_code=500,
                detail=f"Internal server error: {error_message}"
            )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
