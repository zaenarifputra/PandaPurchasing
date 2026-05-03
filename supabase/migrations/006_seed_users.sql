-- ============================================================
-- 006: Seed Data — Users (Owner + Karyawan)
-- 
-- Supabase Auth: user dibuat di auth.users, lalu profil
-- disimpan di public.users dengan id yang sama.
-- Password di-hash menggunakan bcrypt (Supabase default).
-- ============================================================

-- Password: admin123 (bcrypt hash)
-- Gunakan https://bcrypt-generator.com/ atau Supabase Dashboard untuk generate hash
-- Hash di bawah = '$2a$10$...' format bcrypt untuk 'admin123'

-- 1. INSERT ke auth.users (Supabase Auth internal table)
INSERT INTO auth.users (
    id,
    instance_id,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    aud,
    role,
    created_at,
    updated_at,
    confirmation_token,
    recovery_token
) VALUES
-- Owner (Admin)
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    '00000000-0000-0000-0000-000000000000',
    'admin@pandapurchasing.com',
    crypt('admin123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"role": "owner", "nama_lengkap": "Panda Admin"}',
    'authenticated',
    'authenticated',
    now(),
    now(),
    '',
    ''
),
-- Karyawan 1
(
    'b2c3d4e5-f6a7-8901-bcde-f12345678901',
    '00000000-0000-0000-0000-000000000000',
    'karyawan1@pandapurchasing.com',
    crypt('karyawan123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"role": "pekerja", "nama_lengkap": "Karyawan Satu"}',
    'authenticated',
    'authenticated',
    now(),
    now(),
    '',
    ''
),
-- Karyawan 2
(
    'c3d4e5f6-a7b8-9012-cdef-123456789012',
    '00000000-0000-0000-0000-000000000000',
    'karyawan2@pandapurchasing.com',
    crypt('karyawan123', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"role": "pekerja", "nama_lengkap": "Karyawan Dua"}',
    'authenticated',
    'authenticated',
    now(),
    now(),
    '',
    ''
);

-- 2. INSERT ke auth.identities (required oleh Supabase Auth)
INSERT INTO auth.identities (
    id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
) VALUES
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'admin@pandapurchasing.com',
    '{"sub": "a1b2c3d4-e5f6-7890-abcd-ef1234567890", "email": "admin@pandapurchasing.com"}',
    'email',
    now(), now(), now()
),
(
    'b2c3d4e5-f6a7-8901-bcde-f12345678901',
    'b2c3d4e5-f6a7-8901-bcde-f12345678901',
    'karyawan1@pandapurchasing.com',
    '{"sub": "b2c3d4e5-f6a7-8901-bcde-f12345678901", "email": "karyawan1@pandapurchasing.com"}',
    'email',
    now(), now(), now()
),
(
    'c3d4e5f6-a7b8-9012-cdef-123456789012',
    'c3d4e5f6-a7b8-9012-cdef-123456789012',
    'karyawan2@pandapurchasing.com',
    '{"sub": "c3d4e5f6-a7b8-9012-cdef-123456789012", "email": "karyawan2@pandapurchasing.com"}',
    'email',
    now(), now(), now()
);

-- 3. INSERT ke public.users (profil aplikasi)
INSERT INTO public.users (id, username, password_hash, role, nama_lengkap) VALUES
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'admin',
    'managed_by_supabase_auth',
    'owner',
    'Panda Admin'
),
(
    'b2c3d4e5-f6a7-8901-bcde-f12345678901',
    'karyawan1',
    'managed_by_supabase_auth',
    'pekerja',
    'Karyawan Satu'
),
(
    'c3d4e5f6-a7b8-9012-cdef-123456789012',
    'karyawan2',
    'managed_by_supabase_auth',
    'pekerja',
    'Karyawan Dua'
);
