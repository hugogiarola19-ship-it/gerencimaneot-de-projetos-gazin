# Gerenciamento de Projetos Complementares — Gazin

Sistema web para acompanhar os projetos complementares das unidades Gazin, seguindo o fluxo de trabalho:

Cada obra pode ter 7 disciplinas, na ordem: **Arquitetônico → Fachada → Layout → Climatização → Prevenção de incêndio → Elétrico → Comunicação visual**. No cadastro da obra, marque em **Projetos inclusos nesta obra** quais delas a obra terá; só as marcadas aparecem nas abas. Cada obra também tem o **engenheiro responsável** (Juliano, Mateus ou Joel; lista editável em **Dados**).

**Geral**: as complementares (climatização, prevenção e elétrico) começam quando o layout é recebido, com as informações importantes: área total, área de venda e cidade/UF. Quando a obra inclui o projeto de Layout, as complementares ficam em "Aguardando layout" até ele ser entregue (a data de entrega vira a data de layout recebido). Quando o Layout não faz parte da obra, as complementares já começam liberadas.

Arquitetônico, Fachada, Layout e Comunicação visual têm um passo a passo inicial genérico (terminando em gerar PDF e enviar no grupo e no Drive), que pode ser ajustado em `app.js`.

1. **Climatização**
   - quantidade de ar calculada **automaticamente**: área de venda ÷ (57000/700), com duas casas decimais. As máquinas são sugeridas pela parte decimal: até 0,29 mantém as de 57.000 BTU (5,2 → 5 × 57.000); de 0,30 a 0,70 acrescenta uma de 36.000 BTU (5,5 → 5 × 57.000 + 1 × 36.000); acima de 0,70 arredonda para mais (5,8 → 6 × 57.000). As quantidades podem ser alteradas em cada projeto;
   - distribuição dos equipamentos (avanço, painel de TVs) → cotar centro e ponto de dreno → gerar PDF → enviar no grupo e no Drive.
2. **Prevenção**
   - tipo de projeto definido **automaticamente** pela área total e pelo estado, para a ocupação C-1 do Corpo de Bombeiros: acima do limite da UF é *completo (com hidrante)*, até o limite é *simplificado*. Os limites por estado ficam em **Dados** (estados da Gazin: AC, AM, PA, RO, MT, GO, TO, MS, MG e RS; padrão 750 m², ajuste conforme a norma do Corpo de Bombeiros de cada estado). Também é possível definir manualmente em cada projeto;
   - placas de sinalização → iluminação de emergência → extintores → (hidrantes, se completo) → gerar PDF → enviar no grupo e no Drive.
3. **Elétrico**
   - quadro de circuitos gerado **automaticamente** a partir da tabela padrão, com o número de circuitos de ar igual ao de equipamentos da climatização (pode ser alterado). A tabela pode ser copiada para o Excel/AutoCAD ou baixada em .csv, e o padrão é editável em **Dados**;
   - distribuição de lâmpadas, tomadas e pontos de ar → detalhes (caixa, legendas de condutos, fios e peças, quadro de cargas, quadro de demanda, diagrama unifilar) → cotar os pontos → gerar PDF → enviar no grupo e no Drive.

Feito em HTML, CSS e JavaScript puro, sem build e sem dependências (só a fonte Inter do Google Fonts).

## Funcionalidades

| Aba | O que faz |
|---|---|
| **Painel** | Projetos ativos, aguardando layout, disciplinas em aberto, atrasadas, vencendo em 7 dias e entregues nos últimos 30 dias; progresso por disciplina; próximos prazos |
| **Projetos** | Tabela de todas as lojas com etapa, passos concluídos e prazo de cada disciplina; busca e filtros por status, disciplina, UF e atraso |
| **Quadro** | Kanban por etapa (um cartão por projeto × disciplina); arraste os cartões para mudar a etapa |
| **Prazos** | Agenda agrupada em: atrasados, esta semana, próximos 30 dias, mais adiante, sem prazo |
| **Dados** | Backup (.json), planilha (.csv), limites de área por estado, tabela de circuitos padrão, lista de responsáveis |

Cada projeto tem os dados do layout, o link da pasta no Drive, e para cada disciplina: etapa, responsável, prazo, nº da revisão, valor, notas e o **passo a passo** com checkbox. Há também um **histórico** automático (layout recebido, mudanças de etapa, envio do PDF) e registros manuais.

### Etapas (avançam sozinhas conforme o passo a passo)

1. **Aguardando layout**: enquanto não há data de recebimento do layout
2. **A fazer**: layout recebido
3. **Em andamento**: ao marcar o primeiro passo
4. **Revisão / ajustes**: manual, quando a Gazin pede alterações (ao arrastar no quadro, soma uma revisão)
5. **Entregue**: ao marcar todos os passos (registra a data de entrega)

Passos, etapas e fórmulas ficam no topo de `app.js`.

## Cronômetro e relatório semanal

- Cada disciplina de cada obra tem um **cronômetro** (Iniciar / Pausar), que **nunca é zerado**: ele acumula o tempo de todas as versões. Ao iniciar um cronômetro, o que estava rodando é pausado. O cronômetro rodando aparece no topo do sistema, e o tempo é salvo na hora, mesmo sem clicar em Salvar. Tempo esquecido pode ser somado em **Lançar tempo**.
- A aba **Relatório** monta a apresentação semanal de indicadores da equipe no mesmo formato usado com o gerente: capa, itens avaliados, um slide por disciplina (filiais, versões, m² de área de venda, minutos de todas as versões, minutos por m² e taxa de assertividade = 1 ÷ versões), média geral e encerramento. Entram as disciplinas com pelo menos 1 minuto de cronômetro na semana ou entregues nela; cada linha pode ser desmarcada. O botão **Gerar apresentação (.pptx)** baixa o arquivo.
- Versões = revisão + 1 (o campo "Revisão nº" de cada disciplina; ao arrastar um cartão para "Revisão / ajustes" ele soma uma revisão).
- A apresentação é gerada no navegador com a biblioteca PptxGenJS (MIT), guardada em `assets/vendor/`. Na página publicada no claude.ai os arquivos (.pptx, .csv, .json) são entregues pelo recurso de downloads da página, com uma confirmação antes de salvar.

## Banco de dados compartilhado (Supabase)

Com o Supabase configurado, as obras, os cronômetros e as listas ficam num banco online: toda a equipe vê os mesmos dados, em qualquer computador, e as telas abertas se atualizam sozinhas quando alguém salva. Cada pessoa entra com e-mail e senha.

1. Crie um projeto em https://supabase.com (plano gratuito).
2. Em **SQL Editor → New query**, cole o conteúdo de `supabase/schema.sql` e clique em **Run**. Isso cria as tabelas `projetos` e `configuracoes`, libera o acesso só para quem tem login e liga a atualização em tempo real.
3. Em **Authentication → Sign In / Providers**, desligue **Allow new users to sign up** (só o administrador cria contas).
4. Em **Authentication → Users → Add user → Create new user**, cadastre o e-mail e a senha de cada pessoa da equipe, com **Auto Confirm User** marcado.
5. Em **Project Settings → API** (ou **API Keys**), copie o **Project URL** e a chave pública (**anon public** / **publishable**) para `supabase-config.js`. Nunca use a chave `service_role` / `secret` no site.

Sem os dados em `supabase-config.js`, o sistema funciona como antes, só no navegador. Obras cadastradas antes nesse modo podem ser levadas para o banco em **Dados → Enviar dados deste navegador para o banco**.

Cada pessoa tem o próprio cronômetro: duas pessoas podem cronometrar a mesma disciplina ao mesmo tempo, e cada sessão guarda quem trabalhou.

## Instalar como aplicativo

O sistema é um aplicativo instalável (PWA), com ícone próprio e janela sem a barra do navegador:
- **Android (Chrome):** menu ⋮ → **Instalar app** (ou botão "⬇ Instalar app" no sistema);
- **iPhone (Safari):** Compartilhar → **Adicionar à Tela de Início**;
- **Computador (Chrome/Edge):** ícone de instalar na barra de endereço.

Os arquivos ficam guardados no aparelho (`sw.js`), então o app abre rápido e sempre busca a versão mais nova quando há internet. Os dados continuam no banco.

## Onde ficam os dados

Os dados ficam salvos no **navegador** (localStorage) do computador onde o sistema é usado. Ou seja:

- outro computador ou navegador não vê os mesmos dados; use **Dados → Exportar backup** e **Importar backup** para levar de um para outro;
- limpar os dados do navegador apaga os projetos, então exporte backups com frequência.

No primeiro acesso o sistema carrega alguns projetos de exemplo; apague-os em **Dados → Apagar todos os projetos** (as configurações são mantidas).

## Estrutura

```
├── index.html   # estrutura das telas
├── styles.css   # visual
├── manifest.webmanifest, sw.js  # aplicativo instalável (ícones em assets/icones)
├── supabase-config.js  # endereço e chave pública do Supabase (em branco = só no navegador)
├── supabase/schema.sql  # tabelas do banco
├── cidades.js   # municípios (IBGE) dos estados de atuação, para o campo Cidade
├── app.js       # lógica, fluxo de cada disciplina, cálculos e persistência
├── assets/      # logo Gazin Expansão e biblioteca PptxGenJS (vendor/)
├── PROMPT_SISTEMA.md  # descrição completa do sistema para recriá-lo com outra IA
└── README.md
```

## Publicar no GitHub Pages

1. No repositório, acesse **Settings → Pages**.
2. Em **Build and deployment**, escolha **Deploy from a branch**, a branch desejada e a pasta `/ (root)`.
3. Salve. O sistema ficará em `https://<usuario>.github.io/gerencimaneot-de-projetos-gazin/`.

Para usar localmente, basta abrir o `index.html` no navegador.
