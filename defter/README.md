# Haftalık defter

İki kişinin her hafta okuduğu, dinlediği ve izlediği şeylerin bıraktığı hisleri yazdığı ortak defter.
Düz HTML, derleme yok. Veriler Supabase'de, sayfa GitHub Pages'te durur.

## Kurulum

1. **Supabase:** yeni proje aç, `supabase/kurulum.sql` dosyasını SQL Editor'de çalıştır.
2. **Hesaplar:** Authentication > Users > Add user > Create new user. Kendin ve arkadaşın için birer e-posta
   ve şifre oluştur, "Auto Confirm User"ı işaretle. Sonra Authentication ayarlarından
   "Allow new users to sign up"ı kapat; böylece bu ikiniz dışında kimse hesap açamaz.
3. **Bağlantı:** Project Settings > API sayfasındaki Project URL ve `anon` (publishable) anahtarı
   `config.js` dosyasına yaz.
4. **Yayın:** repoyu GitHub'a at, Settings > Pages > Branch: `main` / `(root)` seç.
5. Telefonda adresi Safari'de aç, Paylaş > Ana Ekrana Ekle.

`config.js`'teki anahtar herkese açık olabilir; veriyi giriş zorunluluğu ve `kurulum.sql`'deki
satır kuralları korur. Asla `service_role` anahtarını koyma.

`config.js` boşsa defter yerel modda açılır: yazdıkların kaydedilmez, sadece deneme içindir.
