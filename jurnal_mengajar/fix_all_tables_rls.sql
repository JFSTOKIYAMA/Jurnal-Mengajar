-- =========================================================================
-- SQL Script: Fix Row Level Security (RLS) & Permissions for Jurnal Mengajar
-- =========================================================================
-- Run this script in the Supabase Dashboard -> SQL Editor
-- =========================================================================

-- 1. Grant general privileges to tables and sequences in public schema
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO postgres, service_role, authenticated, anon;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO postgres, service_role, authenticated, anon;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO postgres, service_role, authenticated, anon;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO postgres, service_role, authenticated, anon;

-- 2. Enable RLS and setup policies for 'periode'
ALTER TABLE public.periode ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow read periode" ON public.periode;
DROP POLICY IF EXISTS "Allow admin insert periode" ON public.periode;
DROP POLICY IF EXISTS "Allow admin update periode" ON public.periode;
DROP POLICY IF EXISTS "Allow admin delete periode" ON public.periode;
DROP POLICY IF EXISTS "Allow all for authenticated on periode" ON public.periode;

CREATE POLICY "Allow read periode" ON public.periode FOR SELECT USING (true);
CREATE POLICY "Allow all for authenticated on periode" ON public.periode FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 3. Enable RLS and setup policies for 'pelajaran'
ALTER TABLE public.pelajaran ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow read pelajaran" ON public.pelajaran;
DROP POLICY IF EXISTS "Allow admin insert pelajaran" ON public.pelajaran;
DROP POLICY IF EXISTS "Allow admin update pelajaran" ON public.pelajaran;
DROP POLICY IF EXISTS "Allow admin delete pelajaran" ON public.pelajaran;
DROP POLICY IF EXISTS "Allow all for authenticated on pelajaran" ON public.pelajaran;

CREATE POLICY "Allow read pelajaran" ON public.pelajaran FOR SELECT USING (true);
CREATE POLICY "Allow all for authenticated on pelajaran" ON public.pelajaran FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 4. Enable RLS and setup policies for 'jam_pelajaran'
ALTER TABLE public.jam_pelajaran ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow read jam_pelajaran" ON public.jam_pelajaran;
DROP POLICY IF EXISTS "Allow admin insert jam_pelajaran" ON public.jam_pelajaran;
DROP POLICY IF EXISTS "Allow admin update jam_pelajaran" ON public.jam_pelajaran;
DROP POLICY IF EXISTS "Allow admin delete jam_pelajaran" ON public.jam_pelajaran;
DROP POLICY IF EXISTS "Allow all for authenticated on jam_pelajaran" ON public.jam_pelajaran;

CREATE POLICY "Allow read jam_pelajaran" ON public.jam_pelajaran FOR SELECT USING (true);
CREATE POLICY "Allow all for authenticated on jam_pelajaran" ON public.jam_pelajaran FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 5. Enable RLS and setup policies for 'kelas'
ALTER TABLE public.kelas ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow read kelas" ON public.kelas;
DROP POLICY IF EXISTS "Allow admin insert kelas" ON public.kelas;
DROP POLICY IF EXISTS "Allow admin update kelas" ON public.kelas;
DROP POLICY IF EXISTS "Allow admin delete kelas" ON public.kelas;
DROP POLICY IF EXISTS "Allow all for authenticated on kelas" ON public.kelas;

CREATE POLICY "Allow read kelas" ON public.kelas FOR SELECT USING (true);
CREATE POLICY "Allow all for authenticated on kelas" ON public.kelas FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 6. Enable RLS and setup policies for 'guru'
ALTER TABLE public.guru ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow read guru" ON public.guru;
DROP POLICY IF EXISTS "Allow admin insert guru" ON public.guru;
DROP POLICY IF EXISTS "Allow admin update guru" ON public.guru;
DROP POLICY IF EXISTS "Allow admin delete guru" ON public.guru;
DROP POLICY IF EXISTS "Allow all for authenticated on guru" ON public.guru;

CREATE POLICY "Allow read guru" ON public.guru FOR SELECT USING (true);
CREATE POLICY "Allow all for authenticated on guru" ON public.guru FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 7. Enable RLS and setup policies for 'jadwal_mengajar'
ALTER TABLE public.jadwal_mengajar ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow read jadwal_mengajar" ON public.jadwal_mengajar;
DROP POLICY IF EXISTS "Allow admin insert jadwal_mengajar" ON public.jadwal_mengajar;
DROP POLICY IF EXISTS "Allow admin update jadwal_mengajar" ON public.jadwal_mengajar;
DROP POLICY IF EXISTS "Allow admin delete jadwal_mengajar" ON public.jadwal_mengajar;
DROP POLICY IF EXISTS "Allow all for authenticated on jadwal_mengajar" ON public.jadwal_mengajar;

CREATE POLICY "Allow read jadwal_mengajar" ON public.jadwal_mengajar FOR SELECT USING (true);
CREATE POLICY "Allow all for authenticated on jadwal_mengajar" ON public.jadwal_mengajar FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- 8. Enable RLS and setup policies for 'jurnal_mengajar'
ALTER TABLE public.jurnal_mengajar ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow read jurnal_mengajar" ON public.jurnal_mengajar;
DROP POLICY IF EXISTS "Allow user insert jurnal_mengajar" ON public.jurnal_mengajar;
DROP POLICY IF EXISTS "Allow user update/delete/all jurnal_mengajar" ON public.jurnal_mengajar;
DROP POLICY IF EXISTS "Allow all for authenticated on jurnal_mengajar" ON public.jurnal_mengajar;

CREATE POLICY "Allow read jurnal_mengajar" ON public.jurnal_mengajar FOR SELECT USING (true);
CREATE POLICY "Allow all for authenticated on jurnal_mengajar" ON public.jurnal_mengajar FOR ALL TO authenticated USING (true) WITH CHECK (true);
