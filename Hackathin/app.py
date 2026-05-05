from flask import Flask, render_template, jsonify, request, session, redirect, url_for, flash
import os
import sqlite3
from contextlib import closing
import google.generativeai as genai
from werkzeug.security import generate_password_hash, check_password_hash

# Configure Gemini API
genai.configure(api_key=os.environ.get("GEMINI_API_KEY", "AIzaSyBxWc1ZfMUOnE0uu6yQCCrihJUYO0a4DdY"))

# Initialize Flask app, pointing template and static folders to 'Google Stitch'
app = Flask(__name__, template_folder='Google Stitch', static_folder='Google Stitch')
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
    return render_template('home_blank_canvascode.html')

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

@app.route('/settings')
def settings():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    return render_template('settingscode.html')

# API Endpoints for future frontend integration
@app.route('/api/socratic-chat', methods=['POST'])
def socratic_chat():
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
"""

    try:
        model = genai.GenerativeModel(
            model_name="gemini-2.0-flash",
            system_instruction=system_instruction
        )
        
        formatted_history = []
        for msg in history:
            role = "user" if msg['role'] == "user" else "model"
            formatted_history.append({"role": role, "parts": [msg['content']]})
            
        chat = model.start_chat(history=formatted_history)
        response = chat.send_message(message)
        reply_text = response.text
        
    except Exception as e:
        print(f"Error calling Gemini (falling back to mock): {e}")
        reply_text = "This is a mock AI insight because the API key quota was exceeded. I notice your explanation is quite brief. Could you expand on the theoretical underpinnings?"
        
    try:
        if 'user_id' not in session:
            return jsonify({"error": "Unauthorized"}), 401
            
        db = get_db()
        doc_id = data.get('doc_id')
        if not doc_id:
            cursor = db.execute("INSERT INTO documents (user_id, concept, content, status) VALUES (?, ?, ?, 'draft')", (session['user_id'], concept, message))
            db.commit()
            doc_id = cursor.lastrowid
        else:
            db.execute("UPDATE documents SET content = ? WHERE id = ? AND user_id = ?", (message, doc_id, session['user_id']))
            db.commit()
            
        db.execute("INSERT INTO insights (document_id, content) VALUES (?, ?)", (doc_id, reply_text))
        db.commit()
        
        return jsonify({"reply": reply_text, "status": "success", "doc_id": doc_id})
    except Exception as db_err:
        print(f"Database error: {db_err}")
        return jsonify({"error": str(db_err)}), 500

@app.route('/api/analyze', methods=['POST'])
def analyze_text():
    data = request.get_json()
    if not data or 'text' not in data:
        return jsonify({"error": "No text provided"}), 400
    
    text = data['text']
    insights = [
        {"type": "suggestion", "content": "Consider making this more concise."},
        {"type": "insight", "content": "The tone is very professional."}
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
    app.run(debug=True, host='0.0.0.0', port=6969)
