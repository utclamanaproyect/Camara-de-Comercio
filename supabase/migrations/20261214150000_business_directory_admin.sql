-- Directorio público y administración de empresas de la Cámara.
-- Los perfiles públicos solo contienen información comercial autorizada.

create table if not exists public.companies (
  id bigint generated always as identity primary key,
  name text not null,
  category text not null,
  city text not null default 'La Maná',
  phone text,
  email text,
  website text,
  description text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.companies
  add column if not exists slug text,
  add column if not exists address text,
  add column if not exists parish text,
  add column if not exists whatsapp text,
  add column if not exists facebook_url text,
  add column if not exists instagram_url text,
  add column if not exists opening_hours text,
  add column if not exists logo_path text,
  add column if not exists cover_path text,
  add column if not exists latitude double precision,
  add column if not exists longitude double precision,
  add column if not exists is_published boolean not null default false,
  add column if not exists updated_at timestamptz not null default now();

create unique index if not exists companies_slug_uidx
  on public.companies (slug) where slug is not null;
create index if not exists companies_category_idx on public.companies (category);
create index if not exists companies_public_listing_idx
  on public.companies (is_published, active, name);

create table if not exists public.categories (
  id bigint generated always as identity primary key,
  name text not null unique,
  description text,
  sort_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

insert into public.categories (name, sort_order) values
  ('Comercio', 1), ('Agro', 2), ('Servicios', 3),
  ('Transporte', 4), ('Construcción', 5), ('Turismo', 6)
on conflict (name) do nothing;

create table if not exists public.company_photos (
  id bigint generated always as identity primary key,
  company_id bigint not null references public.companies(id) on delete cascade,
  storage_path text not null,
  alt_text text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  unique (company_id, storage_path)
);

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  role text not null default 'editor' check (role in ('admin', 'editor')),
  created_at timestamptz not null default now()
);

create or replace function public.is_chamber_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.admin_users au
    where au.user_id = (select auth.uid())
  );
$$;

create table if not exists public.contact_messages (
  id bigint generated always as identity primary key,
  name text not null,
  email text not null,
  subject text not null,
  message text not null,
  created_at timestamptz not null default now()
);
alter table public.contact_messages
  add column if not exists status text not null default 'new'
    check (status in ('new', 'in_progress', 'answered', 'archived')),
  add column if not exists admin_notes text;

create table if not exists public.membership_applications (
  id bigint generated always as identity primary key,
  business_name text not null,
  contact_name text not null,
  email text not null,
  phone text,
  city text not null default 'La Maná',
  message text,
  status text not null default 'pending'
    check (status in ('pending', 'reviewing', 'approved', 'rejected')),
  admin_notes text,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);

alter table public.companies enable row level security;
alter table public.categories enable row level security;
alter table public.company_photos enable row level security;
alter table public.admin_users enable row level security;
alter table public.contact_messages enable row level security;
alter table public.membership_applications enable row level security;

drop policy if exists "Publico ve empresas activas" on public.companies;
drop policy if exists "Public sees published companies" on public.companies;
create policy "Public sees published companies" on public.companies
  for select to anon, authenticated using (active and is_published);
create policy "Admins manage companies" on public.companies
  for all to authenticated using (public.is_chamber_admin())
  with check (public.is_chamber_admin());

create policy "Public sees active categories" on public.categories
  for select to anon, authenticated using (active);
create policy "Admins manage categories" on public.categories
  for all to authenticated using (public.is_chamber_admin())
  with check (public.is_chamber_admin());

create policy "Public sees photos for published companies" on public.company_photos
  for select to anon, authenticated using (
    exists (select 1 from public.companies c where c.id = company_id and c.active and c.is_published)
  );
create policy "Admins manage company photos" on public.company_photos
  for all to authenticated using (public.is_chamber_admin())
  with check (public.is_chamber_admin());

create policy "Admins read contact messages" on public.contact_messages
  for select to authenticated using (public.is_chamber_admin());
create policy "Admins update contact messages" on public.contact_messages
  for update to authenticated using (public.is_chamber_admin())
  with check (public.is_chamber_admin());
create policy "Public sends contact messages" on public.contact_messages
  for insert to anon, authenticated with check (
    char_length(name) between 1 and 120 and char_length(email) between 3 and 200
    and char_length(subject) between 1 and 200 and char_length(message) between 1 and 3000
  );

create policy "Public submits membership applications" on public.membership_applications
  for insert to anon, authenticated with check (
    char_length(business_name) between 1 and 200 and char_length(contact_name) between 1 and 160
    and char_length(email) between 3 and 200
  );
create policy "Admins manage membership applications" on public.membership_applications
  for all to authenticated using (public.is_chamber_admin())
  with check (public.is_chamber_admin());

-- Solo elimina las ocho filas de demostración del esquema anterior.
delete from public.companies
where (name, category, city) in (
  ('Agroexportadora La Maná', 'Agro', 'La Maná'),
  ('Cacao del Valle', 'Agro', 'La Maná'),
  ('Ferretería Central', 'Comercio', 'La Maná'),
  ('Supermercado Cotopaxi', 'Comercio', 'La Maná'),
  ('Hotel Río Quindigua', 'Servicios', 'La Maná'),
  ('Clínica Santa Marta', 'Servicios', 'La Maná'),
  ('Transportes Subtropical', 'Transporte', 'La Maná'),
  ('Constructora 19 de Mayo', 'Construcción', 'La Maná')
)
and phone is null and email is null and website is null and description is null;

-- Fotos de fichas públicas. Los documentos de afiliación deben ir en un bucket privado.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('company-photos', 'company-photos', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create policy "Public lists company photos" on storage.objects
  for select to anon, authenticated using (bucket_id = 'company-photos');
create policy "Admins upload company photos" on storage.objects
  for insert to authenticated with check (
    bucket_id = 'company-photos' and public.is_chamber_admin()
  );
create policy "Admins update company photos" on storage.objects
  for update to authenticated using (
    bucket_id = 'company-photos' and public.is_chamber_admin()
  ) with check (bucket_id = 'company-photos' and public.is_chamber_admin());
create policy "Admins delete company photos" on storage.objects
  for delete to authenticated using (
    bucket_id = 'company-photos' and public.is_chamber_admin()
  );
