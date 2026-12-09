-- Esquema para Supabase (PostgreSQL). Pégalo en: Supabase > SQL Editor > New query > Run.

create table if not exists public.companies (
  id          bigint generated always as identity primary key,
  name        text not null,
  category    text not null,
  city        text default 'La Maná',
  phone       text,
  email       text,
  website     text,
  description text,
  active      boolean not null default true,
  created_at  timestamptz not null default now()
);

create table if not exists public.contact_messages (
  id          bigint generated always as identity primary key,
  name        text not null,
  email       text not null,
  subject     text not null,
  message     text not null,
  created_at  timestamptz not null default now()
);

create index if not exists companies_category_idx on public.companies (category);

-- Seguridad (Row Level Security): el público solo puede LEER empresas activas
-- y ENVIAR mensajes. Nadie del público puede leer los mensajes de contacto.
alter table public.companies enable row level security;
alter table public.contact_messages enable row level security;

drop policy if exists "Publico ve empresas activas" on public.companies;
create policy "Publico ve empresas activas" on public.companies
  for select to anon, authenticated using (active = true);

drop policy if exists "Publico envia mensajes" on public.contact_messages;
create policy "Publico envia mensajes" on public.contact_messages
  for insert to anon, authenticated
  with check (char_length(name) <= 120 and char_length(email) <= 200
              and char_length(subject) <= 200 and char_length(message) <= 3000);

-- Datos de ejemplo (bórralos y reemplázalos por las empresas reales).
insert into public.companies (name, category, city) values
  ('Agroexportadora La Maná','Agro','La Maná'),
  ('Cacao del Valle','Agro','La Maná'),
  ('Ferretería Central','Comercio','La Maná'),
  ('Supermercado Cotopaxi','Comercio','La Maná'),
  ('Hotel Río Quindigua','Servicios','La Maná'),
  ('Clínica Santa Marta','Servicios','La Maná'),
  ('Transportes Subtropical','Transporte','La Maná'),
  ('Constructora 19 de Mayo','Construcción','La Maná');
