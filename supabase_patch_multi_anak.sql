-- ============================================================================
-- Migrasi 06: Manajemen Multi-Anak, Edit Orang Tua, & Registrasi 2 Role (F1–F6)
-- Jalankan di Supabase Dashboard -> SQL Editor
-- ============================================================================

SET search_path TO public, extensions;

-- 1. RPC bagi Kader/Admin Puskesmas untuk memperbarui Nama & Nomor WhatsApp Orang Tua
CREATE OR REPLACE FUNCTION public.rpc_kader_update_parent_profile(
  p_parent_id UUID,
  p_nama_lengkap TEXT,
  p_no_whatsapp TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, extensions
AS $$
DECLARE
  v_caller_role public.user_role;
  v_norm_wa TEXT;
  v_new_email TEXT;
  v_old_wa TEXT;
BEGIN
  SELECT role INTO v_caller_role
  FROM public.profiles
  WHERE id = auth.uid() AND is_active = TRUE;

  IF v_caller_role IS NULL OR v_caller_role NOT IN ('kader', 'admin_puskesmas') THEN
    RAISE EXCEPTION 'Hanya Kader atau Admin Puskesmas aktif yang dapat mengubah data Orang Tua.';
  END IF;

  IF p_nama_lengkap IS NULL OR BTRIM(p_nama_lengkap) = '' THEN
    RAISE EXCEPTION 'Nama lengkap Orang Tua wajib diisi.';
  END IF;

  v_norm_wa := public.normalize_indonesia_phone(p_no_whatsapp);
  IF v_norm_wa IS NULL OR v_norm_wa !~ '^08[1-9][0-9]{7,11}$' THEN
    RAISE EXCEPTION 'Format nomor WhatsApp tidak valid (gunakan awalan 08...).';
  END IF;

  SELECT no_whatsapp INTO v_old_wa
  FROM public.profiles
  WHERE id = p_parent_id AND role = 'orang_tua';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Akun Orang Tua tidak ditemukan.';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.profiles
    WHERE no_whatsapp = v_norm_wa AND id <> p_parent_id
  ) THEN
    RAISE EXCEPTION 'Nomor WhatsApp % sudah digunakan oleh akun lain.', v_norm_wa;
  END IF;

  UPDATE public.profiles
  SET nama_lengkap = BTRIM(p_nama_lengkap),
      no_whatsapp  = v_norm_wa,
      updated_at   = NOW()
  WHERE id = p_parent_id;

  IF v_old_wa IS DISTINCT FROM v_norm_wa THEN
    v_new_email := v_norm_wa || '@orangtua.kepompongku.id';

    UPDATE auth.users
    SET email              = v_new_email,
        raw_user_meta_data = COALESCE(raw_user_meta_data, '{}'::JSONB) ||
                             jsonb_build_object(
                               'nama_lengkap', BTRIM(p_nama_lengkap),
                               'no_whatsapp', v_norm_wa
                             ),
        updated_at         = NOW()
    WHERE id = p_parent_id;

    IF EXISTS (
      SELECT 1 FROM information_schema.tables
      WHERE table_schema = 'auth' AND table_name = 'identities'
    ) THEN
      UPDATE auth.identities
      SET identity_data = COALESCE(identity_data, '{}'::JSONB) ||
                          jsonb_build_object('email', v_new_email),
          updated_at    = NOW()
      WHERE user_id = p_parent_id AND provider = 'email';
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'success', TRUE,
    'id', p_parent_id,
    'nama_lengkap', BTRIM(p_nama_lengkap),
    'no_whatsapp', v_norm_wa
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.rpc_kader_update_parent_profile(UUID, TEXT, TEXT)
  TO authenticated, service_role;

-- 2. RPC Registrasi Akun 2 Role (Orang Tua & Kader Posyandu) tanpa perlu Edge Function CLI
CREATE OR REPLACE FUNCTION public.rpc_register_account(
  p_role public.user_role,
  p_nama_lengkap TEXT,
  p_no_whatsapp TEXT,
  p_password TEXT,
  p_posyandu_id UUID DEFAULT NULL,
  p_nik TEXT DEFAULT NULL,
  p_jabatan_kader TEXT DEFAULT NULL,
  p_nama_anak TEXT DEFAULT NULL,
  p_tanggal_lahir_anak DATE DEFAULT NULL,
  p_jenis_kelamin_anak public.gender_type DEFAULT 'L',
  p_nik_anak TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, extensions
AS $$
DECLARE
  v_user_id UUID := gen_random_uuid();
  v_child_id UUID := NULL;
  v_posyandu UUID := p_posyandu_id;
  v_norm_wa TEXT;
  v_clean_nik TEXT;
  v_email TEXT;
  v_pw_hash TEXT;
  v_meta JSONB;
BEGIN
  IF p_role NOT IN ('orang_tua', 'kader') THEN
    RAISE EXCEPTION 'Peran registrasi hanya tersedia untuk Orang Tua atau Kader.';
  END IF;

  IF p_nama_lengkap IS NULL OR BTRIM(p_nama_lengkap) = '' THEN
    RAISE EXCEPTION 'Nama lengkap wajib diisi.';
  END IF;

  IF p_password IS NULL OR LENGTH(p_password) < 8 THEN
    RAISE EXCEPTION 'Kata sandi minimal 8 karakter.';
  END IF;

  v_norm_wa := public.normalize_indonesia_phone(p_no_whatsapp);
  IF v_norm_wa IS NULL OR v_norm_wa !~ '^08[1-9][0-9]{7,11}$' THEN
    RAISE EXCEPTION 'Format nomor WhatsApp tidak valid (gunakan awalan 08...).';
  END IF;

  IF EXISTS (SELECT 1 FROM public.profiles WHERE no_whatsapp = v_norm_wa) THEN
    RAISE EXCEPTION 'Nomor WhatsApp % sudah terdaftar.', v_norm_wa;
  END IF;

  IF v_posyandu IS NULL THEN
    SELECT id INTO v_posyandu
    FROM public.posyandu_units
    WHERE is_active = TRUE
    ORDER BY nama ASC
    LIMIT 1;
  END IF;

  IF p_role = 'kader' THEN
    v_clean_nik := NULLIF(UPPER(BTRIM(COALESCE(p_nik, ''))), '');
    IF v_clean_nik IS NULL THEN
      RAISE EXCEPTION 'NIK 16 digit atau ID Kader wajib diisi untuk pendaftaran Kader.';
    END IF;
    IF EXISTS (
      SELECT 1 FROM public.profiles
      WHERE nik = v_clean_nik OR UPPER(COALESCE(id_kader, '')) = v_clean_nik
    ) THEN
      RAISE EXCEPTION 'NIK / ID Kader % sudah terdaftar.', v_clean_nik;
    END IF;
    v_email := LOWER(REGEXP_REPLACE(v_clean_nik, '[^a-zA-Z0-9-]', '', 'g')) || '@kader.kepompongku.id';
    v_meta := jsonb_build_object(
      'role', 'kader',
      'nama_lengkap', BTRIM(p_nama_lengkap),
      'no_whatsapp', v_norm_wa,
      'nik', CASE WHEN v_clean_nik ~ '^[0-9]{16}$' THEN v_clean_nik ELSE NULL END,
      'id_kader', CASE WHEN v_clean_nik ~ '^[0-9]{16}$' THEN NULL ELSE v_clean_nik END,
      'jabatan_kader', COALESCE(NULLIF(BTRIM(p_jabatan_kader), ''), 'Kader Posyandu'),
      'is_sip_verified', TRUE,
      'active_posyandu_id', v_posyandu
    );
  ELSE
    v_email := v_norm_wa || '@orangtua.kepompongku.id';
    v_meta := jsonb_build_object(
      'role', 'orang_tua',
      'nama_lengkap', BTRIM(p_nama_lengkap),
      'no_whatsapp', v_norm_wa,
      'active_posyandu_id', v_posyandu
    );
  END IF;

  v_pw_hash := crypt(p_password, gen_salt('bf'));

  INSERT INTO auth.users (
    id, instance_id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at
  )
  VALUES (
    v_user_id,
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    v_email,
    v_pw_hash,
    NOW(),
    '{"provider":"email","providers":["email"]}'::JSONB,
    v_meta,
    NOW(),
    NOW()
  );

  -- Pastikan kolom token GoTrue v2.189+ bernilai string kosong non-null
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'auth' AND table_name = 'users' AND column_name = 'confirmation_token'
  ) THEN
    EXECUTE FORMAT(
      $gt$
      UPDATE auth.users
         SET confirmation_token         = COALESCE(confirmation_token, ''),
             recovery_token             = COALESCE(recovery_token, ''),
             email_change_token_new     = COALESCE(email_change_token_new, ''),
             email_change               = COALESCE(email_change, ''),
             email_change_token_current = COALESCE(email_change_token_current, ''),
             phone_change               = COALESCE(phone_change, ''),
             phone_change_token         = COALESCE(phone_change_token, ''),
             reauthentication_token     = COALESCE(reauthentication_token, '')
       WHERE id = %L::UUID
      $gt$,
      v_user_id
    );
  END IF;

  -- Tambahkan baris auth.identities agar GoTrue signInWithPassword langsung mengenali akun
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'auth' AND table_name = 'identities'
  ) THEN
    INSERT INTO auth.identities (
      id, user_id, provider_id, identity_data, provider,
      last_sign_in_at, created_at, updated_at
    )
    VALUES (
      gen_random_uuid(),
      v_user_id,
      v_user_id::TEXT,
      jsonb_build_object(
        'sub', v_user_id::TEXT,
        'email', v_email,
        'email_verified', TRUE,
        'phone_verified', FALSE
      ),
      'email',
      NOW(),
      NOW(),
      NOW()
    );
  END IF;

  IF p_role = 'kader' AND v_posyandu IS NOT NULL THEN
    INSERT INTO public.kader_posyandu_assignments (kader_id, posyandu_id, is_active)
    VALUES (v_user_id, v_posyandu, TRUE)
    ON CONFLICT DO NOTHING;
  END IF;

  IF p_role = 'orang_tua' AND p_nama_anak IS NOT NULL AND BTRIM(p_nama_anak) <> '' THEN
    INSERT INTO public.children (
      parent_id, posyandu_id, nama_lengkap, status_anak,
      jenis_kelamin, tanggal_lahir, nik, created_by
    )
    VALUES (
      v_user_id,
      v_posyandu,
      BTRIM(p_nama_anak),
      'balita',
      COALESCE(p_jenis_kelamin_anak, 'L'),
      COALESCE(p_tanggal_lahir_anak, CURRENT_DATE - INTERVAL '6 months'),
      NULLIF(BTRIM(COALESCE(p_nik_anak, '')), ''),
      COALESCE(auth.uid(), v_user_id)
    )
    RETURNING id INTO v_child_id;
  END IF;

  RETURN jsonb_build_object(
    'success', TRUE,
    'user_id', v_user_id,
    'role', p_role,
    'email', v_email,
    'posyandu_id', v_posyandu,
    'child_id', v_child_id
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.rpc_register_account(
  public.user_role, TEXT, TEXT, TEXT, UUID, TEXT, TEXT, TEXT, DATE, public.gender_type, TEXT
) TO anon, authenticated, service_role;
