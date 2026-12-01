-- =====================================================================
-- CARGOS DOS FUNCIONÁRIOS DO PAINEL
-- ---------------------------------------------------------------------
-- ANTES de rodar:
--   1. Authentication > Users > Add user > Create new user
--      (e-mail + senha forte + marque "Auto Confirm User")
--   2. Authentication > Sign In / Providers > Email:
--      DESLIGUE "Allow new users to sign up"
--
-- Troque os e-mails pelos reais e rode. Cargos aceitos:
--   ADMINISTRADOR, VENDEDOR, OPTOMETRISTA
-- Quem já estava no painel precisa clicar em "Sair" e entrar de novo.
-- =====================================================================

update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"cargo":"ADMINISTRADOR"}'
 where email = 'admin@oticamuniz.com';

-- update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"cargo":"VENDEDOR"}'
--  where email = 'vendas@oticamuniz.com';

-- update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"cargo":"OPTOMETRISTA"}'
--  where email = 'opto@oticamuniz.com';

-- Conferir quem tem cargo:
select email, raw_app_meta_data ->> 'cargo' as cargo, email_confirmed_at is not null as confirmado
  from auth.users order by email;
