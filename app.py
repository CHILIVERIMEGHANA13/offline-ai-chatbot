from flask import Flask, request, jsonify
from flask_cors import CORS
import requests, sqlite3, datetime, hashlib

app = Flask(__name__)
CORS(app)

EXPANSIONS = {
    "oops": "Object Oriented Programming concepts (Encapsulation, Inheritance, Polymorphism, Abstraction)",
    "oop": "Object Oriented Programming concepts (Encapsulation, Inheritance, Polymorphism, Abstraction)",
    "dbms": "Database Management System",
    "os": "Operating System",
    "cn": "Computer Networks",
    "ds": "Data Structures",
    "dsa": "Data Structures and Algorithms",
    "ai": "Artificial Intelligence",
    "ml": "Machine Learning",
    "dl": "Deep Learning",
    "nlp": "Natural Language Processing",
    "api": "Application Programming Interface",
    "sql": "Structured Query Language",
    "html": "HyperText Markup Language",
    "css": "Cascading Style Sheets",
    "js": "JavaScript",
    "py": "Python programming language",
    "se": "Software Engineering",
    "dc": "Digital Communications",
    "cd": "Compiler Design",
    "toc": "Theory of Computation",
    "ide": "Integrated Development Environment (IDE) software tools",
}

def expand_abbreviations(text):
    words = text.lower().split()
    expanded = []
    for word in words:
        clean = word.strip("?.,!")
        if clean in EXPANSIONS:
            expanded.append(EXPANSIONS[clean])
        else:
            expanded.append(word)
    return " ".join(expanded)

def init_db():
    conn = sqlite3.connect('chat.db')
    conn.execute('''CREATE TABLE IF NOT EXISTS messages
        (id INTEGER PRIMARY KEY, user_email TEXT, role TEXT,
         content TEXT, timestamp TEXT)''')
    conn.execute('''CREATE TABLE IF NOT EXISTS users
        (id INTEGER PRIMARY KEY, name TEXT,
         email TEXT UNIQUE, password TEXT)''')
    conn.commit()
    conn.close()

def hash_password(password):
    return hashlib.sha256(password.encode()).hexdigest()

@app.route('/signup', methods=['POST'])
def signup():
    data = request.json
    name = data.get('name', '')
    email = data.get('email', '')
    password = data.get('password', '')
    if not name or not email or not password:
        return jsonify({'success': False, 'message': 'All fields are required'}), 400
    conn = sqlite3.connect('chat.db')
    try:
        conn.execute('INSERT INTO users (name, email, password) VALUES (?, ?, ?)',
                     (name, email, hash_password(password)))
        conn.commit()
        conn.close()
        return jsonify({'success': True, 'message': 'Account created successfully'})
    except sqlite3.IntegrityError:
        conn.close()
        return jsonify({'success': False, 'message': 'Email already registered'}), 400

@app.route('/login', methods=['POST'])
def login():
    data = request.json
    email = data.get('email', '')
    password = data.get('password', '')
    conn = sqlite3.connect('chat.db')
    row = conn.execute('SELECT name, email FROM users WHERE email=? AND password=?',
                        (email, hash_password(password))).fetchone()
    conn.close()
    if row:
        return jsonify({'success': True, 'name': row[0], 'email': row[1]})
    else:
        return jsonify({'success': False, 'message': 'Invalid email or password'}), 401

@app.route('/chat', methods=['POST'])
def chat():
    data = request.json
    user_msg = data.get('message', '')
    user_email = data.get('email', 'unknown')

    expanded_msg = expand_abbreviations(user_msg)
    save_message(user_email, 'user', user_msg)

    response = requests.post(
        'http://localhost:11434/api/generate',
        json={"model": "llama3.2",
              "prompt": f"You are a helpful AI assistant. Answer the exact question asked, do not go off-topic. If asked about IDE, suggest software tools like Eclipse, IntelliJ IDEA, NetBeans etc. If asked about syntax, give code examples. Question: {expanded_msg}\nAnswer:",
              "stream": False}
    )
    bot_reply = response.json()['response']
    save_message(user_email, 'assistant', bot_reply)
    return jsonify({'reply': bot_reply})

@app.route('/history', methods=['GET'])
def history():
    user_email = request.args.get('email', 'unknown')
    conn = sqlite3.connect('chat.db')
    rows = conn.execute(
        'SELECT role, content, timestamp FROM messages WHERE user_email=?'
        ' ORDER BY id DESC LIMIT 50', (user_email,)).fetchall()
    conn.close()
    return jsonify([{'role':r[0],'content':r[1],'time':r[2]} for r in rows])

def save_message(user_email, role, content):
    conn = sqlite3.connect('chat.db')
    conn.execute('INSERT INTO messages VALUES (?,?,?,?,?)',
        (None, user_email, role, content,
         datetime.datetime.now().isoformat()))
    conn.commit()
    conn.close()

if __name__ == '__main__':
    init_db()
    app.run(host='0.0.0.0', port=5000)