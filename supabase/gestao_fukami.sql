-- ════════════════════════════════════════════════════════════════
-- EletroGo · Painel de gestão (gestao.html)
-- Permite que administradores leiam as recargas de todos os clientes.
-- Rode no SQL Editor do Supabase. Sem isso, o RLS só deixa cada
-- usuário ver as próprias recargas e a sincronização volta vazia.
-- ════════════════════════════════════════════════════════════════

create table if not exists public.admins (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admins enable row level security;

-- Cada admin só enxerga a própria linha (evita listar admins).
drop policy if exists "admins_self_read" on public.admins;
create policy "admins_self_read" on public.admins
  for select using (user_id = auth.uid());

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

-- Leitura de todas as recargas para administradores.
drop policy if exists "charging_sessions_admin_read" on public.charging_sessions;
create policy "charging_sessions_admin_read" on public.charging_sessions
  for select using (public.is_admin());

-- Para liberar um usuário como admin (troque o e-mail):
-- insert into public.admins (user_id)
--   select id from auth.users where email = 'SEU_EMAIL_ADMIN';
