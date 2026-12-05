# Agendamento da Casa
Arquivos: index.html (site + painel em /#admin), build.js/vercel.json (publicação na Vercel),
supabase/schema.sql + 02-hardening.sql (banco e RLS), supabase/functions/notify (notificações).
Ordem: 1) Supabase (schema, hardening, conta admin) → 2) função notify + webhook → 3) GitHub (repositório privado)
→ 4) Vercel (variáveis SUPABASE_URL e SUPABASE_ANON_KEY) → 5) Supabase Auth > URL Configuration com o link da Vercel.
Nunca publique chaves service_role/secret. Para testar localmente, copie config.example.js para config.js (ignorado pelo Git).
