# Tea Collection App — Data Model

## Firestore Collections

---

### `/tea_bags/{teaBagId}`

Основная коллекция — каждый документ описывает один вид пакетика.

```jsonc
{
  // Идентификация
  "id": "string",              // auto-id Firestore
  "brandId": "string",         // ref → /brands/{id}
  "name": "string",            // название чая (напр. "Natural Rooibos")
  "variety": "string | null",  // сорт/серия (напр. "Darjeeling FTGFOP1")

  // Классификация
  "teaTypeId": "string",       // ref → /tea_types/{id}
  "manufacturer": "string | null",
  "countryOfOrigin": "string | null",   // ISO 3166-1 alpha-2 (напр. "LK", "CN")

  // Медиа
  "photoUrl": "string",        // Firebase Storage full URL
  "thumbnailUrl": "string",    // 200×200 px, генерирует Cloud Function

  // Количество
  "quantity": "number",        // целое ≥ 0; 0 = «был, но нет экземпляров»

  // Происхождение
  "acquisition": {
    "source": "string | null",   // «подарок», «купил в Вене», «обмен»
    "date": "Timestamp | null",
    "location": "string | null", // свободный текст
    "notes": "string | null"
  },

  // Оценки
  "ratings": {
    "packaging": "number | null",  // 1–5
    "taste": "number | null",      // 1–5; null = не пробовал
    "tasted": "boolean"            // false по умолчанию
  },

  // Теги и текст
  "tags": ["string"],          // массив строк в lowercase (напр. ["green","china","gift"])
  "comments": "string | null",

  // Поисковый индекс (заполняется автоматически при сохранении)
  "searchTokens": ["string"],  // lowercase токены: brand + name + variety + tags

  // Служебные
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp",
  "createdBy": "string"        // uid пользователя
}
```

**Индексы Firestore:**
- Composite: `(teaTypeId ASC, name ASC)` — фильтр по типу
- Composite: `(brandId ASC, name ASC)` — фильтр по бренду
- Composite: `(ratings.packaging DESC, createdAt DESC)` — сортировка по рейтингу
- Array-contains: `searchTokens` — текстовый поиск

---

### `/brands/{brandId}`

```jsonc
{
  "id": "string",
  "name": "string",           // напр. "Dilmah"
  "country": "string | null", // ISO 3166-1 alpha-2
  "website": "string | null",
  "logoUrl": "string | null",
  "notes": "string | null",
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

---

### `/tea_types/{typeId}`

Справочник типов чая (предзаполнен, управляется администратором).

```jsonc
{
  "id": "string",
  "nameRu": "string",      // напр. "Зелёный чай"
  "nameEn": "string",      // напр. "Green Tea"
  "icon": "string",        // emoji или имя иконки (напр. "🍵")
  "sortOrder": "number",   // для упорядочивания в фильтре
  "colorHex": "string"     // цвет чипа/бейджа (напр. "#4CAF50")
}
```

**Предустановленные значения:**

| id | nameRu | nameEn | icon |
|----|--------|--------|------|
| `black` | Чёрный чай | Black Tea | 🫖 |
| `green` | Зелёный чай | Green Tea | 🍵 |
| `white` | Белый чай | White Tea | ☕ |
| `oolong` | Улун | Oolong Tea | 🍃 |
| `pu_erh` | Пуэр | Pu-erh Tea | 🏺 |
| `yellow` | Жёлтый чай | Yellow Tea | 🌼 |
| `herbal` | Травяной | Herbal Infusion | 🌿 |
| `fruit` | Фруктовый | Fruit Tea | 🍒 |
| `rooibos` | Ройбуш | Rooibos | 🌺 |
| `blend` | Купаж | Blend | 🎨 |
| `mate` | Мате | Mate | 🧉 |

---

### `/users/{uid}`

```jsonc
{
  "uid": "string",              // совпадает с Firebase Auth UID
  "email": "string",
  "displayName": "string",
  "avatarUrl": "string | null",
  "role": "admin | viewer",     // Custom Claim + дублируется здесь для UI
  "isActive": "boolean",
  "wishlist": ["string"],       // array of tea_bag ids
  "createdAt": "Timestamp",
  "lastSeenAt": "Timestamp"
}
```

> **Роль** устанавливается через Firebase Admin SDK (Custom Claims) и дублируется в документе пользователя для быстрого UI-рендера. Security Rules проверяют только Custom Claim.

---

### `/trade_offers/{offerId}`

```jsonc
{
  "id": "string",
  "fromUserId": "string",       // uid отправителя
  "fromUserName": "string",     // snapshot имени на момент отправки
  "targetTeaBagId": "string",   // что хочет получить
  "targetTeaBagName": "string", // snapshot
  "offeredTeaBagIds": ["string"], // что предлагает взамен (может быть пустым)
  "message": "string | null",
  "status": "pending | accepted | declined | counter_offered",
  "adminReply": "string | null",
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp",
  "readByAdmin": "boolean"
}
```

---

## Storage Bucket Layout

```
gs://<project>.firebasestorage.app/
└── tea_bags/
    └── {teaBagId}/
        ├── original.jpg      (загружается клиентом, ≤ 500 КБ)
        └── thumbnail.jpg     (200×200, генерирует Cloud Function generateThumbnail)
```

---

## Firestore Security Rules (псевдокод)

```javascript
// tea_bags
match /tea_bags/{id} {
  allow read: if request.auth != null;
  allow write: if isAdmin();
}

// brands, tea_types
match /brands/{id} {
  allow read: if request.auth != null;
  allow write: if isAdmin();
}

// users
match /users/{uid} {
  allow read: if request.auth.uid == uid || isAdmin();
  allow update: if request.auth.uid == uid
    && !request.resource.data.diff(resource.data).affectedKeys().hasAny(['role']);
  allow write: if isAdmin();
}

// trade_offers
match /trade_offers/{id} {
  allow read: if isAdmin() || request.auth.uid == resource.data.fromUserId;
  allow create: if request.auth != null;
  allow update, delete: if isAdmin();
}

function isAdmin() {
  return request.auth.token.role == 'admin';
}
```

---

## Локальный кэш (Hive)

| Box | Ключ | Значение | Описание |
|-----|------|----------|----------|
| `settings` | `viewMode` | `string` | grid / list / byBrand / byType |
| `settings` | `sortBy` | `string` | last_added / name / brand / rating |
| `settings` | `locale` | `string` | ru / en |
| `settings` | `theme` | `string` | light / dark / system |
| `cache` | `lastSyncAt` | `int` (epoch ms) | время последней синхронизации |
