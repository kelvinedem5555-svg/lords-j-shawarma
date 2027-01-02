-- ============================================================================
-- Lord's J Shawarma â€” Admin management schema v6
-- Adds the Outlets / Owners / Settings tables and opens product & category
-- writes for the static admin dashboard.
--
-- HOW TO RUN:
--   1. Open https://supabase.com/dashboard -> project rnxfoozhfiijcxlouzla
--   2. SQL Editor -> New query -> paste this whole file -> Run.
--   3. Reload the dashboard. The "Device mode" badge becomes "Supabase connected"
--      and every product/outlet/owner/setting change syncs for all devices.
--
-- SECURITY NOTE:
--   The static site uses the public anon key and the admin password is checked
--   in the browser, so Postgres cannot tell an admin from a customer. These
--   policies therefore allow the anon role to manage content â€” the same model
--   already used by the orders table. For true protection later, move admin
--   sign-in to Supabase Auth and restrict writes to an admin role.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Outlets (branches + per-outlet administrator login)
-- ----------------------------------------------------------------------------
create table if not exists public.outlets (
  id                 uuid primary key default gen_random_uuid(),
  name               text not null,
  location           text not null default '',
  address            text not null default '',
  phone              text not null default '',
  opening_hours      text not null default '',
  sort_order         integer not null default 0,
  is_active          boolean not null default true,
  taking_orders      boolean not null default true,
  admin_username     text unique,
  admin_password     text not null default 'lordj2026',
  admin_active       boolean not null default true,
  last_sign_in       timestamptz,
  password_set_at    timestamptz default now(),
  created_at         timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 2. Owners (emails that may use Owner sign in)
-- ----------------------------------------------------------------------------
create table if not exists public.owners (
  id          uuid primary key default gen_random_uuid(),
  name        text not null default '',
  email       text not null unique,
  created_at  timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 3. App settings (single JSON document per key)
-- ----------------------------------------------------------------------------
create table if not exists public.app_settings (
  key         text primary key,
  value       jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 4. Row Level Security â€” allow the anon key to read/write management content
--    (idempotent: safe to run more than once)
-- ----------------------------------------------------------------------------
alter table public.outlets       enable row level security;
alter table public.owners        enable row level security;
alter table public.app_settings  enable row level security;
alter table public.products      enable row level security;
alter table public.categories    enable row level security;

do $$
declare t text;
begin
  foreach t in array array['outlets','owners','app_settings','products','categories']
  loop
    execute format('drop policy if exists %I on public.%I', t || '_anon_all', t);
    execute format(
      'create policy %I on public.%I for all to anon using (true) with check (true)',
      t || '_anon_all', t
    );
  end loop;
end $$;

-- ----------------------------------------------------------------------------
-- 5. Seed the two real branches (matches the live site)
-- ----------------------------------------------------------------------------
insert into public.outlets
  (id, name, location, address, phone, opening_hours, sort_order, is_active, taking_orders,
   admin_username, admin_password, admin_active, last_sign_in, password_set_at)
values
  ('00000000-0000-4000-8000-000000000001', 'DANSOMAN BRANCH', 'Asoredanho, Dansoman',
   'Asoredanho, Near Pizzaman, Dansoman', '+233 59 1601 814', 'Mon â€“ Sun Â· 3:00 PM â€“ 12:00 AM',
   1, true, true, 'dansoman-branch', 'aHob848koYqVBW', true, null, '2027-01-01T02:45:00Z'),
  ('00000000-0000-4000-8000-000000000002', 'DARKUMAN BRANCH', 'Alafia, Darkuman',
   'Accra', '+233 59 5449 290', 'Mon â€“ Sun Â· 10:00 AM â€“ 11:00 PM',
   2, true, true, 'darkuman-branch', 'lordj2026', true, '2026-11-20T17:33:00Z', '2026-12-28T03:41:00Z')
on conflict (id) do nothing;

-- ----------------------------------------------------------------------------
-- 6. Seed owners
-- ----------------------------------------------------------------------------
insert into public.owners (name, email)
values
  ('Kwesi Leo', 'kwesileo4@gmail.com'),
  ('Kwesi Leo', 'kwesileo3@gmail.com')
on conflict (email) do nothing;

-- ----------------------------------------------------------------------------
-- 7. Seed default settings document
-- ----------------------------------------------------------------------------
insert into public.app_settings (key, value)
values ('business', jsonb_build_object(
  'business_name', 'Lord''s J Shawarma',
  'phone', '+233 55 807 0062 / +233 55 039 6903',
  'whatsapp', '233558070062',
  'location', 'Alafia, Darkuman & Dansoman Asoredanho',
  'opening_hours', 'Mon â€“ Sun Â· 10:00 AM - 2:00 AM',
  'delivery_fee', 0,
  'orders_enabled', true,
  'delivery_enabled', true,
  'pickup_enabled', true
))
on conflict (key) do nothing;

-- ----------------------------------------------------------------------------
-- 8. Optional: remove the three duplicate category rows created earlier.
--    Products reference the original 15:33 categories, so these unreferenced
--    16:29 duplicates are safe to delete. The site also de-duplicates by name.
-- ----------------------------------------------------------------------------
delete from public.categories
where id in (
  'a0a275fc-d295-4ade-8a62-1cf31d1aaf0f',
  'd2882639-686b-4322-848e-5151b26da76c',
  'bb06aaed-cd7a-4589-b6f7-3caa0d9264cf'
)
and not exists (
  select 1 from public.products p where p.category_id = public.categories.id
);

-- Done. Reload the admin dashboard.
