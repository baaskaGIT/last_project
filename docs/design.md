# Загвар

## Дэлгэц ба зам

| Зам | Дэлгэц | Хэн |
|---|---|---|
| `/login` | Нэвтрэх | Нэвтрээгүй |
| `/register` | Бүртгүүлэх | Нэвтрээгүй |
| `/home` | Миний ачаа, нийт төлбөр | Хэрэглэгч |
| `/home/new` | Ачаа нэмэх | Хэрэглэгч |
| `/home/shipment/:id` | Дэлгэрэнгүй, түүх | Хэрэглэгч (зөвхөн өөрийн) |
| `/home/shipment/:id/edit` | Засах | Хэрэглэгч (зөвхөн «Бүртгүүлсэн») |
| `/admin` | Бүх ачаа, хайлт, шүүлт, төлвийн тоо | Админ |
| `/admin/shipment/:id` | Жин, төлөв, түүх | Админ |

Router-ийн redirect: нэвтрээгүй бол `/login`; хэрэглэгч `/admin...` руу очвол `/home`; админ `/home...` руу очвол `/admin`.

## Хүснэгтүүд

```mermaid
erDiagram
    users ||--o{ shipments : "owner_id"
    shipments ||--|{ status_history : "shipment_id"
    users {
        INTEGER id PK
        TEXT name
        TEXT phone UK
        TEXT password_hash
        TEXT password_salt
        TEXT role "customer | admin"
        TEXT created_at
        TEXT cloud_uid "Firebase uid"
    }
    shipments {
        INTEGER id PK
        TEXT track_code UK
        TEXT description
        INTEGER owner_id FK
        TEXT status
        REAL weight_kg "0 < x <= 1000, null = жинлээгүй"
        INTEGER price "null = бодогдоогүй"
        TEXT created_at
    }
    status_history {
        INTEGER id PK
        INTEGER shipment_id FK
        TEXT status
        TEXT changed_at
    }
```

## Firestore

| Баримт | Талбар |
|---|---|
| `users/{uid}` | name, phone, role |
| `shipments/{трак код}` | description, ownerUid, ownerName, ownerPhone, status, weightKg, price, history {төлөв: огноо} |

| Үйлдэл | Хэрэглэгч | Админ |
|---|---|---|
| Унших | Зөвхөн өөрийн | Бүгд |
| Үүсгэх | «Бүртгүүлсэн» төлөвтэй, жин, үнэгүй | Үгүй |
| Тайлбар засах, устгах | «Бүртгүүлсэн» төлөвт | Үгүй |
| Жин, үнэ | Үгүй | «Агуулахад ирсэн» төлөвт, үнэ тарифтай таарах |
| Төлөв | Үгүй | Зөвхөн дараагийн алхам |

## Төлөвийн шилжилт

```mermaid
stateDiagram-v2
    [*] --> Бүртгүүлсэн
    Бүртгүүлсэн --> Агуулахад_ирсэн
    Агуулахад_ирсэн --> Тээвэрлэж_байна : жин бүртгэсэн бол
    Тээвэрлэж_байна --> УБ_д_ирсэн
    УБ_д_ирсэн --> Олгосон
    Олгосон --> [*]
```

## Давхарга

`screens` → `providers` → `data` → SQLite / Firebase. `core` дүрэм, `models` нь Flutter-ээс хамааралгүй цэвэр Dart.
