-- Cole no Supabase: SQL Editor > New query > Run
create table avaliacoes(id uuid primary key default gen_random_uuid(),user_id uuid not null default auth.uid() references auth.users on delete cascade,
 nome text not null check(char_length(nome) between 1 and 60),nota int not null check(nota between 1 and 5),
 texto text not null check(char_length(texto) between 3 and 600),aprovada boolean not null default false,criado_em timestamptz not null default now());
create table pedidos(id uuid primary key default gen_random_uuid(),user_id uuid not null default auth.uid() references auth.users on delete cascade,
 itens jsonb not null,subtotal numeric(10,2) not null,desconto numeric(10,2) not null default 0,total numeric(10,2) not null,cupom text,pagamento text not null,
 cliente jsonb not null,endereco jsonb not null,observacao text,status text not null default 'novo',criado_em timestamptz not null default now());
create table mensagens(id uuid primary key default gen_random_uuid(),nome text not null,email text not null,telefone text,assunto text,mensagem text not null,criado_em timestamptz not null default now());
create table cupons(codigo text primary key,percentual int not null check(percentual between 1 and 100),ativo boolean not null default true);
alter table avaliacoes enable row level security;alter table pedidos enable row level security;alter table mensagens enable row level security;alter table cupons enable row level security;
create policy "ver aprovadas" on avaliacoes for select using(aprovada);
create policy "logado avalia" on avaliacoes for insert to authenticated with check(user_id=auth.uid() and aprovada=false);
create policy "ver meus pedidos" on pedidos for select to authenticated using(user_id=auth.uid());
create policy "logado pede" on pedidos for insert to authenticated with check(user_id=auth.uid() and status='novo');
create policy "enviar mensagem" on mensagens for insert to anon,authenticated with check(true);
create policy "ver cupons" on cupons for select to authenticated using(ativo);
insert into cupons values('ARPLUS10',10);
-- Aprovar avaliação: Table Editor > avaliacoes > marque "aprovada".