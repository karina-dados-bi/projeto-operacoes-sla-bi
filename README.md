# 📊 Monitoramento de Operações, SLA e Custos de Manutenção

Projeto ponta a ponta de Engenharia de Dados e Business Intelligence (**Python + PostgreSQL + Power BI**) desenvolvido para acompanhamento de chamados operacionais, cumprimento de acordos de nível de serviço (SLA), tempo de atendimento e distribuição de custos por cliente e área de negócio.

---

## 🎯 Objetivo do Projeto

Fornecer uma visão clara, confiável e interativa para gestores acompanharem a eficiência da operação de manutenção, identificando gargalos de atendimento, volume mensal de demandas e concentração de custos financeiros desde a ingestão dos dados brutos até a visualização executiva.

---

## 📈 Principais Indicadores e Insights (Visão Geral)

* **Volume Total:** 252 chamados registrados no período (média de 32 chamados/mês).
* **Eficiência de SLA:** 83,33% dos atendimentos concluídos dentro do prazo, com 42 chamados fora do SLA.
* **Tempo de Atendimento:** Tempo médio de 17,48 horas, atingindo picos máximos de 72,00 horas.
* **Impacto Financeiro:** Custo total acumulado de R$ 486,72 Mil, resultando em um ticket médio de R$ 1,93 Mil por chamado.
* **Concentração por Cliente:** A Logística Delta representa a maior fatia de custos operacionais (R$ 155,49 Mil), seguida por Alimentos Gama (R$ 128,15 Mil).

---

## 🛠️ Arquitetura, Ferramentas e Técnicas Aplicadas

### 1. Ingestão e Banco Relacional (Python + PostgreSQL)
* **Ingestão Automatizada (`pipeline_normalizado.py`):** Carga de 4 tabelas normalizadas (`tb_chamados`, `tb_clientes`, `tb_areas_negocio` e `tb_custos_manutencao`) no PostgreSQL utilizando `pandas` e `SQLAlchemy`.
* **Tratamento e Views Analíticas (`consultas_negocio.sql`):** Cruzamento com `LEFT JOIN`, limpeza textual (`TRIM`), tratamento de nulos (`COALESCE`), regra de SLA (`CASE WHEN`), CTEs e Window Functions (`RANK() OVER`) para ranquear custos por cliente.

![Consultas e Views no PostgreSQL](print_postgres.png)

### 2. Modelagem Dimensional e DAX (Power BI Desktop)
* **Modelagem Dimensional:** Relacionamento Star Schema (`1:*`) entre `fChamados` e `dCalendario`.
* **DAX (Data Analysis Expressions):** Criação de medidas dinâmicas para KPIs principais e rótulos de referência contextuais (`DIVIDE`, `CALCULATE`, `AVERAGEX`, `FORMAT`).

![Modelagem Star Schema no Power BI](print_modelo.png)

### 3. UI/UX Design, Tema e Dashboard Executivo
* **Design System via JSON:** Tema customizado (`tema_executivo_dark.json`) em Dark Mode Executivo com paleta `#38BDF8` sobre `#0F1419`.
* **Cartões Contextuais:** Indicadores principais acompanhados de rótulos de referência para facilitar a leitura executiva.
* **Navegação e Filtros:** Barra lateral unificada de segmentação (Mês em blocos e Cliente) com botão interativo de limpeza de filtros via Indicadores (Bookmarks).
* **Cabeçalho Dinâmico:** Pílula informativa exibindo automaticamente o intervalo de datas da base analisada.

![Dashboard Executivo](print_dashboard.png)

---

## 🧮 Principais Medidas DAX

```dax
Custo Médio por Chamado = DIVIDE([Custo Total], [Total Chamados], 0)

Chamados Fora SLA = ROUND([Total Chamados] * (1 - [% SLA No Prazo]), 0)

Média Chamados Mês = AVERAGEX(VALUES(dCalendario[Mês]), [Total Chamados])

Período Base = 
"Período: " & FORMAT(MIN(fChamados[data_chamado]), "mmm/yy") & " a " & FORMAT(MAX(fChamados[data_chamado]), "mmm/yy")
```

---

## 📂 Estrutura do Repositório

* `pipeline_normalizado.py` — Script Python de ingestão das tabelas normalizadas no PostgreSQL.
* `consultas_negocio.sql` — Queries SQL e Views analíticas (`LEFT JOIN`, CTEs e Window Functions).
* `dashboard_operacoes.pbix` — Arquivo principal do projeto no Power BI.
* `tema_executivo_dark.json` — Arquivo de tema JSON utilizado na padronização visual.
* `Template_Executivo_Dark.pbit` — Template reutilizável estruturado a partir deste projeto.

---

## 🚀 Como Executar e Visualizar

1. **Banco de Dados:** Execute `pipeline_normalizado.py` (`pip install pandas numpy sqlalchemy psycopg2-binary`) para popular o PostgreSQL e rode `consultas_negocio.sql` no pgAdmin 4.
2. **Dashboard:** Faça o download do arquivo `dashboard_operacoes.pbix`, abra no Power BI Desktop para interagir imediatamente com os dados em cache (usando os filtros laterais ou o botão de redefinição), ou conecte ao PostgreSQL local (`localhost`) para atualizar a base.
