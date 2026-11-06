# Contributing to Chatify Messenger

Thank you for your interest in contributing to **Chatify Messenger**!

We welcome contributions that improve the application's functionality, performance, security, reliability, and user experience.

This document describes the development workflow, coding standards, project structure, and contribution guidelines.

## 1. About the Project

**Chatify Messenger** is a cross-platform messaging application with AI-powered assistant capabilities.

The project consists of:

- Flutter client application.
- NestJS backend API.
- PostgreSQL database.
- Prisma ORM.
- Firebase Authentication.
- AI integration through Ollama and configurable model providers.

## 2. Technology Stack

### Frontend
- Flutter
- Dart
- Provider
- Firebase Authentication
- Google Sign-In
- HTTP API integration

### Backend
- Node.js
- NestJS
- TypeScript
- Prisma ORM
- PostgreSQL
- Firebase Admin SDK

### AI
- Ollama
- Qwen3 and other supported language models
- Model Gateway
- Context Builder
- AI Orchestrator

## 3. Development Environment

Before contributing, make sure you have installed:

- Git
- Flutter SDK
- Dart SDK
- Node.js
- npm
- Docker Desktop
- PostgreSQL-compatible development environment

Additional requirements may apply depending on the feature being developed.

## 4. Getting Started

### Clone the repository

```bash
git clone <repository-url>
cd <repository-directory>
```

### Frontend setup

Navigate to the Flutter application directory:

```bash
cd frontend
flutter pub get
```

Run the application:

```bash
flutter run
```

### Backend setup

Navigate to the backend directory:

```bash
cd backend
npm install
```

Configure the environment variables using the provided `.env.example` file.

Start the development server:

```bash
npm run start:dev
```

The backend API uses the following prefix:

```text
/api/v1
```

> Adjust directory names and commands if your local repository uses a different structure.

## 5. Environment Configuration

Never commit sensitive configuration files or credentials.

Examples of sensitive information:

- Firebase service account credentials.
- Firebase private keys.
- Database passwords.
- API keys.
- Authentication secrets.
- Production environment variables.

Use `.env.example` to document required environment variables without including real credentials.

Keep the following files out of version control:

- `.env`
- `.env.local`
- Firebase service account JSON files.
- Private keys.
- Local secrets.

## 6. Coding Standards

### General Guidelines

- Write clean, readable, and maintainable code.
- Follow the conventions of the language and framework being used.
- Prefer meaningful variable, class, and function names.
- Avoid unnecessary code duplication.
- Keep functions and classes focused on a single responsibility.
- Handle errors explicitly.
- Avoid introducing breaking changes without discussion.

### Flutter / Dart

- Follow the official Dart style guide.
- Use `dart format` before submitting changes.
- Run `flutter analyze`.
- Keep widgets reusable where appropriate.
- Separate UI, business logic, and API communication.
- Avoid placing complex business logic directly inside widgets.

### NestJS / TypeScript

- Follow NestJS architectural conventions.
- Use DTOs for request validation.
- Keep controllers focused on HTTP handling.
- Place business logic in services.
- Use dependency injection.
- Handle errors using appropriate NestJS exceptions.
- Use TypeScript types instead of unnecessary `any`.

### Database / Prisma

- Update `schema.prisma` when changing the data model.
- Create migrations for database schema changes.
- Never modify production data manually as part of an ordinary feature contribution.
- Do not commit generated credentials or database dumps.
- Preserve existing data and migration history.

## 7. Git Workflow

Create a separate branch for each feature or bug fix.

Recommended branch naming:

```text
feature/feature-name
fix/bug-description
refactor/component-name
docs/documentation-update
test/test-description
```

Examples:

```text
feature/ai-chat-history
fix/message-delivery
refactor/auth-service
docs/update-readme
```

Do not commit directly to the main branch.

## 8. Commit Message Convention

Use clear and descriptive commit messages.

Recommended format:

```text
type(scope): description
```

Supported types:

- `feat` — new functionality.
- `fix` — bug fixes.
- `refactor` — code restructuring.
- `docs` — documentation changes.
- `style` — formatting and styling.
- `test` — adding or updating tests.
- `perf` — performance improvements.
- `chore` — maintenance tasks.

Examples:

```text
feat(ai): add conversation history
fix(auth): handle expired Firebase tokens
refactor(chat): improve message state management
docs(api): update endpoint documentation
test(messages): add message service tests
```

## 9. Pull Request Guidelines

Before submitting a Pull Request:

1. Make sure your branch is up to date.
2. Run the relevant tests.
3. Check formatting and linting.
4. Review your changes.
5. Remove debug logs and temporary code.
6. Update documentation if necessary.

A Pull Request should include:

- A clear title.
- A description of the changes.
- The reason for the changes.
- Related issue references, if applicable.
- Screenshots or recordings for UI changes.
- Testing information.

Keep Pull Requests focused on a single feature or issue whenever possible.

## 10. Testing

Contributors should test their changes before submitting a Pull Request.

### Flutter

```bash
flutter analyze
flutter test
```

### Backend

```bash
npm run lint
npm run test
npm run test:e2e
```

Run only the checks supported by the relevant project configuration.

## 11. API and Authentication

All protected API endpoints must follow the existing authentication architecture.

###