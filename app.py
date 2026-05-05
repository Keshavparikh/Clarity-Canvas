from flask import Flask, render_template, jsonify, request, session, redirect, url_for, flash
import os
import sqlite3
from contextlib import closing
import google.generativeai as genai
from werkzeug.security import generate_password_hash, check_password_hash
import urllib.request
import json

# Configure Gemini API
genai.configure(api_key=os.environ.get("GEMINI_API_KEY", "AIzaSyCDW9K3XwGlQAJZaF2EuQTJebmg7pIiQhw"))

# Initialize Flask app, pointing template and static folders to 'Google Stitch'
app = Flask(__name__, template_folder='src', static_folder='src')
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "super-secret-key-for-clarity-canvas")

DATABASE = 'clarity_canvas.db'

def init_db():
    with closing(sqlite3.connect(DATABASE)) as db:
        db.execute('''
            CREATE TABLE IF NOT EXISTS users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                username TEXT UNIQUE NOT NULL,
                password_hash TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        ''')
        db.execute('''
            CREATE TABLE IF NOT EXISTS documents (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER,
                concept TEXT NOT NULL,
                content TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'draft',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY(user_id) REFERENCES users(id)
            )
        ''')
        db.execute('''
            CREATE TABLE IF NOT EXISTS insights (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                document_id INTEGER,
                content TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY(document_id) REFERENCES documents(id)
            )
        ''')
        
        # Check if user_id column exists in documents (for existing db upgrade)
        cursor = db.execute("PRAGMA table_info(documents)")
        columns = [info[1] for info in cursor.fetchall()]
        if 'user_id' not in columns:
            db.execute("ALTER TABLE documents ADD COLUMN user_id INTEGER REFERENCES users(id)")
            
        cursor = db.execute("PRAGMA table_info(users)")
        user_columns = [info[1] for info in cursor.fetchall()]
        if 'api_key' not in user_columns:
            db.execute("ALTER TABLE users ADD COLUMN api_key TEXT")
        if 'ai_provider' not in user_columns:
            db.execute("ALTER TABLE users ADD COLUMN ai_provider TEXT DEFAULT 'gemini'")
        if 'local_model_name' not in user_columns:
            db.execute("ALTER TABLE users ADD COLUMN local_model_name TEXT DEFAULT 'gemma4:26b'")
        if 'drafting_constraint' not in user_columns:
            db.execute("ALTER TABLE users ADD COLUMN drafting_constraint TEXT DEFAULT 'strict'")
        if 'socratic_mentor_enabled' not in user_columns:
            db.execute("ALTER TABLE users ADD COLUMN socratic_mentor_enabled INTEGER DEFAULT 1")
            
        db.commit()

init_db()

def get_db():
    conn = sqlite3.connect(DATABASE)
    conn.row_factory = sqlite3.Row
    return conn

@app.route('/register', methods=['GET', 'POST'])
def register():
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']
        db = get_db()
        try:
            db.execute("INSERT INTO users (username, password_hash) VALUES (?, ?)", 
                       (username, generate_password_hash(password)))
            db.commit()
            return redirect(url_for('login'))
        except sqlite3.IntegrityError:
            return render_template('registercode.html', error="Username already exists")
    return render_template('registercode.html')

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']
        db = get_db()
        user = db.execute("SELECT * FROM users WHERE username = ?", (username,)).fetchone()
        
        if user and check_password_hash(user['password_hash'], password):
            session['user_id'] = user['id']
            session['username'] = user['username']
            return redirect(url_for('home'))
        else:
            return render_template('logincode.html', error="Invalid username or password")
    return render_template('logincode.html')

@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('login'))

@app.route('/')
def home():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    db = get_db()
    user = db.execute("SELECT drafting_constraint, socratic_mentor_enabled FROM users WHERE id = ?", (session['user_id'],)).fetchone()
    constraint = user['drafting_constraint'] if user and user['drafting_constraint'] else 'strict'
    mentor_enabled = user['socratic_mentor_enabled'] if user and user['socratic_mentor_enabled'] is not None else 1
    return render_template('home_blank_canvascode.html', constraint=constraint, mentor_enabled=mentor_enabled)

@app.route('/active')
def active():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    doc_id = request.args.get('doc_id')
    db = get_db()
    doc = None
    if doc_id:
        doc = db.execute('SELECT * FROM documents WHERE id = ? AND user_id = ?', (doc_id, session['user_id'])).fetchone()
    return render_template('active_draftingcode.html', doc=doc)

@app.route('/archive')
def archive():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    db = get_db()
    docs = db.execute("SELECT * FROM documents WHERE status = 'archived' AND user_id = ? ORDER BY created_at DESC", (session['user_id'],)).fetchall()
    return render_template('archivecode.html', documents=docs, title="Archive")

@app.route('/processing')
def processing():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    doc_id = request.args.get('doc_id')
    return render_template('processing_statecode.html', doc_id=doc_id)

@app.route('/review')
def review():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    db = get_db()
    docs = db.execute("SELECT * FROM documents WHERE status = 'library' AND user_id = ? ORDER BY created_at DESC", (session['user_id'],)).fetchall()
    return render_template('archivecode.html', documents=docs, title="Library")

@app.route('/review/<int:doc_id>')
def review_doc(doc_id):
    if 'user_id' not in session:
        return redirect(url_for('login'))
    db = get_db()
    doc = db.execute('SELECT * FROM documents WHERE id = ? AND user_id = ?', (doc_id, session['user_id'])).fetchone()
    if not doc:
        return redirect(url_for('review'))
    insights = db.execute('SELECT * FROM insights WHERE document_id = ? ORDER BY created_at ASC', (doc_id,)).fetchall()
    return render_template('review_marginaliacode.html', doc=doc, insights=insights)

@app.route('/settings', methods=['GET', 'POST'])
def settings():
    if 'user_id' not in session:
        return redirect(url_for('login'))
        
    db = get_db()
    if request.method == 'POST':
        api_key = request.form.get('api_key')
        ai_provider = request.form.get('ai_provider', 'gemini')
        local_model_name = request.form.get('local_model_name', 'gemma4:26b')
        drafting_constraint = request.form.get('constraint', 'strict')
        socratic_mentor_enabled = 1 if request.form.get('socratic_mentor') == '1' else 0
        
        db.execute("UPDATE users SET api_key = ?, ai_provider = ?, local_model_name = ?, drafting_constraint = ?, socratic_mentor_enabled = ? WHERE id = ?", 
                   (api_key, ai_provider, local_model_name, drafting_constraint, socratic_mentor_enabled, session['user_id']))
        db.commit()
        return redirect(url_for('settings', updated=True))
        
    user = db.execute("SELECT api_key, ai_provider, local_model_name, drafting_constraint, socratic_mentor_enabled FROM users WHERE id = ?", (session['user_id'],)).fetchone()
    current_api_key = user['api_key'] if user and user['api_key'] else ""
    current_ai_provider = user['ai_provider'] if user and user['ai_provider'] else "gemini"
    current_local_model = user['local_model_name'] if user and user['local_model_name'] else "gemma4:26b"
    current_constraint = user['drafting_constraint'] if user and user['drafting_constraint'] else "strict"
    current_mentor = user['socratic_mentor_enabled'] if user and user['socratic_mentor_enabled'] is not None else 1
    
    return render_template('settingscode.html', current_api_key=current_api_key, current_ai_provider=current_ai_provider, current_local_model=current_local_model, current_constraint=current_constraint, current_mentor=current_mentor)

# API Endpoints for future frontend integration
@app.route('/api/socratic-chat', methods=['POST'])
def socratic_chat():
    if 'user_id' not in session:
        return jsonify({"error": "Unauthorized"}), 401

    data = request.get_json()
    if not data or 'message' not in data:
        return jsonify({"error": "No message provided"}), 400
        
    concept = data.get('concept', 'Unknown Concept')
    message = data.get('message', '')
    history = data.get('history', [])
    
    system_instruction = f"""You are a student testing a teacher's understanding.
Do NOT explain concepts unless necessary.
Prioritize asking questions over giving answers.
Identify logical weaknesses in explanations.
Gradually increase difficulty.

You are testing the concept: {concept}.
Act like a curious, slightly skeptical student.
Ask layered follow-up questions like: edge cases, 'What if' scenarios, counterexamples, real-world applications.
Detect logical fallacies (circular reasoning, overgeneralizations, missing causal links, contradictions, vague terms) and challenge the user when these appear. Ask clarifying or corrective questions instead of directly giving answers.
After several interaction turns, summarize what the user understands well, what is unclear, and suggest specific improvements.

IMPORTANT: You MUST return a valid JSON object with EXACTLY two keys:
1. "main_question": A single, concise question summarizing your main inquiry or challenge (1-2 sentences max).
2. "full_response": Your complete response, including any context, observations, and the question itself. Format using Markdown and LaTeX. IMPORTANT: Use $...$ for inline math and do NOT put newlines around inline math. Never use $$...$$ for simple variables or inline equations.
"""

    db = get_db()

    try:
        user = db.execute("SELECT api_key, ai_provider, local_model_name FROM users WHERE id = ?", (session['user_id'],)).fetchone()
        api_key = user['api_key'] if user and user['api_key'] else os.environ.get("GEMINI_API_KEY")
        ai_provider = user['ai_provider'] if user and user['ai_provider'] else "gemini"
        local_model_name = user['local_model_name'] if user and user['local_model_name'] else "gemma4:26b"
        
        if ai_provider == 'local':
            ollama_url = "http://localhost:11434/api/chat"
            messages = [{"role": "system", "content": system_instruction}]
            for msg in history:
                role = "user" if msg['role'] == "user" else "assistant"
                messages.append({"role": role, "content": msg['content']})
            messages.append({"role": "user", "content": message})
            
            payload = {
                "model": local_model_name,
                "messages": messages,
                "stream": False,
                "format": "json"
            }
            req = urllib.request.Request(ollama_url, data=json.dumps(payload).encode('utf-8'), headers={'Content-Type': 'application/json'})
            with urllib.request.urlopen(req) as response:
                result = json.loads(response.read().decode('utf-8'))
                reply_text = result.get('message', {}).get('content', '')
        else:
            if api_key:
                genai.configure(api_key=api_key)

            model = genai.GenerativeModel(
                model_name="gemini-2.0-flash",
                system_instruction=system_instruction,
                generation_config={"response_mime_type": "application/json"}
            )
            
            formatted_history = []
            for msg in history:
                role = "user" if msg['role'] == "user" else "model"
                formatted_history.append({"role": role, "parts": [msg['content']]})
                
            chat = model.start_chat(history=formatted_history)
            response = chat.send_message(message)
            reply_text = response.text
            
    except Exception as e:
        print(f"Error calling AI: {e}")
        return jsonify({"error": str(e), "reply": f"Error calling AI: {str(e)}", "main_question": "Error"}), 500
        
    try:
        doc_id = data.get('doc_id')
        if not doc_id:
            cursor = db.execute("INSERT INTO documents (user_id, concept, content, status) VALUES (?, ?, ?, 'draft')", (session['user_id'], concept, message))
            db.commit()
            doc_id = cursor.lastrowid
        else:
            db.execute("UPDATE documents SET content = ? WHERE id = ? AND user_id = ?", (message, doc_id, session['user_id']))
            db.commit()
            
        # Parse JSON reply
        try:
            import re
            cleaned_reply = reply_text.strip()
            if cleaned_reply.startswith("```json"):
                cleaned_reply = cleaned_reply[7:-3]
            elif cleaned_reply.startswith("```"):
                cleaned_reply = cleaned_reply[3:-3]
            
            try:
                parsed = json.loads(cleaned_reply)
                main_question = parsed.get("main_question", "Question")
                full_response = parsed.get("full_response", "")
                if not full_response:
                    full_response = main_question
            except Exception as parse_err:
                print(f"Error parsing JSON from AI: {parse_err}")
                # Use regex as fallback for hallucinated models
                mq_match = re.search(r'"main_question"\s*:\s*"([^"]+)"', cleaned_reply)
                fr_match = re.search(r'"full_response"\s*:\s*"([^"]+)"', cleaned_reply)
                
                main_question = mq_match.group(1) if mq_match else "Follow-up Question"
                full_response = fr_match.group(1) if fr_match else cleaned_reply
                
                # Clean up if it's still spitting raw JSON text
                if full_response.startswith('{') or '"main_question"' in full_response:
                    full_response = re.sub(r'\{\s*"main_question"\s*:\s*"[^"]*",?\s*', '', full_response)
                    full_response = full_response.replace('"full_response":', '').strip(' "}\n')
                    full_response = full_response.replace('"', '')

        except Exception as e:
            main_question = "Question"
            full_response = "I encountered an error formulating my response. Please try again."
            
        db.execute("INSERT INTO insights (document_id, content) VALUES (?, ?)", (doc_id, full_response))
        db.commit()
        
        return jsonify({"reply": full_response, "main_question": main_question, "status": "success", "doc_id": doc_id})
    except Exception as db_err:
        print(f"Database error: {db_err}")
        return jsonify({"error": str(db_err)}), 500

@app.route('/api/analyze', methods=['POST'])
def analyze_text():
    if 'user_id' not in session:
        return jsonify({"error": "Unauthorized"}), 401
        
    data = request.get_json()
    if not data or 'text' not in data:
        return jsonify({"error": "No text provided"}), 400
    
    text = data['text']
    
    db = get_db()
    try:
        user = db.execute("SELECT api_key, ai_provider, local_model_name FROM users WHERE id = ?", (session['user_id'],)).fetchone()
        api_key = user['api_key'] if user and user['api_key'] else os.environ.get("GEMINI_API_KEY")
        ai_provider = user['ai_provider'] if user and user['ai_provider'] else "gemini"
        local_model_name = user['local_model_name'] if user and user['local_model_name'] else "gemma4:26b"
        
        prompt = f"Analyze this text and provide two short insights (one suggestion, one observation). Format as JSON list of objects with 'type' ('suggestion' or 'insight') and 'content'. Text: {text}"
        
        if ai_provider == 'local':
            ollama_url = "http://localhost:11434/api/generate"
            payload = {
                "model": local_model_name,
                "prompt": prompt,
                "stream": False,
                "format": "json"
            }
            req = urllib.request.Request(ollama_url, data=json.dumps(payload).encode('utf-8'), headers={'Content-Type': 'application/json'})
            with urllib.request.urlopen(req) as response:
                result = json.loads(response.read().decode('utf-8'))
                response_text = result.get('response', '[]')
        else:
            if api_key:
                genai.configure(api_key=api_key)
                
            model = genai.GenerativeModel("gemini-2.0-flash")
            response = model.generate_content(prompt)
            response_text = response.text
            
        import json
        result = response_text.strip()
        if result.startswith("```json"):
            result = result[7:-3]
        elif result.startswith("```"):
            result = result[3:-3]
        insights = json.loads(result.strip())
    except Exception as e:
        print(f"Error calling AI in analyze: {e}")
        insights = [
            {"type": "suggestion", "content": "Consider making this more concise. (Mock)"},
            {"type": "insight", "content": f"Failed to reach AI: {str(e)}"}
        ]
        
    return jsonify({"insights": insights, "status": "success"})

@app.route('/api/save', methods=['POST'])
def save_document():
    if 'user_id' not in session:
        return jsonify({"error": "Unauthorized"}), 401
    data = request.get_json()
    doc_id = data.get('doc_id')
    status = data.get('status', 'library')
    
    if not doc_id:
        return jsonify({"error": "No document ID provided"}), 400
        
    db = get_db()
    db.execute("UPDATE documents SET status = ? WHERE id = ? AND user_id = ?", (status, doc_id, session['user_id']))
    db.commit()
    return jsonify({"status": "saved", "id": doc_id})

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=6741)
