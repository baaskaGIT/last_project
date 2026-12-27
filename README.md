# Карго: ачаа бүртгэл, хяналтын апп

Гадаадаас ирж буй ачааг бүртгэж, явцыг нь хянах Flutter апп. Мобайл апп хөгжүүлэлт хичээлийн улирлын кодын даалгавар.

- Оюутны код: **23B1NUM0133**
- Тариф: 2500 + 100 × 3 = **2800₮ / кг**, доод үнэ 3000₮

## Туршилтын админ

Утас **99999999**, нууц үг **admin123**. SQLite сан анх үүсэхэд бэлэн болно, Firebase дээр мөн бүртгэлтэй. Аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой.

## Дэлгэц

| Нэвтрэх | Миний ачаа | Дэлгэрэнгүй, түүх |
|---|---|---|
| ![](screenshots/login.png) | ![](screenshots/customer_home.png) | ![](screenshots/customer_details.png) |

| Админ: бүх ачаа | Админ: жин бүртгэх | Админ: төлөв урагшлуулах |
|---|---|---|
| ![](screenshots/admin_home.png) | ![](screenshots/admin_weight.png) | ![](screenshots/admin_details.png) |

## Ажиллуулах

    flutter pub get
    flutter run                    # Android утас эсвэл emulator
    flutter test
    flutter analyze
    flutter build apk --release    # build/app/outputs/flutter-apk/app-release.apk

Бүртгүүлэх, ачаа нэмэх, төлөв солиход интернэт хэрэгтэй. Интернэтгүй үед сүүлд татсан өгөгдөл харагдана.

## Хавтасны бүтэц

    lib/
    ├── main.dart, app.dart   # эхлэл: Firebase, SQLite нээх, provider-ууд
    ├── firebase_options.dart # Firebase төслийн тохиргоо
    ├── core/                 # router, үнэ, төлөв ба эрхийн дүрэм, validator, нууц үгийн hash
    ├── models/               # AppUser, Shipment, ShipmentStatus, StatusEvent
    ├── data/                 # AuthRepository, ShipmentRepository (эрх, дүрэм шалгана)
    │   ├── local/            # SQLite (AppDatabase, UserDao, ShipmentDao), SessionStorage
    │   └── cloud/            # Firebase Auth, Firestore
    ├── providers/            # Auth, хэрэглэгчийн ба админы жагсаалт, дэлгэрэнгүй; LoadState
    ├── screens/              # login, register, дэлгэрэнгүй, customer/, admin/
    └── widgets/              # форм, карт, төлөвийн түүх, ачаалж буй/алдаа/хоосон төлөв
    test/                     # unit ба widget тест
    firestore.rules           # Firestore Security Rules
    docs/design.md            # дэлгэц, зам, хүснэгтийн загвар

## Өгөгдөл хэрхэн хадгалагддаг вэ

- **Firestore** нь бүх утсанд нийтлэг эх сурвалж. Ачааны баримтын id нь трак код тул код системд давхардахгүй.
- **SQLite** нь утсан дээрх хуулбар. Дэлгэц үргэлж SQLite-аас уншина, хайлт, шүүлт, тоо, нийт төлбөрийг SQL-ээр бодно.
- Бичих дараалал: дүрэм шалгах → Firestore → амжилттай бол SQLite. Төлөв ба түүхийг нэг transaction-д бичнэ.
- Нэвтрэлтийг Firebase Auth шалгана (утсыг `99112233@cargo.example` хэлбэрт оруулна). SQLite-д нууц үгийн зөвхөн salt-тай PBKDF2 hash хадгалж, интернэтгүй үед нэвтрэхэд ашиглана.
- Ролийг `firestore.rules` хамгаална: аппаас зөвхөн `customer` үүснэ, ролийг солих боломжгүй. Төлөвийг нэг алхмаар урагшлуулах, жин, үнийн дүрмийг сервер талд мөн шалгана.

## Нэмэлт сан

| Сан | Шалтгаан |
|---|---|
| provider, go_router, sqflite | Даалгаврын шаардлага |
| firebase_core, firebase_auth, cloud_firestore | Даалгаврын шаардлага: нэвтрэлт, үүлэн өгөгдөл, Security Rules |
| crypto | Нууц үгийг PBKDF2-HMAC-SHA256-аар hash болгох |
| shared_preferences | Нэвтэрсэн хэрэглэгчийн id-г хадгалж, апп дахин нээхэд сэргээх |
| path | Сангийн файлын замыг зөв угсрах |
| sqflite_common_ffi (dev) | SQLite-ийг утасгүйгээр компьютер дээр тестлэх |

## Хийж амжаагүй зүйл

- Өөрчлөлт бодит хугацаанд автоматаар ирдэггүй: «Шинэчлэх» товч дарж эсвэл жагсаалтыг доош татаж шинэчилнэ.
- Интернэтгүй үед хийсэн өөрчлөлтийг дараалалд хадгалж, хожим илгээх боломжгүй: шууд алдаа харуулна.
- Нууц үг сэргээх, солих хэсэг байхгүй.
- Release APK debug түлхүүрээр гарын үсэг зурсан, аппын дүрс Flutter-ийн анхдагч хэвээр.

## Ашигласан хэрэгсэл

- Claude (AI): төлөвлөлт, код, тест, баримт бичихэд ашигласан.
- Лекц, лабораторийн ажил (ShopLite): давхаргын бүтэц, Firebase холбох дараалал.
