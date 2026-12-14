-- Las políticas RLS filtran filas, pero hacen falta privilegios SQL de tabla
-- para que PostgREST pueda ejecutar las operaciones permitidas.

grant select on public.companies, public.categories, public.company_photos, public.site_content
  to anon, authenticated;
grant insert, update, delete on public.companies, public.categories, public.company_photos, public.site_content
  to authenticated;

grant insert on public.contact_messages, public.membership_applications to anon, authenticated;
grant select, update on public.contact_messages to authenticated;
grant select, update, delete on public.membership_applications to authenticated;

grant usage, select on all sequences in schema public to anon, authenticated;
