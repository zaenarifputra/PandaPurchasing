# Dokumen Desain — Panda Purchasing

## Daftar Isi

1. [Overview](#1-overview)
2. [Arsitektur Sistem](#2-arsitektur-sistem)
3. [Desain Database (ERD)](#3-desain-database-erd)
4. [UML Class Diagram](#4-uml-class-diagram)
5. [Sequence Diagrams](#5-sequence-diagrams)
6. [Komponen dan Antarmuka](#6-komponen-dan-antarmuka)
7. [Model Data](#7-model-data)
8. [Desain API Endpoint](#8-desain-api-endpoint)
9. [Desain UI/UX](#9-desain-uiux)
10. [State Management Design (Riverpod)](#10-state-management-design-riverpod)
11. [Correctness Properties](#11-correctness-properties)
12. [Penanganan Error](#12-penanganan-error)
13. [Strategi Pengujian](#13-strategi-pengujian)

---

## 1. Overview

**Panda Purchasing** adalah aplikasi mobile kasir dan manajemen inventori berbasis Flutter (Android) yang dirancang untuk UMKM kuliner. Sistem ini mengelola transaksi penjualan produk kukus/bakar/mentai, stok bahan baku secara real-time, dan laporan analitik bisnis.

### Tujuan Sistem

- Mempercepat proses pencatatan transaksi penjualan di kasir
- Memastikan akurasi stok bahan baku secara otomatis setiap transaksi
- Memberikan visibilitas real-time kondisi stok kepada Pekerja
- Menyediakan analitik bisnis harian kepada Owner
- Mencegah inkonsistensi data melalui operasi atomik di backend

### Batasan Sistem

- Platform: Android (minimum API level 26 / Android 8.0)
- Backend: Supabase (PostgreSQL + Auth + Realtime + Storage)
- Koneksi: Membutuhkan koneksi internet aktif untuk semua operasi
- Pengguna: Maksimal 2 role — Owner dan Pekerja

### Perubahan UI Group 2 (April 2026)

Aplikasi telah mengalami pembaruan signifikan dari Group 1 ke Group 2 dengan penambahan:
- **9 Screen Baru**: Registrasi Pekerja, Lupa Password, Notifikasi, Pengaturan Profil, Detail Transaksi, Riwayat Stok Rusak, Pilih Metode Pembayaran, Transaksi Berhasil, Bakar Series
- **6 Screen Diubah**: Login, Restock, Input Stok Rusak, Manajemen Produk, Alur Kasir Worker, Worker Dashboard
- **1 Screen Dihapus**: Form Input Stok Rusak versi lama

### Keputusan Desain Utama

| Keputusan | Pilihan | Alasan |
|---|---|---|
| Backend Platform | Supabase | PostgreSQL penuh, RLS untuk security, biaya terjangkau, open source |
| State Management | Riverpod | Compile-safe, testable, mendukung async dengan baik |
| HTTP Client | supabase_flutter | Official Supabase client dengan auth & realtime built-in |
| Local Storage | SharedPreferences | Ringan, cukup untuk menyimpan session dan user info |
| Arsitektur Flutter | Repository Pattern + Clean Architecture | Separation of concerns, mudah ditest |
| Atomicity | PostgreSQL Transaction + RPC | Mencegah inkonsistensi stok saat transaksi gagal di tengah jalan |
| UI Component Library | flutter_screenutil + google_fonts | Responsive sizing dan typography konsisten |
| Design System | Material Design 3 | Modern, accessible, well-documented |

---

## 2. Arsitektur Sistem

### 2.1 Diagram Arsitektur High-Level

```mermaid
graph TB
    subgraph "Mobile App (Flutter/Android)"
        UI[Presentation Layer\nWidgets & Screens]
        BL[Business Logic Layer\nRiverpod Providers & Notifiers]
        DL[Data Layer\nRepositories & Supabase Client]
    end

    subgraph "Supabase Backend"
        AUTH[Supabase Auth\nJWT & Session Management]
        DB[(PostgreSQL Database\nwith Row Level Security)]
        RPC[Database Functions\nRPC for Complex Logic]
        RT[Realtime\nWebSocket Subscriptions]
    end

    UI <-->|State & Events| BL
    BL <-->|Data Requests| DL
    DL <-->|HTTPS/JSON| AUTH
    DL <-->|SQL Queries| DB
    DL <-->|Function Calls| RPC
    DL <-.->|Realtime Updates| RT
    AUTH --> DB
    RPC --> DB
    RT --> DB
```

### 2.2 Layer Presentation (Flutter)

Layer ini bertanggung jawab atas semua tampilan UI dan interaksi pengguna.

- **Screens**: Halaman utama (Login, Dashboard, Kasir, Riwayat, Restock, Stok Rusak)
- **Widgets**: Komponen UI yang dapat digunakan ulang (StokCard, TransaksiItem, MixChecklist)
- **Navigation**: GoRouter untuk routing berbasis role
- **Dependency**: Hanya berkomunikasi dengan Business Logic Layer melalui Riverpod providers

### 2.3 Layer Business Logic (Riverpod)

Layer ini mengelola state aplikasi dan aturan bisnis di sisi klien.

- **Notifiers**: AuthNotifier, StokNotifier, TransaksiNotifier, DashboardNotifier
- **Providers**: Menyediakan state ke UI dan mengorkestrasi panggilan ke repository
- **Validators**: Validasi input sisi klien (Mix harus 4 bahan, qty > 0, dll.)
- **Dependency**: Berkomunikasi dengan Data Layer melalui Repository interfaces

### 2.4 Layer Data (Repository Pattern)

Layer ini mengabstraksi sumber data dan menangani komunikasi dengan backend.

- **Repositories**: AuthRepository, StokRepository, TransaksiRepository, DashboardRepository
- **Supabase Client**: Official supabase_flutter client dengan auth, database, dan realtime
- **Local Storage**: SharedPreferences untuk menyimpan session dan data user
- **DTOs**: Data Transfer Objects untuk serialisasi/deserialisasi JSON

### 2.5 Supabase Architecture

```mermaid
graph LR
    subgraph "Request Pipeline"
        REQ[Flutter App Request] --> SUPA[Supabase Client]
        SUPA --> AUTH{Auth Check}
        AUTH -->|Valid JWT| RLS[Row Level Security]
        AUTH -->|Invalid| REJECT[401 Unauthorized]
        RLS -->|Authorized| QUERY[SQL Query/RPC]
        RLS -->|Unauthorized| REJECT2[403 Forbidden]
        QUERY --> DB[(PostgreSQL)]
        DB --> RESPONSE[JSON Response]
    end
```

**Keuntungan Supabase**:
- **Row Level Security (RLS)**: Authorization di level database, tidak bisa dibypass
- **PostgreSQL Functions**: Complex business logic (transaksi atomik) di database
- **Realtime**: Optional WebSocket untuk live updates stok
- **Built-in Auth**: JWT management, session handling, role-based access
- **Type Safety**: Generated Dart types dari database schema

---

## 3. Desain Database (Supabase PostgreSQL)

### 3.1 Entity Relationship Diagram (Updated Group 2)

```mermaid
erDiagram
    users {
        uuid id PK
        text username UK
        text password_hash
        text role "owner|pekerja"
        text nama_lengkap
        text email
        text nomor_hp
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    produk {
        int id PK
        text tipe "kukus_kecil|kukus_besar|mentai|bakar"
        text varian "ayam_ori|ayam_udang|smokebeef|keju|nori|lumpia|mix|saus_bbq"
        int harga
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    stok_bahan {
        int id PK
        text nama_bahan UK "ayam_ori|ayam_udang|smokebeef|keju|nori|lumpia|saus_bbq"
        int jumlah
        timestamptz updated_at
    }

    transaksi {
        int id PK
        uuid user_id FK
        int total_harga
        text status "aktif|dibatalkan"
        timestamptz created_at
        timestamptz updated_at
    }

    detail_transaksi {
        int id PK
        int transaksi_id FK
        int produk_id FK
        int qty
        int harga_satuan
        int subtotal
        timestamptz created_at
    }

    detail_mix {
        int id PK
        int detail_transaksi_id FK
        text nama_bahan "ayam_ori|ayam_udang|smokebeef|keju|nori|lumpia"
    }

    restock_log {
        int id PK
        uuid user_id FK
        text nama_bahan "ayam_ori|ayam_udang|smokebeef|keju|nori|lumpia|saus_bbq"
        int jumlah_tambah
        int stok_sebelum
        int stok_sesudah
        timestamptz created_at
    }

    stok_rusak {
        int id PK
        uuid user_id FK
        text nama_bahan "ayam_ori|ayam_udang|smokebeef|keju|nori|lumpia|saus_bbq"
        int jumlah_rusak
        int stok_sebelum
        int stok_sesudah
        text alasan_kerusakan "pecah_rusak|kadaluarsa|kontaminasi"
        text keterangan
        timestamptz created_at
    }

    notifications {
        int id PK
        uuid user_id FK
        text tipe "stok_kritis|laporan_bulanan|pembaruan_sistem|purchase_order|pesanan_baru|shift_selesai|jadwal_kebersihan"
        text judul
        text pesan
        boolean is_read
        timestamptz created_at
    }

    payment_methods {
        int id PK
        int transaksi_id FK
        text metode "tunai|qris"
        timestamptz created_at
    }

    users ||--o{ transaksi : "melakukan"
    users ||--o{ restock_log : "mencatat"
    users ||--o{ stok_rusak : "mencatat"
    users ||--o{ notifications : "menerima"
    transaksi ||--|{ detail_transaksi : "memiliki"
    transaksi ||--o| payment_methods : "menggunakan"
    produk ||--o{ detail_transaksi : "termasuk dalam"
    detail_transaksi ||--o{ detail_mix : "memiliki (jika Mix)"
```

**Perubahan ERD Group 2:**
- ✅ Tambah kolom `email` dan `nomor_hp` di tabel `users`
- ✅ Update constraint `tipe` di tabel `produk` untuk mendukung "bakar"
- ✅ Update constraint `varian` di tabel `produk` untuk mendukung "saus_bbq"
- ✅ Update `nama_bahan` di semua tabel untuk mendukung "saus_bbq"
- ✅ Tambah kolom `alasan_kerusakan` di tabel `stok_rusak`
- ✅ Tambah tabel baru `notifications`
- ✅ Tambah tabel baru `payment_methods`
- ✅ Tambah relasi baru: users → notifications, transaksi → payment_methods

### 3.2 Spesifikasi Tabel Lengkap (PostgreSQL)

#### Tabel: `users`

**Note**: Tabel ini menggunakan Supabase Auth, tetapi kita extend dengan custom fields

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | UUID | PK, DEFAULT uuid_generate_v4() | ID unik pengguna (dari Supabase Auth) |
| username | TEXT | UNIQUE, NOT NULL | Username untuk login |
| password_hash | TEXT | NOT NULL | Password ter-hash (bcrypt via Supabase Auth) |
| role | TEXT | NOT NULL, CHECK (role IN ('owner','pekerja')) | Peran pengguna |
| nama_lengkap | TEXT | NOT NULL | Nama lengkap untuk tampilan |
| is_active | BOOLEAN | DEFAULT true | Status aktif akun |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | DEFAULT now() | Waktu update terakhir |

**Row Level Security (RLS) Policy**:
```sql
-- Users can only read their own data
CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (auth.uid() = id);

-- Only owners can view all users
CREATE POLICY "Owners can view all users" ON users
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'owner'
    )
  );
```

#### Tabel: `produk`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik produk |
| tipe | TEXT | NOT NULL, CHECK (tipe IN ('kukus_kecil','kukus_besar','mentai','bakar')) | Tipe produk |
| varian | TEXT | NOT NULL, CHECK (varian IN ('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia','mix','saus_bbq')) | Varian produk |
| harga | INTEGER | NOT NULL, CHECK (harga > 0) | Harga dalam Rupiah |
| is_active | BOOLEAN | DEFAULT true | Status aktif produk |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu pembuatan |
| updated_at | TIMESTAMPTZ | DEFAULT now() | Waktu update terakhir |
| | UNIQUE | (tipe, varian) | Kombinasi tipe+varian unik |

**RLS Policy**:
```sql
-- Everyone can read products
CREATE POLICY "Anyone can view products" ON produk
  FOR SELECT USING (true);

-- Only owners can update prices
CREATE POLICY "Only owners can update products" ON produk
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'owner'
    )
  );
```

#### Tabel: `stok_bahan`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik |
| nama_bahan | TEXT | UNIQUE, NOT NULL, CHECK (nama_bahan IN ('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia')) | Nama bahan baku |
| jumlah | INTEGER | NOT NULL, DEFAULT 0, CHECK (jumlah >= 0) | Jumlah stok saat ini (pcs) |
| updated_at | TIMESTAMPTZ | DEFAULT now() | Waktu update terakhir |

> Catatan: `CHECK (jumlah >= 0)` memastikan nilai tidak pernah negatif di level database.

**RLS Policy**:
```sql
-- Everyone authenticated can read stock
CREATE POLICY "Authenticated users can view stock" ON stok_bahan
  FOR SELECT USING (auth.role() = 'authenticated');

-- Only owners can update stock directly (restock, stok rusak)
CREATE POLICY "Only owners can update stock" ON stok_bahan
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'owner'
    )
  );
```

#### Tabel: `transaksi`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik transaksi |
| user_id | UUID | FK → users.id, NOT NULL | Pekerja yang mencatat |
| total_harga | INTEGER | NOT NULL, CHECK (total_harga > 0) | Total harga transaksi |
| status | TEXT | NOT NULL, DEFAULT 'aktif', CHECK (status IN ('aktif','dibatalkan')) | Status transaksi |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu transaksi |
| updated_at | TIMESTAMPTZ | DEFAULT now() | Waktu update terakhir |

**RLS Policy**:
```sql
-- Pekerja can only see their own transactions
CREATE POLICY "Pekerja can view own transactions" ON transaksi
  FOR SELECT USING (
    user_id = auth.uid() OR
    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'owner')
  );

-- Pekerja can only insert their own transactions
CREATE POLICY "Pekerja can create transactions" ON transaksi
  FOR INSERT WITH CHECK (user_id = auth.uid());

-- Pekerja can only update/delete their own transactions
CREATE POLICY "Pekerja can update own transactions" ON transaksi
  FOR UPDATE USING (user_id = auth.uid());
```

#### Tabel: `produk`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | INT UNSIGNED | PK, AUTO_INCREMENT | ID unik produk |
| tipe | ENUM('kukus_kecil','kukus_besar','mentai') | NOT NULL | Tipe produk |
| varian | ENUM('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia','mix') | NOT NULL | Varian produk |
| harga | INT UNSIGNED | NOT NULL | Harga dalam Rupiah |
| is_active | TINYINT(1) | DEFAULT 1 | Status aktif produk |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Waktu pembuatan |
| updated_at | TIMESTAMP | ON UPDATE CURRENT_TIMESTAMP | Waktu update terakhir |
| | UNIQUE KEY | (tipe, varian) | Kombinasi tipe+varian unik |

**Data Awal (Seed) - Updated Group 2:**

| Tipe | Varian | Harga |
|---|---|---|
| kukus_kecil | ayam_ori | 15000 |
| kukus_kecil | ayam_udang | 16000 |
| kukus_kecil | smokebeef | 16000 |
| kukus_kecil | keju | 16000 |
| kukus_kecil | nori | 16000 |
| kukus_kecil | lumpia | 16000 |
| kukus_kecil | mix | 16000 |
| kukus_besar | ayam_ori | 16000 |
| kukus_besar | ayam_udang | 17000 |
| kukus_besar | smokebeef | 17000 |
| kukus_besar | keju | 17000 |
| kukus_besar | nori | 17000 |
| kukus_besar | lumpia | 17000 |
| kukus_besar | mix | 17000 |
| mentai | ayam_ori | 30000 |
| mentai | ayam_udang | 30000 |
| mentai | smokebeef | 30000 |
| mentai | keju | 30000 |
| mentai | nori | 30000 |
| bakar | saus_bbq | 18000 |

#### Tabel: `stok_bahan`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | INT UNSIGNED | PK, AUTO_INCREMENT | ID unik |
| nama_bahan | ENUM('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia') | UNIQUE, NOT NULL | Nama bahan baku |
| jumlah | INT UNSIGNED | NOT NULL, DEFAULT 0 | Jumlah stok saat ini (pcs) |
| updated_at | TIMESTAMP | ON UPDATE CURRENT_TIMESTAMP | Waktu update terakhir |

> Catatan: `INT UNSIGNED` memastikan nilai tidak pernah negatif di level database.

#### Tabel: `transaksi`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | INT UNSIGNED | PK, AUTO_INCREMENT | ID unik transaksi |
| user_id | INT UNSIGNED | FK → users.id, NOT NULL | Pekerja yang mencatat |
| total_harga | INT UNSIGNED | NOT NULL | Total harga transaksi |
| status | ENUM('aktif','dibatalkan') | NOT NULL, DEFAULT 'aktif' | Status transaksi |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP | Waktu transaksi |
| updated_at | TIMESTAMP | ON UPDATE CURRENT_TIMESTAMP | Waktu update terakhir |

#### Tabel: `detail_transaksi`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik detail |
| transaksi_id | INTEGER | FK → transaksi.id, NOT NULL, ON DELETE CASCADE | Referensi transaksi |
| produk_id | INTEGER | FK → produk.id, NOT NULL | Referensi produk |
| qty | INTEGER | NOT NULL, DEFAULT 1, CHECK (qty > 0) | Jumlah porsi |
| harga_satuan | INTEGER | NOT NULL, CHECK (harga_satuan > 0) | Harga saat transaksi (snapshot) |
| subtotal | INTEGER | NOT NULL, CHECK (subtotal > 0) | qty × harga_satuan |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu pembuatan |

#### Tabel: `detail_mix`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik |
| detail_transaksi_id | INTEGER | FK → detail_transaksi.id, NOT NULL, ON DELETE CASCADE | Referensi detail transaksi |
| nama_bahan | TEXT | NOT NULL, CHECK (nama_bahan IN ('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia')) | Bahan yang dipilih dalam Mix |

> Setiap `detail_transaksi` dengan varian Mix harus memiliki tepat 4 baris di tabel ini.

#### Tabel: `restock_log`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik log |
| user_id | UUID | FK → users.id, NOT NULL | Owner yang melakukan restock |
| nama_bahan | TEXT | NOT NULL, CHECK (nama_bahan IN ('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia')) | Bahan yang di-restock |
| jumlah_tambah | INTEGER | NOT NULL, CHECK (jumlah_tambah > 0) | Jumlah yang ditambahkan |
| stok_sebelum | INTEGER | NOT NULL, CHECK (stok_sebelum >= 0) | Stok sebelum restock |
| stok_sesudah | INTEGER | NOT NULL, CHECK (stok_sesudah >= 0) | Stok setelah restock |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu restock |

**RLS Policy**:
```sql
-- Only owners can view and insert restock logs
CREATE POLICY "Only owners can manage restock logs" ON restock_log
  FOR ALL USING (
    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'owner')
  );
```

#### Tabel: `stok_rusak`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik |
| user_id | UUID | FK → users.id, NOT NULL | Owner yang mencatat |
| nama_bahan | TEXT | NOT NULL, CHECK (nama_bahan IN ('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia')) | Bahan yang rusak |
| jumlah_rusak | INTEGER | NOT NULL, CHECK (jumlah_rusak > 0) | Jumlah yang rusak |
| stok_sebelum | INTEGER | NOT NULL, CHECK (stok_sebelum >= 0) | Stok sebelum pencatatan |
| stok_sesudah | INTEGER | NOT NULL, CHECK (stok_sesudah >= 0) | Stok setelah pencatatan |
| alasan_kerusakan | TEXT | CHECK (alasan_kerusakan IN ('pecah_rusak','kadaluarsa','kontaminasi')) | Alasan kerusakan |
| keterangan | TEXT | NULL | Keterangan opsional |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu pencatatan |

#### Tabel: `notifications` (BARU)

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik notifikasi |
| user_id | UUID | FK → users.id, NOT NULL | Penerima notifikasi |
| tipe | TEXT | NOT NULL, CHECK (tipe IN ('stok_kritis','laporan_bulanan','pembaruan_sistem','purchase_order','pesanan_baru','shift_selesai','jadwal_kebersihan')) | Tipe notifikasi |
| judul | TEXT | NOT NULL | Judul notifikasi |
| pesan | TEXT | NOT NULL | Isi pesan |
| is_read | BOOLEAN | DEFAULT false | Status sudah dibaca |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu notifikasi |

#### Tabel: `payment_methods` (BARU)

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | SERIAL | PK | ID unik |
| transaksi_id | INTEGER | FK → transaksi.id, NOT NULL | Referensi transaksi |
| metode | TEXT | NOT NULL, CHECK (metode IN ('tunai','qris')) | Metode pembayaran |
| created_at | TIMESTAMPTZ | DEFAULT now() | Waktu pencatatan |

**RLS Policy**:
```sql
-- Only owners can manage stok rusak
CREATE POLICY "Only owners can manage stok rusak" ON stok_rusak
  FOR ALL USING (
    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'owner')
  );
```

### 3.3 PostgreSQL Functions (RPC) untuk Transaksi Atomik

Supabase memungkinkan kita membuat database functions untuk logika kompleks yang harus atomik:

#### Function: `buat_transaksi`

```sql
CREATE OR REPLACE FUNCTION buat_transaksi(
  p_user_id UUID,
  p_items JSONB
) RETURNS JSONB AS $$
DECLARE
  v_transaksi_id INTEGER;
  v_total_harga INTEGER := 0;
  v_item JSONB;
  v_produk RECORD;
  v_pengurangan JSONB := '{}';
  v_bahan TEXT;
BEGIN
  -- 1. Validasi user adalah pekerja atau owner
  IF NOT EXISTS (SELECT 1 FROM users WHERE id = p_user_id AND is_active = true) THEN
    RAISE EXCEPTION 'User tidak valid atau tidak aktif';
  END IF;

  -- 2. Loop setiap item untuk validasi dan hitung total
  FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    -- Get produk info
    SELECT * INTO v_produk FROM produk 
    WHERE id = (v_item->>'produk_id')::INTEGER AND is_active = true;
    
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Produk tidak ditemukan';
    END IF;

    -- Hitung subtotal
    v_total_harga := v_total_harga + (v_produk.harga * (v_item->>'qty')::INTEGER);

    -- Hitung pengurangan stok
    IF v_produk.varian = 'mix' THEN
      -- Mix: 1 pcs per bahan × qty
      FOR v_bahan IN SELECT jsonb_array_elements_text(v_item->'mix_items')
      LOOP
        v_pengurangan := jsonb_set(
          v_pengurangan,
          ARRAY[v_bahan],
          to_jsonb(COALESCE((v_pengurangan->>v_bahan)::INTEGER, 0) + (v_item->>'qty')::INTEGER)
        );
      END LOOP;
    ELSE
      -- Non-mix: 4 pcs (kukus) atau 6 pcs (mentai) × qty
      DECLARE
        v_faktor INTEGER;
      BEGIN
        IF v_produk.tipe = 'mentai' THEN
          v_faktor := 6;
        ELSE
          v_faktor := 4;
        END IF;
        
        v_pengurangan := jsonb_set(
          v_pengurangan,
          ARRAY[v_produk.varian],
          to_jsonb(COALESCE((v_pengurangan->>v_produk.varian)::INTEGER, 0) + (v_faktor * (v_item->>'qty')::INTEGER))
        );
      END;
    END IF;
  END LOOP;

  -- 3. Lock dan validasi stok mencukupi
  FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
  LOOP
    DECLARE
      v_stok_tersedia INTEGER;
      v_stok_dibutuhkan INTEGER;
    BEGIN
      SELECT jumlah INTO v_stok_tersedia 
      FROM stok_bahan 
      WHERE nama_bahan = v_bahan
      FOR UPDATE;
      
      v_stok_dibutuhkan := (v_pengurangan->>v_bahan)::INTEGER;
      
      IF v_stok_tersedia < v_stok_dibutuhkan THEN
        RAISE EXCEPTION 'Stok % tidak mencukupi (tersedia: % pcs, dibutuhkan: % pcs)', 
          v_bahan, v_stok_tersedia, v_stok_dibutuhkan;
      END IF;
    END;
  END LOOP;

  -- 4. Kurangi stok
  FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
  LOOP
    UPDATE stok_bahan 
    SET jumlah = jumlah - (v_pengurangan->>v_bahan)::INTEGER,
        updated_at = now()
    WHERE nama_bahan = v_bahan;
  END LOOP;

  -- 5. Insert transaksi
  INSERT INTO transaksi (user_id, total_harga, status)
  VALUES (p_user_id, v_total_harga, 'aktif')
  RETURNING id INTO v_transaksi_id;

  -- 6. Insert detail transaksi
  FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    DECLARE
      v_detail_id INTEGER;
    BEGIN
      SELECT * INTO v_produk FROM produk WHERE id = (v_item->>'produk_id')::INTEGER;
      
      INSERT INTO detail_transaksi (transaksi_id, produk_id, qty, harga_satuan, subtotal)
      VALUES (
        v_transaksi_id,
        (v_item->>'produk_id')::INTEGER,
        (v_item->>'qty')::INTEGER,
        v_produk.harga,
        v_produk.harga * (v_item->>'qty')::INTEGER
      )
      RETURNING id INTO v_detail_id;

      -- Insert detail_mix jika ada
      IF v_produk.varian = 'mix' THEN
        FOR v_bahan IN SELECT jsonb_array_elements_text(v_item->'mix_items')
        LOOP
          INSERT INTO detail_mix (detail_transaksi_id, nama_bahan)
          VALUES (v_detail_id, v_bahan);
        END LOOP;
      END IF;
    END;
  END LOOP;

  -- 7. Return transaksi yang baru dibuat
  RETURN jsonb_build_object(
    'transaksi_id', v_transaksi_id,
    'total_harga', v_total_harga,
    'status', 'success'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

#### Function: `batal_transaksi`

```sql
CREATE OR REPLACE FUNCTION batal_transaksi(
  p_transaksi_id INTEGER,
  p_user_id UUID
) RETURNS JSONB AS $$
DECLARE
  v_transaksi RECORD;
  v_detail RECORD;
  v_bahan TEXT;
  v_pengurangan INTEGER;
BEGIN
  -- 1. Lock transaksi
  SELECT * INTO v_transaksi FROM transaksi 
  WHERE id = p_transaksi_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Transaksi tidak ditemukan';
  END IF;

  -- 2. Validasi ownership (pekerja hanya bisa batal transaksi sendiri)
  DECLARE
    v_user_role TEXT;
  BEGIN
    SELECT role INTO v_user_role FROM users WHERE id = p_user_id;
    
    IF v_user_role = 'pekerja' AND v_transaksi.user_id != p_user_id THEN
      RAISE EXCEPTION 'Anda tidak memiliki akses untuk membatalkan transaksi ini';
    END IF;
  END;

  -- 3. Validasi status
  IF v_transaksi.status = 'dibatalkan' THEN
    RAISE EXCEPTION 'Transaksi sudah dibatalkan sebelumnya';
  END IF;

  -- 4. Kembalikan stok untuk setiap detail
  FOR v_detail IN 
    SELECT dt.*, p.tipe, p.varian 
    FROM detail_transaksi dt
    JOIN produk p ON dt.produk_id = p.id
    WHERE dt.transaksi_id = p_transaksi_id
  LOOP
    IF v_detail.varian = 'mix' THEN
      -- Mix: kembalikan 1 pcs per bahan × qty
      FOR v_bahan IN 
        SELECT nama_bahan FROM detail_mix WHERE detail_transaksi_id = v_detail.id
      LOOP
        UPDATE stok_bahan 
        SET jumlah = jumlah + v_detail.qty,
            updated_at = now()
        WHERE nama_bahan = v_bahan;
      END LOOP;
    ELSE
      -- Non-mix: kembalikan 4 atau 6 pcs × qty
      IF v_detail.tipe = 'mentai' THEN
        v_pengurangan := 6 * v_detail.qty;
      ELSE
        v_pengurangan := 4 * v_detail.qty;
      END IF;
      
      UPDATE stok_bahan 
      SET jumlah = jumlah + v_pengurangan,
          updated_at = now()
      WHERE nama_bahan = v_detail.varian;
    END IF;
  END LOOP;

  -- 5. Update status transaksi
  UPDATE transaksi 
  SET status = 'dibatalkan',
      updated_at = now()
  WHERE id = p_transaksi_id;

  RETURN jsonb_build_object(
    'transaksi_id', p_transaksi_id,
    'status', 'dibatalkan',
    'message', 'Transaksi berhasil dibatalkan'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

---

## 4. UML Class Diagram

### 4.1 Model Layer (Flutter)

```mermaid
classDiagram
    class User {
        +int id
        +String username
        +String role
        +String namaLengkap
        +String token
        +bool isOwner()
        +bool isPekerja()
        +User fromJson(Map json)
        +Map toJson()
    }

    class Produk {
        +int id
        +String tipe
        +String varian
        +int harga
        +bool isActive
        +bool isMix()
        +bool isMentai()
        +bool isKukus()
        +String displayName()
        +Produk fromJson(Map json)
        +Map toJson()
    }

    class StokBahan {
        +int id
        +String namaBahan
        +int jumlah
        +DateTime updatedAt
        +bool isKritis()
        +String displayName()
        +StokBahan fromJson(Map json)
        +Map toJson()
    }

    class Transaksi {
        +int id
        +int userId
        +String namaPerkerja
        +int totalHarga
        +String status
        +DateTime createdAt
        +List~DetailTransaksi~ details
        +bool isAktif()
        +bool isDibatalkan()
        +Transaksi fromJson(Map json)
        +Map toJson()
    }

    class DetailTransaksi {
        +int id
        +int transaksiId
        +int produkId
        +String tipeProduk
        +String varianProduk
        +int qty
        +int hargaSatuan
        +int subtotal
        +List~String~ mixItems
        +bool isMix()
        +DetailTransaksi fromJson(Map json)
        +Map toJson()
    }

    class RestockLog {
        +int id
        +int userId
        +String namaOwner
        +String namaBahan
        +int jumlahTambah
        +int stokSebelum
        +int stokSesudah
        +DateTime createdAt
        +RestockLog fromJson(Map json)
        +Map toJson()
    }

    class StokRusak {
        +int id
        +int userId
        +String namaOwner
        +String namaBahan
        +int jumlahRusak
        +int stokSebelum
        +int stokSesudah
        +String keterangan
        +DateTime createdAt
        +StokRusak fromJson(Map json)
        +Map toJson()
    }

    class DashboardOwnerData {
        +int totalPendapatanHariIni
        +int totalTransaksiHariIni
        +List~StokBahan~ stokBahan
        +List~ProdukTerlaris~ produkTerlaris
        +List~StokBahan~ stokKritis()
    }

    class ProdukTerlaris {
        +String tipeProduk
        +String varianProduk
        +int totalPorsi
        +int totalPendapatan
    }

    class NotificationModel {
        +int id
        +int userId
        +String title
        +String message
        +NotificationType type
        +bool isRead
        +DateTime createdAt
        +String? actionUrl
        +bool isStokKritis()
        +bool isTransaksi()
        +NotificationModel fromJson(Map json)
        +Map toJson()
    }

    class NotificationType {
        <<enumeration>>
        STOK_KRITIS
        TRANSAKSI_BARU
        RESTOCK
        STOK_RUSAK
        SISTEM
    }

    class PaymentModel {
        +int id
        +int transaksiId
        +PaymentMethod method
        +int amount
        +DateTime paidAt
        +String? referenceNumber
        +PaymentModel fromJson(Map json)
        +Map toJson()
    }

    class PaymentMethod {
        <<enumeration>>
        TUNAI
        QRIS
        TRANSFER_BANK
        E_WALLET
    }

    class DamagedStockModel {
        +int id
        +int userId
        +String namaOwner
        +String namaBahan
        +int jumlahRusak
        +int stokSebelum
        +int stokSesudah
        +DamageReason reason
        +String keterangan
        +DateTime createdAt
        +String displayReason()
        +DamagedStockModel fromJson(Map json)
        +Map toJson()
    }

    class DamageReason {
        <<enumeration>>
        KADALUARSA
        RUSAK_FISIK
        TUMPAH
        KONTAMINASI
        LAINNYA
    }

    class ProfileModel {
        +int id
        +String username
        +String namaLengkap
        +String role
        +String? email
        +String? noTelepon
        +String? alamat
        +DateTime? tanggalBergabung
        +String? fotoProfil
        +bool canEditProfile()
        +ProfileModel fromJson(Map json)
        +Map toJson()
    }

    class WorkerRegistrationData {
        +String username
        +String password
        +String namaLengkap
        +String? email
        +String? noTelepon
        +bool isValid()
        +Map toJson()
    }

    class ActivityLog {
        +int id
        +int userId
        +String namaUser
        +String action
        +String? details
        +DateTime timestamp
        +String displayAction()
        +ActivityLog fromJson(Map json)
        +Map toJson()
    }

    class TransaksiDetail {
        +Transaksi transaksi
        +PaymentModel? payment
        +List~DetailTransaksi~ items
        +String displayPaymentMethod()
        +String displayTotal()
    }

    Transaksi "1" *-- "1..*" DetailTransaksi : memiliki
    Transaksi "1" o-- "0..1" PaymentModel : dibayar dengan
    DetailTransaksi "1" *-- "0..4" String : mixItems
    DashboardOwnerData "1" *-- "1..*" StokBahan : berisi
    DashboardOwnerData "1" *-- "0..*" ProdukTerlaris : berisi
    NotificationModel "1" -- "1" NotificationType : memiliki tipe
    PaymentModel "1" -- "1" PaymentMethod : menggunakan metode
    DamagedStockModel "1" -- "1" DamageReason : memiliki alasan
    TransaksiDetail "1" *-- "1" Transaksi : berisi
    TransaksiDetail "1" o-- "0..1" PaymentModel : memiliki
    TransaksiDetail "1" *-- "1..*" DetailTransaksi : berisi
```

### 4.2 Repository Layer

```mermaid
classDiagram
    class AuthRepository {
        <<interface>>
        +Future~User~ login(String username, String password)
        +Future~void~ logout()
        +Future~User?~ getCurrentUser()
        +Future~bool~ isLoggedIn()
    }

    class StokRepository {
        <<interface>>
        +Future~List~StokBahan~~ getAllStok()
        +Future~void~ restock(Map~String,int~ items)
        +Future~void~ catatStokRusak(Map~String,int~ items, DamageReason reason, String keterangan)
        +Future~List~RestockLog~~ getRestockLog()
        +Future~List~DamagedStockModel~~ getStokRusakLog()
        +Future~List~DamagedStockModel~~ getStokRusakByReason(DamageReason reason)
    }

    class TransaksiRepository {
        <<interface>>
        +Future~Transaksi~ buatTransaksi(List~ItemTransaksi~ items, PaymentMethod paymentMethod)
        +Future~List~Transaksi~~ getTransaksiHariIni()
        +Future~List~Transaksi~~ getAllTransaksi(TransaksiFilter filter)
        +Future~TransaksiDetail~ getTransaksiDetail(int transaksiId)
        +Future~Transaksi~ editTransaksi(int id, List~ItemTransaksi~ items)
        +Future~void~ batalTransaksi(int id)
    }

    class DashboardRepository {
        <<interface>>
        +Future~DashboardOwnerData~ getDashboardOwner()
        +Future~DashboardPekerjaData~ getDashboardPekerja()
    }

    class ProdukRepository {
        <<interface>>
        +Future~List~Produk~~ getAllProduk()
        +Future~void~ updateHarga(int produkId, int hargaBaru)
    }

    class NotificationRepository {
        <<interface>>
        +Future~List~NotificationModel~~ getAllNotifications(int userId)
        +Future~List~NotificationModel~~ getUnreadNotifications(int userId)
        +Future~void~ markAsRead(int notificationId)
        +Future~void~ markAllAsRead(int userId)
        +Future~void~ createNotification(NotificationModel notification)
        +Future~int~ getUnreadCount(int userId)
    }

    class PaymentRepository {
        <<interface>>
        +Future~PaymentModel~ createPayment(int transaksiId, PaymentMethod method, int amount)
        +Future~PaymentModel?~ getPaymentByTransaksi(int transaksiId)
        +Future~List~PaymentModel~~ getPaymentHistory(DateTime startDate, DateTime endDate)
        +Future~Map~PaymentMethod,int~~ getPaymentMethodStats()
    }

    class ProfileRepository {
        <<interface>>
        +Future~ProfileModel~ getProfile(int userId)
        +Future~void~ updateProfile(int userId, Map~String,dynamic~ updates)
        +Future~void~ updatePassword(int userId, String oldPassword, String newPassword)
        +Future~void~ uploadProfilePhoto(int userId, File photo)
        +Future~List~ActivityLog~~ getActivityLog(int userId)
    }

    class WorkerRepository {
        <<interface>>
        +Future~User~ registerWorker(WorkerRegistrationData data)
        +Future~List~User~~ getAllWorkers()
        +Future~void~ deactivateWorker(int workerId)
        +Future~void~ activateWorker(int workerId)
    }

    class AuthRepositoryImpl {
        -SupabaseClient _supabase
        -LocalStorage _localStorage
        +Future~User~ login(String username, String password)
        +Future~void~ logout()
        +Future~User?~ getCurrentUser()
        +Future~bool~ isLoggedIn()
    }

    class StokRepositoryImpl {
        -SupabaseClient _supabase
        +Future~List~StokBahan~~ getAllStok()
        +Future~void~ restock(Map~String,int~ items)
        +Future~void~ catatStokRusak(Map~String,int~ items, DamageReason reason, String keterangan)
        +Future~List~RestockLog~~ getRestockLog()
        +Future~List~DamagedStockModel~~ getStokRusakLog()
        +Future~List~DamagedStockModel~~ getStokRusakByReason(DamageReason reason)
    }

    class TransaksiRepositoryImpl {
        -SupabaseClient _supabase
        +Future~Transaksi~ buatTransaksi(List~ItemTransaksi~ items, PaymentMethod paymentMethod)
        +Future~List~Transaksi~~ getTransaksiHariIni()
        +Future~List~Transaksi~~ getAllTransaksi(TransaksiFilter filter)
        +Future~TransaksiDetail~ getTransaksiDetail(int transaksiId)
        +Future~Transaksi~ editTransaksi(int id, List~ItemTransaksi~ items)
        +Future~void~ batalTransaksi(int id)
    }

    class NotificationRepositoryImpl {
        -SupabaseClient _supabase
        +Future~List~NotificationModel~~ getAllNotifications(int userId)
        +Future~List~NotificationModel~~ getUnreadNotifications(int userId)
        +Future~void~ markAsRead(int notificationId)
        +Future~void~ markAllAsRead(int userId)
        +Future~void~ createNotification(NotificationModel notification)
        +Future~int~ getUnreadCount(int userId)
    }

    class PaymentRepositoryImpl {
        -SupabaseClient _supabase
        +Future~PaymentModel~ createPayment(int transaksiId, PaymentMethod method, int amount)
        +Future~PaymentModel?~ getPaymentByTransaksi(int transaksiId)
        +Future~List~PaymentModel~~ getPaymentHistory(DateTime startDate, DateTime endDate)
        +Future~Map~PaymentMethod,int~~ getPaymentMethodStats()
    }

    class ProfileRepositoryImpl {
        -SupabaseClient _supabase
        -StorageClient _storage
        +Future~ProfileModel~ getProfile(int userId)
        +Future~void~ updateProfile(int userId, Map~String,dynamic~ updates)
        +Future~void~ updatePassword(int userId, String oldPassword, String newPassword)
        +Future~void~ uploadProfilePhoto(int userId, File photo)
        +Future~List~ActivityLog~~ getActivityLog(int userId)
    }

    class WorkerRepositoryImpl {
        -SupabaseClient _supabase
        +Future~User~ registerWorker(WorkerRegistrationData data)
        +Future~List~User~~ getAllWorkers()
        +Future~void~ deactivateWorker(int workerId)
        +Future~void~ activateWorker(int workerId)
    }

    class SupabaseClientWrapper {
        -SupabaseClient _client
        -LocalStorage _localStorage
        +Future~PostgrestResponse~ query(String table)
        +Future~PostgrestResponse~ insert(String table, Map data)
        +Future~PostgrestResponse~ update(String table, Map data)
        +Future~dynamic~ rpc(String functionName, Map params)
        +void setupAuthListener()
        -void _handleAuthStateChange()
    }

    AuthRepository <|.. AuthRepositoryImpl : implements
    StokRepository <|.. StokRepositoryImpl : implements
    TransaksiRepository <|.. TransaksiRepositoryImpl : implements
    NotificationRepository <|.. NotificationRepositoryImpl : implements
    PaymentRepository <|.. PaymentRepositoryImpl : implements
    ProfileRepository <|.. ProfileRepositoryImpl : implements
    WorkerRepository <|.. WorkerRepositoryImpl : implements
    AuthRepositoryImpl --> SupabaseClientWrapper : uses
    StokRepositoryImpl --> SupabaseClientWrapper : uses
    TransaksiRepositoryImpl --> SupabaseClientWrapper : uses
    NotificationRepositoryImpl --> SupabaseClientWrapper : uses
    PaymentRepositoryImpl --> SupabaseClientWrapper : uses
    ProfileRepositoryImpl --> SupabaseClientWrapper : uses
    WorkerRepositoryImpl --> SupabaseClientWrapper : uses
```

### 4.3 Provider/Riverpod Layer

```mermaid
classDiagram
    class AuthState {
        +User? user
        +bool isLoading
        +String? errorMessage
        +bool isAuthenticated()
    }

    class AuthNotifier {
        -AuthRepository _repository
        +AuthState state
        +Future~void~ login(String username, String password)
        +Future~void~ logout()
        +Future~void~ checkAuthStatus()
    }

    class StokState {
        +List~StokBahan~ stokList
        +bool isLoading
        +String? errorMessage
        +DateTime? lastUpdated
        +List~StokBahan~ stokKritis()
    }

    class StokNotifier {
        -StokRepository _repository
        +StokState state
        +Future~void~ loadStok()
        +Future~void~ restock(Map~String,int~ items)
        +Future~void~ catatStokRusak(Map~String,int~ items)
        +Future~void~ refresh()
    }

    class TransaksiState {
        +List~Transaksi~ transaksiList
        +bool isLoading
        +String? errorMessage
    }

    class TransaksiNotifier {
        -TransaksiRepository _repository
        +TransaksiState state
        +Future~void~ loadTransaksiHariIni()
        +Future~void~ buatTransaksi(List~ItemTransaksi~ items)
        +Future~void~ editTransaksi(int id, List~ItemTransaksi~ items)
        +Future~void~ batalTransaksi(int id)
    }

    class KasirState {
        +List~ItemKeranjang~ keranjang
        +int totalHarga
        +bool isLoading
        +String? errorMessage
        +void tambahItem(ItemKeranjang item)
        +void hapusItem(int index)
        +void reset()
    }

    class KasirNotifier {
        -TransaksiRepository _repository
        +KasirState state
        +void tambahItem(Produk produk, int qty, List~String~ mixItems)
        +void hapusItem(int index)
        +Future~void~ konfirmasiTransaksi()
        +void reset()
    }

    class DashboardOwnerNotifier {
        -DashboardRepository _repository
        +AsyncValue~DashboardOwnerData~ state
        +Future~void~ load()
        +Future~void~ refresh()
    }

    class NotificationState {
        +List~NotificationModel~ notifications
        +int unreadCount
        +bool isLoading
        +String? errorMessage
        +List~NotificationModel~ unreadNotifications()
    }

    class NotificationNotifier {
        -NotificationRepository _repository
        +NotificationState state
        +Future~void~ loadNotifications()
        +Future~void~ markAsRead(int notificationId)
        +Future~void~ markAllAsRead()
        +Future~void~ refresh()
        +Stream~NotificationModel~ subscribeToNotifications()
    }

    class PaymentState {
        +PaymentMethod selectedMethod
        +bool isProcessing
        +String? errorMessage
        +Map~PaymentMethod,int~ methodStats
    }

    class PaymentNotifier {
        -PaymentRepository _repository
        +PaymentState state
        +void selectPaymentMethod(PaymentMethod method)
        +Future~PaymentModel~ processPayment(int transaksiId, int amount)
        +Future~void~ loadPaymentStats()
    }

    class ProfileState {
        +ProfileModel? profile
        +bool isLoading
        +bool isEditing
        +String? errorMessage
        +List~ActivityLog~ activityLogs
    }

    class ProfileNotifier {
        -ProfileRepository _repository
        +ProfileState state
        +Future~void~ loadProfile(int userId)
        +Future~void~ updateProfile(Map~String,dynamic~ updates)
        +Future~void~ changePassword(String oldPassword, String newPassword)
        +Future~void~ uploadPhoto(File photo)
        +Future~void~ loadActivityLog()
        +void toggleEditMode()
    }

    class WorkerRegistrationState {
        +WorkerRegistrationData data
        +bool isSubmitting
        +String? errorMessage
        +Map~String,String~ validationErrors
    }

    class WorkerRegistrationNotifier {
        -WorkerRepository _repository
        +WorkerRegistrationState state
        +void updateField(String field, String value)
        +Future~void~ submitRegistration()
        +bool validateForm()
    }

    AuthNotifier --> AuthState : manages
    StokNotifier --> StokState : manages
    TransaksiNotifier --> TransaksiState : manages
    KasirNotifier --> KasirState : manages
    NotificationNotifier --> NotificationState : manages
    PaymentNotifier --> PaymentState : manages
    ProfileNotifier --> ProfileState : manages
    WorkerRegistrationNotifier --> WorkerRegistrationState : manages
```

## 5. Sequence Diagrams

### SD-01: Login & Autentikasi

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter App
    participant Auth as AuthNotifier
    participant Repo as AuthRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    User->>App: Buka aplikasi
    App->>Auth: checkAuthStatus()
    Auth->>Repo: isLoggedIn()
    Repo->>Supa: supabase.auth.currentSession
    Supa-->>Repo: null (tidak ada session)
    Repo-->>Auth: false
    Auth-->>App: state = unauthenticated
    App-->>User: Tampilkan halaman Login

    User->>App: Input username & password
    User->>App: Tekan tombol Login
    App->>Auth: login(username, password)
    Auth->>Auth: state = loading
    App-->>User: Tampilkan loading indicator

    Auth->>Repo: login(username, password)
    Repo->>Supa: supabase.auth.signInWithPassword(\nemail: username, password: password)
    Supa->>DB: SELECT * FROM auth.users\nWHERE email = ?
    DB-->>Supa: User record

    alt Kredensial Valid
        Supa->>Supa: Verifikasi password (bcrypt)
        Supa->>Supa: Generate JWT token & refresh token
        Supa->>DB: SELECT role, nama_lengkap FROM users\nWHERE id = auth.uid()
        DB-->>Supa: User metadata
        Supa-->>Repo: AuthResponse\n{session: {access_token, user}, user: {id, email}}
        Repo->>Repo: Simpan session ke SharedPreferences
        Repo->>DB: Query user metadata (role, nama_lengkap)
        DB-->>Repo: User metadata
        Repo-->>Auth: User object (dengan role)
        Auth->>Auth: state = authenticated(user)

        alt Role = Owner
            Auth-->>App: Redirect ke Dashboard Owner
            App-->>User: Tampilkan Dashboard Owner
        else Role = Pekerja
            Auth-->>App: Redirect ke Dashboard Pekerja
            App-->>User: Tampilkan Dashboard Pekerja
        end

    else Kredensial Tidak Valid
        Supa-->>Repo: AuthException\n{message: "Invalid login credentials"}
        Repo-->>Auth: AuthException
        Auth->>Auth: state = error
        Auth-->>App: errorMessage = "Username atau password salah"
        App-->>User: Tampilkan pesan kesalahan
    end
```

---

### SD-02: Pencatatan Transaksi Non-Mix (Pekerja)

```mermaid
sequenceDiagram
    actor Pekerja
    participant App as Flutter App
    participant Kasir as KasirNotifier
    participant Repo as TransaksiRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Pekerja->>App: Buka modul Kasir
    App-->>Pekerja: Tampilkan pilihan Tipe Produk

    Pekerja->>App: Pilih tipe (mis. Kukus Kecil)
    App-->>Pekerja: Tampilkan daftar varian\n(Ayam Ori, Ayam Udang, dll.)

    Pekerja->>App: Pilih varian (mis. Ayam Udang)
    Pekerja->>App: Set qty (mis. 2)
    App->>Kasir: tambahItem(produk, qty=2, mixItems=[])
    Kasir->>Kasir: Hitung subtotal = 16000 × 2 = 32000
    Kasir->>Kasir: Tambah ke keranjang
    App-->>Pekerja: Update ringkasan transaksi\nTotal: Rp 32.000

    Pekerja->>App: Tekan Konfirmasi Transaksi
    App-->>Pekerja: Tampilkan dialog konfirmasi
    Pekerja->>App: Konfirmasi

    App->>Kasir: konfirmasiTransaksi()
    Kasir->>Kasir: state = loading
    App-->>Pekerja: Tampilkan loading indicator

    Kasir->>Repo: buatTransaksi(items)
    Repo->>Supa: supabase.rpc('buat_transaksi',\n{p_user_id: userId, p_items: items})
    Supa->>DB: CALL buat_transaksi(...)

    Note over DB: PostgreSQL Function Execution
    DB->>DB: BEGIN TRANSACTION
    DB->>DB: SELECT stok_bahan FOR UPDATE (lock row)

    alt Stok Mencukupi (Ayam Udang >= 8 pcs)
        DB->>DB: UPDATE stok_bahan\nSET jumlah = jumlah - 8\nWHERE nama_bahan = 'ayam_udang'
        DB->>DB: INSERT INTO transaksi\n(user_id, total_harga, status)
        DB->>DB: INSERT INTO detail_transaksi\n(transaksi_id, produk_id, qty, ...)
        DB->>DB: COMMIT
        DB-->>Supa: {transaksi_id, total_harga, status: 'success'}
        Supa-->>Repo: JSONB response
        Repo-->>Kasir: Transaksi object
        Kasir->>Kasir: state = success
        Kasir->>Kasir: reset keranjang
        App-->>Pekerja: Tampilkan konfirmasi sukses\n"Transaksi berhasil dicatat!"

    else Stok Tidak Mencukupi
        DB->>DB: ROLLBACK
        DB-->>Supa: PostgrestException\n{message: "Stok Ayam Udang tidak mencukupi\n(tersedia: 4 pcs, dibutuhkan: 8 pcs)"}
        Supa-->>Repo: PostgrestException
        Repo-->>Kasir: StokTidakCukupException
        Kasir->>Kasir: state = error
        App-->>Pekerja: Tampilkan pesan error\n"Stok Ayam Udang tidak mencukupi"
    end
```

---

### SD-03: Pencatatan Transaksi Mix (Pekerja)

```mermaid
sequenceDiagram
    actor Pekerja
    participant App as Flutter App
    participant Kasir as KasirNotifier
    participant Repo as TransaksiRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Pekerja->>App: Pilih tipe Kukus Kecil
    Pekerja->>App: Pilih varian Mix
    App-->>Pekerja: Tampilkan pop-up checklist\n(Ayam Udang, Smokebeef, Keju, Nori, Lumpia)

    loop Pilih bahan (max 4)
        Pekerja->>App: Centang bahan (mis. Ayam Udang)
        App->>App: Hitung jumlah terpilih
        alt Sudah 4 bahan terpilih
            App-->>Pekerja: Nonaktifkan pilihan lain
        end
    end

    Note over Pekerja,App: Pekerja memilih: Ayam Udang, Smokebeef, Keju, Nori

    Pekerja->>App: Tekan Konfirmasi di pop-up
    App->>App: Validasi: tepat 4 bahan unik?
    App->>Kasir: tambahItem(produk_mix, qty=1,\nmixItems=[ayam_udang, smokebeef, keju, nori])
    Kasir->>Kasir: Hitung subtotal = 16000 × 1 = 16000
    App-->>Pekerja: Tutup pop-up\nUpdate ringkasan transaksi

    Pekerja->>App: Konfirmasi Transaksi
    Kasir->>Repo: buatTransaksi(items)
    Repo->>Supa: supabase.rpc('buat_transaksi',\n{p_user_id: userId, p_items: items})

    Supa->>DB: CALL buat_transaksi(...)
    DB->>DB: BEGIN TRANSACTION
    DB->>DB: Validasi mix_items:\n- Tepat 4 item?\n- Semua unik?\n- Semua valid?

    alt Validasi Mix Gagal
        DB->>DB: ROLLBACK
        DB-->>Supa: PostgrestException\n{message: "Mix harus terdiri dari tepat 4 bahan berbeda"}
        Supa-->>Repo: PostgrestException
        Repo-->>Kasir: ValidationException
        App-->>Pekerja: Tampilkan pesan error
    else Validasi Mix Berhasil
        DB->>DB: SELECT stok_bahan FOR UPDATE\nWHERE nama_bahan IN\n(ayam_udang, smokebeef, keju, nori)
        DB-->>DB: Stok masing-masing bahan

        alt Semua Stok Mencukupi (masing-masing >= 1)
            DB->>DB: UPDATE stok_bahan SET jumlah = jumlah - 1\nWHERE nama_bahan = 'ayam_udang'
            DB->>DB: UPDATE stok_bahan SET jumlah = jumlah - 1\nWHERE nama_bahan = 'smokebeef'
            DB->>DB: UPDATE stok_bahan SET jumlah = jumlah - 1\nWHERE nama_bahan = 'keju'
            DB->>DB: UPDATE stok_bahan SET jumlah = jumlah - 1\nWHERE nama_bahan = 'nori'
            DB->>DB: INSERT INTO transaksi (...)
            DB->>DB: INSERT INTO detail_transaksi (...)
            DB->>DB: INSERT INTO detail_mix (4 rows)
            DB->>DB: COMMIT
            DB-->>Supa: {transaksi_id, total_harga, status: 'success'}
            Supa-->>Repo: JSONB response
            Repo-->>Kasir: Transaksi object
            App-->>Pekerja: Konfirmasi sukses
        else Ada Stok Tidak Mencukupi
            DB->>DB: ROLLBACK
            DB-->>Supa: PostgrestException\n{message: "Stok [nama_bahan] tidak mencukupi"}
            Supa-->>Repo: PostgrestException
            Repo-->>Kasir: StokTidakCukupException
            App-->>Pekerja: Tampilkan pesan error
        end
    end
```

---

### SD-04: Edit Transaksi (Pekerja)

```mermaid
sequenceDiagram
    actor Pekerja
    participant App as Flutter App
    participant TxNotifier as TransaksiNotifier
    participant Repo as TransaksiRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Pekerja->>App: Buka Riwayat Transaksi
    App-->>Pekerja: Tampilkan daftar transaksi hari ini

    Pekerja->>App: Pilih transaksi yang ingin diedit
    App-->>Pekerja: Tampilkan detail transaksi

    Pekerja->>App: Tekan tombol Edit
    App-->>Pekerja: Tampilkan form edit\n(pre-filled dengan data lama)

    Pekerja->>App: Ubah item/varian/qty
    Pekerja->>App: Tekan Simpan Perubahan

    App->>TxNotifier: editTransaksi(id, newItems)
    TxNotifier->>TxNotifier: state = loading
    App-->>Pekerja: Tampilkan loading indicator

    TxNotifier->>Repo: editTransaksi(id, newItems)
    Repo->>Supa: supabase.rpc('edit_transaksi',\n{p_transaksi_id: id, p_items: newItems})

    Supa->>DB: CALL edit_transaksi(...)
    DB->>DB: BEGIN TRANSACTION
    DB->>DB: SELECT transaksi WHERE id = ?\nFOR UPDATE
    DB-->>DB: Data transaksi lama + detail lama

    Note over DB: Rollback stok dari transaksi lama
    DB->>DB: UPDATE stok_bahan\nSET jumlah = jumlah + [qty_lama × faktor]\nFOR EACH item lama

    Note over DB: Validasi & kurangi stok untuk transaksi baru
    DB->>DB: SELECT stok_bahan FOR UPDATE\nFOR EACH bahan baru

    alt Stok Baru Mencukupi
        DB->>DB: UPDATE stok_bahan\nSET jumlah = jumlah - [qty_baru × faktor]\nFOR EACH item baru
        DB->>DB: DELETE FROM detail_transaksi\nWHERE transaksi_id = ?
        DB->>DB: DELETE FROM detail_mix\nWHERE detail_transaksi_id IN (...)
        DB->>DB: INSERT INTO detail_transaksi (new items)
        DB->>DB: UPDATE transaksi\nSET total_harga = ?, updated_at = NOW()
        DB->>DB: COMMIT
        DB-->>Supa: {transaksi: {...updated}}
        Supa-->>Repo: JSONB response
        Repo-->>TxNotifier: Updated Transaksi
        TxNotifier->>TxNotifier: Update state list
        App-->>Pekerja: Tampilkan konfirmasi\n"Transaksi berhasil diperbarui"

    else Stok Baru Tidak Mencukupi
        DB->>DB: ROLLBACK
        Note over DB: Stok kembali ke kondisi sebelum edit
        DB-->>Supa: PostgrestException\n{message: "Stok [bahan] tidak mencukupi"}
        Supa-->>Repo: PostgrestException
        Repo-->>TxNotifier: StokTidakCukupException
        App-->>Pekerja: Tampilkan pesan error
    end
```

---

### SD-05: Batal Transaksi (Pekerja)

```mermaid
sequenceDiagram
    actor Pekerja
    participant App as Flutter App
    participant TxNotifier as TransaksiNotifier
    participant Repo as TransaksiRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Pekerja->>App: Pilih transaksi dari riwayat
    App-->>Pekerja: Tampilkan detail transaksi

    Pekerja->>App: Tekan tombol Batal Transaksi
    App-->>Pekerja: Tampilkan dialog konfirmasi\n"Yakin ingin membatalkan transaksi ini?"

    Pekerja->>App: Konfirmasi "Ya, Batalkan"
    App->>TxNotifier: batalTransaksi(id)
    TxNotifier->>TxNotifier: state = loading

    TxNotifier->>Repo: batalTransaksi(id)
    Repo->>Supa: supabase.rpc('batal_transaksi',\n{p_transaksi_id: id, p_user_id: userId})

    Supa->>DB: CALL batal_transaksi(...)
    DB->>DB: BEGIN TRANSACTION
    DB->>DB: SELECT transaksi WHERE id = ?\nFOR UPDATE
    DB-->>DB: Data transaksi + detail

    alt Transaksi Masih Aktif
        Note over DB: Rollback stok untuk setiap item
        loop Untuk setiap detail_transaksi
            alt Varian Non-Mix (Kukus)
                DB->>DB: UPDATE stok_bahan\nSET jumlah = jumlah + (qty × 4)\nWHERE nama_bahan = [varian]
            else Varian Non-Mix (Mentai)
                DB->>DB: UPDATE stok_bahan\nSET jumlah = jumlah + (qty × 6)\nWHERE nama_bahan = [varian]
            else Varian Mix
                DB->>DB: UPDATE stok_bahan\nSET jumlah = jumlah + qty\nFOR EACH bahan in detail_mix
            end
        end

        DB->>DB: UPDATE transaksi\nSET status = 'dibatalkan', updated_at = NOW()\nWHERE id = ?
        DB->>DB: COMMIT
        DB-->>Supa: {message: "Transaksi berhasil dibatalkan"}
        Supa-->>Repo: JSONB response
        Repo-->>TxNotifier: Success
        TxNotifier->>TxNotifier: Update status transaksi di state
        App-->>Pekerja: Tampilkan konfirmasi\n"Transaksi berhasil dibatalkan"

    else Transaksi Sudah Dibatalkan
        DB->>DB: ROLLBACK
        DB-->>Supa: PostgrestException\n{message: "Transaksi sudah dibatalkan sebelumnya"}
        Supa-->>Repo: PostgrestException
        Repo-->>TxNotifier: ValidationException
        App-->>Pekerja: Tampilkan pesan error
    end
```

---

### SD-06: Restock Bahan Baku (Owner)

```mermaid
sequenceDiagram
    actor Owner
    participant App as Flutter App
    participant StokNotifier as StokNotifier
    participant Repo as StokRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Owner->>App: Buka halaman Restock
    App->>StokNotifier: loadStok()
    StokNotifier->>Repo: getAllStok()
    Repo->>Supa: supabase.from('stok_bahan').select('*')
    Supa->>DB: SELECT * FROM stok_bahan
    DB-->>Supa: Data stok semua bahan
    Supa-->>Repo: List<Map<String, dynamic>>
    Repo-->>StokNotifier: List StokBahan
    App-->>Owner: Tampilkan form restock dengan stok terkini setiap bahan

    Owner->>App: Input jumlah restock per bahan (mis. Ayam Ori +50, Keju +30)
    App->>App: Validasi semua nilai lebih dari 0 dan bilangan bulat

    alt Validasi Gagal
        App-->>Owner: Tampilkan pesan validasi
    else Validasi Berhasil
        Owner->>App: Tekan Simpan Restock
        App->>StokNotifier: restock({ayam_ori: 50, keju: 30})
        StokNotifier->>StokNotifier: state = loading
        StokNotifier->>Repo: restock(items)
        Repo->>Supa: supabase.rpc('restock_bahan',\n{p_user_id: userId, p_items: items})
        Supa->>DB: CALL restock_bahan(...)
        DB->>DB: BEGIN TRANSACTION
        loop Untuk setiap bahan yang di-restock
            DB->>DB: SELECT jumlah FROM stok_bahan WHERE nama_bahan = ? FOR UPDATE
            DB-->>DB: Stok sebelum
            DB->>DB: UPDATE stok_bahan SET jumlah = jumlah + ? WHERE nama_bahan = ?
            DB->>DB: INSERT INTO restock_log (user_id, nama_bahan, jumlah_tambah, stok_sebelum, stok_sesudah)
        end
        DB->>DB: COMMIT
        DB-->>Supa: {status: 'success', message: 'Restock berhasil'}
        Supa-->>Repo: JSONB response
        Repo-->>StokNotifier: Success
        StokNotifier->>StokNotifier: Reload stok terbaru
        App-->>Owner: Tampilkan konfirmasi "Restock berhasil disimpan"
        App-->>Owner: Update tampilan stok terkini
    end
```

---

### SD-07: Input Stok Rusak (Owner)

```mermaid
sequenceDiagram
    actor Owner
    participant App as Flutter App
    participant StokNotifier as StokNotifier
    participant Repo as StokRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Owner->>App: Buka halaman Stok Rusak
    App->>StokNotifier: loadStok()
    StokNotifier->>Repo: getAllStok()
    Repo->>Supa: supabase.from('stok_bahan').select('*')
    Supa->>DB: SELECT * FROM stok_bahan
    DB-->>Supa: Data stok
    Supa-->>Repo: List<Map<String, dynamic>>
    Repo-->>StokNotifier: List StokBahan
    App-->>Owner: Tampilkan form stok rusak dengan stok terkini

    Owner->>App: Input jumlah rusak per bahan (mis. Nori: 10 pcs rusak)
    App->>App: Validasi sisi klien: nilai lebih dari 0, bilangan bulat, tidak melebihi stok

    alt Validasi Klien Gagal
        App-->>Owner: Tampilkan pesan validasi
    else Validasi Klien Berhasil
        Owner->>App: Tekan Simpan
        App->>StokNotifier: catatStokRusak({nori: 10}, keterangan)
        StokNotifier->>StokNotifier: state = loading
        StokNotifier->>Repo: catatStokRusak(items)
        Repo->>Supa: supabase.rpc('catat_stok_rusak',\n{p_user_id: userId, p_items: items, p_keterangan: keterangan})
        Supa->>DB: CALL catat_stok_rusak(...)
        DB->>DB: BEGIN TRANSACTION
        loop Untuk setiap bahan rusak
            DB->>DB: SELECT jumlah FROM stok_bahan WHERE nama_bahan = ? FOR UPDATE
            DB-->>DB: Stok saat ini
            alt Jumlah Rusak melebihi Stok Tersedia
                DB->>DB: ROLLBACK
                DB-->>Supa: PostgrestException\n{message: "Jumlah rusak melebihi stok [nama_bahan]"}
                Supa-->>Repo: PostgrestException
                Repo-->>StokNotifier: ValidationException
                App-->>Owner: Tampilkan pesan error
            else Stok Mencukupi
                DB->>DB: UPDATE stok_bahan SET jumlah = jumlah - ? WHERE nama_bahan = ?
                DB->>DB: INSERT INTO stok_rusak (user_id, nama_bahan, jumlah_rusak, stok_sebelum, stok_sesudah, keterangan)
            end
        end
        DB->>DB: COMMIT
        DB-->>Supa: {status: 'success', message: 'Stok rusak berhasil dicatat'}
        Supa-->>Repo: JSONB response
        Repo-->>StokNotifier: Success
        StokNotifier->>StokNotifier: Reload stok terbaru
        App-->>Owner: Tampilkan konfirmasi sukses
    end
```

---

### SD-08: Dashboard Owner (Load Analytics)

```mermaid
sequenceDiagram
    actor Owner
    participant App as Flutter App
    participant DashNotifier as DashboardOwnerNotifier
    participant Repo as DashboardRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Owner->>App: Login berhasil atau buka Dashboard Owner
    App->>DashNotifier: load()
    DashNotifier->>DashNotifier: state = loading
    App-->>Owner: Tampilkan skeleton loading

    DashNotifier->>Repo: getDashboardOwner()
    Repo->>Supa: Multiple queries in parallel

    par Query Paralel ke Database
        Supa->>DB: SELECT SUM(total_harga), COUNT(*) FROM transaksi WHERE DATE(created_at) = CURRENT_DATE AND status = 'aktif'
        DB-->>Supa: {pendapatan: 450000, total_transaksi: 28}
    and
        Supa->>DB: SELECT * FROM stok_bahan ORDER BY jumlah ASC
        DB-->>Supa: List stok semua bahan
    and
        Supa->>DB: SELECT p.tipe, p.varian, SUM(dt.qty) as total_porsi FROM detail_transaksi dt JOIN produk p ON dt.produk_id = p.id JOIN transaksi t ON dt.transaksi_id = t.id WHERE DATE(t.created_at) = CURRENT_DATE AND t.status = 'aktif' GROUP BY p.id ORDER BY total_porsi DESC LIMIT 5
        DB-->>Supa: List produk terlaris
    end

    Repo->>Repo: Aggregate semua data dan tandai stok kritis
    Repo-->>DashNotifier: DashboardOwnerData
    DashNotifier->>DashNotifier: state = data(dashboardData)
    App-->>Owner: Render Dashboard dengan Total Pendapatan, Total Transaksi, Stok Bahan, Produk Terlaris, dan Alert stok kritis
```

---

### SD-09: Dashboard Pekerja (Load Stok)

```mermaid
sequenceDiagram
    actor Pekerja
    participant App as Flutter App
    participant StokNotifier as StokNotifier
    participant Repo as StokRepository
    participant Supa as Supabase Client
    participant DB as PostgreSQL

    Pekerja->>App: Login berhasil atau buka Dashboard Pekerja
    App->>StokNotifier: loadStok()
    StokNotifier->>StokNotifier: state = loading
    App-->>Pekerja: Tampilkan skeleton loading

    StokNotifier->>Repo: getAllStok()
    Repo->>Supa: supabase.from('stok_bahan').select('*').order('nama_bahan')
    Supa->>DB: SELECT * FROM stok_bahan ORDER BY nama_bahan ASC
    DB-->>Supa: List semua stok bahan
    Supa-->>Repo: List<Map<String, dynamic>>
    Repo->>Repo: Tandai stok kritis jika jumlah kurang dari 20
    Repo-->>StokNotifier: List StokBahan dan timestamp
    StokNotifier->>StokNotifier: state = loaded(stokList, lastUpdated)
    App-->>Pekerja: Render Dashboard dengan indikator warna hijau untuk stok >= 20 dan merah untuk stok < 20

    Pekerja->>App: Tekan tombol Refresh
    App->>StokNotifier: refresh()
    Note over App,DB: Ulangi alur di atas
    App-->>Pekerja: Update tampilan stok terkini
```

---

### SD-10: Token Expired / Auto Logout

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter App
    participant ApiClient as Supabase Client Interceptor
    participant Auth as AuthNotifier
    participant Repo as AuthRepository
    participant Supa as Supabase

    User->>App: Melakukan aksi apapun (mis. buka dashboard, catat transaksi)
    App->>ApiClient: Request ke Supabase dengan token lama di header
    ApiClient->>Supa: Query atau RPC dengan Authorization Bearer expired_token
    Supa->>Supa: Validasi token
    Supa->>Supa: Token expired atau tidak valid
    Supa-->>ApiClient: 401 Unauthorized {message: "Token tidak valid atau kedaluwarsa"}

    Note over ApiClient: Supabase client menangkap response 401
    ApiClient->>Auth: handleUnauthorized()
    Auth->>Repo: logout()
    Repo->>Repo: Hapus session dari Supabase Auth
    Repo->>Repo: Hapus data user dari SharedPreferences
    Repo-->>Auth: Done
    Auth->>Auth: state = unauthenticated
    Auth-->>App: Trigger redirect ke Login
    App-->>User: Redirect ke halaman Login
    App-->>User: Tampilkan pesan "Sesi Anda telah berakhir. Silakan login kembali."
```


## 6. Komponen dan Antarmuka

### 6.1 Komponen Flutter Utama

#### SupabaseClientWrapper

Kelas singleton yang membungkus Supabase client dengan konfigurasi:

- **Supabase URL & Anon Key**: Dikonfigurasi dari environment variable
- **Auth State Listener**: Mendengarkan perubahan auth state (login/logout)
- **Automatic Token Refresh**: Supabase SDK handle token refresh otomatis
- **Error Handling**: Centralized error handling untuk PostgrestException

```dart
class SupabaseClientWrapper {
  static final SupabaseClient _client = Supabase.instance.client;
  
  // Auth methods
  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
  
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
  
  User? get currentUser => _client.auth.currentUser;
  
  // Database queries
  PostgrestFilterBuilder from(String table) {
    return _client.from(table);
  }
  
  // RPC calls
  Future<T> rpc<T>(String functionName, {Map<String, dynamic>? params}) async {
    return await _client.rpc(functionName, params: params);
  }
  
  // Realtime subscriptions (optional)
  RealtimeChannel channel(String channelName) {
    return _client.channel(channelName);
  }
}
```

#### GoRouter Configuration (Updated Group 2)

```
/ (root)
├── /login                          → LoginScreen
├── /register-worker                → RegisterWorkerScreen (NEW)
├── /forgot-password                → ForgotPasswordScreen (NEW)
│   └── /reset-password             → ResetPasswordScreen (NEW)
├── /notifications                  → NotificationScreen (NEW - Shared)
├── /profile                        → ProfileScreen (NEW - Shared)
├── /dashboard/pekerja              → DashboardPekerjaScreen (guard: isPekerja)
│   ├── /kasir                      → KasirScreen
│   │   ├── /payment-method         → PaymentMethodScreen (NEW)
│   │   └── /transaction-success    → TransactionSuccessScreen (NEW)
│   └── /riwayat                    → RiwayatTransaksiScreen
└── /dashboard/owner                → DashboardOwnerScreen (guard: isOwner)
    ├── /monitoring                 → MonitoringTransaksiScreen
    │   └── /detail/:id             → TransactionDetailScreen (NEW)
    ├── /restock                    → RestockScreen
    ├── /stok-rusak                 → StokRusakScreen
    │   └── /riwayat                → DamagedStockHistoryScreen (NEW)
    └── /manajemen-produk           → ManajemenProdukScreen
```

**Perubahan Navigasi Group 2:**
- **Auth Flow**: Tambah register worker, forgot password, reset password
- **Shared**: Tambah notifications dan profile (accessible dari header icon)
- **Worker Flow**: Tambah payment method dan transaction success dalam kasir flow
- **Owner Flow**: Tambah transaction detail dan damaged stock history

**Auth Guard Implementation**:
```dart
redirect: (context, state) {
  final isLoggedIn = ref.read(authProvider).maybeWhen(
    authenticated: (_) => true,
    orElse: () => false,
  );
  
  if (!isLoggedIn && state.location != '/login') {
    return '/login';
  }
  
  final userRole = ref.read(userRoleProvider);
  if (state.location.startsWith('/dashboard/owner') && userRole != 'owner') {
    return '/dashboard/pekerja';
  }
  
  return null;
}
```

### 6.2 Antarmuka Repository

Semua repository menggunakan interface (abstract class) untuk memungkinkan dependency injection dan pengujian dengan mock.

```dart
abstract class AuthRepository {
  Future<User> login(String username, String password);
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> isLoggedIn();
  Future<void> registerWorker(WorkerRegistrationData data); // NEW
  Future<void> sendPasswordResetEmail(String email); // NEW
  Future<void> resetPassword(String token, String newPassword); // NEW
}

abstract class StokRepository {
  Future<List<StokBahan>> getAllStok();
  Future<void> restock(Map<String, int> items);
  Future<void> catatStokRusak(Map<String, int> items, {String? keterangan, DamageReason? alasan}); // UPDATED
  Future<List<RestockLog>> getRestockLog();
  Future<List<StokRusak>> getStokRusakLog();
  Future<int> getTotalRusakBulanIni(); // NEW
}

abstract class TransaksiRepository {
  Future<Transaksi> buatTransaksi(List<ItemTransaksi> items, PaymentMethod metode); // UPDATED
  Future<List<Transaksi>> getTransaksiHariIni();
  Future<List<Transaksi>> getAllTransaksi(TransaksiFilter filter);
  Future<Transaksi> editTransaksi(int id, List<ItemTransaksi> items);
  Future<void> batalTransaksi(int id);
  Future<Transaksi> getTransaksiDetail(int id); // NEW
  Future<void> hapusTransaksi(int id); // NEW
}

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotifications();
  Future<void> markAsRead(int notificationId);
  Future<void> markAllAsRead();
  Future<int> getUnreadCount();
  Stream<NotificationModel> watchNotifications(); // Realtime
}

abstract class ProfileRepository {
  Future<User> getProfile();
  Future<void> updateProfile(ProfileUpdateData data);
  Future<void> changePassword(String oldPassword, String newPassword);
  Future<void> updateNotificationSettings(bool enabled);
  Future<void> updateLanguage(String languageCode);
  Future<List<ActivityLog>> getRecentActivities();
}

abstract class ProdukRepository {
  Future<List<Produk>> getAllProduk();
  Future<void> updateHarga(int produkId, int hargaBaru);
  Future<void> tambahProduk(ProdukCreateData data); // NEW
  Future<void> hapusProduk(int produkId); // NEW
}
```

**Implementation Example (TransaksiRepository)**:
```dart
class TransaksiRepositoryImpl implements TransaksiRepository {
  final SupabaseClient _supabase;
  
  @override
  Future<Transaksi> buatTransaksi(List<ItemTransaksi> items) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final itemsJson = items.map((e) => e.toJson()).toList();
      
      // Call PostgreSQL function via RPC
      final response = await _supabase.rpc('buat_transaksi', params: {
        'p_user_id': userId,
        'p_items': itemsJson,
      });
      
      // Fetch full transaction details
      final transaksiId = response['transaksi_id'];
      final transaksi = await _supabase
        .from('transaksi')
        .select('*, detail_transaksi(*)')
        .eq('id', transaksiId)
        .single();
      
      return Transaksi.fromJson(transaksi);
    } on PostgrestException catch (e) {
      if (e.message.contains('tidak mencukupi')) {
        throw StokTidakCukupException(e.message);
      }
      throw AppException(e.message);
    }
  }
  
  @override
  Future<void> batalTransaksi(int id) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      await _supabase.rpc('batal_transaksi', params: {
        'p_transaksi_id': id,
        'p_user_id': userId,
      });
    } on PostgrestException catch (e) {
      throw AppException(e.message);
    }
  }
}
```

---

## 7. Model Data

### 7.1 ItemTransaksi (DTO untuk Request)

```dart
class ItemTransaksi {
  final int produkId;
  final int qty;
  final List<String> mixItems; // kosong jika bukan Mix

  bool get isMix => mixItems.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'produk_id': produkId,
    'qty': qty,
    if (isMix) 'mix_items': mixItems,
  };
}
```

### 7.2 TransaksiFilter (DTO untuk Query)

```dart
class TransaksiFilter {
  final String? namaPekerja;
  final DateTime? tanggalMulai;
  final DateTime? tanggalAkhir;
  final String? status;

  Map<String, dynamic> toQueryParams() => {
    if (namaPekerja != null) 'pekerja': namaPekerja,
    if (tanggalMulai != null) 'dari': tanggalMulai!.toIso8601String(),
    if (tanggalAkhir != null) 'sampai': tanggalAkhir!.toIso8601String(),
    if (status != null) 'status': status,
  };
}
```

### 7.3 Model Data Baru (Group 2)

#### NotificationModel

```dart
class NotificationModel {
  final int id;
  final String userId;
  final String tipe;
  final String judul;
  final String pesan;
  final bool isRead;
  final DateTime createdAt;

  bool get isStokKritis => tipe == 'stok_kritis';
  bool get isLaporanBulanan => tipe == 'laporan_bulanan';
  
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  NotificationModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      userId = json['user_id'],
      tipe = json['tipe'],
      judul = json['judul'],
      pesan = json['pesan'],
      isRead = json['is_read'] ?? false,
      createdAt = DateTime.parse(json['created_at']);

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'tipe': tipe,
    'judul': judul,
    'pesan': pesan,
    'is_read': isRead,
    'created_at': createdAt.toIso8601String(),
  };
}
```

#### PaymentModel

```dart
enum PaymentMethod {
  tunai('tunai', 'Tunai (Cash)', 'Bayar langsung di kasir'),
  qris('qris', 'QRIS', 'Scan QR untuk pembayaran');

  const PaymentMethod(this.value, this.displayName, this.description);
  
  final String value;
  final String displayName;
  final String description;
}

class PaymentModel {
  final int id;
  final int transaksiId;
  final PaymentMethod metode;
  final DateTime createdAt;

  PaymentModel({
    required this.id,
    required this.transaksiId,
    required this.metode,
    required this.createdAt,
  });

  PaymentModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      transaksiId = json['transaksi_id'],
      metode = PaymentMethod.values.firstWhere(
        (e) => e.value == json['metode'],
        orElse: () => PaymentMethod.tunai,
      ),
      createdAt = DateTime.parse(json['created_at']);

  Map<String, dynamic> toJson() => {
    'id': id,
    'transaksi_id': transaksiId,
    'metode': metode.value,
    'created_at': createdAt.toIso8601String(),
  };
}
```

#### DamagedStockModel (Updated)

```dart
enum DamageReason {
  pecahRusak('pecah_rusak', 'Pecah/Rusak'),
  kadaluarsa('kadaluarsa', 'Kadaluarsa'),
  kontaminasi('kontaminasi', 'Kontaminasi');

  const DamageReason(this.value, this.displayName);
  
  final String value;
  final String displayName;
}

class DamagedStockModel {
  final int id;
  final String userId;
  final String namaOwner;
  final String namaBahan;
  final int jumlahRusak;
  final int stokSebelum;
  final int stokSesudah;
  final DamageReason? alasanKerusakan;
  final String? keterangan;
  final DateTime createdAt;

  // Calculated properties
  int get totalRusakRupiah => jumlahRusak * _getHargaPerPcs(namaBahan);
  
  static int _getHargaPerPcs(String namaBahan) {
    // Estimasi harga per pcs berdasarkan harga produk
    switch (namaBahan) {
      case 'ayam_ori': return 3750; // 15000/4
      case 'ayam_udang': return 4000; // 16000/4
      case 'smokebeef': return 4000;
      case 'keju': return 4000;
      case 'nori': return 4000;
      case 'lumpia': return 4000;
      default: return 4000;
    }
  }

  DamagedStockModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      userId = json['user_id'],
      namaOwner = json['nama_owner'] ?? '',
      namaBahan = json['nama_bahan'],
      jumlahRusak = json['jumlah_rusak'],
      stokSebelum = json['stok_sebelum'],
      stokSesudah = json['stok_sesudah'],
      alasanKerusakan = json['alasan_kerusakan'] != null
        ? DamageReason.values.firstWhere(
            (e) => e.value == json['alasan_kerusakan'],
            orElse: () => DamageReason.pecahRusak,
          )
        : null,
      keterangan = json['keterangan'],
      createdAt = DateTime.parse(json['created_at']);

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'nama_bahan': namaBahan,
    'jumlah_rusak': jumlahRusak,
    'stok_sebelum': stokSebelum,
    'stok_sesudah': stokSesudah,
    'alasan_kerusakan': alasanKerusakan?.value,
    'keterangan': keterangan,
    'created_at': createdAt.toIso8601String(),
  };
}
```

### 7.4 Aturan Pengurangan Stok (Updated)

| Tipe Produk | Varian | Pengurangan per Porsi |
|---|---|---|
| Kukus Kecil | Non-Mix | 4 pcs bahan sesuai varian |
| Kukus Besar | Non-Mix | 4 pcs bahan sesuai varian |
| Mentai | Non-Mix | 6 pcs bahan sesuai varian |
| Bakar | Saus BBQ | 4 pcs bahan saus_bbq |
| Kukus Kecil | Mix | 1 pcs × 4 bahan yang dipilih |
| Kukus Besar | Mix | 1 pcs × 4 bahan yang dipilih |

**Mapping Varian ke Bahan Baku (Updated):**

| Varian | Bahan Baku |
|---|---|
| ayam_ori | ayam_ori |
| ayam_udang | ayam_udang |
| smokebeef | smokebeef |
| keju | keju |
| nori | nori |
| lumpia | lumpia |
| saus_bbq | saus_bbq |
| mix | (ditentukan oleh mix_items) |

---

## 8. Desain Supabase Queries & RPC

### 8.1 Autentikasi (Supabase Auth)

#### Sign In

**Method**: `supabase.auth.signInWithPassword()`

**Parameters**:
```dart
{
  email: "username@pandapurchasing.local", // username as email
  password: "password123"
}
```

**Response Success**:
```dart
AuthResponse {
  session: Session {
    access_token: "eyJ...",
    refresh_token: "...",
    expires_in: 3600,
    user: User {
      id: "uuid",
      email: "username@pandapurchasing.local"
    }
  }
}
```

**Response Error**:
```dart
AuthException {
  message: "Invalid login credentials"
}
```

**Additional Query** (get user metadata):
```dart
final userData = await supabase
  .from('users')
  .select('role, nama_lengkap')
  .eq('id', userId)
  .single();
```

---

#### Sign Out

**Method**: `supabase.auth.signOut()`

**Response**: `void` (always succeeds)

---

### 8.2 Stok Bahan Baku

#### Get All Stok

**Query**:
```dart
final stok = await supabase
  .from('stok_bahan')
  .select('*')
  .order('nama_bahan', ascending: true);
```

**Response**:
```dart
List<Map<String, dynamic>> [
  {
    "id": 1,
    "nama_bahan": "ayam_ori",
    "jumlah": 45,
    "updated_at": "2024-01-15T10:30:00Z"
  },
  {
    "id": 2,
    "nama_bahan": "nori",
    "jumlah": 12,
    "updated_at": "2024-01-15T09:15:00Z"
  }
]
```

---

### 8.3 Transaksi

#### Buat Transaksi (RPC)

**RPC Call**:
```dart
final result = await supabase.rpc('buat_transaksi', params: {
  'p_user_id': userId,
  'p_items': [
    {
      "produk_id": 2,
      "qty": 2
    },
    {
      "produk_id": 7,
      "qty": 1,
      "mix_items": ["ayam_udang", "smokebeef", "keju", "nori"]
    }
  ]
});
```

**Response Success**:
```dart
{
  "transaksi_id": 101,
  "total_harga": 48000,
  "status": "success"
}
```

**Response Error** (PostgrestException):
```dart
PostgrestException {
  message: "Stok ayam_udang tidak mencukupi (tersedia: 4 pcs, dibutuhkan: 8 pcs)"
}
```

**Fetch Full Transaction Details**:
```dart
final transaksi = await supabase
  .from('transaksi')
  .select('''
    *,
    users!inner(nama_lengkap),
    detail_transaksi(
      *,
      produk(*),
      detail_mix(nama_bahan)
    )
  ''')
  .eq('id', transaksiId)
  .single();
```

---

#### Get Transaksi Hari Ini (Pekerja)

**Query**:
```dart
final today = DateTime.now();
final startOfDay = DateTime(today.year, today.month, today.day);

final transaksi = await supabase
  .from('transaksi')
  .select('''
    *,
    detail_transaksi(
      *,
      produk(tipe, varian, harga)
    )
  ''')
  .eq('user_id', userId)
  .gte('created_at', startOfDay.toIso8601String())
  .order('created_at', ascending: false);
```

---

#### Get All Transaksi (Owner dengan Filter)

**Query**:
```dart
var query = supabase
  .from('transaksi')
  .select('''
    *,
    users!inner(nama_lengkap),
    detail_transaksi(
      *,
      produk(tipe, varian)
    )
  ''');

// Apply filters
if (filter.namaPekerja != null) {
  query = query.eq('users.nama_lengkap', filter.namaPekerja);
}

if (filter.tanggalMulai != null) {
  query = query.gte('created_at', filter.tanggalMulai!.toIso8601String());
}

if (filter.tanggalAkhir != null) {
  query = query.lte('created_at', filter.tanggalAkhir!.toIso8601String());
}

if (filter.status != null) {
  query = query.eq('status', filter.status);
}

final transaksi = await query.order('created_at', ascending: false);
```

---

#### Batal Transaksi (RPC)

**RPC Call**:
```dart
await supabase.rpc('batal_transaksi', params: {
  'p_transaksi_id': transaksiId,
  'p_user_id': userId,
});
```

**Response Success**:
```dart
{
  "transaksi_id": 101,
  "status": "dibatalkan",
  "message": "Transaksi berhasil dibatalkan"
}
```

**Response Error**:
```dart
PostgrestException {
  message: "Transaksi sudah dibatalkan sebelumnya"
}
// or
PostgrestException {
  message: "Anda tidak memiliki akses untuk membatalkan transaksi ini"
}
```

---

### 8.4 Restock

#### Catat Restock

**Query** (dengan transaction):
```dart
// Start transaction
await supabase.rpc('restock_bahan', params: {
  'p_user_id': userId,
  'p_items': [
    {"nama_bahan": "ayam_ori", "jumlah": 50},
    {"nama_bahan": "keju", "jumlah": 30}
  ]
});
```

**PostgreSQL Function** (backend):
```sql
CREATE OR REPLACE FUNCTION restock_bahan(
  p_user_id UUID,
  p_items JSONB
) RETURNS JSONB AS $$
DECLARE
  v_item JSONB;
  v_stok_sebelum INTEGER;
  v_stok_sesudah INTEGER;
BEGIN
  FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    -- Lock and get current stock
    SELECT jumlah INTO v_stok_sebelum
    FROM stok_bahan
    WHERE nama_bahan = (v_item->>'nama_bahan')
    FOR UPDATE;
    
    -- Update stock
    UPDATE stok_bahan
    SET jumlah = jumlah + (v_item->>'jumlah')::INTEGER,
        updated_at = now()
    WHERE nama_bahan = (v_item->>'nama_bahan')
    RETURNING jumlah INTO v_stok_sesudah;
    
    -- Log restock
    INSERT INTO restock_log (user_id, nama_bahan, jumlah_tambah, stok_sebelum, stok_sesudah)
    VALUES (p_user_id, v_item->>'nama_bahan', (v_item->>'jumlah')::INTEGER, v_stok_sebelum, v_stok_sesudah);
  END LOOP;
  
  RETURN jsonb_build_object('status', 'success', 'message', 'Restock berhasil disimpan');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

---

#### Get Restock Log

**Query**:
```dart
final log = await supabase
  .from('restock_log')
  .select('''
    *,
    users!inner(nama_lengkap)
  ''')
  .order('created_at', ascending: false)
  .limit(50);
```

---

### 8.5 Stok Rusak

#### Catat Stok Rusak

**RPC Call**:
```dart
await supabase.rpc('catat_stok_rusak', params: {
  'p_user_id': userId,
  'p_items': [
    {"nama_bahan": "nori", "jumlah": 10}
  ],
  'p_keterangan': "Nori basi karena terlalu lama disimpan"
});
```

**PostgreSQL Function**:
```sql
CREATE OR REPLACE FUNCTION catat_stok_rusak(
  p_user_id UUID,
  p_items JSONB,
  p_keterangan TEXT DEFAULT NULL
) RETURNS JSONB AS $$
DECLARE
  v_item JSONB;
  v_stok_tersedia INTEGER;
  v_stok_sebelum INTEGER;
  v_stok_sesudah INTEGER;
BEGIN
  FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    -- Lock and validate stock
    SELECT jumlah INTO v_stok_tersedia
    FROM stok_bahan
    WHERE nama_bahan = (v_item->>'nama_bahan')
    FOR UPDATE;
    
    IF v_stok_tersedia < (v_item->>'jumlah')::INTEGER THEN
      RAISE EXCEPTION 'Jumlah rusak melebihi stok tersedia untuk % (tersedia: % pcs, diminta: % pcs)',
        v_item->>'nama_bahan', v_stok_tersedia, (v_item->>'jumlah')::INTEGER;
    END IF;
    
    v_stok_sebelum := v_stok_tersedia;
    
    -- Update stock
    UPDATE stok_bahan
    SET jumlah = jumlah - (v_item->>'jumlah')::INTEGER,
        updated_at = now()
    WHERE nama_bahan = (v_item->>'nama_bahan')
    RETURNING jumlah INTO v_stok_sesudah;
    
    -- Log stok rusak
    INSERT INTO stok_rusak (user_id, nama_bahan, jumlah_rusak, stok_sebelum, stok_sesudah, keterangan)
    VALUES (p_user_id, v_item->>'nama_bahan', (v_item->>'jumlah')::INTEGER, v_stok_sebelum, v_stok_sesudah, p_keterangan);
  END LOOP;
  
  RETURN jsonb_build_object('status', 'success', 'message', 'Stok rusak berhasil dicatat');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

---

### 8.6 Dashboard

#### Dashboard Owner

**Query** (multiple queries in parallel):
```dart
// 1. Pendapatan dan total transaksi hari ini
final today = DateTime.now();
final startOfDay = DateTime(today.year, today.month, today.day);

final transaksiHariIni = await supabase
  .from('transaksi')
  .select('total_harga')
  .eq('status', 'aktif')
  .gte('created_at', startOfDay.toIso8601String());

final pendapatan = transaksiHariIni.fold<int>(
  0, (sum, t) => sum + (t['total_harga'] as int)
);
final totalTransaksi = transaksiHariIni.length;

// 2. Stok semua bahan
final stok = await supabase
  .from('stok_bahan')
  .select('*')
  .order('jumlah', ascending: true);

// 3. Produk terlaris
final produkTerlaris = await supabase
  .from('detail_transaksi')
  .select('''
    qty,
    produk!inner(tipe, varian, harga),
    transaksi!inner(status, created_at)
  ''')
  .eq('transaksi.status', 'aktif')
  .gte('transaksi.created_at', startOfDay.toIso8601String());

// Aggregate di client side
final Map<String, dynamic> aggregated = {};
for (final item in produkTerlaris) {
  final key = '${item['produk']['tipe']}_${item['produk']['varian']}';
  if (!aggregated.containsKey(key)) {
    aggregated[key] = {
      'tipe': item['produk']['tipe'],
      'varian': item['produk']['varian'],
      'total_porsi': 0,
      'total_pendapatan': 0,
    };
  }
  aggregated[key]['total_porsi'] += item['qty'] as int;
  aggregated[key]['total_pendapatan'] += (item['qty'] as int) * (item['produk']['harga'] as int);
}

final sortedProduk = aggregated.values.toList()
  ..sort((a, b) => (b['total_porsi'] as int).compareTo(a['total_porsi'] as int));
```

---

#### Dashboard Pekerja

**Query**:
```dart
final stok = await supabase
  .from('stok_bahan')
  .select('*')
  .order('nama_bahan', ascending: true);
```

---

### 8.7 Produk

#### Get All Produk

**Query**:
```dart
final produk = await supabase
  .from('produk')
  .select('*')
  .eq('is_active', true)
  .order('tipe, varian', ascending: true);
```

---

#### Update Harga Produk (Owner only)

**Query**:
```dart
await supabase
  .from('produk')
  .update({'harga': hargaBaru, 'updated_at': DateTime.now().toIso8601String()})
  .eq('id', produkId);
```

> **Note**: RLS policy memastikan hanya Owner yang bisa update

---

### 8.8 Ringkasan Queries

| Operation | Method | RLS Protected |
|---|---|---|
| Sign In | `supabase.auth.signInWithPassword()` | No (public) |
| Sign Out | `supabase.auth.signOut()` | No |
| Get Stok | `supabase.from('stok_bahan').select()` | Yes (authenticated) |
| Get Produk | `supabase.from('produk').select()` | Yes (authenticated) |
| Update Harga | `supabase.from('produk').update()` | Yes (owner only) |
| Buat Transaksi | `supabase.rpc('buat_transaksi')` | Yes (pekerja/owner) |
| Get Transaksi | `supabase.from('transaksi').select()` | Yes (own data or owner) |
| Batal Transaksi | `supabase.rpc('batal_transaksi')` | Yes (own data or owner) |
| Restock | `supabase.rpc('restock_bahan')` | Yes (owner only) |
| Stok Rusak | `supabase.rpc('catat_stok_rusak')` | Yes (owner only) |
| Dashboard Owner | Multiple queries | Yes (owner only) |
| Dashboard Pekerja | `supabase.from('stok_bahan').select()` | Yes (authenticated) |

---
## 9. Desain UI/UX

### 9.0 Design System & Component Library

#### 9.0.1 Flutter Component Library

**Rekomendasi Library yang Mudah dan Bagus**:

| Library | Fungsi | Alasan Pilihan |
|---|---|---|
| **flutter_screenutil** | Responsive sizing | Otomatis scale UI di berbagai ukuran layar |
| **google_fonts** | Typography | Akses mudah ke Google Fonts tanpa download manual |
| **flutter_svg** | Icon & ilustrasi | SVG rendering untuk icon yang tajam |
| **shimmer** | Loading skeleton | Loading state yang smooth dan modern |
| **fl_chart** | Charts untuk analitik | Chart library yang mudah dan customizable |
| **cached_network_image** | Image loading | Caching otomatis untuk performa |
| **flutter_hooks** | State management helper | Simplify widget lifecycle dengan Riverpod |

**UI Component Kit**: Gunakan **Material Design 3** (built-in Flutter) dengan customization

#### 9.0.2 Color Scheme

**Primary Palette** (Panda Theme - Hitam & Putih dengan accent):

```dart
// lib/core/theme/app_colors.dart
class AppColors {
  // Primary Colors
  static const primary = Color(0xFF2D2D2D);        // Hitam Panda (Dark Gray)
  static const primaryLight = Color(0xFF4A4A4A);   // Gray Medium
  static const primaryDark = Color(0xFF1A1A1A);    // Almost Black
  
  // Secondary/Accent Colors
  static const accent = Color(0xFF4CAF50);         // Green (untuk stok aman)
  static const accentLight = Color(0xFF81C784);    // Light Green
  
  // Semantic Colors
  static const success = Color(0xFF4CAF50);        // Green - stok aman, sukses
  static const warning = Color(0xFFFF9800);        // Orange - stok menipis
  static const danger = Color(0xFFF44336);         // Red - stok kritis, error
  static const info = Color(0xFF2196F3);           // Blue - informasi
  
  // Neutral Colors
  static const background = Color(0xFFF5F5F5);     // Light Gray Background
  static const surface = Color(0xFFFFFFFF);        // White Surface
  static const surfaceVariant = Color(0xFFFAFAFA); // Off-White
  
  // Text Colors
  static const textPrimary = Color(0xFF212121);    // Almost Black
  static const textSecondary = Color(0xFF757575);  // Medium Gray
  static const textDisabled = Color(0xFFBDBDBD);   // Light Gray
  static const textOnPrimary = Color(0xFFFFFFFF);  // White on dark
  
  // Border & Divider
  static const border = Color(0xFFE0E0E0);         // Light Gray Border
  static const divider = Color(0xFFEEEEEE);        // Very Light Gray
}
```

**Color Usage Guidelines**:
- **Primary (Hitam Panda)**: AppBar, tombol utama, header
- **Success (Hijau)**: Stok >= 20 pcs, konfirmasi sukses
- **Danger (Merah)**: Stok < 20 pcs, error, tombol batal
- **Warning (Orange)**: Peringatan, stok menipis (optional)
- **Background**: Layar utama, scaffold background
- **Surface**: Card, dialog, bottom sheet

#### 9.0.3 Typography

```dart
// lib/core/theme/app_text_styles.dart
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  // Heading Styles
  static TextStyle h1 = GoogleFonts.poppins(
    fontSize: 32.sp,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    height: 1.2,
  );
  
  static TextStyle h2 = GoogleFonts.poppins(
    fontSize: 24.sp,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    height: 1.3,
  );
  
  static TextStyle h3 = GoogleFonts.poppins(
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );
  
  static TextStyle h4 = GoogleFonts.poppins(
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );
  
  // Body Styles
  static TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 16.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 12.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.5,
  );
  
  // Button Styles
  static TextStyle button = GoogleFonts.inter(
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.textOnPrimary,
    letterSpacing: 0.5,
  );
  
  static TextStyle buttonSmall = GoogleFonts.inter(
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  
  // Caption & Label
  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.3,
  );
  
  static TextStyle label = GoogleFonts.inter(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.1,
  );
  
  // Number Display (untuk harga, stok)
  static TextStyle numberLarge = GoogleFonts.robotoMono(
    fontSize: 28.sp,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static TextStyle numberMedium = GoogleFonts.robotoMono(
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
}
```

**Font Choices**:
- **Poppins**: Heading (modern, friendly, mudah dibaca)
- **Inter**: Body text (clean, professional, excellent readability)
- **Roboto Mono**: Numbers (monospace untuk alignment angka)

#### 9.0.4 Spacing & Layout

```dart
// lib/core/theme/app_spacing.dart
class AppSpacing {
  // Base unit: 4px
  static const double xs = 4.0;    // Extra small
  static const double sm = 8.0;    // Small
  static const double md = 16.0;   // Medium (default)
  static const double lg = 24.0;   // Large
  static const double xl = 32.0;   // Extra large
  static const double xxl = 48.0;  // Extra extra large
  
  // Specific Use Cases
  static const double cardPadding = 16.0;
  static const double screenPadding = 20.0;
  static const double buttonHeight = 48.0;
  static const double inputHeight = 56.0;
  static const double iconSize = 24.0;
  static const double iconSizeLarge = 32.0;
  
  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;
  
  // Elevation (for shadows)
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
}
```

**Layout Guidelines**:
- **Screen Padding**: 20px kiri-kanan, 16px atas-bawah
- **Card Spacing**: 16px padding internal, 12px margin antar card
- **Button**: 48px height minimum (touch target), 16px padding horizontal
- **Input Field**: 56px height, 16px padding
- **Icon**: 24px default, 32px untuk tombol utama

#### 9.0.5 Component Specifications

**Button Component**:
```dart
// Primary Button
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.textOnPrimary,
    minimumSize: Size(double.infinity, AppSpacing.buttonHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
    ),
    elevation: AppSpacing.elevationLow,
  ),
  child: Text('KONFIRMASI', style: AppTextStyles.button),
)

// Danger Button (Batal)
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.danger,
    // ... same as above
  ),
)

// Outline Button (Secondary)
OutlinedButton(
  style: OutlinedButton.styleFrom(
    foregroundColor: AppColors.primary,
    side: BorderSide(color: AppColors.border, width: 1.5),
    minimumSize: Size(double.infinity, AppSpacing.buttonHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
    ),
  ),
)
```

**Card Component**:
```dart
Card(
  elevation: AppSpacing.elevationLow,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
  ),
  child: Padding(
    padding: EdgeInsets.all(AppSpacing.cardPadding),
    child: // ... content
  ),
)
```

**Input Field Component**:
```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Username',
    labelStyle: AppTextStyles.label,
    filled: true,
    fillColor: AppColors.surfaceVariant,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      borderSide: BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      borderSide: BorderSide(color: AppColors.primary, width: 2),
    ),
    contentPadding: EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.md,
    ),
  ),
  style: AppTextStyles.bodyLarge,
)
```

**Stok Card Component** (Custom):
```dart
class StokCard extends StatelessWidget {
  final StokBahan stok;
  
  @override
  Widget build(BuildContext context) {
    final isKritis = stok.jumlah < 20;
    final indicatorColor = isKritis ? AppColors.danger : AppColors.success;
    
    return Card(
      elevation: AppSpacing.elevationLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        side: isKritis 
          ? BorderSide(color: AppColors.danger, width: 2)
          : BorderSide.none,
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.cardPadding),
        child: Row(
          children: [
            // Indicator Circle
            Container(
              width: 12.w,
              height: 12.h,
              decoration: BoxDecoration(
                color: indicatorColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            // Nama Bahan
            Expanded(
              child: Text(
                stok.displayName,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Jumlah Stok
            Text(
              '${stok.jumlah} pcs',
              style: AppTextStyles.numberMedium.copyWith(
                color: indicatorColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### 9.1 Login Screen

**Layout**: Layar penuh dengan background warna brand Panda Purchasing

```
┌─────────────────────────────────┐
│                                 │
│         🐼 Panda Purchasing     │
│         [Logo Aplikasi]         │
│                                 │
│  ┌─────────────────────────┐   │
│  │  Username               │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │  Password          👁   │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │       MASUK             │   │
│  └─────────────────────────┘   │
│                                 │
│  [Pesan error jika ada]         │
│                                 │
└─────────────────────────────────┘
```

**Komponen**:
- Logo aplikasi di tengah atas
- TextField username (tidak ada autocomplete)
- TextField password dengan toggle visibility
- Tombol MASUK (disabled saat loading)
- CircularProgressIndicator saat proses login
- SnackBar merah untuk pesan error

---

### 9.2 Dashboard Pekerja

**Layout**: Scaffold dengan AppBar dan body scrollable

```
┌─────────────────────────────────┐
│ 🐼 Panda Purchasing    [Logout] │
│ Selamat datang, Siti Rahayu     │
├─────────────────────────────────┤
│ STOK BAHAN BAKU                 │
│ Terakhir diperbarui: 10:30      │
│                          [🔄]  │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ 🟢 Ayam Original    45 pcs │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ 🟢 Ayam Udang       32 pcs │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ 🔴 Nori             12 pcs │ │
│ └─────────────────────────────┘ │
│ ... (semua 6 bahan)             │
├─────────────────────────────────┤
│ [KASIR]          [RIWAYAT]      │
└─────────────────────────────────┘
```

**Komponen**:
- AppBar dengan nama pengguna dan tombol logout
- Kartu stok per bahan dengan indikator warna (hijau/merah)
- Tombol refresh di pojok kanan atas
- Bottom navigation atau tombol aksi ke Kasir dan Riwayat

---

### 9.3 Kasir Screen

**Layout**: Dua panel — panel kiri pilihan produk, panel bawah keranjang

```
┌─────────────────────────────────┐
│ ← Kasir                         │
├─────────────────────────────────┤
│ PILIH TIPE PRODUK               │
│ ┌──────────┐ ┌──────────┐      │
│ │Kukus Kecil│ │Kukus Besar│     │
│ └──────────┘ └──────────┘      │
│ ┌──────────┐                   │
│ │  Mentai  │                   │
│ └──────────┘                   │
├─────────────────────────────────┤
│ PILIH VARIAN (Kukus Kecil)      │
│ ┌────────┐ ┌────────┐          │
│ │Ayam Ori│ │Ayam Udang│        │
│ └────────┘ └────────┘          │
│ ┌────────┐ ┌────────┐          │
│ │Smokebeef│ │  Keju  │         │
│ └────────┘ └────────┘          │
│ ┌────────┐ ┌────────┐          │
│ │  Nori  │ │ Lumpia │          │
│ └────────┘ └────────┘          │
│ ┌────────┐                     │
│ │  Mix   │                     │
│ └────────┘                     │
├─────────────────────────────────┤
│ QTY: [-] 1 [+]    [TAMBAH]     │
├─────────────────────────────────┤
│ KERANJANG (2 item)              │
│ Kukus Kecil Ayam Udang x2 32k  │
│ Kukus Kecil Mix x1        16k  │
│                                 │
│ TOTAL: Rp 48.000                │
│ ┌─────────────────────────────┐ │
│ │      KONFIRMASI TRANSAKSI   │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

**Pop-up Mix Checklist**:
```
┌─────────────────────────────────┐
│ Pilih 4 Bahan untuk Mix         │
│ (3/4 dipilih)                   │
├─────────────────────────────────┤
│ ☑ Ayam Udang                   │
│ ☑ Smokebeef                    │
│ ☑ Keju                         │
│ ☐ Nori                         │
│ ☐ Lumpia  (disabled jika 4)    │
├─────────────────────────────────┤
│ [BATAL]          [KONFIRMASI]   │
└─────────────────────────────────┘
```

---

### 9.4 Riwayat Transaksi Pekerja

```
┌─────────────────────────────────┐
│ ← Riwayat Transaksi Hari Ini    │
├─────────────────────────────────┤
│ Senin, 15 Januari 2024          │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ 11:00 • AKTIF               │ │
│ │ Kukus Kecil Ayam Udang x2   │ │
│ │ Kukus Kecil Mix x1          │ │
---

### 9.7 Screen Baru Group 2

#### 9.7.1 Registrasi Pekerja Baru (Owner)

```
┌─────────────────────────────────┐
│ ← Registrasi Pekerja Baru       │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ Nama Lengkap                │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ +62 [Nomor HP]              │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Email                       │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Buat Password               │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Konfirmasi Password         │ │
│ └─────────────────────────────┘ │
│                                 │
│ ⚠️ Password minimal 8 karakter  │
│                                 │
│ ┌─────────────────────────────┐ │
│ │     DAFTARKAN PEKERJA       │ │
│ └─────────────────────────────┘ │
│                                 │
│ 💡 Pastikan data yang dimasukkan│
│    sudah benar                  │
└─────────────────────────────────┘
```

#### 9.7.2 Lupa Password (Shared)

**Step 1 - Input Email:**
```
┌─────────────────────────────────┐
│ ← Lupa Password                 │
├─────────────────────────────────┤
│ Masukkan email terdaftar untuk  │
│ menerima tautan pemulihan       │
│                                 │
│ ┌─────────────────────────────┐ │
│ │ Email                       │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │   KIRIM TAUTAN PEMULIHAN    │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

**Step 2 - Reset Password:**
```
┌─────────────────────────────────┐
│ ← Atur Ulang Kata Sandi         │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ Password Baru               │ │
│ └─────────────────────────────┘ │
│ Kekuatan: Sedang 🟡🟡⚪⚪      │
│                                 │
│ ┌─────────────────────────────┐ │
│ │ Konfirmasi Password         │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │     SIMPAN KATA SANDI       │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

#### 9.7.3 Notifikasi (Shared)

```
┌─────────────────────────────────┐
│ ← Notifikasi            [🔔 3]  │
├─────────────────────────────────┤
│ TODAY                           │
│ ┌─────────────────────────────┐ │
│ │ 🔴 Stok Kritis              │ │
│ │ Nori tinggal 12 pcs         │ │
│ │ 2m ago                      │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ 📊 Laporan Bulanan Siap     │ │
│ │ Laporan April 2026 tersedia │ │
│ │ 1h ago                      │ │
│ └─────────────────────────────┘ │
│                                 │
│ YESTERDAY                       │
│ ┌─────────────────────────────┐ │
│ │ 🛒 Pesanan Baru Masuk       │ │
│ │ 5 pesanan menunggu          │ │
│ │ Yesterday 15:30             │ │
│ └─────────────────────────────┘ │
│                                 │
│ No more notifications for today │
└─────────────────────────────────┘
```

#### 9.7.4 Pengaturan Profil & Keamanan (Shared)

```
┌─────────────────────────────────┐
│ ← Pengaturan Profil             │
├─────────────────────────────────┤
│ INFORMASI PROFIL                │
│ Nama: Siti Rahayu               │
│ ID Pekerja: PK001               │
│ Email: siti@pandapurchasing.com │
├─────────────────────────────────┤
│ KEAMANAN                        │
│ ┌─────────────────────────────┐ │
│ │ Ubah Password               │ │
│ └─────────────────────────────┘ │
│ 💡 Tips: Gunakan kombinasi      │
│    huruf, angka, dan simbol     │
├─────────────────────────────────┤
│ PREFERENSI                      │
│ Notifikasi Pesanan    [🔘 ON]  │
│ Bahasa: Indonesia        [▼]   │
├─────────────────────────────────┤
│ RIWAYAT AKTIVITAS               │
│ Login terakhir: 10:30 WIB       │
│ Transaksi terakhir: 09:45 WIB   │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │        KELUAR SESI          │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

#### 9.7.5 Detail Transaksi (Owner)

```
┌─────────────────────────────────┐
│ ← Detail Transaksi #0045        │
├─────────────────────────────────┤
│ ID Transaksi: #0045             │
│ Tanggal: 15 Apr 2026, 11:00    │
│ Pekerja: Siti Rahayu            │
├─────────────────────────────────┤
│ DAFTAR ITEM                     │
│ ┌─────────────────────────────┐ │
│ │ Kukus Kecil Ayam Udang  x2  │ │
│ │ @ Rp 16.000 = Rp 32.000     │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Kukus Kecil Mix         x1  │ │
│ │ @ Rp 16.000 = Rp 16.000     │ │
│ │ Mix: Ayam Udang, Smokebeef, │ │
│ │      Keju, Nori             │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ TOTAL TAGIHAN: Rp 48.000        │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ ⚠️  HAPUS TRANSAKSI         │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

#### 9.7.6 Riwayat Stok Rusak (Owner)

```
┌─────────────────────────────────┐
│ ← Riwayat Stok Rusak            │
├─────────────────────────────────┤
│ TOTAL RUSAK BULAN INI           │
│ Rp 125.000                      │
├─────────────────────────────────┤
│ HARI INI                        │
│ ┌─────────────────────────────┐ │
│ │ Nori - 10 pcs               │ │
│ │ Alasan: Kadaluarsa          │ │
│ │ 09:00 WIB                   │ │
│ └─────────────────────────────┘ │
│                                 │
│ SELASA, 14 APR                  │
│ ┌─────────────────────────────┐ │
│ │ Lumpia - 5 pcs              │ │
│ │ Alasan: Pecah/Rusak         │ │
│ │ 16:00 WIB                   │ │
│ └─────────────────────────────┘ │
│                                 │
│ SENIN, 13 APR                   │
│ ┌─────────────────────────────┐ │
│ │ Keju - 8 pcs                │ │
│ │ Alasan: Kontaminasi         │ │
│ │ 14:30 WIB                   │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

#### 9.7.7 Pilih Metode Pembayaran (Worker)

```
┌─────────────────────────────────┐
│ ← Pilih Metode Pembayaran       │
├─────────────────────────────────┤
│ Total Tagihan: Rp 48.000        │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ 💵 TUNAI (CASH)             │ │
│ │ Bayar langsung di kasir     │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │ 📱 QRIS                     │ │
│ │ Scan QR untuk pembayaran    │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

#### 9.7.8 Transaksi Berhasil (Worker)

```
┌─────────────────────────────────┐
│           ✅ BERHASIL           │
├─────────────────────────────────┤
│ Pembayaran telah diterima       │
│                                 │
│ Total Pembayaran: Rp 48.000     │
│ ID Transaksi: #0045             │
│ Metode: Tunai (Cash)            │
│ Waktu: 15 Apr 2026, 11:00 WIB   │
│                                 │
│ ┌─────────────────────────────┐ │
│ │      KEMBALI KE KASIR       │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

#### 9.7.9 Bakar Series - Produk Baru (Shared)

**Tambahan di Kasir Screen:**
```
┌─────────────────────────────────┐
│ PILIH TIPE PRODUK               │
│ ┌──────────┐ ┌──────────┐      │
│ │Kukus Kecil│ │Kukus Besar│     │
│ └──────────┘ └──────────┘      │
│ ┌──────────┐ ┌──────────┐      │
│ │  Mentai  │ │  Bakar   │      │
│ └──────────┘ └──────────┘      │
├─────────────────────────────────┤
│ PILIH VARIAN (Bakar)            │
│ ┌─────────────────────────────┐ │
│ │        Saus BBQ             │ │
│ │      Rp 18.000              │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

---

### 9.8 Screen yang Diubah Group 2

#### 9.8.1 Login Screen (Updated)

```
┌─────────────────────────────────┐
│                                 │
│         🐼 Panda Purchasing     │
│         [Logo Aplikasi]         │
│                                 │
│  ┌─────────────────────────┐   │
│  │  Username               │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │  Password          👁   │   │
│  └─────────────────────────┘   │
│                                 │
│  [Lupa kata sandi?]             │
│                                 │
│  ┌─────────────────────────┐   │
│  │       MASUK             │   │
│  └─────────────────────────┘   │
│                                 │
│  [Belum Punya Akun? Buat Akun]  │
│                                 │
│  [Pesan error jika ada]         │
└─────────────────────────────────┘
```

**Perubahan:**
- Tambah link "Lupa kata sandi?" → ke Lupa Password
- Tambah link "Belum Punya Akun? Buat Akun" → ke Registrasi Pekerja

#### 9.8.2 Restock Screen (Updated)

```
┌─────────────────────────────────┐
│ ← Restock Bahan Baku            │
├─────────────────────────────────┤
│ STOK SAAT INI                   │
│ Ayam Ori: 45 pcs | Keju: 32 pcs│
│ Nori: 12 pcs | Lumpia: 28 pcs  │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ 🔍 Cari bahan...            │ │
│ └─────────────────────────────┘ │
│                                 │
│ PILIH BAHAN                     │
│ ☐ Ayam Original                 │
│ ☑ Ayam Udang                    │
│ ☐ Smokebeef                     │
│ ☑ Keju                          │
│                                 │
│ DAFTAR RESTOCK                  │
│ ┌─────────────────────────────┐ │
│ │ Ayam Udang: 50 Pcs          │ │
│ │ Keju: 30 Porsi              │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │       SIMPAN RESTOCK        │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

**Perubahan:**
- Alur baru: Search → Pilih satuan → Konfirmasi
- Tambah section "Stok Saat Ini"
- Bottom sheet konfirmasi sebelum simpan

#### 9.8.3 Input Stok Rusak (Refactored)

```
┌─────────────────────────────────┐
│ ← Input Stok Rusak              │
├─────────────────────────────────┤
│ PILIH BAHAN RUSAK               │
│ ☑ Nori (tersedia: 12 pcs)      │
│   ┌───────────────────────────┐ │
│   │ Jumlah: [10] pcs          │ │
│   │ Alasan: [Kadaluarsa ▼]    │ │
│   │ Deskripsi: Nori basi...   │ │
│   └───────────────────────────┘ │
│                                 │
│ ☐ Keju (tersedia: 32 pcs)      │
│ ☐ Lumpia (tersedia: 28 pcs)    │
│                                 │
│ ☑ Tambah Baru (Luar Menu)      │
│   ┌───────────────────────────┐ │
│   │ Nama: Saus Sambal         │ │
│   │ Jumlah: [5] botol         │ │
│   │ Alasan: [Pecah/Rusak ▼]   │ │
│   └───────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │     SIMPAN STOK RUSAK       │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

**Perubahan:**
- Checkbox untuk aktifkan item
- Pilih alasan kerusakan (Pecah/Rusak, Kadaluarsa, Kontaminasi)
- Opsi "Tambah Baru (Luar Menu)"
- Deskripsi opsional per item

#### 9.8.4 Manajemen Produk (Updated)

```
┌─────────────────────────────────┐
│ ← Manajemen Produk              │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │      + TAMBAH PRODUK        │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ DAFTAR PRODUK                   │
│ ┌─────────────────────────────┐ │
│ │ Kukus Kecil Ayam Ori        │ │
│ │ Rp 15.000    [Edit] [Hapus] │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Bakar Saus BBQ              │ │
│ │ Rp 18.000    [Edit] [Hapus] │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │     SIMPAN PERUBAHAN        │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

**Form Tambah Produk:**
```
┌─────────────────────────────────┐
│ ← Tambah Produk Baru            │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │ Nama Produk                 │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Informasi                   │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Harga Jual                  │ │
│ └─────────────────────────────┘ │
│                                 │
│ ┌─────────────────────────────┐ │
│ │       SIMPAN PRODUK         │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

#### 9.8.5 Alur Kasir Worker (Extended)

**Alur Baru (5 Step):**
1. Pilih Produk → Keranjang
2. Konfirmasi Transaksi
3. **[BARU]** Pilih Metode Pembayaran
4. **[BARU]** Transaksi Berhasil
5. Kembali ke Kasir

**Ringkasan Keranjang (Improved):**
```
┌─────────────────────────────────┐
│ KERANJANG (2 item)              │
│ ┌─────────────────────────────┐ │
│ │ Kukus Kecil Ayam Udang  x2  │ │
│ │ 2 porsi × Rp 16.000         │ │
│ │ Subtotal: Rp 32.000         │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ Kukus Kecil Mix         x1  │ │
│ │ 1 porsi × Rp 16.000         │ │
│ │ Mix: Ayam Udang, Smokebeef, │ │
│ │      Keju, Nori             │ │
│ │ Subtotal: Rp 16.000         │ │
│ └─────────────────────────────┘ │
│                                 │
│ TOTAL: Rp 48.000                │
└─────────────────────────────────┘
```

#### 9.8.6 Worker Dashboard (Enhanced)

```
┌─────────────────────────────────┐
│ 🐼 Panda Purchasing  [🔔3][👤] │
│ Selamat datang, Siti Rahayu     │
├─────────────────────────────────┤
│ ALERTS TERBARU                  │
│ ┌─────────────────────────────┐ │
│ │ 🔴 Stok Nori kritis (2m ago)│ │
│ │ 📦 Restock selesai (1h ago) │ │
│ │ 🧹 Jadwal kebersihan (3h ago│ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ STOK BAHAN BAKU                 │
│ ┌─────────────────────────────┐ │
│ │ 🟢 Ayam Original    45 pcs  │ │
│ │ 🔴 Nori             12 pcs  │ │
│ │ 🟢 Dimsum Bakaran   25 pcs  │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ [KASIR]          [RIWAYAT]      │
└─────────────────────────────────┘
```

**Perubahan:**
- Tambah icon notifikasi [🔔] dan profil [👤] di header
- Section "Alerts Terbaru" dengan timestamp
- Produk Dimsum Bakaran di daftar stok
- Alert real-time untuk stok kritis
│ │ Total: Rp 48.000            │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ 10:45 • Budi S. • AKTIF    │ │
│ │ Mentai Keju x3              │ │
│ │ Total: Rp 90.000            │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

---

### 9.7 Halaman Restock

```
┌─────────────────────────────────┐
│ ← Restock Bahan Baku            │
├─────────────────────────────────┤
│ Masukkan jumlah penambahan stok │
├─────────────────────────────────┤
│ Ayam Original (stok: 45 pcs)    │
│ ┌─────────────────────────────┐ │
│ │ Tambah: [    0    ] pcs     │ │
│ └─────────────────────────────┘ │
│                                 │
│ Ayam Udang (stok: 32 pcs)       │
│ ┌─────────────────────────────┐ │
│ │ Tambah: [   50    ] pcs     │ │
│ └─────────────────────────────┘ │
│ ... (semua 6 bahan)             │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │       SIMPAN RESTOCK        │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ RIWAYAT RESTOCK                 │
│ 15/01 08:00 - Ayam Ori +50     │
│ 14/01 07:30 - Keju +30         │
└─────────────────────────────────┘
```

---

### 9.8 Halaman Stok Rusak

```
┌─────────────────────────────────┐
│ ← Pencatatan Stok Rusak         │
├─────────────────────────────────┤
│ Masukkan jumlah stok yang rusak │
├─────────────────────────────────┤
│ Nori (stok tersedia: 12 pcs)    │
│ ┌─────────────────────────────┐ │
│ │ Rusak: [    0    ] pcs      │ │
│ └─────────────────────────────┘ │
│ ⚠️ Maks: 12 pcs                │
│                                 │
│ Keterangan (opsional):          │
│ ┌─────────────────────────────┐ │
│ │ Nori basi karena...         │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │       SIMPAN STOK RUSAK     │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ RIWAYAT STOK RUSAK              │
│ 15/01 09:00 - Nori 10 pcs      │
│ 13/01 16:00 - Lumpia 5 pcs     │
└─────────────────────────────────┘
```

---

## 10. State Management Design (Riverpod)

### 10.1 Provider Tree

```mermaid
graph TD
    subgraph "Core Providers"
        AP[apiClientProvider\nApiClient singleton]
        LS[localStorageProvider\nSharedPreferences]
    end

    subgraph "Repository Providers"
        AR[authRepositoryProvider\nAuthRepositoryImpl]
        SR[stokRepositoryProvider\nStokRepositoryImpl]
        TR[transaksiRepositoryProvider\nTransaksiRepositoryImpl]
        DR[dashboardRepositoryProvider\nDashboardRepositoryImpl]
        PR[produkRepositoryProvider\nProdukRepositoryImpl]
    end

    subgraph "Notifier Providers"
        AN[authProvider\nAuthNotifier]
        SN[stokProvider\nStokNotifier]
        TN[transaksiProvider\nTransaksiNotifier]
        KN[kasirProvider\nKasirNotifier]
        DON[dashboardOwnerProvider\nDashboardOwnerNotifier]
        NN[notificationProvider\nNotificationNotifier]
        PN[paymentProvider\nPaymentNotifier]
        PFN[profileProvider\nProfileNotifier]
    end

    subgraph "Derived Providers"
        SKP[stokKritisProvider\nList StokBahan kritis]
        URP[userRoleProvider\nString role]
        UNP[unreadNotificationProvider\nint count]
    end

    AP --> AR
    AP --> SR
    AP --> TR
    AP --> DR
    AP --> PR
    LS --> AR

    AR --> AN
    SR --> SN
    TR --> TN
    TR --> KN
    DR --> DON
    AR --> NN
    TR --> PN
    AR --> PFN

    AN --> URP
    SN --> SKP
    NN --> UNP
```

### 10.1.1 Provider Baru Group 2

#### NotificationProvider

```dart
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepositoryImpl(ref.watch(supabaseClientProvider));
});

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(ref.watch(notificationRepositoryProvider));
});

final unreadNotificationProvider = Provider<int>((ref) {
  final state = ref.watch(notificationProvider);
  return state.notifications.where((n) => !n.isRead).length;
});
```

#### PaymentProvider

```dart
final paymentProvider = StateNotifierProvider<PaymentNotifier, PaymentState>((ref) {
  return PaymentNotifier(ref.watch(transaksiRepositoryProvider));
});

class PaymentState {
  final PaymentMethod? selectedMethod;
  final bool isProcessing;
  final String? errorMessage;
  
  const PaymentState({
    this.selectedMethod,
    this.isProcessing = false,
    this.errorMessage,
  });
}
```

#### ProfileProvider

```dart
final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(localStorageProvider),
  );
});

class ProfileState {
  final User? user;
  final bool notificationEnabled;
  final String language;
  final List<ActivityLog> recentActivities;
  
  const ProfileState({
    this.user,
    this.notificationEnabled = true,
    this.language = 'id',
    this.recentActivities = const [],
  });
}
```
```

### 10.2 State Definitions

#### AuthState

```dart
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(User user) = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error(String message) = _Error;
}
```

#### StokState

```dart
@freezed
class StokState with _$StokState {
  const factory StokState({
    @Default([]) List<StokBahan> stokList,
    @Default(false) bool isLoading,
    String? errorMessage,
    DateTime? lastUpdated,
  }) = _StokState;
}
```

#### KasirState

```dart
@freezed
class KasirState with _$KasirState {
  const factory KasirState({
    @Default([]) List<ItemKeranjang> keranjang,
    @Default(false) bool isLoading,
    @Default(false) bool isSuccess,
    String? errorMessage,
  }) = _KasirState;

  // Computed
  int get totalHarga => keranjang.fold(0, (sum, item) => sum + item.subtotal);
}
```

### 10.3 Alur Data dari API ke UI

```mermaid
sequenceDiagram
    participant UI as Widget (UI)
    participant Provider as Riverpod Provider
    participant Notifier as Notifier
    participant Repo as Repository
    participant Supa as Supabase

    UI->>Provider: ref.watch(stokProvider)
    Provider-->>UI: StokState.initial()
    UI-->>UI: Render skeleton loading

    UI->>Notifier: ref.read(stokProvider.notifier).loadStok()
    Notifier->>Notifier: emit StokState(isLoading: true)
    Provider-->>UI: StokState(isLoading: true)
    UI-->>UI: Tampilkan loading indicator

    Notifier->>Repo: getAllStok()
    Repo->>Supa: supabase.from('stok_bahan').select('*')
    Supa-->>Repo: List<Map<String, dynamic>>
    Repo-->>Notifier: List<StokBahan>

    Notifier->>Notifier: emit StokState(stokList: [...], lastUpdated: now)
    Provider-->>UI: StokState(stokList: [...])
    UI-->>UI: Render daftar stok dengan indikator warna
```

### 10.4 Derived Providers

```dart
// Provider untuk stok yang kritis (< 20 pcs)
final stokKritisProvider = Provider<List<StokBahan>>((ref) {
  final stokState = ref.watch(stokProvider);
  return stokState.stokList.where((s) => s.jumlah < 20).toList();
});

// Provider untuk role pengguna saat ini
final userRoleProvider = Provider<String?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.maybeWhen(
    authenticated: (user) => user.role,
    orElse: () => null,
  );
});

// Provider untuk cek apakah pengguna adalah Owner
final isOwnerProvider = Provider<bool>((ref) {
  return ref.watch(userRoleProvider) == 'owner';
});
```

---
## 11. Correctness Properties

*Sebuah properti adalah karakteristik atau perilaku yang harus selalu benar di semua eksekusi sistem yang valid — pada dasarnya, pernyataan formal tentang apa yang seharusnya dilakukan sistem. Properti berfungsi sebagai jembatan antara spesifikasi yang dapat dibaca manusia dan jaminan kebenaran yang dapat diverifikasi oleh mesin.*

Fitur ini melibatkan logika bisnis yang kaya (pengurangan stok, validasi Mix, rollback transaksi) yang sangat cocok untuk property-based testing. Setiap properti di bawah ini adalah pernyataan universal yang harus berlaku untuk semua input yang valid.

**Library PBT yang digunakan**: `fast_check` (Dart) atau `glados` (Dart) untuk Flutter.

---

### Property 1: Stok Tidak Pernah Negatif

*Untuk sembarang* sequence operasi yang valid (transaksi, stok rusak, restock), nilai stok setiap bahan baku tidak pernah bernilai negatif setelah operasi tersebut selesai.

**Validates: Requirements 3.8, 4.5**

---

### Property 2: Pengurangan Stok Kukus Selalu 4 × Qty

*Untuk sembarang* transaksi produk Kukus Kecil atau Kukus Besar dengan varian non-Mix dan qty porsi berapa pun, total pengurangan stok bahan baku yang sesuai harus selalu sama dengan 4 × qty.

**Validates: Requirements 4.1**

---

### Property 3: Pengurangan Stok Mentai Selalu 6 × Qty

*Untuk sembarang* transaksi produk Mentai dengan varian non-Mix dan qty porsi berapa pun, total pengurangan stok bahan baku yang sesuai harus selalu sama dengan 6 × qty.

**Validates: Requirements 4.2**

---

### Property 4: Pengurangan Mix Selalu Tepat 4 Bahan Unik

*Untuk sembarang* transaksi varian Mix dengan qty porsi berapa pun, total pengurangan stok harus selalu tepat 4 pcs per porsi (1 pcs dari masing-masing 4 bahan yang dipilih), dan semua 4 bahan yang dikurangi harus berbeda satu sama lain.

**Validates: Requirements 4.3, 4.4**

---

### Property 5: Rollback Transaksi Mengembalikan Stok ke Nilai Semula

*Untuk sembarang* transaksi yang valid, stok semua bahan baku setelah transaksi tersebut dibatalkan harus sama persis dengan stok sebelum transaksi tersebut dibuat.

Secara formal: `stok_setelah_batal == stok_sebelum_transaksi` untuk semua bahan baku yang terlibat.

**Validates: Requirements 4.6, 7.7**

---

### Property 6: Edit Transaksi Menjaga Konsistensi Stok

*Untuk sembarang* transaksi aktif yang diedit dengan item baru yang valid, stok akhir harus sama dengan: `stok_awal - pengurangan_transaksi_baru + pengurangan_transaksi_lama`.

Secara formal: `stok_akhir = stok_sebelum_edit - delta_baru + delta_lama`

**Validates: Requirements 7.5**

---

### Property 7: Stok Rusak Tidak Pernah Melebihi Stok Tersedia

*Untuk sembarang* input stok rusak, jika jumlah yang diinput melebihi stok yang tersedia untuk bahan baku tertentu, sistem harus menolak operasi tersebut dan stok tidak berubah.

Secara formal: `jumlah_rusak > stok_tersedia → operasi ditolak ∧ stok tidak berubah`

**Validates: Requirements 3.7, 11.3**

---

### Property 8: Pendapatan Hanya Dihitung dari Transaksi Aktif

*Untuk sembarang* set transaksi yang terdiri dari campuran transaksi aktif dan dibatalkan, total pendapatan yang dilaporkan harus sama persis dengan jumlah `total_harga` dari transaksi berstatus `aktif` saja.

Secara formal: `pendapatan = Σ(total_harga) WHERE status = 'aktif'`

**Validates: Requirements 8.2, 11.6**

---

### Property 9: Isolasi Riwayat Transaksi Pekerja

*Untuk sembarang* Pekerja yang sedang login, semua transaksi yang ditampilkan di halaman riwayat harus memiliki `user_id` yang sama dengan ID Pekerja tersebut. Tidak ada transaksi dari Pekerja lain yang boleh muncul.

Secara formal: `∀ transaksi ∈ riwayat_pekerja_X: transaksi.user_id == X.id`

**Validates: Requirements 7.9, 13.1**

---

### Property 10: Validasi Kredensial Login

*Untuk sembarang* kombinasi username dan password yang tidak terdaftar di sistem, proses login harus selalu ditolak dengan pesan error yang tidak mengungkapkan field mana yang salah.

**Validates: Requirements 1.3**

---

### Property 11: Token Expired Selalu Memicu Redirect Login

*Untuk sembarang* request API yang menggunakan token yang sudah kedaluwarsa atau tidak valid, sistem harus selalu mengembalikan 401 dan aplikasi harus selalu mengarahkan pengguna ke halaman login.

**Validates: Requirements 1.7**

---

## 12. Penanganan Error

### 12.1 Kategori Error

| Exception Type | Kategori | Penanganan di Aplikasi |
|---|---|---|
| AuthException | Authentication Error | Tampilkan "Username atau password salah" atau redirect ke login |
| PostgrestException | Database/Query Error | Parse message dan tampilkan error spesifik |
| FunctionException | RPC Error | Parse message dari database function |
| NetworkException | Network Error | Tampilkan "Tidak ada koneksi internet" |
| TimeoutException | Timeout | Tampilkan "Koneksi timeout. Coba lagi." |

### 12.2 Error Handling di Repository

```dart
class TransaksiRepositoryImpl implements TransaksiRepository {
  @override
  Future<Transaksi> buatTransaksi(List<ItemTransaksi> items) async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final itemsJson = items.map((e) => e.toJson()).toList();
      
      final response = await _supabase.rpc('buat_transaksi', params: {
        'p_user_id': userId,
        'p_items': itemsJson,
      });
      
      // ... fetch and return transaksi
    } on PostgrestException catch (e) {
      // Parse specific error messages from database
      if (e.message.contains('tidak mencukupi')) {
        throw StokTidakCukupException(e.message);
      } else if (e.message.contains('tidak valid')) {
        throw ValidationException(e.message);
      }
      throw AppException('Terjadi kesalahan: ${e.message}');
    } on AuthException catch (e) {
      throw UnauthorizedException(e.message);
    } catch (e) {
      throw AppException('Terjadi kesalahan tidak terduga');
    }
  }
}
```

### 12.3 Custom Exception Classes

```dart
class AppException implements Exception {
  final String message;
  AppException(this.message);
  
  @override
  String toString() => message;
}

class StokTidakCukupException extends AppException {
  StokTidakCukupException(String message) : super(message);
}

class ValidationException extends AppException {
  ValidationException(String message) : super(message);
}

class UnauthorizedException extends AppException {
  UnauthorizedException(String message) : super(message);
}
```

### 12.4 Atomicity dan Rollback

Semua operasi yang melibatkan perubahan stok dan pencatatan transaksi secara bersamaan **harus** dieksekusi dalam satu PostgreSQL function dengan transaction:

```sql
-- Contoh: Buat transaksi dengan pengurangan stok
CREATE OR REPLACE FUNCTION buat_transaksi(...) RETURNS JSONB AS $$
BEGIN
  -- PostgreSQL automatically wraps function in transaction
  
  -- 1. Lock baris stok yang akan diubah
  SELECT jumlah FROM stok_bahan 
  WHERE nama_bahan IN ('ayam_udang') 
  FOR UPDATE;

  -- 2. Validasi stok mencukupi
  IF stok_tersedia < stok_dibutuhkan THEN
    RAISE EXCEPTION 'Stok tidak mencukupi';
    -- Automatic ROLLBACK
  END IF;

  -- 3. Kurangi stok
  UPDATE stok_bahan 
  SET jumlah = jumlah - 8 
  WHERE nama_bahan = 'ayam_udang';

  -- 4. Simpan transaksi
  INSERT INTO transaksi (...) VALUES (...);
  INSERT INTO detail_transaksi (...) VALUES (...);

  -- Automatic COMMIT if no exception
  RETURN jsonb_build_object('status', 'success');
EXCEPTION
  WHEN OTHERS THEN
    -- Automatic ROLLBACK on any error
    RAISE;
END;
$$ LANGUAGE plpgsql;
```

**Keuntungan PostgreSQL Functions**:
- Transaction otomatis (BEGIN/COMMIT/ROLLBACK)
- Atomicity dijamin di level database
- Tidak bisa dibypass dari client
- Performa lebih baik (single round-trip)

### 12.5 Row Level Security (RLS) Error Handling

Jika user mencoba akses data yang tidak diizinkan oleh RLS policy:

```dart
try {
  final transaksi = await supabase
    .from('transaksi')
    .select('*')
    .eq('id', transaksiId)
    .single();
} on PostgrestException catch (e) {
  if (e.code == 'PGRST116') {
    // No rows returned (RLS blocked or not found)
    throw NotFoundException('Transaksi tidak ditemukan atau Anda tidak memiliki akses');
  }
  throw AppException(e.message);
}
```

---

## 13. Strategi Pengujian

### 13.1 Pendekatan Pengujian

Sistem ini menggunakan **dual testing approach**:

1. **Unit Tests**: Memverifikasi contoh spesifik, edge case, dan kondisi error
2. **Property-Based Tests**: Memverifikasi properti universal di semua input yang mungkin

Keduanya saling melengkapi — unit test menangkap bug konkret, property test memverifikasi kebenaran umum.

### 13.2 Unit Tests

**Target**: Logika bisnis yang spesifik dan dapat diprediksi

Contoh unit test yang diperlukan:

```dart
// Test harga produk
test('Kukus Kecil Ayam Ori harganya Rp 15.000', () {
  final produk = Produk(tipe: 'kukus_kecil', varian: 'ayam_ori', harga: 15000);
  expect(produk.harga, equals(15000));
});

// Test indikator stok kritis
test('Stok 19 pcs ditandai kritis', () {
  final stok = StokBahan(namaBahan: 'nori', jumlah: 19);
  expect(stok.isKritis(), isTrue);
});

test('Stok 20 pcs tidak kritis', () {
  final stok = StokBahan(namaBahan: 'nori', jumlah: 20);
  expect(stok.isKritis(), isFalse);
});

// Test validasi Mix
test('Mix dengan 3 bahan ditolak', () {
  final mixItems = ['ayam_udang', 'smokebeef', 'keju'];
  expect(() => validateMixItems(mixItems), throwsA(isA<ValidationException>()));
});

test('Mix dengan bahan duplikat ditolak', () {
  final mixItems = ['ayam_udang', 'ayam_udang', 'keju', 'nori'];
  expect(() => validateMixItems(mixItems), throwsA(isA<ValidationException>()));
});
```

### 13.3 Property-Based Tests

**Target**: Properti universal yang harus berlaku untuk semua input

**Konfigurasi**: Minimum 100 iterasi per property test

```dart
// Property 2: Pengurangan stok Kukus selalu 4 × qty
// Feature: panda-purchasing, Property 2: Pengurangan Stok Kukus Selalu 4 × Qty
test('Pengurangan stok Kukus selalu 4 × qty', () {
  forAll(
    Arbitrary.integer(min: 1, max: 100), // qty
    Arbitrary.choose(['kukus_kecil', 'kukus_besar']), // tipe
    Arbitrary.choose(['ayam_ori', 'ayam_udang', 'smokebeef', 'keju', 'nori', 'lumpia']), // varian
  ).check((qty, tipe, varian) {
    final stokSebelum = 1000; // stok awal cukup
    final pengurangan = hitungPenguranganStok(tipe: tipe, varian: varian, qty: qty);
    expect(pengurangan, equals(4 * qty));
  });
}, count: 100);

// Property 4: Mix selalu tepat 4 bahan unik
// Feature: panda-purchasing, Property 4: Pengurangan Mix Selalu Tepat 4 Bahan Unik
test('Mix selalu mengurangi tepat 4 bahan unik masing-masing 1 pcs', () {
  final bahanList = ['ayam_ori', 'ayam_udang', 'smokebeef', 'keju', 'nori', 'lumpia'];
  forAll(
    Arbitrary.choose4Unique(bahanList), // pilih 4 bahan unik
    Arbitrary.integer(min: 1, max: 10), // qty
  ).check((mixItems, qty) {
    final pengurangan = hitungPenguranganMix(mixItems: mixItems, qty: qty);
    // Total pengurangan = 4 × qty
    final totalPengurangan = pengurangan.values.fold(0, (a, b) => a + b);
    expect(totalPengurangan, equals(4 * qty));
    // Setiap bahan dikurangi tepat qty pcs
    for (final bahan in mixItems) {
      expect(pengurangan[bahan], equals(qty));
    }
    // Semua bahan unik
    expect(mixItems.toSet().length, equals(4));
  });
}, count: 100);

// Property 5: Rollback transaksi mengembalikan stok ke nilai semula
// Feature: panda-purchasing, Property 5: Rollback Transaksi Mengembalikan Stok ke Nilai Semula
test('Batal transaksi mengembalikan stok ke nilai semula', () {
  forAll(
    generateRandomTransaksi(), // generator transaksi valid
    generateRandomStok(minJumlah: 100), // stok awal yang cukup
  ).check((transaksi, stokAwal) async {
    // Buat transaksi
    final stokSetelahTransaksi = await buatTransaksi(transaksi, stokAwal);
    // Batalkan transaksi
    final stokSetelahBatal = await batalTransaksi(transaksi.id, stokSetelahTransaksi);
    // Stok harus kembali ke nilai semula
    expect(stokSetelahBatal, equals(stokAwal));
  });
}, count: 100);
```

### 13.4 Integration Tests

**Target**: Alur end-to-end yang melibatkan API dan database

- Login → Dashboard → Kasir → Konfirmasi Transaksi → Verifikasi Stok Berkurang
- Login Owner → Restock → Verifikasi Stok Bertambah
- Login Owner → Stok Rusak → Verifikasi Stok Berkurang dan Tidak Tercatat sebagai Penjualan
- Verifikasi 401 auto-logout dengan token expired

### 13.5 Smoke Tests

- Aplikasi dapat terhubung ke backend API
- Semua endpoint yang diperlukan tersedia dan merespons
- Database migration berjalan tanpa error
- Seed data produk dan stok awal tersedia

### 13.6 Test Coverage Target

| Layer | Target Coverage |
|---|---|
| Model (serialisasi/deserialisasi) | 95% |
| Business Logic (kalkulasi stok) | 90% |
| Repository (dengan mock API) | 80% |
| UI Widgets | 70% |
| Integration Tests | Semua happy path + error path utama |


---

## 14. Catatan Teknis Group 2 untuk Tim Frontend

### 14.1 Model Baru yang Perlu Dibuat

Berdasarkan perubahan UI Group 2, berikut komponen dan provider baru yang perlu dibuat:

#### Model Baru

```dart
// lib/features/auth/domain/models/worker_registration_data.dart
class WorkerRegistrationData {
  final String namaLengkap;
  final String nomorHp;
  final String email;
  final String password;
  final String confirmPassword;
}

// lib/features/notification/domain/models/notification_model.dart
class NotificationModel {
  final int id;
  final String userId;
  final String tipe; // stok_kritis, laporan_bulanan, pembaruan_sistem, etc.
  final String judul;
  final String pesan;
  final bool isRead;
  final DateTime createdAt;
  
  String get timeAgo; // "2m ago", "1h ago", "3h ago"
}

// lib/features/stok/domain/models/damaged_stock_model.dart
enum DamageReason {
  pecahRusak('pecah_rusak', 'Pecah/Rusak'),
  kadaluarsa('kadaluarsa', 'Kadaluarsa'),
  kontaminasi('kontaminasi', 'Kontaminasi');
}

class DamagedStockModel {
  final int id;
  final String userId;
  final String namaBahan;
  final int jumlahRusak;
  final DamageReason? alasanKerusakan;
  final String? keterangan;
  final DateTime createdAt;
}

// lib/features/kasir/domain/models/payment_model.dart
enum PaymentMethod {
  tunai('tunai', 'Tunai (Cash)', 'Bayar langsung di kasir'),
  qris('qris', 'QRIS', 'Scan QR untuk pembayaran');
}

class PaymentModel {
  final int id;
  final int transaksiId;
  final PaymentMethod metode;
  final DateTime createdAt;
}

// lib/features/profile/domain/models/activity_log.dart
class ActivityLog {
  final String action;
  final DateTime timestamp;
  final String description;
}
```

### 14.2 Provider Baru (Riverpod)

```dart
// lib/features/notification/presentation/providers/notification_provider.dart
final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(ref.watch(notificationRepositoryProvider));
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationProvider);
  return state.notifications.where((n) => !n.isRead).length;
});

// lib/features/kasir/presentation/providers/payment_provider.dart
final paymentProvider = StateNotifierProvider<PaymentNotifier, PaymentState>((ref) {
  return PaymentNotifier(ref.watch(transaksiRepositoryProvider));
});

// lib/features/profile/presentation/providers/profile_provider.dart
final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(localStorageProvider),
  );
});
```

### 14.3 Screen Baru (Flutter)

Struktur folder yang perlu dibuat:

```
lib/
├── features/
│   ├── auth/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   ├── register_worker_screen.dart (NEW)
│   │   │   │   ├── forgot_password_screen.dart (NEW)
│   │   │   │   └── reset_password_screen.dart (NEW)
│   │   │   └── widgets/
│   │   │       └── password_strength_indicator.dart (NEW)
│   ├── notification/
│   │   ├── data/
│   │   │   └── repositories/
│   │   │       └── notification_repository_impl.dart (NEW)
│   │   ├── domain/
│   │   │   ├── models/
│   │   │   │   └── notification_model.dart (NEW)
│   │   │   └── repositories/
│   │   │       └── notification_repository.dart (NEW)
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── notification_screen.dart (NEW)
│   │       ├── widgets/
│   │       │   └── notification_card.dart (NEW)
│   │       └── providers/
│   │           └── notification_provider.dart (NEW)
│   ├── profile/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── profile_screen.dart (NEW)
│   │   │   └── widgets/
│   │   │       ├── profile_info_section.dart (NEW)
│   │   │       ├── security_section.dart (NEW)
│   │   │       └── preferences_section.dart (NEW)
│   ├── transaksi/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── transaction_detail_screen.dart (NEW - Owner)
│   ├── stok/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── damaged_stock_history_screen.dart (NEW - Owner)
│   │   │   └── widgets/
│   │   │       └── damage_reason_selector.dart (NEW)
│   └── kasir/
│       ├── presentation/
│       │   ├── screens/
│       │   │   ├── payment_method_screen.dart (NEW - Worker)
│       │   │   └── transaction_success_screen.dart (NEW - Worker)
│       │   └── widgets/
│       │       └── payment_method_card.dart (NEW)
```

### 14.4 Perubahan pada Screen Existing

#### Login Screen
- **File**: `lib/features/auth/presentation/screens/login_screen.dart`
- **Perubahan**: 
  - Tambah link "Lupa kata sandi?" → navigasi ke `/forgot-password`
  - Tambah link "Belum Punya Akun? Buat Akun" → navigasi ke `/register-worker`

#### Restock Screen
- **File**: `lib/features/stok/presentation/screens/restock_screen.dart`
- **Perubahan**:
  - Ubah alur input: search bar → pilih satuan → konfirmasi bottom sheet
  - Tambah section "Stok Saat Ini"
  - Tambah bottom sheet konfirmasi sebelum simpan

#### Input Stok Rusak Screen
- **File**: `lib/features/stok/presentation/screens/input_stok_rusak_screen.dart`
- **Perubahan**:
  - Refactor total: checkbox untuk aktifkan item
  - Tambah dropdown pilih alasan kerusakan
  - Tambah opsi "Tambah Baru (Luar Menu)"
  - Tambah field deskripsi opsional per item

#### Manajemen Produk Screen
- **File**: `lib/features/produk/presentation/screens/manajemen_produk_screen.dart`
- **Perubahan**:
  - Tambah tombol "Tambah Produk" dengan form lengkap
  - Tambah tombol "Hapus Menu" per produk
  - Tambah tombol "Simpan Produk" dan "Simpan Perubahan"

#### Kasir Worker Screen
- **File**: `lib/features/kasir/presentation/screens/kasir_screen.dart`
- **Perubahan**:
  - Extend flow: Konfirmasi → Pilih Metode Pembayaran → Transaksi Berhasil
  - Improve ringkasan keranjang: tampil nama varian + jumlah porsi
  - Total tagihan konsisten di setiap step

#### Worker Dashboard Screen
- **File**: `lib/features/dashboard/presentation/screens/worker_dashboard_screen.dart`
- **Perubahan**:
  - Tambah icon notifikasi [🔔] dan profil [👤] di header
  - Tambah section "Alerts Terbaru" dengan timestamp
  - Tambah produk Dimsum Bakaran ke daftar stok
  - Alert real-time untuk stok kritis

### 14.5 Database Schema Updates

#### Tabel Baru

```sql
-- Tabel notifications
CREATE TABLE notifications (
  id SERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  tipe TEXT NOT NULL CHECK (tipe IN ('stok_kritis','laporan_bulanan','pembaruan_sistem','purchase_order','pesanan_baru','shift_selesai','jadwal_kebersihan')),
  judul TEXT NOT NULL,
  pesan TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Tabel payment_methods
CREATE TABLE payment_methods (
  id SERIAL PRIMARY KEY,
  transaksi_id INTEGER NOT NULL REFERENCES transaksi(id),
  metode TEXT NOT NULL CHECK (metode IN ('tunai','qris')),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Update tabel stok_rusak
ALTER TABLE stok_rusak 
ADD COLUMN alasan_kerusakan TEXT CHECK (alasan_kerusakan IN ('pecah_rusak','kadaluarsa','kontaminasi'));

-- Update tabel produk untuk Bakar Series
ALTER TABLE produk 
DROP CONSTRAINT produk_tipe_check,
ADD CONSTRAINT produk_tipe_check CHECK (tipe IN ('kukus_kecil','kukus_besar','mentai','bakar'));

ALTER TABLE produk 
DROP CONSTRAINT produk_varian_check,
ADD CONSTRAINT produk_varian_check CHECK (varian IN ('ayam_ori','ayam_udang','smokebeef','keju','nori','lumpia','mix','saus_bbq'));
```

### 14.6 Supabase RPC Functions Updates

#### Update `buat_transaksi` function

```sql
-- Tambah parameter metode pembayaran
CREATE OR REPLACE FUNCTION buat_transaksi(
  p_user_id UUID,
  p_items JSONB,
  p_metode_pembayaran TEXT DEFAULT 'tunai'
) RETURNS JSONB AS $$
DECLARE
  v_transaksi_id INTEGER;
  -- ... existing code
BEGIN
  -- ... existing transaction logic
  
  -- Insert payment method
  INSERT INTO payment_methods (transaksi_id, metode)
  VALUES (v_transaksi_id, p_metode_pembayaran);
  
  RETURN jsonb_build_object(
    'transaksi_id', v_transaksi_id,
    'total_harga', v_total_harga,
    'metode_pembayaran', p_metode_pembayaran,
    'status', 'success'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

#### New RPC: `get_total_rusak_bulan_ini`

```sql
CREATE OR REPLACE FUNCTION get_total_rusak_bulan_ini()
RETURNS INTEGER AS $$
DECLARE
  v_total INTEGER;
BEGIN
  SELECT COALESCE(SUM(jumlah_rusak), 0) INTO v_total
  FROM stok_rusak
  WHERE DATE_TRUNC('month', created_at) = DATE_TRUNC('month', CURRENT_DATE);
  
  RETURN v_total;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

### 14.7 Testing Checklist

#### Unit Tests
- [ ] NotificationModel serialization/deserialization
- [ ] PaymentModel enum handling
- [ ] DamageReason enum handling
- [ ] Password strength validator
- [ ] Time ago formatter

#### Widget Tests
- [ ] RegisterWorkerScreen form validation
- [ ] ForgotPasswordScreen email validation
- [ ] PasswordStrengthIndicator widget
- [ ] NotificationCard widget
- [ ] PaymentMethodCard selection
- [ ] DamageReasonSelector dropdown

#### Integration Tests
- [ ] Complete registration flow
- [ ] Password reset flow
- [ ] Notification mark as read
- [ ] Payment method selection in kasir flow
- [ ] Damaged stock with reason selection

### 14.8 Dependencies Tambahan

Tambahkan ke `pubspec.yaml`:

```yaml
dependencies:
  # Existing dependencies...
  
  # NEW for Group 2
  intl: ^0.18.0              # For date formatting and localization
  timeago: ^3.5.0            # For "2m ago" formatting
  flutter_local_notifications: ^16.0.0  # For push notifications
  url_launcher: ^6.2.0       # For email links in forgot password
```

### 14.9 Environment Variables

Update `.env` file:

```env
# Existing
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key

# NEW for Group 2
ENABLE_NOTIFICATIONS=true
NOTIFICATION_POLLING_INTERVAL=30000  # 30 seconds
PASSWORD_MIN_LENGTH=8
PASSWORD_RESET_TOKEN_EXPIRY=3600     # 1 hour
```

### 14.10 Prioritas Implementasi

**Phase 1 - Core Features (Week 1-2)**
1. Model baru (NotificationModel, PaymentModel, DamagedStockModel)
2. Repository interfaces dan implementations
3. Provider setup (NotificationProvider, PaymentProvider)

**Phase 2 - Auth & Profile (Week 2-3)**
4. RegisterWorkerScreen
5. ForgotPasswordScreen & ResetPasswordScreen
6. ProfileScreen dengan semua sections

**Phase 3 - Notifications (Week 3-4)**
7. NotificationScreen
8. Notification badge di header
9. Real-time notification updates

**Phase 4 - Enhanced Flows (Week 4-5)**
10. Payment method selection
11. Transaction success screen
12. Transaction detail screen (Owner)
13. Damaged stock history screen

**Phase 5 - Refinements (Week 5-6)**
14. Update existing screens (Login, Restock, Stok Rusak, etc.)
15. Bakar Series product integration
16. Testing dan bug fixes

---

## 15. Kesimpulan

Dokumen desain ini telah diperbarui untuk mencerminkan semua perubahan dari Group 1 ke Group 2 (April 2026). Perubahan utama meliputi:

1. **9 Screen Baru**: Registrasi Pekerja, Lupa Password, Notifikasi, Pengaturan Profil, Detail Transaksi, Riwayat Stok Rusak, Pilih Metode Pembayaran, Transaksi Berhasil, dan Bakar Series
2. **6 Screen Diubah**: Login, Restock, Input Stok Rusak, Manajemen Produk, Alur Kasir Worker, dan Worker Dashboard
3. **Database Updates**: Tambah tabel notifications dan payment_methods, update constraint untuk Bakar Series
4. **New Models & Providers**: NotificationModel, PaymentModel, DamagedStockModel dengan provider masing-masing
5. **Enhanced Navigation**: Tambah routes untuk semua screen baru dengan proper guards

Tim frontend dapat menggunakan dokumen ini sebagai referensi lengkap untuk implementasi Group 2. Semua perubahan telah didokumentasikan dengan detail termasuk struktur folder, model data, provider, dan database schema.

---

**Versi Dokumen**: 2.0 (Updated April 2026)  
**Status**: Final - Ready for Implementation  
**Last Updated**: {{ current_date }}
