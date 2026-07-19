# Harcama Takibi

Harcama Takipçisi, günlük harcamaları kaydetmek, kategorilere göre düzenlemek, para birimine göre ayırmak ve toplam harcama dağılımını görmek için geliştirilmiş bir Flutter uygulamasıdır. Uygulama verileri cihaz içinde SQLite veritabanına kaydeder, böylece kullanıcı uygulamayı kapatsa bile kayıtlar korunur. Ayrıca özel uygulama ikonu ile cihazda daha belirgin görünür.

## Projenin Amacı

Bu projenin amacı kullanıcıların harcamalarını basit, hızlı ve anlaşılır bir arayüz ile takip edebilmesidir. Uygulama özellikle şu ihtiyaçlara odaklanır:

- Harcama ekleme
- Harcama düzenleme
- Harcamaları yıl ve ay bazında görüntüleme
- Kategoriye göre harcama dağılımını inceleme
- Harcamaları TL, Dolar ve Euro olarak kaydetme
- Para birimine göre ayrı toplamları görme
- Verileri cihaz üzerinde kalıcı olarak saklama

## Uygulama Özellikleri

- Açılışta kısa bir splash ekranı gösterir.
- Ana ekranda tüm harcamalar yıl ve ay gruplarına ayrılarak listelenir.
- Yeni harcama ekleme ekranında başlık, tutar, para birimi ve kategori bilgisi alınır.
- Harcamalar ana ekranda düzenlenebilir ve silinebilir.
- İstatistik ekranında para birimine göre ayrı toplamlar ve kategori bazlı dağılım gösterilir.
- Harcamalar SQLite veritabanında tutulur.
- Uygulama simgesi özel olarak tanımlanmış launcher icon ile değiştirilmiştir.

## Proje Yapısı

Uygulama dosyaları mantıksal olarak şu şekilde ayrılmıştır:

### `lib/`

Uygulamanın tüm Dart kodu burada yer alır.

### `lib/main.dart`

Uygulamanın giriş noktasıdır. `MaterialApp` burada kurulur, tema ayarları yapılır ve başlangıç ekranı olarak splash screen açılır.

### `lib/screens/`

Ekranların bulunduğu klasördür.

- `splash_screen.dart`: Uygulama açılırken kısa süre görünen başlangıç ekranı.
- `home_screen.dart`: Harcamaların listelendiği ana ekran.
- `add_expense_screen.dart`: Yeni harcama ekleme ekranı.
- `statistics_screen.dart`: Toplam harcama ve kategori dağılımı ekranı.

### `lib/models/`

Veri modelleri burada tanımlanır.

- `expense.dart`: Harcama verisinin yapısını temsil eder. `id`, `title`, `amount`, `category` ve `date` alanlarını içerir.
- `expense.dart`: Harcama verisinin yapısını temsil eder. `id`, `title`, `amount`, `category`, `currency` ve `date` alanlarını içerir.

### `lib/services/`

Veri erişimi ve kalıcı kayıt işlemleri için kullanılan servisler burada bulunur.

- `storage_service.dart`: SQLite veritabanını oluşturur, verileri kaydeder, okur ve silme işlemini yönetir.
- `storage_service.dart`: SQLite veritabanını oluşturur, verileri kaydeder, okur, günceller ve silme işlemini yönetir.

### `lib/widgets/`

Tekrarlanabilir arayüz parçaları burada tutulur.

- `expense_card.dart`: Tek bir harcamayı kart görünümünde gösteren bileşen.
- `expense_card.dart`: Tek bir harcamayı kart görünümünde gösteren, düzenleme ve silme işlemlerini başlatan bileşen.

### `lib/utils/`

Yardımcı sabitler ve küçük veri grupları burada yer alır.

- `categories.dart`: Harcama kategorilerinin listesi.
- `categories.dart`: Harcama kategorilerinin genişletilmiş listesi.

## Kodlama Mantığı

Uygulamanın çalışma mantığı sade bir veri akışına dayanır:

1. Uygulama açıldığında `SplashScreen` kısa süre gösterilir.
2. Ardından `HomeScreen` açılır ve kayıtlı harcamalar SQLite veritabanından çekilir.
3. Ana ekranda harcamalar yıl ve aya göre gruplanır, her grup altında ilgili harcamalar listelenir.
4. Kullanıcı yeni harcama eklemek istediğinde `AddExpenseScreen` açılır.
5. Girilen veriler doğrulandıktan sonra `Expense` modeli oluşturulur ve `StorageService` üzerinden veritabanına kaydedilir.
6. Kayıt tamamlanınca ana ekrana dönülür ve liste yenilenir.
7. Mevcut bir harcama düzenlenmek istendiğinde `AddExpenseScreen`, kayıt bilgileri ile dolu şekilde açılır ve güncelleme yapılır.
8. `StatisticsScreen`, tüm harcamaları okuyarak para birimine göre toplamları ve kategori bazlı dağılımı hesaplar.

### Veri Modeli

Harcama verileri `Expense` modeli ile temsil edilir. Model, Dart nesnesi ile veritabanı satırı arasında dönüşüm sağlayan `toMap()` ve `fromMap()` metodlarını içerir. Ayrıca her kayıt için para birimi bilgisi de tutulur.

### Veritabanı Yapısı

SQLite içinde `expenses` adlı bir tablo kullanılır. Bu tabloda şunlar tutulur:

- `id`
- `title`
- `amount`
- `category`
- `currency`
- `date`

### Ekranlar Arası Akış

- Splash ekranı -> Ana ekran
- Ana ekran -> Harcama ekleme ekranı
- Ana ekran -> Harcama düzenleme ekranı
- Ana ekran -> İstatistik ekranı
- Harcama ekleme ekranından dönüş -> Ana listenin yenilenmesi
- Harcama düzenleme ekranından dönüş -> Ana listenin yenilenmesi

## Çalıştırma

Projeyi yerel ortamda çalıştırmak için:

```bash
flutter pub get
flutter run
```

APK üretmek için:

```bash
flutter build apk --release
```

## Notlar

- Uygulama verileri cihaz içinde saklar, bulut senkronizasyonu yoktur.
- Tarih alanı veritabanında `yyyy-MM-dd` formatında tutulur.
- Kategori listesi sabit olarak tanımlanmıştır ve `utils/categories.dart` dosyasından gelir.
- Varsayılan para birimi TL'dir; kullanıcı isterse Dolar veya Euro seçebilir.
