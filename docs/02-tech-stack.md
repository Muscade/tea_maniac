# Tea Collection App — Technology Stack

## Decision Summary

| Слой | Технология | Альтернативы | Почему выбрана |
|------|-----------|-------------|----------------|
| UI / Cross-platform | Flutter 3.x (Dart) | React Native, KMM | Уже установлен + Android Studio; единый код для Android/iOS/Web; богатая экосистема |
| State management | Riverpod 2.x (code-gen) | BLoC, Provider | Compile-safe, хорошо масштабируется, нативная поддержка async |
| Navigation | Go Router 13.x | Auto Route | Официально рекомендован командой Flutter; поддерживает deep links и web URLs |
| Backend / DB | Firebase Firestore | Supabase, custom API | Бесплатный tier щедрый; офлайн-кэш из коробки; realtime обновления |
| Файлы / Фото | Firebase Storage | Cloudinary | Уже в Firebase-экосистеме; прямые правила доступа |
| Auth | Firebase Auth | Custom JWT | Google Sign-In + email; роли через Custom Claims |
| Serverless | Cloud Functions (Node.js 20) | — | Безопасный прокси для Claude API; Firestore triggers |
| LLM | Claude API (claude-sonnet-4-6) | OpenAI GPT-4o | Актуальная модель Anthropic; пользователь уже в экосистеме Anthropic |
| Local cache | Hive 2.x + Hive Flutter | Isar, SharedPrefs | Лёгкий, не требует FFI, работает на Web |
| Image | flutter_image_compress + cached_network_image | — | Сжатие до загрузки + кэш при просмотре |
| CI/CD | GitHub Actions | — | Бесплатно для публичных репо; flutter + firebase tools |
| Hosting (web) | Firebase Hosting | Vercel | В экосистеме; CDN; custom domain |

---

## Flutter Project Structure

```
lib/
├── core/
│   ├── constants/          # цвета, размеры, строки-ключи
│   ├── l10n/               # ARB-файлы (ru, en)
│   ├── router/             # GoRouter конфигурация
│   ├── theme/              # Material 3 тема
│   └── utils/              # extensions, formatters
├── data/
│   ├── models/             # Firestore ↔ Dart DTO (freezed + json_serializable)
│   ├── repositories/       # TeaBagRepository, BrandRepository, UserRepository
│   └── services/           # FirebaseStorageService, LlmService
├── domain/
│   ├── entities/           # чистые бизнес-объекты
│   └── use_cases/          # AddTeaBag, SearchCollection, SubmitTradeOffer …
├── features/
│   ├── collection/         # главный экран, сетка/список карточек
│   ├── item_detail/        # карточка пакетика
│   ├── add_edit_item/      # форма добавления / редактирования
│   ├── search/             # поиск + LLM-рекомендации
│   ├── trade/              # предложения обмена
│   ├── admin/              # панель администратора, справочники
│   └── settings/           # язык, тема, профиль
└── shared/
    └── widgets/            # TeaBagCard, TagChip, RatingStars, ImagePicker …
```

---

## Firebase Project Layout

```
Firestore:
  /tea_bags/{id}
  /brands/{id}
  /tea_types/{id}       (справочник)
  /users/{uid}
  /trade_offers/{id}

Storage:
  /tea_bags/{id}/original.jpg
  /tea_bags/{id}/thumbnail.jpg   (генерирует Cloud Function)

Functions:
  llmSearch            (POST) — Claude API proxy, поиск по коллекции
  llmRecommend         (POST) — рекомендации
  generateThumbnail    (Storage trigger) — авто-миниатюра
  onTradeOffer         (Firestore trigger) — уведомление администратору
```

---

## Key Flutter Packages

```yaml
dependencies:
  flutter:
    sdk: flutter
  # Firebase
  firebase_core: ^3.x
  firebase_auth: ^5.x
  cloud_firestore: ^5.x
  firebase_storage: ^12.x
  cloud_functions: ^5.x
  # State
  flutter_riverpod: ^2.x
  riverpod_annotation: ^2.x
  # Navigation
  go_router: ^13.x
  # Data
  freezed_annotation: ^2.x
  json_annotation: ^4.x
  hive_flutter: ^1.x
  # Images
  image_picker: ^1.x
  flutter_image_compress: ^2.x
  cached_network_image: ^3.x
  # UI
  flutter_staggered_grid_view: ^0.7
  shimmer: ^3.x
  photo_view: ^0.15
  # Localization
  flutter_localizations:
    sdk: flutter
  intl: ^0.19

dev_dependencies:
  build_runner: ^2.x
  riverpod_generator: ^2.x
  freezed: ^2.x
  json_serializable: ^6.x
  hive_generator: ^2.x
  flutter_test:
    sdk: flutter
  mocktail: ^1.x
```

---

## Cloud Functions (Node.js)

```
functions/
├── src/
│   ├── llm/
│   │   ├── search.ts        # Claude API — semantic search
│   │   └── recommend.ts     # Claude API — recommendations
│   ├── storage/
│   │   └── thumbnail.ts     # sharp — generate thumbnail on upload
│   └── trade/
│       └── notify.ts        # Firestore trigger — notify admin
├── package.json
└── tsconfig.json
```

Dependencies: `@anthropic-ai/sdk`, `firebase-admin`, `firebase-functions`, `sharp`.

---

## Security Rules (overview)

```
// tea_bags — read: auth; write: admin only
// brands, tea_types — read: auth; write: admin only
// users — read: own doc; write: own doc (role field: only admin can set)
// trade_offers — read: admin OR author; create: auth; update/delete: admin
```

Full rules live in `firestore.rules`. Unit-tested with `@firebase/rules-unit-testing`.

---

## Environment Configuration

| Variable | Where stored | Used by |
|---------|-------------|---------|
| `ANTHROPIC_API_KEY` | Firebase Functions secrets (`firebase functions:secrets:set`) | Cloud Functions |
| `firebase_options.dart` | Generated by `flutterfire configure`, committed (safe) | Flutter app |
| `.env.local` | gitignored | Local dev only |
