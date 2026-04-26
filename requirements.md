# Dokumen Requirements

## Pendahuluan

Panda Purchasing adalah aplikasi mobile kasir dan manajemen inventori berbasis Flutter (Android) yang dirancang untuk UMKM kuliner. Aplikasi ini mengelola transaksi penjualan, stok bahan baku, dan laporan analitik untuk bisnis makanan kukus/bakar/mentai. Sistem terdiri dari aplikasi mobile Flutter yang berkomunikasi dengan backend Supabase (PostgreSQL dengan Row Level Security, Authentication, dan Realtime capabilities).

Terdapat dua peran pengguna: **Owner** (pemilik usaha) yang memiliki akses penuh termasuk analitik dan manajemen, serta **Pekerja** (karyawan) yang memiliki akses terbatas pada operasional kasir dan pemantauan stok harian.

## Glosarium

- **Aplikasi**: Aplikasi mobile Panda Purchasing (Flutter/Android)
- **Sistem**: Keseluruhan sistem Panda Purchasing termasuk aplikasi mobile dan backend Supabase
- **Backend**: Supabase platform dengan PostgreSQL database, Row Level Security (RLS), Authentication, dan Realtime capabilities
- **Owner**: Pengguna dengan peran pemilik usaha, memiliki akses penuh ke seluruh fitur
- **Pekerja**: Pengguna dengan peran karyawan, memiliki akses terbatas pada kasir dan stok harian
- **Kasir**: Modul pencatatan transaksi penjualan
- **Produk**: Item yang dijual, terdiri dari tipe dan varian
- **Tipe Produk**: Kategori produk — Kukus Kecil (isi 4), Kukus Besar (isi 4), atau Mentai (isi 6)
- **Varian**: Pilihan rasa/bahan pada setiap produk — Ayam Ori, Ayam Udang, Smokebeef, Keju, Nori, Lumpia, Mix
- **Varian Mix**: Varian khusus yang memungkinkan pemilihan hingga 4 bahan baku berbeda dalam satu porsi
- **Bahan Baku**: Komponen inventori yang digunakan untuk membuat produk — Ayam Original, Ayam Udang, Smokebeef, Keju, Nori, Lumpia Kulit Tahu
- **Stok**: Jumlah satuan (pcs) bahan baku yang tersedia
- **Restock**: Penambahan stok bahan baku
- **Stok Rusak**: Pengurangan stok akibat bahan baku rusak atau basi, tidak dicatat sebagai penjualan
- **Transaksi**: Satu catatan penjualan yang berisi produk, varian, jumlah, dan waktu
- **Dashboard**: Halaman utama yang menampilkan ringkasan informasi penting
- **Indikator Warna**: Penanda visual merah pada stok yang berada di bawah ambang batas minimum
- **Ambang Batas Minimum**: Jumlah stok minimum sebesar 20 pcs; stok di bawah nilai ini memicu indikator merah
- **Provider/Riverpod**: Library state management Flutter yang digunakan dalam aplikasi

---

## Requirements

### Requirement 1: Autentikasi Pengguna

**User Story:** Sebagai pengguna (Owner atau Pekerja), saya ingin masuk ke aplikasi menggunakan kredensial saya, sehingga hanya pengguna yang berwenang yang dapat mengakses sistem.

#### Acceptance Criteria

1. THE Aplikasi SHALL menampilkan halaman login sebagai halaman pertama saat aplikasi dibuka tanpa sesi aktif.
2. WHEN pengguna memasukkan username dan password yang valid lalu menekan tombol login, THE Aplikasi SHALL mengautentikasi pengguna melalui Supabase Auth dan mengarahkan pengguna ke dashboard sesuai perannya.
3. IF pengguna memasukkan username atau password yang tidak valid, THEN THE Aplikasi SHALL menampilkan pesan kesalahan "Username atau password salah" tanpa memberikan informasi detail tentang field mana yang salah.
4. WHEN pengguna berhasil login, THE Supabase Auth SHALL mengembalikan JWT token beserta data peran pengguna (Owner atau Pekerja).
5. WHILE sesi pengguna aktif, THE Aplikasi SHALL menyimpan token autentikasi secara lokal dan menyertakannya pada setiap permintaan ke Supabase.
6. WHEN pengguna menekan tombol logout, THE Aplikasi SHALL menghapus token autentikasi lokal dan mengarahkan pengguna ke halaman login.
7. IF token autentikasi kedaluwarsa atau tidak valid saat melakukan permintaan ke Supabase, THEN THE Aplikasi SHALL mengarahkan pengguna ke halaman login secara otomatis.
8. THE Supabase Row Level Security (RLS) SHALL membedakan hak akses data berdasarkan peran pengguna (Owner atau Pekerja) menggunakan token autentikasi.

---

### Requirement 2: Manajemen Produk dan Harga

**User Story:** Sebagai Owner, saya ingin sistem mengetahui daftar produk beserta harganya, sehingga kasir dapat mencatat transaksi dengan harga yang benar.

#### Acceptance Criteria

1. THE Sistem SHALL mendukung tiga tipe produk: Kukus Kecil (isi 4 pcs), Kukus Besar (isi 4 pcs), dan Mentai (isi 6 pcs).
2. THE Sistem SHALL mendukung tujuh varian produk: Ayam Ori, Ayam Udang, Smokebeef, Keju, Nori, Lumpia, dan Mix.
3. THE Sistem SHALL menetapkan harga Kukus Kecil varian Ayam Ori sebesar Rp 15.000 per porsi.
4. THE Sistem SHALL menetapkan harga Kukus Kecil varian Ayam Udang, Smokebeef, Keju, Nori, Lumpia, dan Mix masing-masing sebesar Rp 16.000 per porsi.
5. THE Sistem SHALL menetapkan harga Kukus Besar varian Ayam Ori sebesar Rp 16.000 per porsi.
6. THE Sistem SHALL menetapkan harga Kukus Besar varian Ayam Udang, Smokebeef, Keju, Nori, Lumpia, dan Mix masing-masing sebesar Rp 17.000 per porsi.
7. THE Sistem SHALL menetapkan harga Mentai untuk semua varian (Ayam Ori, Ayam Udang, Smokebeef, Keju, Nori) masing-masing sebesar Rp 30.000 per porsi.
8. WHERE Owner mengaktifkan fitur manajemen harga, THE Aplikasi SHALL memungkinkan Owner mengubah harga produk melalui antarmuka manajemen produk.
9. WHEN harga produk diubah oleh Owner, THE PostgreSQL database SHALL menyimpan perubahan harga dan menerapkannya pada transaksi baru.

---

### Requirement 3: Manajemen Stok Bahan Baku

**User Story:** Sebagai Owner, saya ingin mengelola stok bahan baku secara real-time, sehingga saya dapat memastikan ketersediaan bahan untuk produksi.

#### Acceptance Criteria

1. THE Sistem SHALL mengelola stok untuk enam bahan baku: Ayam Original, Ayam Udang, Smokebeef, Keju, Nori, dan Lumpia Kulit Tahu, masing-masing dalam satuan pcs.
2. THE PostgreSQL database SHALL menyimpan jumlah stok terkini untuk setiap bahan baku.
3. WHEN Owner melakukan restock, THE Aplikasi SHALL menampilkan form input jumlah penambahan stok per bahan baku.
4. WHEN Owner menyimpan data restock, THE PostgreSQL database function SHALL menambahkan jumlah yang diinput ke stok bahan baku yang bersangkutan dan mencatat waktu restock dalam satu transaksi atomik.
5. WHEN Owner menginput stok rusak/basi, THE Aplikasi SHALL menampilkan form input jumlah stok yang rusak per bahan baku.
6. WHEN Owner menyimpan data stok rusak, THE PostgreSQL database function SHALL mengurangi stok bahan baku yang bersangkutan sebesar jumlah yang diinput dan mencatat kejadian sebagai stok rusak, bukan sebagai penjualan, dalam satu transaksi atomik.
7. IF jumlah stok rusak yang diinput melebihi stok yang tersedia, THEN THE PostgreSQL database function SHALL menolak operasi dengan exception dan mencegah penyimpanan data.
8. THE PostgreSQL database SHALL memastikan nilai stok bahan baku tidak pernah bernilai negatif melalui CHECK constraint.

---

### Requirement 4: Aturan Pengurangan Stok Otomatis

**User Story:** Sebagai sistem, saya ingin stok bahan baku berkurang secara otomatis saat transaksi dicatat, sehingga data stok selalu akurat tanpa input manual dari pekerja.

#### Acceptance Criteria

1. WHEN transaksi produk Kukus Kecil atau Kukus Besar dengan varian non-Mix dicatat, THE PostgreSQL database function SHALL mengurangi stok bahan baku yang sesuai dengan varian sebesar 4 pcs per porsi yang terjual.
2. WHEN transaksi produk Mentai dengan varian non-Mix dicatat, THE PostgreSQL database function SHALL mengurangi stok bahan baku yang sesuai dengan varian sebesar 6 pcs per porsi yang terjual.
3. WHEN transaksi produk Kukus Kecil atau Kukus Besar dengan varian Mix dicatat, THE PostgreSQL database function SHALL mengurangi stok masing-masing bahan baku yang dipilih dalam Mix sebesar 1 pcs, dengan total pengurangan 4 pcs per porsi.
4. THE PostgreSQL database function SHALL memvalidasi bahwa pemilihan varian Mix terdiri dari tepat 4 bahan baku yang berbeda sebelum menyimpan transaksi.
5. IF stok bahan baku tidak mencukupi untuk memenuhi pengurangan yang diperlukan oleh transaksi, THEN THE PostgreSQL database function SHALL menolak transaksi dengan exception dan mengembalikan pesan kesalahan yang menjelaskan bahan baku mana yang stoknya tidak mencukupi.
6. WHEN transaksi dibatalkan, THE PostgreSQL database function SHALL mengembalikan stok bahan baku yang telah dikurangi ke jumlah semula secara atomik.
7. THE PostgreSQL database function SHALL memproses pengurangan stok dan pencatatan transaksi dalam satu operasi database yang atomik untuk mencegah inkonsistensi data.

---

### Requirement 5: Dashboard Stok Harian (Pekerja)

**User Story:** Sebagai Pekerja, saya ingin melihat kondisi stok bahan baku secara real-time di dashboard, sehingga saya dapat memantau ketersediaan bahan sebelum melayani pelanggan.

#### Acceptance Criteria

1. WHEN Pekerja berhasil login, THE Aplikasi SHALL menampilkan dashboard yang memuat daftar stok semua bahan baku beserta jumlah stok terkini.
2. THE Aplikasi SHALL menampilkan stok setiap bahan baku dengan indikator warna hijau jika jumlah stok lebih dari atau sama dengan 20 pcs.
3. THE Aplikasi SHALL menampilkan stok setiap bahan baku dengan indikator warna merah jika jumlah stok kurang dari 20 pcs.
4. WHEN Pekerja membuka dashboard, THE Aplikasi SHALL mengambil data stok terkini dari Backend.
5. THE Aplikasi SHALL menampilkan waktu terakhir data stok diperbarui pada dashboard Pekerja.
6. WHEN Pekerja menekan tombol refresh pada dashboard, THE Aplikasi SHALL mengambil ulang data stok terkini dari Backend dan memperbarui tampilan.

---

### Requirement 6: Kasir — Pencatatan Transaksi

**User Story:** Sebagai Pekerja, saya ingin mencatat transaksi penjualan dengan mudah, sehingga setiap penjualan tercatat akurat dan stok berkurang secara otomatis.

#### Acceptance Criteria

1. WHEN Pekerja membuka modul kasir, THE Aplikasi SHALL menampilkan antarmuka pemilihan produk yang memungkinkan pemilihan tipe produk dan varian.
2. THE Aplikasi SHALL menampilkan tiga pilihan tipe produk: Kukus Kecil, Kukus Besar, dan Mentai.
3. WHEN Pekerja memilih tipe produk, THE Aplikasi SHALL menampilkan daftar varian yang tersedia untuk tipe tersebut.
4. WHEN Pekerja memilih varian Mix, THE Aplikasi SHALL menampilkan pop-up checklist yang memuat semua bahan baku yang tersedia.
5. WHILE pop-up checklist Mix ditampilkan, THE Aplikasi SHALL membatasi pemilihan maksimal 4 bahan baku dan menonaktifkan pilihan lain setelah 4 bahan baku dipilih.
6. WHEN Pekerja telah memilih tepat 4 bahan baku pada pop-up Mix dan menekan konfirmasi, THE Aplikasi SHALL menutup pop-up dan mencatat pilihan Mix tersebut pada item transaksi.
7. THE Aplikasi SHALL memungkinkan Pekerja menambahkan lebih dari satu item produk dalam satu sesi transaksi sebelum dikonfirmasi.
8. THE Aplikasi SHALL menampilkan ringkasan transaksi yang mencakup daftar item, jumlah per item, dan total harga sebelum konfirmasi.
9. WHEN Pekerja mengkonfirmasi transaksi, THE Aplikasi SHALL mengirimkan data transaksi ke Supabase RPC function untuk disimpan dan stok dikurangi secara atomik.
10. WHEN PostgreSQL database function berhasil menyimpan transaksi, THE Aplikasi SHALL menampilkan konfirmasi keberhasilan dan mereset antarmuka kasir untuk transaksi berikutnya.
11. IF PostgreSQL database function menolak transaksi karena stok tidak mencukupi, THEN THE Aplikasi SHALL menampilkan pesan kesalahan yang menyebutkan bahan baku mana yang stoknya tidak mencukupi.
12. THE Aplikasi SHALL mencatat nama Pekerja yang melakukan transaksi pada setiap data transaksi yang disimpan.
13. THE PostgreSQL database SHALL mencatat waktu (timestamp) setiap transaksi secara otomatis saat data diterima.

---

### Requirement 7: Riwayat Transaksi Harian (Pekerja)

**User Story:** Sebagai Pekerja, saya ingin melihat riwayat transaksi hari ini, sehingga saya dapat memverifikasi transaksi yang telah dicatat dan melakukan koreksi jika diperlukan.

#### Acceptance Criteria

1. WHEN Pekerja membuka halaman riwayat transaksi, THE Aplikasi SHALL menampilkan daftar semua transaksi yang dicatat pada hari yang sama (berdasarkan tanggal lokal perangkat).
2. THE Aplikasi SHALL menampilkan setiap transaksi dengan informasi: waktu transaksi, daftar produk beserta varian, jumlah, dan total harga.
3. WHEN Pekerja memilih transaksi dari daftar riwayat, THE Aplikasi SHALL menampilkan detail lengkap transaksi tersebut.
4. WHEN Pekerja menekan tombol Edit pada transaksi, THE Aplikasi SHALL menampilkan antarmuka edit yang memungkinkan perubahan item, varian, atau jumlah pada transaksi tersebut.
5. WHEN Pekerja menyimpan perubahan pada transaksi yang diedit, THE PostgreSQL database function SHALL memperbarui data transaksi, mengembalikan stok dari transaksi lama, dan mengurangi stok sesuai transaksi baru secara atomik.
6. WHEN Pekerja menekan tombol Batal pada transaksi, THE Aplikasi SHALL menampilkan dialog konfirmasi pembatalan.
7. WHEN Pekerja mengkonfirmasi pembatalan transaksi, THE PostgreSQL database function SHALL menandai transaksi sebagai dibatalkan dan mengembalikan stok bahan baku yang telah dikurangi ke jumlah semula secara atomik.
8. THE Aplikasi SHALL menampilkan status transaksi (aktif atau dibatalkan) pada daftar riwayat.
9. THE Supabase Row Level Security SHALL memastikan Pekerja hanya dapat melihat transaksi yang dilakukan oleh dirinya sendiri pada halaman riwayat Pekerja.

---

### Requirement 8: Dashboard Analitik (Owner)

**User Story:** Sebagai Owner, saya ingin melihat ringkasan penjualan dan kondisi stok secara real-time di dashboard, sehingga saya dapat memantau performa bisnis dan mengambil keputusan yang tepat.

#### Acceptance Criteria

1. WHEN Owner berhasil login, THE Aplikasi SHALL menampilkan dashboard analitik yang memuat ringkasan penjualan hari ini dan kondisi stok real-time.
2. THE Aplikasi SHALL menampilkan total pendapatan penjualan hari ini dalam satuan Rupiah pada dashboard Owner.
3. THE Aplikasi SHALL menampilkan jumlah total transaksi yang berhasil pada hari ini pada dashboard Owner.
4. THE Aplikasi SHALL menampilkan daftar stok semua bahan baku dengan indikator warna merah untuk stok di bawah 20 pcs pada dashboard Owner.
5. WHEN stok satu atau lebih bahan baku berada di bawah 20 pcs, THE Aplikasi SHALL menampilkan notifikasi peringatan pada dashboard Owner yang menyebutkan nama bahan baku yang stoknya rendah.
6. THE Aplikasi SHALL menampilkan ringkasan produk terlaris hari ini berdasarkan jumlah porsi terjual pada dashboard Owner.
7. WHEN Owner membuka dashboard, THE Aplikasi SHALL mengambil data analitik terkini dari Backend.
8. WHEN Owner menekan tombol refresh pada dashboard, THE Aplikasi SHALL mengambil ulang data analitik terkini dari Backend dan memperbarui tampilan.

---

### Requirement 9: Monitoring Transaksi Pekerja (Owner)

**User Story:** Sebagai Owner, saya ingin memantau seluruh transaksi yang dilakukan oleh semua pekerja, sehingga saya dapat mengawasi operasional dan mendeteksi anomali.

#### Acceptance Criteria

1. WHEN Owner membuka halaman monitoring transaksi, THE Aplikasi SHALL menampilkan daftar semua transaksi dari semua Pekerja.
2. THE Aplikasi SHALL menampilkan nama Pekerja yang melakukan setiap transaksi pada daftar monitoring.
3. THE Aplikasi SHALL memungkinkan Owner memfilter daftar transaksi berdasarkan nama Pekerja.
4. THE Aplikasi SHALL memungkinkan Owner memfilter daftar transaksi berdasarkan rentang waktu (tanggal mulai dan tanggal akhir).
5. WHEN Owner menerapkan filter, THE Aplikasi SHALL mengirimkan parameter filter ke Supabase query dan menampilkan hasil yang sesuai.
6. THE Aplikasi SHALL menampilkan setiap transaksi dengan informasi: waktu transaksi, nama Pekerja, daftar produk beserta varian, jumlah, total harga, dan status transaksi.
7. WHEN Owner memilih transaksi dari daftar monitoring, THE Aplikasi SHALL menampilkan detail lengkap transaksi tersebut.
8. THE Supabase Row Level Security SHALL memastikan hanya Owner yang dapat mengakses data transaksi dari semua Pekerja.

---

### Requirement 10: Manajemen Restock (Owner)

**User Story:** Sebagai Owner, saya ingin mencatat penambahan stok bahan baku, sehingga data inventori selalu mencerminkan kondisi fisik yang sebenarnya.

#### Acceptance Criteria

1. WHEN Owner membuka halaman restock, THE Aplikasi SHALL menampilkan daftar semua bahan baku beserta jumlah stok terkini.
2. THE Aplikasi SHALL memungkinkan Owner memasukkan jumlah penambahan stok untuk satu atau lebih bahan baku dalam satu sesi restock.
3. IF Owner memasukkan nilai penambahan stok yang bukan bilangan bulat positif, THEN THE Aplikasi SHALL menampilkan pesan validasi dan mencegah penyimpanan data.
4. WHEN Owner menyimpan data restock, THE PostgreSQL database function SHALL menambahkan jumlah yang diinput ke stok masing-masing bahan baku dan mencatat riwayat restock beserta waktu dan nama Owner yang melakukan restock dalam satu transaksi atomik.
5. WHEN PostgreSQL database function berhasil menyimpan data restock, THE Aplikasi SHALL menampilkan konfirmasi keberhasilan dan memperbarui tampilan stok.
6. THE Aplikasi SHALL menampilkan riwayat restock yang mencakup tanggal, nama bahan baku, jumlah penambahan, dan nama Owner yang melakukan restock.

---

### Requirement 11: Pencatatan Stok Rusak/Basi (Owner)

**User Story:** Sebagai Owner, saya ingin mencatat bahan baku yang rusak atau basi, sehingga stok yang tercatat akurat dan kerugian dapat dipantau secara terpisah dari penjualan.

#### Acceptance Criteria

1. WHEN Owner membuka halaman pencatatan stok rusak, THE Aplikasi SHALL menampilkan daftar semua bahan baku beserta jumlah stok terkini.
2. THE Aplikasi SHALL memungkinkan Owner memasukkan jumlah stok rusak/basi untuk satu atau lebih bahan baku.
3. IF Owner memasukkan jumlah stok rusak yang melebihi stok tersedia untuk bahan baku tertentu, THEN THE PostgreSQL database function SHALL menolak operasi dengan exception dan THE Aplikasi SHALL menampilkan pesan kesalahan yang menyebutkan nama bahan baku dan jumlah stok yang tersedia.
4. IF Owner memasukkan nilai stok rusak yang bukan bilangan bulat positif, THEN THE Aplikasi SHALL menampilkan pesan validasi dan mencegah penyimpanan data.
5. WHEN Owner menyimpan data stok rusak, THE PostgreSQL database function SHALL mengurangi stok bahan baku yang bersangkutan dan mencatat kejadian sebagai stok rusak dengan atribut: waktu, nama bahan baku, jumlah, dan nama Owner yang mencatat, dalam satu transaksi atomik.
6. THE PostgreSQL database SHALL memastikan pencatatan stok rusak tidak dicatat sebagai transaksi penjualan dan tidak mempengaruhi laporan pendapatan.
7. THE Aplikasi SHALL menampilkan riwayat pencatatan stok rusak yang mencakup tanggal, nama bahan baku, jumlah, dan nama Owner yang mencatat.

---

### Requirement 12: Komunikasi Aplikasi dengan Supabase

**User Story:** Sebagai sistem, saya ingin aplikasi mobile berkomunikasi dengan Supabase secara andal, sehingga data selalu tersinkronisasi antara perangkat dan server.

#### Acceptance Criteria

1. THE Aplikasi SHALL berkomunikasi dengan Supabase menggunakan protokol HTTPS untuk semua permintaan.
2. THE Aplikasi SHALL menyertakan JWT token autentikasi pada header setiap permintaan yang memerlukan otorisasi.
3. IF Supabase mengembalikan kode respons HTTP 4xx atau 5xx, THEN THE Aplikasi SHALL menampilkan pesan kesalahan yang sesuai kepada pengguna tanpa menampilkan detail teknis internal.
4. IF koneksi jaringan tidak tersedia saat Aplikasi mencoba menghubungi Supabase, THEN THE Aplikasi SHALL menampilkan pesan "Tidak ada koneksi internet. Periksa koneksi Anda dan coba lagi."
5. THE Supabase SHALL mengembalikan respons dalam format JSON untuk semua query dan RPC calls.
6. THE PostgreSQL database functions SHALL memvalidasi semua input yang diterima dari Aplikasi sebelum memproses atau menyimpan data.
7. WHEN PostgreSQL database function menerima input yang tidak valid, THE function SHALL menolak operasi dengan exception yang menjelaskan field mana yang tidak valid.

---

### Requirement 13: Keamanan dan Otorisasi

**User Story:** Sebagai Owner, saya ingin memastikan bahwa Pekerja hanya dapat mengakses fitur yang sesuai dengan perannya, sehingga data sensitif bisnis terlindungi.

#### Acceptance Criteria

1. THE Supabase Row Level Security (RLS) SHALL membatasi akses data restock, pencatatan stok rusak, monitoring transaksi semua Pekerja, dan dashboard analitik hanya untuk pengguna dengan peran Owner.
2. IF Pekerja mencoba mengakses data yang hanya diizinkan untuk Owner, THEN THE Supabase RLS SHALL menolak query dan mengembalikan hasil kosong atau error 403.
3. THE Aplikasi SHALL menampilkan menu navigasi yang hanya memuat fitur sesuai peran pengguna yang sedang login.
4. THE Supabase Row Level Security SHALL memvalidasi peran pengguna dari JWT token pada setiap query ke tabel yang dibatasi.
5. THE Supabase Auth SHALL menyimpan password pengguna menggunakan algoritma hashing yang aman (bcrypt) dan tidak pernah menyimpan password dalam bentuk teks biasa.
6. THE Supabase Auth SHALL menggunakan JWT token dengan masa berlaku (expiry) yang terbatas.

---

### Requirement 14: Performa dan Keandalan Aplikasi

**User Story:** Sebagai pengguna, saya ingin aplikasi merespons dengan cepat dan andal, sehingga operasional kasir tidak terganggu.

#### Acceptance Criteria

1. WHEN Pekerja mengkonfirmasi transaksi, THE Aplikasi SHALL menampilkan konfirmasi keberhasilan atau pesan kesalahan dalam waktu tidak lebih dari 5 detik pada kondisi jaringan normal.
2. WHEN pengguna membuka halaman dashboard, THE Aplikasi SHALL menampilkan data dalam waktu tidak lebih dari 5 detik pada kondisi jaringan normal.
3. THE Aplikasi SHALL menampilkan indikator loading saat menunggu respons dari Supabase untuk operasi yang memerlukan waktu lebih dari 1 detik.
4. IF Supabase tidak merespons dalam waktu 30 detik, THEN THE Aplikasi SHALL menampilkan pesan timeout dan memungkinkan pengguna mencoba ulang.
5. THE Aplikasi SHALL berjalan pada perangkat Android dengan versi minimum Android 8.0 (API level 26).
