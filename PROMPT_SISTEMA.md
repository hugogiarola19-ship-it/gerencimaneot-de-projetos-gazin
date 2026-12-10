# Prompt: Sistema de Gestão de Projetos — Gazin Expansão

Este arquivo descreve o sistema completo para que outra IA consiga recriá-lo do zero.

## Como usar

1. Copie **todo o texto entre as linhas `INÍCIO DO PROMPT` e `FIM DO PROMPT`** e cole na IA.
2. Se a IA aceitar anexos, anexe também:
   - `assets/logo-gazin-expansao.png` (logo do topo);
   - `cidades.js` (lista de municípios do IBGE dos 10 estados);
   - opcional: a apresentação de exemplo `INDICADORES - EQUIPE PROJETO - NOVEMBRO SEMANA 03.pptx`.
3. Se a IA cortar a resposta ou disser que o pedido é grande demais, peça por partes (o próprio prompt já orienta isso no fim).
4. Use a seção **"Testes de aceite"** do final para conferir se a IA acertou.
5. O sistema funciona em dois modos: **sem banco** (dados só no navegador) e **com banco** (Supabase, compartilhado com login). Se a IA interna da Gazin não for usar o Supabase, peça para ela entregar só o modo sem banco (seções 1 a 11, 14 e 16) e ignorar as seções 12 e 13.

---

`=================== INÍCIO DO PROMPT ===================`

Você é um desenvolvedor web sênior. Crie um sistema web completo de **gestão de projetos de engenharia** para o departamento **Gazin Expansão** (rede de lojas Gazin). A equipe faz os projetos de cada obra (loja nova, reforma etc.): arquitetônico, fachada, layout, climatização, prevenção de incêndio, elétrico e comunicação visual. O sistema acompanha cada obra e cada disciplina, faz cálculos automáticos de engenharia, cronometra o tempo gasto por pessoa, gera o relatório semanal em PowerPoint para o gerente, guarda tudo num banco de dados compartilhado com login e pode ser instalado como aplicativo.

Siga **exatamente** as regras, fórmulas, textos e tabelas abaixo. Onde algo não estiver especificado, escolha a solução mais simples e diga o que escolheu. Toda a interface em **português do Brasil**.

## 1. Tecnologia e restrições

- Site estático: **HTML, CSS e JavaScript puro**, sem framework, sem build, sem servidor próprio. Arquivos: `index.html`, `styles.css`, `app.js`, `cidades.js`, `supabase-config.js`, `manifest.webmanifest`, `sw.js`, a pasta `supabase/` (script do banco) e `assets/` (logo, ícones e bibliotecas).
- Precisa funcionar abrindo o `index.html` direto no navegador e também publicado no GitHub Pages.
- Bibliotecas externas, baixadas e guardadas em `assets/vendor/` (não dependa de CDN):
  - **PptxGenJS 3.12.0** (MIT) — gera o .pptx;
  - **@supabase/supabase-js 2.x** (MIT), build UMD que expõe `window.supabase` — banco de dados.
  - Fonte Inter do Google Fonts, com fallback `system-ui, sans-serif`.
- **Dois modos de persistência:**
  - **Sem banco** (arquivo `supabase-config.js` com os campos em branco): tudo no **localStorage** (chave `gazin-complementares-v2`), num único objeto JSON, lido e gravado com try/catch. É como o sistema abre fora da rede ou sem Supabase.
  - **Com banco** (endereço e chave preenchidos): login por e-mail e dados no Supabase (seção 12).
- Nunca use `alert()`, `confirm()` ou `prompt()`: confirmações são um diálogo da própria página (`<dialog>` com botões "Cancelar" e o verbo da ação, ex.: "Excluir").
- Avisos curtos aparecem num "toast" no rodapé por ~2,5 s (ex.: "Projeto salvo.").
- Responsivo: funciona em celular (≈390 px) sem rolagem horizontal da página; tabelas largas rolam dentro do próprio quadro.
- Todo texto vindo do usuário é escapado antes de entrar no HTML.

## 2. Identidade visual

- Cores (variáveis CSS):
  - azul da marca `#0e109c` (topo, botões ativos), azul escuro `#08096a`, amarelo `#ffc20e` (botão principal "+ Novo projeto", texto azul escuro);
  - fundo `#f3f5f9`, cartões `#ffffff`, texto `#1d2433`, texto secundário `#667085`, bordas `#e2e6ee`;
  - ok `#12925a`, alerta `#d97706`, erro `#d92d20`.
- Cor de cada disciplina: Arquitetônico `#7c5cbf`, Fachada `#8b6a45`, Layout `#c8467f`, Climatização `#0e8fc7`, Prevenção de incêndio `#d92d20`, Elétrico `#e8a200`, Comunicação visual `#14a39a`.
- Topo fixo azul: logo "Gazin Expansão" à esquerda (imagem com fundo transparente, 40 px de altura; 32 px no celular), separador fino, título **"Gestão de Projetos"**, abas, indicador do cronômetro (quando houver um rodando), botão "⬇ Instalar app" (quando o navegador permitir), o usuário logado com indicador "● Salvo" e botão "Sair" (no modo com banco) e o botão amarelo **"+ Novo projeto"** à direita.
- Abas: **Painel, Projetos, Quadro, Prazos, Relatório, Dados**.
- Cartões brancos com borda e sombra leve, cantos de 10 px. Título da aba do navegador: "Gestão de Projetos Gazin".

## 3. Listas fixas

- **Estados de atuação** (únicos disponíveis no campo UF): AC Acre, AM Amazonas, PA Pará, RO Rondônia, MT Mato Grosso, GO Goiás, TO Tocantins, MS Mato Grosso do Sul, MG Minas Gerais, RS Rio Grande do Sul.
- **Cidades**: municípios oficiais do IBGE desses 10 estados, num arquivo `cidades.js` com `const CIDADES = { AC: [...], AM: [...], ... }`, em ordem alfabética. Quantidades oficiais: AC 22, AM 62, PA 144, RO 52, MT 142, GO 246, TO 139, MS 79, MG 853, RS 497. (Se eu anexar o `cidades.js`, use o anexo.)
- **Tipos de obra**: Loja nova, Reforma de loja, Ampliação, Troca de prédio, Centro de distribuição, Escritório / administrativo, Outro.
- **Status da obra**: Ativo, Pausado, Concluído, Cancelado.
- **Responsáveis pelos projetos (equipe)**: Hugo, Gustavo, Ariane, Thais (lista editável na aba Dados).
- **Engenheiros responsáveis pelas obras**: Juliano, Mateus, Joel (lista editável na aba Dados).

## 4. Disciplinas (ordem fixa) e passo a passo

Cada obra pode ter estas 7 disciplinas, sempre nesta ordem. Cada uma tem uma **sigla**, uma cor e um **passo a passo** (checklist). Todas terminam com os passos "Gerar PDF" e "Enviar no grupo e no Drive".

1. **Arquitetônico** (ARQ): Levantamento / informações do terreno ou imóvel → Estudo preliminar → Projeto executivo (plantas, cortes e elevações) → Gerar PDF → Enviar no grupo e no Drive.
2. **Fachada** (FAC): Proposta da fachada → Detalhamento e medidas → Gerar PDF → Enviar no grupo e no Drive.
3. **Layout** (LAY): Distribuição dos setores, expositores e mobiliário → Conferir área total e área de venda → Gerar PDF → Enviar no grupo e no Drive.
4. **Climatização** (CLI) — *depende do layout*: Calcular quantidade de ar (área de venda ÷ 57000/700) e definir as máquinas de 57.000 / 36.000 BTU → Distribuir equipamentos no prédio (avanço, painel de TVs) → Cotar centro e ponto de dreno → Gerar PDF → Enviar no grupo e no Drive.
5. **Prevenção de incêndio** (PCI) — *depende do layout*: Verificar norma do estado para ocupação C-1 (completo ou simplificado) → Posicionar placas de sinalização → Posicionar iluminação de emergência → Posicionar extintores → **Hidrantes e reserva técnica** (este passo só aparece quando o projeto é "completo") → Gerar PDF → Enviar no grupo e no Drive.
6. **Elétrico** (ELE) — *depende do layout*: Distribuir lâmpadas, tomadas, pontos de ar e demais pontos (tabela de circuitos) → Detalhe: caixa → Detalhe: legenda de condutos → Detalhe: legenda de fios → Detalhe: legenda de peças → Detalhe: quadro de cargas → Detalhe: quadro de demanda → Detalhe: diagrama unifilar → Cotar todos os pontos elétricos → Gerar PDF → Enviar no grupo e no Drive.
7. **Comunicação visual** (CV): Definir peças (letreiro, totem, adesivos, sinalização interna) → Detalhamento e medidas → Gerar PDF → Enviar no grupo e no Drive.

Deixe a configuração das disciplinas (nome, sigla, cor, `dependeLayout`, passos) num objeto no topo do `app.js`, fácil de editar.

## 5. Etapas de cada disciplina

Cinco etapas, com cor: **Aguardando layout** (`#98a2b3`), **A fazer** (`#7a8cff`), **Em andamento** (`#0a4a9c`), **Revisão / ajustes** (`#d97706`), **Entregue** (`#12925a`).

Regras automáticas, aplicadas ao salvar a obra (e ao mover cartões):
- **Liberação pelo layout**: só Climatização, Prevenção e Elétrico esperam o layout. Elas ficam em "Aguardando layout" enquanto a obra **inclui** a disciplina Layout e ela ainda **não foi entregue**. Se a obra não inclui Layout, elas já começam liberadas.
- Disciplina liberada que está em "Aguardando layout" passa para "A fazer".
- Ao marcar o primeiro passo, se estiver em "Aguardando layout" ou "A fazer", passa para "Em andamento".
- Ao marcar todos os passos visíveis, se estiver antes de "Revisão / ajustes", passa para "Entregue".
- Ao chegar em "Entregue", grava a data de entrega (`entregueEm` = hoje); saindo de "Entregue", apaga a data.
- Quando a disciplina Layout é entregue, a obra grava a data de "layout recebido" (= data de entrega do Layout), registra no histórico "Layout entregue: complementares liberadas (dd/mm/aaaa)" e reaplica as regras (as complementares vão para "A fazer").
- A etapa também pode ser escolhida à mão no formulário. As regras automáticas só fazem a etapa avançar, nunca voltar (exceto a volta para "Aguardando layout" quando o layout ainda não saiu).
- **Revisão nº** (número, começa em 0): ao arrastar um cartão para "Revisão / ajustes" no quadro, soma 1. **Versões = revisão + 1**.
- **Atrasada** = disciplina em aberto (incluída, não entregue, obra Ativa ou Pausada) com prazo anterior a hoje.
- **Progresso (%)** = passos visíveis marcados ÷ total de passos visíveis; 100% se Entregue.

## 6. Modelo de dados

```js
state = {
  versao: 2,
  equipe: ['Hugo', 'Gustavo', 'Ariane', 'Thais'],
  engenheiros: ['Juliano', 'Mateus', 'Joel'],
  config: { limites: { /* UF: m² */ }, circuitos: '/* tabela padrão em texto */' },
  projetos: [{
    id, codigo, nome, tipo, cidade, uf, areaTotal, areaVenda, prazoFinal, status, engenheiro, drive, obs,
    layout /* data em que o layout saiu (preenchida pela regra acima) */, criadoEm,
    _rev /* id da última versão enviada ao banco, para ignorar o próprio eco do tempo real */,
    historico: [{ data: 'aaaa-mm-ddThh:mm', texto }],
    disciplinas: {
      arquitetonico: {
        ativa, etapa /* 0..4 */, prazo, responsavel, valor, revisao, feitos: ['id-do-passo', ...], notas, entregueEm,
        equipamentos /* máquinas 57k, só climatização */, equipamentos36 /* só climatização */,
        classificacao /* 'auto' | 'completo' | 'simplificado', só prevenção */, circuitosAr /* só elétrico */,
        tempo: {
          sessoes: [{ ini: ISO, fim: ISO, por?: 'email', manual?: true }],
          ativos: { 'email-de-quem-esta-rodando': ISO-do-inicio, ... }  // um cronômetro por pessoa
        }
      },
      fachada: {...}, layout: {...}, climatizacao: {...}, prevencao: {...}, eletrico: {...}, comunicacao: {...}
    }
  }]
}
```

Ao carregar, normalize dados antigos ou incompletos (campos faltando recebem o padrão). Se um `tempo` antigo tiver `rodando` (formato antigo, um só cronômetro), converta para `ativos` sob o e-mail de quem está usando (ou "local" sem banco). O histórico registra automaticamente: projeto cadastrado, mudança de etapa ("Climatização: etapa alterada para “Em andamento”"), disciplina incluída/removida, PDF enviado no grupo e no Drive (quando o passo "envio" é marcado), mudança de status e tempo lançado no cronômetro.

## 7. Cadastro da obra (janela "Novo projeto" / editar)

Janela grande (`<dialog>`), com rolagem interna, cabeçalho com o título (código · nome) e botão "Abrir pasta no Drive ↗" (só aparece com um link https válido), e rodapé com **Excluir** (só ao editar, com confirmação), **Cancelar** e **Salvar** (amarelo).

**Seção "Dados da obra"** (grade de 4 colunas; 2 no celular):
- Código (ex.: "FL 305"), Loja / unidade (obrigatório), Tipo;
- **UF** (só os 10 estados, exibidos como "MS – Mato Grosso do Sul") e **Cidade** — a cidade sugere (datalist) apenas os municípios da UF escolhida, com placeholder "Escolha a UF primeiro" ou "Digite (79 cidades)". Ao trocar a UF, se a cidade digitada não for da nova UF, ela é apagada. O campo continua aceitando texto livre;
- Área total (m²), Área de venda (m²);
- Entrega final (data), Status, **Eng. responsável pela obra** (lista: Juliano, Mateus, Joel);
- **Projetos inclusos nesta obra**: 7 caixas de seleção, uma por disciplina, com a cor dela (todas marcadas num projeto novo). Só as disciplinas marcadas aparecem nas abas abaixo, na lista e no quadro. Se nenhuma estiver marcada, mostre "Marque acima os projetos inclusos nesta obra.";
- Pasta no Drive (link), Informações importantes (texto).

**Resumo automático** (3 cartões, atualizados enquanto se digita — ver seção 8): Climatização · quantidade de ar; Prevenção · ocupação C-1; Elétrico · quadro de circuitos.

**Abas das disciplinas** ("1. Arquitetônico", "2. Fachada"…, só as inclusas; quebram linha se não couberem). Cada aba tem:
- o **cronômetro** (seção 9);
- Etapa, Responsável (lista com a equipe), Prazo de entrega, Revisão nº, Valor (R$);
- campos extras: Climatização → "Máquinas 57.000 BTU" e "Máquinas 36.000 BTU" (em branco = valor sugerido, mostrado no placeholder como "auto: 6"); Prevenção → "Classificação" (Automática (área total × limite da UF) / Completo (com hidrante) / Simplificado (sem hidrante)); Elétrico → "Circuitos de ar" (em branco = total de máquinas da climatização);
- **Passo a passo**: lista numerada com caixas de seleção; passo marcado fica riscado;
- Elétrico: a **tabela do quadro de circuitos** gerada (seção 8.3), com botões "Copiar tabela" (texto separado por tabulação, para colar no Excel/AutoCAD) e "Baixar .csv";
- Notas.

**Histórico**: campo "Registrar ocorrência (reunião, revisão, pendência…)" + botão Adicionar (Enter também adiciona) e a lista, do mais novo para o mais antigo, com data e hora.

## 8. Cálculos automáticos

### 8.1 Climatização — quantidade de ar e máquinas

- **Quantidade de ar** = área de venda ÷ (57000 / 700), arredondada para **2 casas decimais**. Ex.: 514 m² → 6,31; 1.000 m² → 12,28.
- **Máquinas sugeridas**, pela parte decimal (em centésimos) da quantidade de ar:
  - até 0,29 → mantém só as de 57.000 BTU (inteiro). Ex.: 5,20 → 5 × 57.000;
  - de 0,30 a 0,70 → inteiro × 57.000 **+ 1 × 36.000**. Ex.: 5,30 → 5 × 57.000 + 1 × 36.000; 5,70 → idem;
  - acima de 0,70 → arredonda para cima. Ex.: 5,71 → 6 × 57.000;
  - caso especial: se o inteiro for 0 e a parte decimal for menor que 0,30 (ex.: 0,20), sugere 1 × 36.000.
- O cartão mostra: "6,31" e "514 m² ÷ (57000/700) → 6 × 57.000 + 1 × 36.000 BTU".
- Os campos de máquinas, se preenchidos, substituem a sugestão. **Total de máquinas** = 57k + 36k (usado no elétrico).

### 8.2 Prevenção — completo ou simplificado (ocupação C-1)

- Ocupação das lojas no Corpo de Bombeiros: **C-1**.
- Limite de área total por estado (m²): editável na aba Dados; padrão **750 m²** para todos, marcado como **"a confirmar"** até o usuário salvar um valor para o estado.
- Regra: área total **>** limite da UF → **Completo (com hidrante)**; área total ≤ limite → **Simplificado (sem hidrante)**. Sem área total ou UF → "Informe área total e UF". A escolha manual no campo "Classificação" vence a regra.
- Cartão: "Completo (com hidrante)" e "1.000 m² > 750 m² (limite MT, C-1) · limite a confirmar" (o aviso "limite a confirmar" em laranja, só se o estado não foi confirmado).
- O passo "Hidrantes e reserva técnica" só aparece (e só conta no progresso) quando o resultado é Completo.
- Na aba Dados, ao lado de cada estado, mostre o link da norma de referência:
  - AC: CBMAC – NT 22/2025 (hidrantes e mangotinhos) — https://www.cbmac.ac.gov.br/normas-tecnicas/
  - AM: CBMAM – Instruções técnicas (portal SISGAT) — https://sisgat.cbm.am.gov.br/
  - PA: CBMPA – IT 01 Parte I, Tabela 4C — https://www.bombeiros.pa.gov.br/wp-content/uploads/2019/01/IT-01-PARTE-I.pdf
  - RO: CBMRO – IT 01/2022 Anexo A, Tabela 6C — https://www.cbm.ro.gov.br/wp-content/uploads/2024/01/6.ANEXO_A_-_IT-01_PROCEDIMENTOS_ADMINISTRATIVOS.pdf
  - MT: CBMMT – NTCB 01/2026, Tabela 6C — https://www.bombeiros.mt.gov.br/documents/d/bombeiros/ntcb_0-1
  - GO: CBMGO – NT 01/2026, Anexo A — https://www.bombeiros.go.gov.br/wp-content/uploads/2026/05/NT-01_2026_-_Procedimentos_Administrativos.pdf
  - TO: CBMTO – NT 01 (Portaria 13/2022) — https://prevenir.bombeiros.to.gov.br/files/pdf/nt/nova/NT_01.pdf
  - MS: CBMMS – norma técnica de exigências (link não localizado)
  - MG: CBMMG – Decreto 47.998/2020, tabela do Grupo C — https://www.almg.gov.br/legislacao-mineira/texto/DEC/47998/2020/
  - RS: CBMRS – Decreto 51.803/2014 e RT 05, Tabela 6C — https://www.bombeiros.rs.gov.br/upload/arquivos/202001/17121500-dec-51803-14-ate-54942-19.pdf

### 8.3 Elétrico — quadro de circuitos

Tabela padrão (editável na aba Dados, uma linha por circuito no formato `Descrição; Esquema; Método; Tensão; Seção; Disjuntor`):

```
ILUM. VENDAS 01; F+F; B1; 220 V; 2,5; 10
ILUM. VENDAS 02; F+F; B1; 220 V; 4; 10
ILUM. EXTERNA; F+F+T; B1; 220 V; 2,5; 10
ILUM. SPOT; F+F+T; B1; 220 V; 2,5; 10
ILUM. EMERGÊNCIA; F+F+T; B1; 220 V; 2,5; 10
ILUM. B.W.C/COPA/DEP; F+F; B1; 220 V; 2,5; 10
AR 01; F+F+T; B1; 220 V; 6; 40
AR 02; F+F+T; B1; 220 V; 6; 40
AR 03; F+F+T; B1; 220 V; 6; 40
AR 04; F+F+T; B1; 220 V; 6; 40
AR 05; F+F+T; B1; 220 V; 6; 40
AR 06; F+F+T; B1; 220 V; 6; 40
AR 07; F+F+T; B1; 220 V; 10; 40
AR 08; F+F+T; B1; 220 V; 6; 20
MOTOR PORTA; F+F+T; B1; 220 V; 2,5; 16
CORTINA DE AR; F+F+T; B1; 220 V; 2,5; 10
NOBREAK; 2F+N+T; B1; 220/127 V; 6; 32
TUG CUIDADOS PESSOAIS; F+N+T; B1; 127 V; 2,5; 10
TUG ILHA DE TECNOLOGIA; F+F+T; B1; 220 V; 2,5; 10
TV 01; F+F+T; B1; 220 V; 2,5; 10
TV 02; F+F+T; B1; 220 V; 2,5; 10
TUG B.W.C; F+F+T; B1; 220 V; 4; 10
TUG COPA/BEBEDOURO; F+F+T; B1; 220 V; 4; 10
TUG ALARME/SOM; F+F+T; B1; 220 V; 2,5; 10
TUG AVAN. COZINHA/ROUPEIRO; F+F+T; B1; 220 V; 2,5; 16
TUG PORTA 127V; F+N+T; B1; 127 V; 6; 40
TUG PORTA 220V; F+F+T; B1; 220 V; 6; 40
```

Geração do quadro de cada obra:
- As linhas cujo nome é "AR" + número formam o **bloco de ar-condicionado**. No lugar desse bloco entram **N** circuitos de ar, onde N = "Circuitos de ar" (se preenchido) ou o total de máquinas da climatização. O circuito AR i usa os dados da linha AR i da tabela; acima de 8, repete os dados do AR 01. Os nomes viram AR 01, AR 02… até N.
- Os circuitos são numerados de 1 em diante. Colunas: Circ. | Descrição | Esquema | Método | Tensão | Seção (mm²) | Disj. (A). Linhas de ar com fundo levemente azulado.
- Cartão: "32 circuitos" e "13 circuito(s) de ar (da climatização)". Ex.: 13 máquinas → 27 − 8 + 13 = 32 circuitos.

## 9. Cronômetro (um por pessoa, por disciplina de cada obra; nunca zera)

- No topo de cada aba de disciplina: mostrador grande **HH:MM:SS** (total acumulado de todas as versões, de todas as pessoas), o texto "Tempo total, todas as versões", "Esta semana: 2h06" (a partir de segunda-feira 00:00), o botão **▶ Iniciar / ⏸ Pausar** e, quando outra pessoa estiver com o cronômetro dessa disciplina ligado, "Rodando também com: ariane".
- **Não existe botão de zerar.** O tempo só cresce.
- **Um cronômetro por pessoa**: `tempo.ativos` é um mapa e-mail → hora de início. Iniciar grava `ativos[meu e-mail] = agora`; pausar empurra `{ini, fim, por: meu e-mail}` para `sessoes` e remove a minha entrada de `ativos`. Duas pessoas podem cronometrar a mesma disciplina ao mesmo tempo, cada uma a sua. Sem banco, a "pessoa" é "local".
- Tempo total = soma das sessões + (agora − início) de cada entrada ativa. Tempo num período = soma das partes que caem no período.
- Iniciar/pausar **salva na hora** (localStorage ou banco), sem depender do botão Salvar (e Cancelar não desfaz). Ao salvar a obra, o tempo vem sempre do que já está gravado (nunca sobrescrito pela cópia em edição) — assim o cronômetro de outra pessoa não some quando você salva a mesma obra.
- Ao iniciar o **seu** cronômetro, se **você** já tiver outro rodando, o seu outro é pausado (uma pessoa trabalha em um projeto por vez), com aviso "Pausado: GZ-26-001 · Climatização". O cronômetro das outras pessoas não é afetado.
- Se a página for fechada com o cronômetro rodando, ele continua contando (usa a hora de início).
- **Lançar tempo** (área recolhível): campo "min" + "Adicionar" — cria uma sessão manual terminando agora com essa duração e registra no histórico "Climatização: 30 min lançados no cronômetro". Só soma, nunca subtrai.
- Obra ainda não salva: no lugar do botão, "Salve o projeto para usar o cronômetro."
- Quando **você** tem um cronômetro rodando, o topo do sistema mostra um botão "⏱ GZ-26-003 · Arquitetônico 05:06:01" que abre a obra naquela disciplina. Tudo atualiza a cada 1 segundo. Mostrador e aba ficam verdes quando há alguém rodando.
- No quadro (kanban), cartões com tempo mostram "⏱ 4h10" (verde se alguém está rodando).

## 10. Relatório semanal em PowerPoint (aba "Relatório")

Toda semana a equipe envia ao gerente uma apresentação de indicadores. O sistema monta essa apresentação automaticamente.

**Controles**: Início e Fim (datas; padrão: segunda a sexta da semana atual), **Título da capa** (gerado automaticamente, editável), **Meta (%)** (padrão 75) e o botão amarelo **"Gerar apresentação (.pptx)"**.
- Título automático: `MÊS [SEMANA NN de D a D]`, em maiúsculas, onde NN = semana do mês = ⌊(dia do início − 1) ÷ 7⌋ + 1 com 2 dígitos. Ex.: início 16/11, fim 19/11 → "NOVEMBRO [SEMANA 03 de 16 a 19]". Trocar as datas refaz o título (a não ser que o usuário tenha editado o título).

**Quais linhas entram**: para cada disciplina, as obras não canceladas que incluem a disciplina e que tiveram **pelo menos 1 minuto de cronômetro dentro do período** ou foram **entregues dentro do período**.

**Valores de cada linha**:
- **Filiais** = Código + " " + Cidade + " - " + UF (ex.: "FL 305 Corumbá - MS"); sem código e cidade, usa o nome da loja;
- coluna da disciplina = "Sim";
- **Versões** = revisão + 1;
- **M² (Área de venda)** = área de venda com 2 casas (ex.: "285,28"), ou "-";
- **Média de minutos (todas as versões)** = minutos totais acumulados no cronômetro (todas as semanas, todas as pessoas), inteiro;
- **Média de minutos por m²** = minutos ÷ área de venda, 2 casas;
- **Taxa de assertividade** = 1 ÷ versões, em %: inteiro sem casas ("100%", "50%") ou com 2 casas ("33,33%").

**Linha Total**: Versões = média das versões (2 casas); M² = "-"; Minutos = média dos minutos (2 casas); Min/m² = média dos min/m² das linhas; Taxa = média das taxas. Sem linhas: todos "-".
**Linha de quantidade** (mesclada em toda a largura, negrito): "Quantidade de projetos: 03 projetos" (2 dígitos; "projeto" no singular quando for 1).

**Pré-visualização na tela**: um cartão por disciplina com o título, um selo "100% · meta 75%" (verde se taxa ≥ meta, vermelho se abaixo), a tabela com uma **caixa de seleção por linha** (desmarcar tira a linha da apresentação e dos totais; linha desmarcada fica riscada) e uma coluna extra "Nesta semana" (minutos no período, só na tela). No fim, o cartão **MÉDIA GERAL**.

**A apresentação (.pptx)** — slide 20 × 11,25 polegadas (16:9), fundo branco, fonte Arial, texto preto. 11 slides, nesta ordem:

1. **Capa**: "EQUIPE DE PROJETOS" (44 pt, negrito, sublinhado), linha em branco e o título da semana (32 pt, negrito), centralizados.
2. **Itens avaliados**: "INDICADORES DE DESEMPENHO (KPIs) EXPANSÃO." (negrito, sublinhado), linha em branco, "EQUIPE DE PROJETOS" (negrito), "ITENS AVALIADOS NOS INDICADORES:" e a lista com marcadores: PROJETO ARQUITETÔNICO; FACHADAS; LAYOUT; COMUNICAÇÃO VISUAL; ELÉTRICO; CLIMATIZAÇÃO; PREVENÇÃO DE INCÊNDIOS. (texto 16 pt, lista 14 pt, alinhado em cima, à esquerda, a partir de x = 2,92").
3. a 9. **Um slide por disciplina**, nesta ordem e com estes textos:

| Slide | Título (24 pt, negrito, x 2,06" y 0,54") | Cabeçalho da 2ª coluna | Texto da quantidade |
|---|---|---|---|
| 3 | 1. PROJETO ARQUITETÔNICO | Projeto Arquitetônico | Quantidade de projetos: |
| 4 | 2. FACHADAS | Fachada | Quantidade de fachadas: |
| 5 | 3. LAYOUT | Layout | Quantidade de layouts: |
| 6 | 4. COMUNICAÇÃO VISUAL | Comunicação Visual | Quantidade de CV: |
| 7 | 5. PROJETO ELÉTRICO | Projeto Elétrico | Quantidade de projeto elétrico: |
| 8 | 6. PROJETO DE CLIMATIZAÇÃO | Projeto Climatização | Quantidade de Projeto de climatização: |
| 9 | 7. PROJETO DE PREVENÇÃO DE INCÊNDIOS | PPCIP | Quantidade de PPCIP: |

   - Colunas: Filiais | (2ª coluna) | Versões | M² (Área de venda) | Média de minutos (todas as versões) | Média de minutos por m² | Taxa de assertividade.
   - **Exceção Comunicação visual**: Filiais | Comunicação Visual | Versões | Prazo de entrega (data do prazo dd/mm/aaaa ou "-") | Taxa de assertividade.
   - Tabela centralizada horizontalmente em y = 2,4", fonte 12 pt, bordas pretas de 1 pt, linhas de 0,5", cabeçalho em negrito com fundo **#8DB3E2**, 1ª coluna alinhada à esquerda e as demais ao centro, linha Total em negrito, linha de quantidade mesclada. Sem linhas no período: uma linha vazia, Total com "-" e quantidade "00 projetos".
   - Canto superior direito: caixa "Meta: 75%" (fundo **#4BACC6**, texto branco 16 pt, x 17,92" y 0,12", 1,89" × 0,67") e, abaixo, uma **seta para cima verde** (#00A651) se a taxa total ≥ meta, ou **para baixo vermelha** (#D92D20) se abaixo (sem seta quando não há linhas).
10. **MÉDIA GERAL**: título, selo da meta + seta (da média geral) e tabela de 2 colunas (PROJETOS | MÉDIAS) com as linhas Projeto Arquitetônico, Projeto de Fachadas, Projeto de Layout, Projeto de Comunicação Visual, Projeto Elétrico, Projeto de Climatização, Projeto de Prevenção de Incêndio (taxa total de cada disciplina ou "-") e Total = média das taxas das disciplinas que tiveram linhas. Uma pequena seta verde/vermelha ao lado de cada linha com valor.
11. **Encerramento**: "Obrigado!!" (54 pt, negrito, centralizado).

Nome do arquivo: `INDICADORES - EQUIPE PROJETO - NOVEMBRO SEMANA 03.pptx` (título sem colchetes e sem "de D a D"). Gere com `pptx.write({ outputType: 'blob' })` e baixe com um link temporário (`URL.createObjectURL`).

## 11. Demais abas

**Painel**: indicadores em cartões — Projetos ativos; Aguardando layout (obras ativas com alguma complementar incluída em "Aguardando layout"); Disciplinas em aberto; Atrasadas (vermelho se > 0); Vencem em 7 dias; Entregues (30 dias). Abaixo: "Andamento por disciplina" (barra de progresso médio por disciplina, na cor dela, com "4 proj. · 60% · 1 atras."), "Próximos prazos" (8 itens mais próximos: código · loja, disciplina · etapa · passos · responsável e um selo "2d · 29/11/2026", "vence hoje", "1d atrasado" em vermelho ou "Entregue dd/mm") e "Distribuição por etapa" (barra empilhada com as 5 etapas e legenda). Clicar num item abre a obra na disciplina.

**Projetos**: filtros — busca (código, loja, cidade, UF, engenheiro, tipo), status, disciplina, UF, **engenheiro**, "Só atrasados". Tabela: Código (com "Layout dd/mm/aaaa" ou "aguardando layout" em laranja embaixo) | Unidade (com "tipo · Eng. Juliano" embaixo) | Cidade/UF | Área venda / total (m²) | **Disciplinas** (uma etiqueta por disciplina inclusa com a **sigla**, colorida pela etapa; borda vermelha se atrasada; dica ao passar o mouse: "Climatização: Em andamento · 2/5 passos · prazo 29/11/2026") | Status. Abaixo da tabela, a legenda das siglas e das cores das etapas. Clicar na linha abre a obra.

**Quadro (kanban)**: uma coluna por etapa, um cartão por obra × disciplina (obras Ativas e Pausadas), com borda esquerda na cor da disciplina, código · loja, disciplina · cidade/UF, barra fina de progresso, selo de prazo, "✓ 2/5" e tempo do cronômetro. Filtro por disciplina (botões segmentados) e busca. **Arrastar** o cartão para outra coluna muda a etapa (registrando no histórico; para "Revisão / ajustes" soma uma revisão; para "Entregue" grava a data; se for o Layout, aplica a liberação das complementares).

**Prazos**: grupos — Atrasados, Esta semana, Próximos 30 dias, Mais adiante, Sem prazo definido e (opcional, com caixa "Mostrar concluídos") Entregues / fora de andamento; filtro por disciplina.

**Dados**:
- Banco de dados (só no modo com banco): mostra "Conectado como fulano@… N obra(s) no banco" e o botão "Enviar dados deste navegador para o banco" (migra obras do localStorage; mesmo id substitui, id novo acrescenta);
- Backup: "Exportar backup (.json)" e "Importar backup" (no modo sem banco, substitui tudo; no modo com banco, acrescenta/atualiza as obras e mantém as demais da equipe — sempre com confirmação);
- Relatórios: "Exportar planilha (.csv)" — uma linha por obra × disciplina, separador ";", com BOM UTF-8 para abrir no Excel, colunas: Código, Unidade, Tipo, Cidade, UF, Área total, Área de venda, Layout recebido, Status do projeto, Eng. responsável, Qtd. de ar, Máquinas 57.000 BTU, Máquinas 36.000 BTU, Prevenção, Disciplina, Etapa, Passos feitos, Progresso (%), Responsável, Prazo, Situação do prazo, Revisão (R00), Entregue em, Valor (R$);
- Instalar como aplicativo (seção 13): instruções e botão "Instalar agora";
- Prevenção: limite de área por estado (ocupação C-1) — um campo por estado ("MT · Mato Grosso"), placeholder "750 (a confirmar)", status "✓ confirmado" / "a confirmar" e link da norma; botão "Salvar limites";
- Elétrico: tabela de circuitos padrão (área de texto, fonte monoespaçada) com "Salvar tabela" e "Restaurar padrão";
- Engenheiros responsáveis pelas obras (um por linha) e Responsáveis (um por linha), cada um com "Salvar lista";
- Dados de exemplo (só no modo sem banco): "Carregar exemplos"; e "Apagar todos os projetos" (com confirmação; mantém listas e configurações).

Downloads (.pptx, .csv, .json): quando a página roda dentro do claude.ai (ambiente que bloqueia download comum) use o recurso de downloads da página; fora dele, use o download comum do navegador (link temporário). Numa IA interna da Gazin, basta o download comum.

## 12. Banco de dados compartilhado (Supabase) — modo com login

Com o Supabase configurado, as obras, os cronômetros e as listas ficam num banco online: toda a equipe vê os mesmos dados, em qualquer computador, e as telas abertas se atualizam sozinhas quando alguém salva. Cada pessoa entra com e-mail e senha. **Sem** o Supabase configurado, o sistema funciona como as seções 1 a 11 descrevem, só no navegador.

**Configuração** — arquivo `supabase-config.js`:
```js
window.SUPABASE_URL = '';            // ex.: https://xxxx.supabase.co  (em branco = modo sem banco)
window.SUPABASE_CHAVE_PUBLICA = '';  // chave "anon public" / "publishable"; NUNCA a "service_role"/"secret"
```
Quando os dois estão preenchidos e `window.supabase.createClient` existe, o sistema entra no modo com banco.

**Tabelas** — arquivo `supabase/schema.sql`, para colar no SQL Editor do Supabase:
- `projetos (id text primary key, dados jsonb, atualizado_em timestamptz, atualizado_por text)` — uma linha por obra; `dados` guarda a obra inteira (igual ao objeto do modelo de dados).
- `configuracoes (chave text primary key, valor jsonb, atualizado_em timestamptz)` — linhas `equipe`, `engenheiros`, `config`.
- **RLS (Row Level Security) ligado** nas duas, com políticas que permitem SELECT/INSERT/UPDATE/DELETE **somente para `authenticated`** (quem fez login). O papel `anon` não lê nem escreve.
- As duas tabelas entram na publicação `supabase_realtime` (atualização em tempo real).

**Login (tela cheia antes do sistema)**: cartão com a logo, "Gestão de Projetos", campos E-mail e Senha e botão "Entrar". Usa `supabase.auth.signInWithPassword`. Erro de senha → "E-mail ou senha incorretos."; outro erro → mensagem de conexão. Ao abrir, `auth.getSession()`: se já houver sessão, entra direto; senão mostra o login. Botão "Sair" no topo faz `auth.signOut()` e recarrega (pausando antes o cronômetro próprio). Os usuários são criados pelo administrador no painel do Supabase (Authentication → Users); o cadastro livre fica desligado.

**Carga**: ao entrar, lê `projetos` e `configuracoes`, monta o `state` e mostra "Carregando as obras…". Se falhar, mostra uma mensagem pedindo para conferir a conexão e se as tabelas foram criadas.

**Gravação**: `salvar()` no modo com banco agenda um envio (debounce ~400 ms) que manda **só o que mudou** desde a última sincronização (compara o JSON de cada obra): `upsert` das obras alteradas, `delete` das removidas, `upsert` das configurações alteradas. Cada obra enviada recebe um novo `_rev` (id aleatório) guardado num conjunto, para o próprio eco do tempo real ser ignorado. Indicador no topo: "● Salvando…" → "● Salvo"; em falha, "● Sem conexão: tentando de novo" e nova tentativa em ~10 s (e ao voltar a internet). Grava também ao reconectar.

**Tempo real**: assina `postgres_changes` (evento `*`) das duas tabelas num canal. Ao chegar mudança de outra pessoa (ou outra aba): se o `_rev` for um que este navegador mandou, ignora; senão atualiza a obra/with configuração no `state` e re-renderiza (com um pequeno atraso para agrupar). Se a obra aberta na janela for a alterada, espelha o tempo e mostra "Fulano também alterou esta obra." Numa reconexão do canal, reenvia o que estava pendente e recarrega do banco.

**Migração**: botão "Enviar dados deste navegador para o banco" lê o localStorage antigo e junta as obras (mesmo id substitui, id novo acrescenta; converte `tempo.rodando`/"local" para o e-mail de quem está logado).

## 13. Instalar como aplicativo (PWA)

O sistema é instalável, com ícone próprio e janela sem a barra do navegador (não precisa de loja de aplicativos).

- **`manifest.webmanifest`**: `name` "Gestão de Projetos – Gazin Expansão", `short_name` "Gestão GZ", `display` "standalone", `theme_color` "#0e109c", `background_color` "#f3f5f9", `start_url`/`scope` "./", e ícones 192, 512 e 512 "maskable" (gerados a partir da logo: logo branca centrada sobre o azul `#0e109c`; o maskable com margem de ~15% para a área segura). No `index.html`: `<link rel="manifest">`, `<meta name="theme-color">`, `apple-touch-icon` (180) e as metas `apple-mobile-web-app-*`/`mobile-web-app-capable`.
- **`sw.js`** (service worker): registrado em `http(s)`, guarda os arquivos do sistema (index, css, js, cidades, supabase-config, libs, ícones, manifest) num cache. Estratégia **rede primeiro, cache como reserva**: sempre tenta a versão nova online e atualiza o cache; sem internet, serve a cópia guardada (e o `index.html` como reserva da navegação). Não intercepta o Supabase nem o Google Fonts (só o mesmo domínio, método GET).
- **Botão "Instalar"**: captura `beforeinstallprompt`, guarda o evento e mostra os botões "⬇ Instalar app" (topo), "⬇ Instalar como aplicativo" (tela de login) e "Instalar agora" (aba Dados); ao clicar, chama `prompt()`. Esconde os botões depois de instalado (`appinstalled` ou `display-mode: standalone`); a aba Dados mostra "Você já está usando o aplicativo instalado." No iPhone não há `beforeinstallprompt`: deixe as instruções (Safari → Compartilhar → Adicionar à Tela de Início).

## 14. Dados de exemplo (modo sem banco)

No primeiro acesso sem banco (localStorage vazio), carregue 4 obras de exemplo, claramente fictícias, com etapas variadas, prazos relativos a hoje e algumas sessões de cronômetro (algumas hoje, para aparecerem no relatório da semana). Sugestão:
- GZ-26-001 · Loja nova – Av. Brasil · Campo Grande/MS · 1.250 / 980 m² · Eng. Juliano · ARQ, FAC e LAY entregues, CLI e PCI em andamento, ELE a fazer, CV em andamento;
- GZ-26-002 · Reforma loja 218 · Cuiabá/MT · 620 / 540 m² · sem ARQ · CLI entregue, PCI atrasada;
- GZ-26-003 · Loja nova – Centro · Porto Velho/RO · 1.480 / 1.150 m² · layout ainda não entregue (complementares aguardando);
- GZ-26-004 · Ampliação loja 145 · Goiânia/GO · 900 / 700 m² · sem FAC e CV · PCI em revisão.

No modo com banco não carregue exemplos: o sistema começa vazio e os dados vêm do Supabase.

## 15. Testes de aceite (confira antes de entregar)

1. Área de venda 514 m² → "6,31" e "6 × 57.000 + 1 × 36.000 BTU"; 440 m² → 5,40 → 5 × 57.000 + 1 × 36.000; 480 m² → 5,89 → 6 × 57.000; 1.000 m² → 12,28 → 12 × 57.000.
2. Máquinas: 5,20 → 5×57; 5,29 → 5×57; 5,30 → 5×57 + 1×36; 5,70 → 5×57 + 1×36; 5,71 → 6×57; 0,20 → 1×36; 0,80 → 1×57.
3. UF MT, área total 1.000 m² → Completo (com hidrante) e o passo "Hidrantes" aparece; 700 m² → Simplificado e o passo some. Salvando limite MT = 600, 700 m² vira Completo e MT passa a "✓ confirmado".
4. 13 máquinas → quadro com 32 circuitos, 13 de ar; 7 máquinas → 26 circuitos.
5. Escolher UF MS → 79 cidades sugeridas; trocar para MG com "Dourados" digitado → cidade apagada, 853 sugeridas.
6. Obra só com Climatização, Prevenção e Elétrico marcados → as três começam em "A fazer". Obra com Layout marcado → as três ficam em "Aguardando layout"; marcar todos os passos do Layout e salvar → Layout "Entregue", data de layout gravada e as três em "A fazer".
7. Marcar todos os passos de uma disciplina → "Entregue" com a data de hoje.
8. Cronômetro: iniciar, esperar, pausar; recarregar a página → o tempo continua lá. Iniciar outro do mesmo usuário → o primeiro dele pausa. Lançar 30 min → total +30 min. Fechar a janela com Cancelar → o tempo não se perde. Não há como zerar.
9. Relatório: 3 linhas com 1, 2 e 1 versões e 240 min / 285,28 m², 480 min / 531,00 m², 660 min / 933,87 m² → min/m² 0,84 / 0,90 / 0,71 e taxas 100% / 50% / 100%; Total: versões 1,33, minutos 460,00, min/m² 0,82, taxa 83,33%; "Quantidade de projetos: 03 projetos".
10. Média geral com Arquitetônico 83,33% (versões 1, 2, 1), Fachada 100% e Layout 77,78% (versões 3, 1, 1), demais sem linhas → Total 87,04% (a conta usa os valores sem arredondar: (0,8333 + 1 + 0,7778) ÷ 3).
11. O .pptx baixado abre no PowerPoint com 11 slides de 20 × 11,25" e as tabelas no formato acima.
12. No celular, nenhuma tela tem rolagem horizontal da página.
13. (Modo com banco) Com `supabase-config.js` preenchido, o sistema abre na tela de login. Senha errada mostra o aviso; senha certa entra e carrega as obras do banco. Uma obra criada por uma pessoa aparece na tela de outra sem recarregar. Duas pessoas podem rodar o cronômetro da mesma disciplina ao mesmo tempo, cada uma a sua, e salvar a obra não apaga o cronômetro da outra. Recarregar mantém o login.
14. (App) O navegador reconhece o sistema como instalável (manifesto e service worker válidos, sem erros) e ele abre mesmo sem internet (a partir do cache).

## 16. Como entregar

- Entregue os arquivos completos (`index.html`, `styles.css`, `app.js`, `cidades.js`, `supabase-config.js`, `supabase/schema.sql`, `manifest.webmanifest`, `sw.js`), cada um num bloco de código, sem omitir trechos ("..." ou "resto igual" não vale). Os ícones do app e a logo podem ser descritos (gerados a partir da logo anexada).
- Se não couber numa resposta, divida em partes e avise no fim "Continua na parte X". Sugestão de ordem: Parte 1 — estrutura, cadastro, disciplinas, etapas, Projetos, Quadro, Prazos; Parte 2 — cálculos (seção 8); Parte 3 — cronômetro e relatório (seções 9 e 10); Parte 4 — Painel, Dados, exemplos; Parte 5 — banco de dados (seção 12) e app (seção 13).
- No fim, liste o que foi feito, o que ficou de fora e como testar. Se o Supabase não for usado, entregue só o modo sem banco e diga isso.

`=================== FIM DO PROMPT ===================`
