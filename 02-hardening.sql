-- Rode DEPOIS do schema.sql. Defesa extra: o papel "anon" (visitante) perde qualquer acesso direto às tabelas.
revoke all on table public.bookings, public.blocked_dates, public.admins from anon;
-- Conferência (deve mostrar rowsecurity = true nas 3 tabelas):
select tablename, rowsecurity from pg_tables where schemaname='public' order by 1;
-- Conferência das políticas (todas devem usar is_admin() ou auth.uid()):
select tablename, policyname, cmd, qual from pg_policies where schemaname='public' order by 1;
