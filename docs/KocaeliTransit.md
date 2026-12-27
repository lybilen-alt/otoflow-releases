# Kocaeli Ulaşım — Kocaeli Toplu Taşıma iOS Uygulaması

Kocaeli toplu taşıma hatları için modern, hızlı ve kullanıcı dostu bir iOS
uygulaması. Kullanıcılar otobüs, tramvay ve
diğer hatların güzergâhlarına, duraklarına ve sefer saatlerine kolayca
ulaşabilir.

> **Veri durumu:** Resmi bir API doğrulanmadı. Uygulama
> `https://www.kocaeli.bel.tr/api/hatlar` adresini dener; bu adres bir
> varsayımdır. Veri alınamazsa önce önbelleğe, o da yoksa uygulamanın içindeki
> yerel **örnek** veriye düşülür. Örnek sefer saatleri ve duraklar gerçek
> tarife değildir.

## Öne Çıkan Özellikler

- **Ana Sayfa** — Tüm hatlar kart görünümünde; hat numarasına göre sıralama,
  anlık arama ve ulaşım türüne göre filtreleme.
- **Arama** — Hat numarası, hat adı veya durak/güzergâh adıyla; Türkçe
  karakterlere duyarsız, anlık sonuçlar. Son aramalar önerilir.
- **Hat Detayı** — Güzergâh, gidiş/dönüş bilgisi, durak listesi, sefer saatleri,
  hat uzunluğu, tahmini süre ve harita üzerinde güzergâh gösterimi.
- **Harita / Yakınım** — Apple Maps entegrasyonu, durak pinleri, kullanıcının
  konumu, yakın durakların listesi ve duraklara yürüyüş rotası.
- **Favoriler** — Favori hat ekleme, düzenleme (silme/sıralama) ve tek dokunuşla
  erişim (SwiftData ile kalıcı).
- **Ayarlar** — Açık/Koyu/Sistem tema, yazı tipi boyutu, bildirim tercihi,
  otomatik veri yenileme ve önbellek yönetimi.

## Teknik Özellikler

| Alan | Teknoloji |
|------|-----------|
| Dil | Swift 6 |
| Arayüz | SwiftUI |
| Minimum sürüm | iOS 18 |
| Mimari | MVVM |
| Ağ | URLSession (async/await) |
| Veri modeli | Codable |
| Yerel saklama | SwiftData |
| Bağımlılık yönetimi | Swift Package Manager (harici bağımlılık yok) |
| Harita | MapKit / Apple Maps |
| Konum | CoreLocation |

## Mimari

Uygulama katmanlı ve MVVM tabanlı bir mimari kullanır:

```
KocaeliTransit/
├── App/                    # Giriş noktası ve bağımlılık kapsayıcısı (AppEnvironment)
├── Models/                 # Codable domain modelleri + SwiftData kalıcı modelleri
│   └── Persistence/        # FavoriteLine, RecentSearch (SwiftData)
├── Networking/             # APIClient, Endpoint, NetworkError, NetworkMonitor
├── Repository/             # TransitRepository (tek veri erişim noktası)
├── Services/               # CacheService, FavoritesService, RecentSearchService, LocationManager
├── Features/               # Ekranlar (her biri View + ViewModel + Components)
│   ├── Home/               # Ana sayfa (listeleme, arama, filtreleme)
│   ├── LineDetail/         # Hat detayı (durak, sefer, harita)
│   ├── Map/                # Yakınımdaki duraklar
│   ├── Favorites/          # Favoriler
│   ├── Settings/           # Ayarlar
│   └── Root/               # Sekme çubuğu
├── DesignSystem/           # Tasarım belirteçleri ve yeniden kullanılabilir bileşenler
├── Utilities/              # AppSettings, uzantılar, örnek veriler
└── Resources/              # Assets.xcassets
```

### Veri Akışı ve Dayanıklılık

`TransitRepository` akıllı bir geri düşüş (fallback) stratejisi uygular:

1. **Taze önbellek** varsa anında döndürülür (gereksiz ağ isteği yok).
2. Yoksa **ağdan** güncel veri çekilir ve önbellek tazelenir.
3. Ağ başarısızsa **bayat önbelleğe** düşülür (çevrimdışı çalışma).
4. Önbellek de yoksa **yerel örnek verilere** düşülür — kullanıcı asla boş
   ekran görmez.

Bu sayede uygulama çevrimdışıyken bile kullanılabilir ve ağ hataları kullanıcı
dostu mesajlarla yönetilir.

> **Not:** Kocaeli B.B. resmi bir açık REST API'si yayımladığında, yalnızca
> `Networking/Endpoint.swift` içindeki uç noktaların güncellenmesi yeterlidir;
> geri kalan katmanlar değişmeden çalışır. Şu an gerçek uç nokta erişilebilir
> olmadığında uygulama otomatik olarak yerel örnek verilere düşer.

## Kod Kalitesi

- **SOLID** ilkeleri: protokol tabanlı bağımlılıklar (`APIClientProtocol`,
  `CacheServiceProtocol`, `TransitRepositoryProtocol`) ile tersine çevirme ve
  test edilebilirlik.
- Her bileşen **tek bir sorumluluğa** sahiptir (SRP).
- Swift 6 **strict concurrency** uyumlu (`Sendable`, `@MainActor`, aktörler).
- Açıklayıcı Türkçe yorumlarla desteklenmiştir.

## Erişilebilirlik ve Deneyim

- Dark Mode ve Dynamic Type tam desteği.
- VoiceOver için anlamlı erişilebilirlik etiketleri.
- Apple Human Interface Guidelines'a uygun, akıcı animasyonlu modern tasarım.
- Lazy loading (`LazyVStack`, `LazyVGrid`) ile yüksek liste performansı.

## Testler

`KocaeliTransitTests` hedefi, Swift Testing çatısıyla yazılmış birim testleri
içerir:

- **ModelTests** — arama eşleştirme, sıralama, Türkçe normalleştirme.
- **ScheduleTests** — gün tipi hesabı, bir sonraki sefer, Codable dönüşü.
- **RepositoryTests** — ağ/önbellek/örnek veri geri düşüş stratejisi (mock'larla).
- **DecodingTests** — esnek JSON çözümleme (alternatif alan adları).

## Çalıştırma

1. `KocaeliTransit.xcodeproj` dosyasını **Xcode 16 veya üzeri** ile açın.
2. Bir iOS 18 simülatörü veya cihazı seçin.
3. **Run** (⌘R). Konum tabanlı özellikler için simülatörde bir konum ayarlayın.

Harici bağımlılık yoktur. Derleme ve testler, `KocaeliTransit iOS` GitHub Actions
iş akışında (macOS 15, Xcode 16.4, iOS 18 simülatörü) çalıştırılır.

## Yol Haritası (Gelecek Özellikler)

- Gerçek zamanlı araç takibi ve otobüsün anlık konumu
- QR kod ile bilet işlemleri
- Durak bazlı bildirimler ve Live Activities
- Widget, Apple Watch, CarPlay ve Siri Kestirmeleri desteği
- Çoklu dil ve Apple Intelligence entegrasyonu
