# EUNOIA
### AI-Powered Mental Health Screening & Support System

EUNOIA is an AI-powered mental health screening and support platform that combines Natural Language Processing (NLP), Machine Learning, validated psychological questionnaires, and Large Language Models (LLMs).

The system aims to identify potential indicators of anxiety, depression, and stress through structured questionnaire responses and user-written text, then provide personalized, evidence-based support and recommendations.

> **Disclaimer:** EUNOIA is designed as an initial screening and supportive tool. It does not provide medical diagnoses or replace professional mental health consultation.

## Project Architecture

EUNOIA follows a modular architecture consisting of three main components:

| Component | Technology | Responsibility |
|---|---|---|
| Frontend | Flutter / Dart | Mobile application and user experience |
| Backend | Node.js / Express / TypeScript | REST APIs, authentication, database, and business logic |
| AI Service | Python / FastAPI | NLP, ML, questionnaire fusion, safety, RAG, and LLM integration |

## Repository Structure

```text
EUNOIA/
├── frontend/          # Flutter application
├── backend/           # Node.js backend
├── ai-service/        # Python AI service
├── docs/              # Project documentation
├── README.md
├── CONTRIBUTING.md
└── .gitignore
```

## Core Features

- User authentication and profile management.
- Psychological questionnaire assessment.
- NLP-based analysis of written responses.
- Machine Learning-based screening indicators.
- Questionnaire and text feature fusion.
- Safety and crisis-response mechanisms.
- Retrieval-Augmented Generation (RAG).
- Personalized, evidence-based recommendations.
- Assessment history and progress tracking.

*Features are subject to implementation and validation.*

## Technology Stack

- **Frontend:** Flutter, Dart
- **Backend:** Node.js, Express.js, TypeScript
- **Database:** Microsoft SQL Server, Prisma ORM
- **AI:** Python, FastAPI, NLP, Machine Learning
- **NLP & Transformers:** Hugging Face, Transformers, NLTK
- **Generative AI:** LLMs, RAG

## Development Team

EUNOIA is developed by a team of four members:

- Backend Development
- Flutter Development
- AI / NLP Engineering
- AI / ML Engineering

## Development Status

**Status:** In Development

The frontend and backend development have started. AI pipeline implementation and system integration are ongoing.

## Project Disclaimer

EUNOIA is not a diagnostic system. Its outputs are intended for preliminary screening and supportive guidance only. Users should consult qualified mental health professionals for diagnosis and treatment.
