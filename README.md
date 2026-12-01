# Ótica Estações MZ — Loja online + Painel Neuro Vision

| Arquivo | O que é |
|---|---|
| `index.html` | Loja online (catálogo, carrinho, Pix, pedidos) |
| `painel.html` | Painel interno da ótica (clientes, produtos, vendas/OS, pedidos do site) |
| `supabase/1-instalar-banco.sql` | Cria tabelas, função de pedido e regras de segurança (rodar 1 vez) |
| `supabase/2-cargos-funcionarios.sql` | Define o cargo de cada funcionário do painel |

Os dois usam o mesmo banco no **Supabase**: o que o painel cadastra aparece na loja, e os pedidos da loja aparecem no painel.

## Publicar no GitHub Pages
1. No repositório: **Settings → Pages**.
2. Em *Source*, escolha **Deploy from a branch**, branch **main**, pasta **/ (root)** → *Save*.
3. Em 1–2 minutos o site fica em `https://abneralvesf-cell.github.io/Otica-MZ/`
   e o painel em `https://abneralvesf-cell.github.io/Otica-MZ/painel.html`.

## Antes de divulgar a loja
No `index.html`, bloco `CONFIG` (perto do início do `<script>`):
- `WHATSAPP` — número real da loja (ex.: `5511987654321`)
- `PIX_CHAVE` — chave Pix da loja (sem ela não aparece o QR Code)
- `PIX_NOME` / `PIX_CIDADE` — nome e cidade do recebedor, sem acento

E no rodapé, troque “Endereço da loja aqui, Cidade/UF”.

## Segurança do painel
- O login é conferido **só no Supabase**. Não há senha escrita no código.
- No SQL Editor do Supabase, rode `supabase/1-instalar-banco.sql`.
- Crie os usuários em *Authentication → Users* (marque *Auto Confirm User*), **desligue o cadastro aberto** (*Allow new users to sign up*) e rode `supabase/2-cargos-funcionarios.sql`.
- Quem não tiver cargo não entra no painel.
- A chave `anon` que aparece no código é pública por natureza; quem protege os dados são as regras (RLS) do banco. Nunca coloque a chave `service_role` em nenhum arquivo.

## Limitações conhecidas
- Clientes, vendas/OS, funcionários e fornecedores ficam salvos **no navegador** do computador do painel (localStorage). Limpar o navegador ou trocar de computador perde esses dados. O próximo passo é levá-los para tabelas no Supabase.
- Pedidos do site não dão baixa automática no estoque; a equipe ajusta no painel ao confirmar o pedido.
