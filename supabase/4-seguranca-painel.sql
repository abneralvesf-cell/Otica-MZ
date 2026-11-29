-- =====================================================================
-- 4) SEGURANÇA DO PAINEL — rode no Supabase em: SQL Editor > New query
-- ---------------------------------------------------------------------
-- O que este arquivo faz:
--   1. Dá um CARGO a cada funcionário (guardado no "app_metadata",
--      que só o administrador do banco consegue alterar).
--   2. Cria regras RESTRITIVAS: mesmo logado, só quem tem cargo pode
--      alterar produtos ou ver/mudar pedidos. Regras restritivas se
--      SOMAM às que você já tem — elas só apertam, não liberam nada.
--
-- ANTES DE RODAR, no painel do Supabase:
--   • Authentication > Sign In / Providers > Email:
--     DESLIGUE "Allow new users to sign up".
--     (Senão qualquer pessoa cria uma conta usando a chave pública.)
--   • Authentication > Users > Add user: crie o login de cada
--     funcionário com o e-mail dele e uma senha forte.
-- =====================================================================

-- 1) CARGOS — troque os e-mails pelos reais. Rode uma linha por pessoa.
--    Cargos aceitos: ADMINISTRADOR, VENDEDOR, OPTOMETRISTA
update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"cargo":"ADMINISTRADOR"}'
 where email = 'admin@oticamuniz.com';
update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"cargo":"VENDEDOR"}'
 where email = 'vendas@oticamuniz.com';
update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"cargo":"OPTOMETRISTA"}'
 where email = 'opto@oticamuniz.com';

-- Conferir quem tem cargo:
-- select email, raw_app_meta_data ->> 'cargo' as cargo from auth.users order by email;

-- 2) Função que lê o cargo de quem está logado
create or replace function public.cargo_painel()
returns text language sql stable as $$
  select coalesce(auth.jwt() -> 'app_metadata' ->> 'cargo', '')
$$;

-- 3) PRODUTOS: só funcionários com cargo gravam.
--    Vendedor precisa gravar porque a venda dá baixa no estoque.
--    Excluir produto: só administrador.
drop policy if exists painel_produtos_inserir on public.produtos;
drop policy if exists painel_produtos_alterar on public.produtos;
drop policy if exists painel_produtos_excluir on public.produtos;

create policy painel_produtos_inserir on public.produtos as restrictive
  for insert to authenticated
  with check (public.cargo_painel() in ('ADMINISTRADOR', 'VENDEDOR'));

create policy painel_produtos_alterar on public.produtos as restrictive
  for update to authenticated
  using (public.cargo_painel() in ('ADMINISTRADOR', 'VENDEDOR'))
  with check (public.cargo_painel() in ('ADMINISTRADOR', 'VENDEDOR'));

create policy painel_produtos_excluir on public.produtos as restrictive
  for delete to authenticated
  using (public.cargo_painel() = 'ADMINISTRADOR');

-- 4) PEDIDOS DO SITE: só administrador e vendedor veem e mudam a situação
--    (os pedidos têm nome, telefone e endereço dos clientes).
--    Não afeta o site: o cliente grava o pedido pela função criar_pedido.
drop policy if exists painel_pedidos_ler on public.pedidos;
drop policy if exists painel_pedidos_alterar on public.pedidos;

create policy painel_pedidos_ler on public.pedidos as restrictive
  for select to authenticated
  using (public.cargo_painel() in ('ADMINISTRADOR', 'VENDEDOR'));

create policy painel_pedidos_alterar on public.pedidos as restrictive
  for update to authenticated
  using (public.cargo_painel() in ('ADMINISTRADOR', 'VENDEDOR'))
  with check (public.cargo_painel() in ('ADMINISTRADOR', 'VENDEDOR'));

-- IMPORTANTE: o cargo entra no login. Depois de rodar este arquivo,
-- quem já estava no painel precisa clicar em "Sair" e entrar de novo.
