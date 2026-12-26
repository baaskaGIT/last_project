# Карго: ачаа бүртгэл, хяналтын апп

Гадаадаас ирж буй ачааг бүртгэж, явцыг нь хянах Flutter апп. Мобайл апп хөгжүүлэлт хичээлийн улирлын кодын даалгавар.

- Оюутны код: **23B1NUM0133**
- Тариф: 2500 + 100 × 3 = **2800₮ / кг**, доод үнэ 3000₮

## Туршилтын админ

Утас **99999999**, нууц үг **admin123**. Өгөгдлийн сан анх үүсэхэд бэлэн болно. Аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой.

## Ажиллуулах

    flutter pub get
    flutter run
    flutter test
    flutter analyze

## Явц

- [x] 1-р өдөр: төсөл, модель, системийн дүрэм, SQLite схем, unit тест
- [x] 2-р өдөр: бүртгүүлэх, нэвтрэх, роль, router-ийн хамгаалалт
- [x] 3-р өдөр: хэрэглэгчийн ба админы хэсэг
- [ ] 4-р өдөр: Firebase, Security Rules, widget тест, APK, README

## Хавтасны бүтэц

    lib/
    ├── main.dart, app.dart   # эхлэл
    ├── core/                 # router, үнэ, төлөв ба эрхийн дүрэм, validator, нууц үгийн hash
    ├── models/               # AppUser, Shipment, ShipmentStatus, StatusEvent
    ├── data/                 # AuthRepository, ShipmentRepository (эрх, дүрэм шалгана)
    │   └── local/            # SQLite (AppDatabase, UserDao, ShipmentDao), SessionStorage
    ├── providers/            # Auth, хэрэглэгчийн ба админы жагсаалт, дэлгэрэнгүй; LoadState
    ├── screens/              # login, register, дэлгэрэнгүй, customer/, admin/
    └── widgets/              # форм, карт, төлөвийн түүх, ачаалж буй/алдаа/хоосон төлөв
    test/                     # unit ба widget тест
    docs/design.md            # дэлгэц, зам, хүснэгтийн загвар

## Нэмэлт сан

| Сан | Шалтгаан |
|---|---|
| crypto | Нууц үгийг PBKDF2-HMAC-SHA256-аар hash болгох |
| shared_preferences | Нэвтэрсэн хэрэглэгчийн id-г хадгалж, апп дахин нээхэд сэргээх |
| path | Сангийн файлын замыг зөв угсрах |
| sqflite_common_ffi (dev) | SQLite-ийг утасгүйгээр компьютер дээр тестлэх |

## Ашигласан хэрэгсэл

- Claude (AI): төлөвлөлт, код, тест, баримт бичихэд ашигласан.
