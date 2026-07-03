-- =============================================
-- Fix RLS Policies for jam_pelajaran dan kelas
-- Run di Supabase SQL Editor
-- =============================================

-- 1. JAM PELAJARAN: Enable RLS and add policies
ALTER TABLE public.jam_pelajaran ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow read jam_pelajaran" ON public.jam_pelajaran;
DROP POLICY IF EXISTS "Allow admin insert jam_pelajaran" ON public.jam_pelajaran;
DROP POLICY IF EXISTS "Allow admin update jam_pelajaran" ON public.jam_pelajaran;
DROP POLICY IF EXISTS "Allow admin delete jam_pelajaran" ON public.jam_pelajaran;

CREATE POLICY "Allow read jam_pelajaran"
  ON public.jam_pelajaran FOR SELECT
  USING (true);

CREATE POLICY "Allow admin insert jam_pelajaran"
  ON public.jam_pelajaran FOR INSERT
  WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Allow admin update jam_pelajaran"
  ON public.jam_pelajaran FOR UPDATE
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Allow admin delete jam_pelajaran"
  ON public.jam_pelajaran FOR DELETE
  USING (auth.uid() IS NOT NULL);

-- 2. KELAS: Enable RLS and add policies
ALTER TABLE public.kelas ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow read kelas" ON public.kelas;
DROP POLICY IF EXISTS "Allow admin insert kelas" ON public.kelas;
DROP POLICY IF EXISTS "Allow admin update kelas" ON public.kelas;
DROP POLICY IF EXISTS "Allow admin delete kelas" ON public.kelas;

CREATE POLICY "Allow read kelas"
  ON public.kelas FOR SELECT
  USING (true);

CREATE POLICY "Allow admin insert kelas"
  ON public.kelas FOR INSERT
  WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Allow admin update kelas"
  ON public.kelas FOR UPDATE
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Allow admin delete kelas"
  ON public.kelas FOR DELETE
  USING (auth.uid() IS NOT NULL);

-- 3. GURU: Tambahkan write policies (agar admin bisa tambah/edit/hapus)
DROP POLICY IF EXISTS "Allow admin insert guru" ON public.guru;
DROP POLICY IF EXISTS "Allow admin update guru" ON public.guru;
DROP POLICY IF EXISTS "Allow admin delete guru" ON public.guru;

CREATE POLICY "Allow admin insert guru"
  ON public.guru FOR INSERT
  WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Allow admin update guru"
  ON public.guru FOR UPDATE
  USING (auth.uid() IS NOT NULL);

CREATE POLICY "Allow admin delete guru"
  ON public.guru FOR DELETE
  USING (auth.uid() IS NOT NULL);

-- 4. Buat tabel jika belum ada
CREATE TABLE IF NOT EXISTS public.jam_pelajaran (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  jam_ke INTEGER NOT NULL,
  jam_mulai TIME NOT NULL,
  jam_selesai TIME NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.kelas (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nama_kelas TEXT NOT NULL,
  jumlah_siswa INTEGER DEFAULT 0,
  periode_id UUID REFERENCES public.periode(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
