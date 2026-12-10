-- Gestão de Projetos Gazin Expansão: tabelas do banco de dados.
-- Cole este script inteiro no Supabase em "SQL Editor" → "New query" e clique em "Run".
-- Pode ser executado mais de uma vez sem problema.

-- Obras: cada linha é uma obra, com todas as disciplinas, cronômetros e histórico no campo "dados".
create table if not exists public.projetos (
  id             text primary key,
  dados          jsonb not null,
  atualizado_em  timestamptz not null default now(),
  atualizado_por text
);

-- Listas e configurações compartilhadas: equipe, engenheiros, limites de hidrante e tabela de circuitos.
create table if not exists public.configuracoes (
  chave          text primary key,
  valor          jsonb not null,
  atualizado_em  timestamptz not null default now()
);

-- Só quem entrou com login (usuários criados em Authentication → Users) lê e altera os dados.
alter table public.projetos      enable row level security;
alter table public.configuracoes enable row level security;

drop policy if exists "Equipe lê projetos"     on public.projetos;
drop policy if exists "Equipe cria projetos"   on public.projetos;
drop policy if exists "Equipe altera projetos" on public.projetos;
drop policy if exists "Equipe exclui projetos" on public.projetos;
create policy "Equipe lê projetos"     on public.projetos for select to authenticated using (true);
create policy "Equipe cria projetos"   on public.projetos for insert to authenticated with check (true);
create policy "Equipe altera projetos" on public.projetos for update to authenticated using (true) with check (true);
create policy "Equipe exclui projetos" on public.projetos for delete to authenticated using (true);

drop policy if exists "Equipe lê configurações"     on public.configuracoes;
drop policy if exists "Equipe grava configurações"  on public.configuracoes;
drop policy if exists "Equipe altera configurações" on public.configuracoes;
create policy "Equipe lê configurações"     on public.configuracoes for select to authenticated using (true);
create policy "Equipe grava configurações"  on public.configuracoes for insert to authenticated with check (true);
create policy "Equipe altera configurações" on public.configuracoes for update to authenticated using (true) with check (true);

grant select, insert, update, delete on public.projetos      to authenticated;
grant select, insert, update         on public.configuracoes to authenticated;
revoke all on public.projetos, public.configuracoes from anon;

-- Atualização em tempo real: quando alguém salva, as telas abertas da equipe se atualizam.
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'projetos') then
    alter publication supabase_realtime add table public.projetos;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'configuracoes') then
    alter publication supabase_realtime add table public.configuracoes;
  end if;
end $$;
