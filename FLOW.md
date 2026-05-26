# Alur Kerja Aplikasi (Application Flow) - kuistpm

Dokumen ini menjelaskan alur (flow) aplikasi Toko Elektronik berbasis Flutter dari masuk hingga keluar, mekanisme pengiriman data antar-halaman, serta perilaku state di dalamnya.

---

## 1. Diagram Alur (Flowchart)

```mermaid
graph TD
    Start([Mulai Aplikasi]) --> Main[main.dart]
    Main -->|Mengatur halaman awal| Login[LoginPage]
    
    %% Alur Login
    Login --> Input[Input NIM & Password]
    Input --> Validasi{Validasi NIM & Password?}
    Validasi -->|Salah| Salah[1. Border Input jadi Merah <br> 2. Muncul SnackBar Gagal <br> 3. User tetap di LoginPage]
    Salah --> Input
    Validasi -->|Benar: NIM 123230145 / kuis_123230145| Sukses[1. Muncul SnackBar Berhasil <br> 2. Navigator.pushReplacement]
    
    %% Alur Home
    Sukses --> Home[HomePage]
    Home -->|Menampilkan list produk elektronik| List[ListView.builder]
    
    %% Pilihan di Home
    List -->|Pilih item produk| Detail[DetailPage]
    Home -->|Klik tombol Logout di AppBar| Logout[Navigator.pushReplacement]
    Logout --> Login
    
    %% Alur Detail
    Detail -->|Menampilkan info lengkap produk| DetailInfo[Gambar, Nama, Rating, Deskripsi, Kategori]
    DetailInfo -->|Klik Back Arrow| Home
    DetailInfo -->|Klik Tombol Favorite| FavAction[1. Balikkan nilai product.isFavorite <br> 2. Tampilkan SnackBar status favoriting]
```

---

## 2. Struktur Folder & Peran File Utama
Aplikasi menggunakan pembagian folder standar Flutter:
* **`lib/main.dart`** : Entry point utama aplikasi. Mengonfigurasi tema global (menggunakan `Colors.blueGrey` untuk AppBar) dan mengatur `LoginPage` sebagai halaman pertama.
* **`lib/models/product.dart`** : Berisi blueprint kelas `Product` dan inisialisasi data dummy elektronik di dalam variabel `List<Product> products`.
* **`lib/pages/login_page.dart`** : Mengontrol autentikasi pengguna dengan kredensial hardcoded.
* **`lib/pages/home_page.dart`** : Menyajikan daftar produk secara dinamis menggunakan `ListView.builder`.
* **`lib/pages/detail_page.dart`** : Menampilkan informasi terperinci produk terpilih dan fitur interaksi favorit.

---

## 3. Penjelasan Alur Halaman demi Halaman

### A. Inisialisasi Aplikasi (`main.dart`)
1. Aplikasi dimulai di fungsi `main()`, yang memanggil widget `MyApp`.
2. Di dalam `MaterialApp`, properti `home` diset ke `LoginPage()`.
3. Tema AppBar diatur menggunakan `Colors.blueGrey` sebagai warna latar belakang dengan teks putih.

### B. Autentikasi Pengguna (`login_page.dart`)
1. **Tampilan & Input**:
   * Menampilkan logo (`assets/logo.png`), input field `Username` (NIM), input field `Password`, dan tombol **Login**.
   * Memakai `_usernameController` dan `_passwordController` untuk membaca input pengguna.
2. **Proses Validasi & Fitur Lock (`_login`)**:
   * Kredensial masuk yang valid didefinisikan secara statis:
     * **Username**: `123230145`
     * **Password**: `kuis_123230145`
   * **Skenario Sukses**:
     * Status `_isLoginFailed` diset ke `false`.
     * Variabel hitungan `_failedAttempts` direset kembali ke `0`.
     * Menampilkan `SnackBar` sukses berwarna **biru** ("Login Berhasil Brok").
     * Melakukan perpindahan halaman ke `HomePage` menggunakan `Navigator.pushReplacement()`.
       > [!NOTE]
       > Penggunaan `pushReplacement` menggantikan halaman login di stack navigasi saat ini. Ini mencegah pengguna kembali ke halaman login saat menekan tombol "Back" fisik di HP mereka setelah berhasil masuk.
   * **Skenario Gagal**:
     * Variabel `_failedAttempts` akan bertambah 1 (`_failedAttempts++`).
     * Status `_isLoginFailed` diset ke `true`, memicu *rebuild* UI untuk mewarnai border input menjadi **merah**.
     * **Jika gagal kurang dari 3 kali**:
       * Menampilkan `SnackBar` error berwarna **merah** dengan informasi sisa percobaan (`3 - _failedAttempts`).
     * **Jika gagal mencapai 3 kali**:
       * Variabel `_isLocked` diset ke `true`.
       * Menampilkan `SnackBar` hitam ("Aplikasi Terkunci! Lu gagal login 3 kali.").
       * **Efek Penguncian UI**:
         * Input field `Username` dan `Password` dinonaktifkan (`enabled: !_isLocked`).
         * Tombol login dinonaktifkan (`onPressed: null`) dan teks berubah menjadi "Terkunci".
         * Menampilkan sebuah widget **Card merah** berisi peringatan *"Aplikasi Terkunci! Hubungi admin karena gagal login 3 kali."* tepat di atas kolom input.

### C. Halaman Utama (`home_page.dart`)
1. **Memuat Daftar Produk**:
   * Membaca list global `products` dari `lib/models/product.dart`.
   * Menggunakan widget `ListView.builder` untuk menampilkan data secara efisien sesuai dengan jumlah item yang ada (`products.length`).
2. **Informasi dalam Card**:
   * Setiap item dibungkus dalam `Card` dengan elevasi bayangan `2`.
   * Menampilkan gambar mini (`Image.network`), nama produk (tebal), harga produk (warna hijau), dan rating produk (warna oranye).
3. **Interaksi & Navigasi**:
   * **Klik Item**: Mengetuk item (`onTap`) akan mengarahkan pengguna ke `DetailPage` menggunakan `Navigator.push()`, dengan menyuntikkan objek produk yang dipilih: `DetailPage(product: product)`.
   * **Logout**: Mengetuk icon logout (`Icons.logout`) di kanan atas AppBar mengembalikan pengguna ke `LoginPage` menggunakan `Navigator.pushReplacement()`.

### D. Deskripsi Lengkap & Favorit (`detail_page.dart`)
1. **Penerimaan Parameter**:
   * Halaman ini merupakan `StatelessWidget` yang membutuhkan data objek `Product` di konstruktornya.
2. **Penyajian Data**:
   * Menampilkan gambar beresolusi lebih besar di bagian atas dengan rasio gambar disesuaikan (`BoxFit.contain`).
   * Menampilkan nama, rating, harga, teks deskripsi lengkap, serta kategori produk.
3. **Tombol Favorit**:
   * Tombol berbentuk ikon hati berada di AppBar kanan atas. Warnanya berubah secara dinamis berdasarkan nilai boolean `product.isFavorite` (Merah jika `true`, Abu-abu jika `false`).
   * Ketika tombol ditekan:
     * Nilai boolean diubah dengan operasi inversi: `product.isFavorite = !product.isFavorite`.
     * Memunculkan `SnackBar` dinamis bertuliskan `"Added to favorites"` atau `"Removed from favorites"`.
     * **Catatan Penting Mengenai State**:
       > [!WARNING]
       > Karena `DetailPage` dibuat sebagai `StatelessWidget`, menekan ikon favorit tidak akan langsung mengubah warna ikon hati di layar secara instan. UI baru akan terperbarui (re-render) setelah Anda kembali ke `HomePage` lalu masuk kembali ke `DetailPage` tersebut.

---

## 4. Mekanisme Pengiriman Data (Data Passing)

Data di dalam aplikasi mengalir menggunakan kombinasi **Global State** dan **Constructor Injection**:
1. **Global State**: Variabel list `products` dideklarasikan secara global di `lib/models/product.dart`. Semua halaman mengimpor file ini sehingga mereka mengakses referensi memori yang sama.
2. **Constructor Injection**: Ketika item di `HomePage` ditekan, instansi objek `Product` dari list diteruskan langsung ke konstruktor `DetailPage`. Karena objek di Dart dioper dengan sistem *pass-by-reference*, perubahan properti `isFavorite` yang dilakukan di `DetailPage` akan langsung memperbarui objek asli yang ada dalam daftar global `products` tersebut.
