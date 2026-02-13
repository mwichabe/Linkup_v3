# LinkUp — Full-Stack Social Platform

> A production-ready Instagram-like social media platform built with Flutter (mobile) + Node.js/Express/MongoDB (backend), featuring real-time messaging, AI-powered features, and a complete social graph.

---

## 🎨 Brand Identity

| | |
|---|---|
| **App Name** | LinkUp |
| **Tagline** | Connect · Share · Inspire |
| **Primary Color** | `#6C63FF` Electric Violet |
| **Accent** | `#00D4AA` Teal |
| **Gradient** | Violet → Magenta → Coral |
| **Background** | `#0A0A0F` Near-Black |
| **Typography** | Poppins |

---

## 🏗️ Architecture

```
linkup/
├── backend/                    ← Node.js + Express + MongoDB
│   └── src/
│       ├── config/             ← DB, Cloudinary configs
│       ├── models/             ← Mongoose schemas
│       │   ├── User.js         ← Full user with auth, privacy, AI profiling
│       │   ├── Post.js         ← Posts/Reels/Stories with AI metadata
│       │   └── Social.js       ← Comment, Notification, Message, Conversation, Hashtag, Report
│       ├── controllers/        ← Business logic
│       │   ├── authController.js
│       │   ├── postController.js
│       │   ├── userController.js
│       │   ├── messageController.js
│       │   ├── notificationController.js
│       │   └── searchController.js
│       ├── middleware/
│       │   ├── auth.js         ← JWT protect, optional auth, socket auth
│       │   └── upload.js       ← Multer file handling
│       ├── routes/
│       │   └── index.js        ← All 50+ API routes
│       └── services/
│           ├── aiService.js    ← OpenAI integrations
│           └── socketService.js ← Socket.io real-time
│
└── flutter_app/                ← Flutter mobile app
    └── lib/
        ├── controllers/        ← ChangeNotifier state management
        │   ├── auth_controller.dart
        │   └── app_controllers.dart   ← Feed, Reels, Profile, Messages, Explore, Nav
        ├── services/
        │   ├── api_service.dart       ← Dio HTTP client with auth interceptor
        │   └── socket_service.dart    ← Socket.io real-time client
        ├── views/
        │   ├── auth/           ← Login + Register
        │   ├── home/           ← Feed + Stories
        │   ├── explore/        ← Search + Discovery
        │   ├── reels/          ← Vertical video feed
        │   ├── notifications/  ← Activity
        │   ├── profile/        ← User profile
        │   ├── messages/       ← DMs + Group chats
        │   └── create/         ← Post creation
        ├── theme/
        │   └── app_theme.dart  ← LinkUp design system
        └── main.dart           ← App entry + root scaffold
```

---

## 🚀 Getting Started

### Prerequisites
- Node.js ≥ 18
- MongoDB ≥ 6 (local or Atlas)
- Flutter SDK ≥ 3.0
- Redis (optional, for caching)

### Backend Setup

```bash
cd linkup/backend

# Install dependencies
npm install

# Configure environment
cp .env.example .env
# Edit .env with your:
# - MongoDB URI
# - JWT secrets
# - Cloudinary credentials
# - OpenAI API key

# Start development server
npm run dev
# Server: http://localhost:5000
# Socket.io: ws://localhost:5000
```

### Flutter Setup

```bash
cd linkup/flutter_app

# Install dependencies
flutter pub get

# Update API base URL in lib/services/api_service.dart
# Android emulator: http://10.0.2.2:5000/api
# iOS simulator:    http://localhost:5000/api
# Production:       https://api.linkup.app/api

# Run
flutter run
```

---

## 📡 API Reference

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Register new user |
| POST | `/api/auth/login` | Login |
| POST | `/api/auth/refresh` | Refresh access token |
| POST | `/api/auth/logout` | Logout + invalidate token |
| POST | `/api/auth/send-otp` | Send OTP to email |
| POST | `/api/auth/verify-otp` | Verify OTP |
| POST | `/api/auth/forgot-password` | Request password reset |
| POST | `/api/auth/reset-password/:token` | Reset password |
| GET | `/api/auth/me` | Get current user |
| PUT | `/api/auth/profile` | Update profile |
| PUT | `/api/auth/privacy` | Update privacy settings |

### Posts
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/posts/feed` | Personalized feed |
| GET | `/api/posts/reels` | Reels feed |
| GET | `/api/posts/stories` | Stories from following |
| GET | `/api/posts/explore` | Explore grid |
| GET | `/api/posts/trending` | Trending posts |
| POST | `/api/posts` | Create post/reel/story |
| GET | `/api/posts/:id` | Get single post |
| DELETE | `/api/posts/:id` | Delete post |
| POST | `/api/posts/:id/like` | Toggle like |
| POST | `/api/posts/:id/save` | Toggle save |
| GET | `/api/posts/:id/comments` | Get comments |
| POST | `/api/posts/:id/comments` | Add comment |
| POST | `/api/posts/:id/ai-caption` | Get AI caption suggestions |
| POST | `/api/posts/ai-hashtags` | Get AI hashtag suggestions |

### Users
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/users/:username` | Get user profile |
| GET | `/api/users/:username/posts` | Get user posts |
| GET | `/api/users/:username/followers` | Get followers |
| GET | `/api/users/:username/following` | Get following |
| POST | `/api/users/:id/follow` | Toggle follow |
| POST | `/api/users/:id/block` | Toggle block |
| GET | `/api/users/suggestions` | Get suggested users |
| GET | `/api/users/search` | Search users |
| POST | `/api/users/follow-requests/:id/accept` | Accept follow request |

### Messages
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/conversations` | Get all conversations |
| POST | `/api/conversations` | Create/get DM |
| GET | `/api/conversations/:id/messages` | Get messages |
| POST | `/api/conversations/:id/messages` | Send message |
| GET | `/api/conversations/:id/ai-suggestions` | AI reply suggestions |
| DELETE | `/api/messages/:id` | Delete message |
| POST | `/api/messages/:id/react` | React to message |

### Search
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/search` | Global search |
| GET | `/api/search/hashtag/:tag` | Hashtag posts |
| GET | `/api/search/trending` | Trending hashtags |

---

## ⚡ Real-Time (Socket.io)

### Client Events (emit)
```js
socket.emit('typing_start', { conversationId })
socket.emit('typing_stop', { conversationId })
socket.emit('message_read', { messageId, conversationId })
socket.emit('story_viewed', { storyId, authorId })
socket.emit('start_live', { streamId })
```

### Server Events (on)
```js
socket.on('new_message', message => {})
socket.on('typing', { userId, username, conversationId })
socket.on('stopped_typing', { userId, conversationId })
socket.on('message_seen', { messageId, userId })
socket.on('user_online', { userId })
socket.on('user_offline', { userId })
socket.on('live_started', { streamId, user })
```

---

## 🤖 AI Features

| Feature | Model | Endpoint |
|---------|-------|----------|
| Smart caption generation | GPT-4o | `POST /posts/:id/ai-caption` |
| Auto hashtag suggestions | GPT-4o-mini | `POST /posts/ai-hashtags` |
| Image tag detection | GPT-4o Vision | Auto on post creation |
| Alt text generation | GPT-4o Vision | Auto on post creation |
| Content moderation | OpenAI Moderation | Auto on comments |
| Comment sentiment analysis | GPT-4o-mini | Background |
| DM reply suggestions | GPT-4o-mini | `GET /conversations/:id/ai-suggestions` |
| Spam detection | GPT-4o-mini + heuristics | Auto on comments |
| User interest profiling | GPT-4o-mini | Background job |

---

## 🔒 Security

- **JWT** access tokens (30d) + refresh tokens (90d)
- **bcrypt** password hashing (12 rounds)
- **Helmet.js** security headers
- **express-mongo-sanitize** NoSQL injection prevention
- **express-rate-limit** — 100 req/15min global, 10 req/15min for auth
- **CORS** with allowlist
- **Soft delete** for content
- **Block lists** enforced at query level
- **Private account** follow request system
- **Token rotation** — up to 5 refresh tokens per user

---

## 🗄️ Database Indexes

All hot-path queries are covered by compound MongoDB indexes:
- `user: { username, email, text(username, displayName, bio), lastActive }`  
- `post: { author+createdAt, hashtags, likesCount+createdAt, type+createdAt }`
- `notification: { recipient+createdAt, recipient+isRead, TTL 90d }`
- `message: { conversation+createdAt, sender }`
- `conversation: { participants+lastActivity }`

---

## 🎯 Feature Checklist

### ✅ Complete
- Authentication (register, login, JWT, refresh, OTP)
- User profiles (bio, avatar, stats)
- Follow / unfollow / follow requests (private accounts)
- Posts (images, carousel, captions, hashtags, mentions)
- Reels (vertical video)
- Stories (24h expiry via MongoDB TTL)
- Like / save / comment system
- Real-time DMs with Socket.io
- Group conversations
- AI caption & hashtag generation
- AI content moderation
- AI reply suggestions
- Notifications (like, comment, follow, mention, etc.)
- Global search (users, posts, hashtags)
- Explore grid
- Trending hashtags
- Block users
- Report system (model)
- Saved collections
- Privacy settings

### 🔜 Roadmap
- Push notifications (Firebase)
- Live streaming (WebRTC)
- Audio posts
- Polls & quizzes in stories
- Shopping / product tags
- Creator analytics dashboard
- Admin moderation panel
- Post insights
- Link in bio tools
- Close Friends stories

---

## 🌐 Deployment

### Backend (Render / Railway / DigitalOcean)
```bash
# Build
npm install --production

# Set environment variables in your platform
# Start
npm start
```

### MongoDB Atlas
Replace `MONGO_URI` with your Atlas connection string.

### Cloudinary
Create a free account at cloudinary.com and add credentials to `.env`.

### Flutter Production Build
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

*Built with ❤️ — LinkUp © 2025*
# Linkup_v3
