-- ============================================================
-- 009: Reset Kredensial Karyawan (Safe Update)
-- ============================================================

DO $$
DECLARE
    v_k1_id UUID;
    v_k2_id UUID;
BEGIN
    -- 1. RESET / INSERT Karyawan 1
    SELECT id INTO v_k1_id FROM auth.users WHERE email = 'karyawan1@pandapurchasing.com';
    
    IF v_k1_id IS NULL THEN
        v_k1_id := 'b2c3d4e5-f6a7-8901-bcde-f12345678901';
        INSERT INTO auth.users (
            id, instance_id, email, encrypted_password, email_confirmed_at, 
            raw_app_meta_data, raw_user_meta_data, aud, role, created_at, updated_at
        ) VALUES (
            v_k1_id, '00000000-0000-0000-0000-000000000000', 'karyawan1@pandapurchasing.com', 
            crypt('karyawan123', gen_salt('bf')), now(), 
            '{"provider": "email", "providers": ["email"]}', '{"role": "pekerja", "nama_lengkap": "Karyawan Satu"}', 
            'authenticated', 'authenticated', now(), now()
        );
    ELSE
        UPDATE auth.users 
        SET encrypted_password = crypt('karyawan123', gen_salt('bf')),
            raw_user_meta_data = '{"role": "pekerja", "nama_lengkap": "Karyawan Satu"}'
        WHERE id = v_k1_id;
    END IF;

    -- Pastikan identity auth.identities ada
    INSERT INTO auth.identities (
        id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
    ) VALUES (
        v_k1_id, v_k1_id, 'karyawan1@pandapurchasing.com', 
        jsonb_build_object('sub', v_k1_id, 'email', 'karyawan1@pandapurchasing.com'), 
        'email', now(), now(), now()
    ) ON CONFLICT (provider, provider_id) DO NOTHING;

    -- Pastikan profile public.users ada
    INSERT INTO public.users (id, username, password_hash, role, nama_lengkap)
    VALUES (v_k1_id, 'karyawan1', 'managed_by_supabase_auth', 'pekerja', 'Karyawan Satu')
    ON CONFLICT (id) DO UPDATE SET username = 'karyawan1', nama_lengkap = 'Karyawan Satu', role = 'pekerja';


    -- 2. RESET / INSERT Karyawan 2
    SELECT id INTO v_k2_id FROM auth.users WHERE email = 'karyawan2@pandapurchasing.com';
    
    IF v_k2_id IS NULL THEN
        v_k2_id := 'c3d4e5f6-a7b8-9012-cdef-123456789012';
        INSERT INTO auth.users (
            id, instance_id, email, encrypted_password, email_confirmed_at, 
            raw_app_meta_data, raw_user_meta_data, aud, role, created_at, updated_at
        ) VALUES (
            v_k2_id, '00000000-0000-0000-0000-000000000000', 'karyawan2@pandapurchasing.com', 
            crypt('karyawan123', gen_salt('bf')), now(), 
            '{"provider": "email", "providers": ["email"]}', '{"role": "pekerja", "nama_lengkap": "Karyawan Dua"}', 
            'authenticated', 'authenticated', now(), now()
        );
    ELSE
        UPDATE auth.users 
        SET encrypted_password = crypt('karyawan123', gen_salt('bf')),
            raw_user_meta_data = '{"role": "pekerja", "nama_lengkap": "Karyawan Dua"}'
        WHERE id = v_k2_id;
    END IF;

    -- Pastikan identity auth.identities ada
    INSERT INTO auth.identities (
        id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
    ) VALUES (
        v_k2_id, v_k2_id, 'karyawan2@pandapurchasing.com', 
        jsonb_build_object('sub', v_k2_id, 'email', 'karyawan2@pandapurchasing.com'), 
        'email', now(), now(), now()
    ) ON CONFLICT (provider, provider_id) DO NOTHING;

    -- Pastikan profile public.users ada
    INSERT INTO public.users (id, username, password_hash, role, nama_lengkap)
    VALUES (v_k2_id, 'karyawan2', 'managed_by_supabase_auth', 'pekerja', 'Karyawan Dua')
    ON CONFLICT (id) DO UPDATE SET username = 'karyawan2', nama_lengkap = 'Karyawan Dua', role = 'pekerja';

END $$;
