# OfflineIQ – Offline AI Chatbot Using Small LLM

## 📌 Project Overview

OfflineIQ is a desktop-based AI chatbot designed to provide intelligent conversations and academic assistance without depending on cloud-based AI services or a continuous internet connection.

The system uses a locally running Small Language Model (SLM), Microsoft Phi-2 2.7B, through Ollama. It provides a privacy-focused environment where users can interact with AI, ask academic questions, study programming concepts, and chat with PDF documents.

The project aims to make AI assistance accessible, private, and usable in offline environments.

## 🎯 Objectives

- Develop an AI chatbot that operates locally without cloud dependency.
- Provide academic assistance for students.
- Maintain user authentication and individual chat histories.
- Enable PDF-based question answering.
- Support multi-turn conversations.
- Protect user data through local storage and secure authentication.

## ✨ Features

- **Offline AI Chat:** Interact with a locally running language model.
- **User Authentication:** Login and signup functionality.
- **Chat History:** Store and retrieve previous conversations.
- **Study Mode:** Learn programming and academic subjects.
- **PDF Chat:** Ask questions based on uploaded PDF documents.
- **Multi-turn Conversations:** Maintain conversational context.
- **Academic Assistance:** Support topics such as Java, Python, DSA, DBMS, OS, CN, and ML.
- **Privacy-focused Design:** User conversations are processed locally without sending prompts to a cloud AI service during local inference.

## 🛠️ Technology Stack

| Component | Technology |
|---|---|
| Frontend | Flutter |
| Backend | Python Flask REST API |
| Database | SQLite |
| AI Model | Microsoft Phi-2 2.7B |
| Model Runtime | Ollama |
| Authentication | SHA-256 Password Hashing |
| API Communication | REST API |
| Development Language | Dart, Python |

## 🏗️ System Architecture

```text
              User
               |
               v
       Flutter Desktop UI
               |
               v
        Flask REST API
         /     |     \
        v      v      v
    SQLite   Ollama  PDF Processing
    Database    |
                v
          Microsoft Phi-2
          Local Language Model
                |
                v
          AI Generated Response
                |
                v
        Flutter Chat Interface
```

## 🔄 Working Process

1. The user logs in to the OfflineIQ application.
2. The user enters a question through the Flutter interface.
3. Flutter sends the request to the Flask backend.
4. The backend processes the request and interacts with the local Ollama model.
5. Microsoft Phi-2 generates the response.
6. The response is returned to the frontend.
7. Chat messages and conversation history are stored in SQLite.
8. The user can access previous conversations and use Study Mode or PDF Chat.

## 📂 Project Structure

```text
OfflineIQ/
│
├── README.md
├── frontend/
│   ├── lib/
│   │   └── main.dart
│   ├── assets/
│   └── pubspec.yaml
│
├── backend/
│   ├── app.py
│   ├── requirements.txt
│   └── database.py
│
├── docs/
│   ├── Project_Abstract.pdf
│   ├── Project_Report.pdf
│   ├── Research_Paper.pdf
│   └── Project_Presentation.pdf
│
├── Screenshots/
│   ├── Login.png
│   ├── Dashboard.png
│   ├── Chat.png
│   ├── Study_Mode.png
│   └── PDF_Chat.png
│
└── tests/
```

*Note: The structure above is a suggested organization. Actual filenames and folders may differ depending on the uploaded project files.*

## 💻 Installation and Setup

### Prerequisites

- Flutter SDK
- Python 3
- Ollama
- Microsoft Phi-2 2.7B model
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR-USERNAME/OfflineIQ.git
cd OfflineIQ
```

### 2. Setup Flutter Frontend

```bash
flutter pub get
flutter run
```

### 3. Setup Python Backend

```bash
cd backend
pip install -r requirements.txt
python app.py
```

### 4. Setup Local AI Model

Install Ollama and download the supported Phi-2 model using the appropriate Ollama model command.

Start Ollama and ensure the backend can communicate with the local model.

## 🔐 Privacy and Security

- Local AI inference using Ollama.
- Local SQLite database for conversation storage.
- User authentication and chat-history separation.
- No cloud-based AI API is required for local inference.
- Internet connectivity is not required after the necessary software and model have been installed.

## 🚀 Future Enhancements

- Support for additional small language models.
- Improved response quality and generation speed.
- Advanced PDF document understanding.
- Voice-based interaction.
- Enhanced academic learning tools.
- Improved desktop application packaging.

## 👩‍💻 Project Team

**Project Name:** OfflineIQ – Offline AI Chatbot Using Small LLM

**Team Members:**
- Ch. Meghana
- P. Lakshmi Priya
- C. ShivaLingam

**Project Guide:**
- Dr. G. Kalyani
- Dr. Ch. Phaneedra
- Ms. S. Spandana

**Institution:** Geethanjali College of Engineering and Technology

## 📜 License

This project is developed for academic and educational purposes.

---

⭐ OfflineIQ – Bringing AI Assistance to Your Desktop, Even Offline!
