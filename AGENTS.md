# AGENTS.md

## Project
Chatter: a Flutter chat app for students and small teams.
Backend: Firebase (already initialized).

## Design
- design/DESIGN.md is the source for colors, typography, spacing and shapes.
- design/ screen folders contain code.html and screen.png.
- Match the designs. Do not redesign or invent screens. If a screen
  or design detail is missing, ask me first.
- No hardcoded colors, text styles or spacing in screens. Use lib/theme/.
- code.html is a reference only. Write native Flutter widgets.
- No voice or video call features.

## Structure
lib/
  main.dart
  theme/        colors, text styles, spacing, ThemeData
  models/       data classes with fromMap / toMap
  services/     Firebase calls only
  controllers/  providers (ChangeNotifier)
  screens/      one folder per feature (auth, chat, profile, settings)
  components/   reusable widgets

## Architecture
- State management: provider.
- Flow: Screen -> Provider -> Service -> Firebase.
- Screens never call Firebase directly.
- Providers hold loading, error and data state.

## Firebase
- Auth: firebase_auth with email and password.
- Database: cloud_firestore. No dummy data.
- users/{uid}: name, email, photoUrl, createdAt
- chats/{chatId}: type, memberIds, lastMessage, updatedAt
- chats/{chatId}/messages/{messageId}: senderId, text, createdAt
- Use server timestamps. Paginate messages.
- Keep firestore.rules updated. Only chat members can read or write
  that chat. Never allow open access.
- Do not edit firebase_options.dart.

## Code quality
- Null-safe, clean, small widgets. Use const where possible.
- Files snake_case, classes PascalCase.
- Dispose controllers and stream subscriptions.
- Every screen handles loading, empty and error states.
- Show friendly error messages, not raw Firebase errors.
- Ask before adding a new package.

## Workflow
- Do only the step I ask for.
- Before coding, give a short plan.
- After coding, run flutter analyze and fix all errors.
- Then tell me what changed and how to test it.

## Build order
1. Structure, theme, main.dart with Firebase and MultiProvider
2. Auth: welcome, sign up, login, forgot password, logout
3. Profile and contacts
4. Chat list
5. Messages
6. Groups, images, notifications