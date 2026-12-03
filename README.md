# FACILITA — A vida fica mais fácil

Portal/PWA para descoberta de serviços, pedidos, projectos educativos, oportunidades e iniciativas comunitárias.

## Implementado neste repositório

- Interface responsiva para telemóvel e computador.
- Pesquisa por texto, categoria e localidade.
- Publicação de serviços com validação.
- Registo de pedidos de serviço.
- Favoritos e painel local.
- Exportação de dados locais em JSON.
- Modo de demonstração para testar a interface (não é autenticação real).
- Manifesto PWA e service worker para cache da interface.
- Esquema inicial de base de dados em `supabase/schema.sql`.

**Limite actual:** os dados de demonstração ficam apenas no armazenamento local do navegador. Não são sincronizados entre dispositivos nem partilhados com outros utilizadores.

## Directório do ecossistema

A página `projectos.html` apresenta os projectos identificados, com pesquisa por nome/tema e filtro por área. As ligações externas só são mostradas quando existe um repositório público localizado; iniciativas sem ligação técnica confirmada são identificadas como tal, sem botões fictícios. O directório preserva a autonomia dos projectos e exclui o DMEM Digital.

## Executar

1. Clone/descarregue o repositório.
2. Sirva os ficheiros por HTTPS ou localhost (por exemplo, Live Server).
3. Abra `index.html`.
4. Teste publicações, pedidos e favoritos no mesmo navegador.
5. Abra `projectos.html` ou seleccione **Ecossistema** na navegação para pesquisar o directório de projectos.

## Activar Supabase

1. Crie um projecto Supabase.
2. Execute `supabase/schema.sql` no SQL Editor.
3. Configure Auth providers (Google/Facebook) e um fornecedor SMS para telefone.
4. Configure URLs de callback e domínios autorizados.
5. Crie Edge Functions para operações privilegiadas, IA, notificações e webhooks.
6. Guarde chaves privadas apenas nos Secrets do servidor/Supabase. Nunca inclua service-role key, tokens Meta ou chaves de IA no HTML.
7. Ligue o frontend ao projecto e teste RLS com utilizadores diferentes.

O frontend ainda não está ligado ao Supabase. Não existe login online activo.

## Integrações externas ainda pendentes

- **Google/Facebook/telefone:** OAuth, callbacks, credenciais e fornecedor SMS.
- **Instagram/Messenger:** aplicação Meta, contas elegíveis, permissões, webhooks, tokens protegidos e eventual aprovação. Não permite acesso indiscriminado a mensagens pessoais.
- **IA:** Edge Function, chave privada, limites de utilização e controlos de privacidade.
- **Pagamentos:** fornecedor disponível no país, validação legal e webhooks assinados.
- **Notificações:** e-mail/SMS/push e respectivos fornecedores.
- **Administração/moderação:** papéis privilegiados geridos no servidor, auditoria e denúncias.

## Projectos do ecossistema

Os projectos mantêm os repositórios originais; este portal não os substitui nem copia o código.

- [Menongue Educa](https://github.com/leonardonumatchipepes-droid/menongueeduca)
- [Math Fácil](https://github.com/leonardonumatchipepes-droid/Mathfacil)
- [Finança Inteligente](https://github.com/leonardonumatchipepes-droid/financa-inteligente)
- [Tuye Angola Oficial](https://github.com/leonardonumatchipepes-droid/Tuye-Angola-Oficial)
- [Ngolakassupe](https://github.com/leonardonumatchipepes-droid/Ngolakassupe)

VUNONGUE IA, Educa4Everyone, MWANA IA, KUMONA SAPI e Projecto Vida Digna estão identificados no portal, mas a ligação técnica aos sistemas próprios ainda depende de auditoria e dos endpoints/artefactos correspondentes. DMEM Digital está excluído conforme a decisão do proprietário.

## Segurança antes de produção

- Testar RLS com contas distintas e rever todas as políticas.
- Acrescentar verificação de prestadores e moderação administrativa.
- Rever políticas de propostas, organizações e conversas.
- Implementar privacidade, consentimento, retenção e eliminação de dados.
- Implementar rate limiting, anti-abuso e logs.
- Nunca guardar palavras-passe em localStorage.
- Testar acessibilidade, navegadores móveis, desempenho e recuperação de falhas.

## Estado actual

Esta é uma primeira implementação funcional de frontend local e uma base inicial de backend. **Ainda não é uma plataforma multiutilizador pronta para produção.** Autenticação online, IA, pagamentos, Meta Inbox e sincronização entre utilizadores ainda não estão activos.
