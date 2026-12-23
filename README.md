# Monitoramento de Operações, SLA e Custos de Manutenção

Projeto prático de Business Intelligence e Engenharia de Dados voltado para as áreas de **Operações Técnicas** e **Financeiro**, simulando o ciclo completo desde a ingestão de dados normalizados de um ERP até a visualização executiva para tomada de decisão.

---

## Arquitetura da Solução

1. **Ingestão Automatizada (`Python` — `pipeline_normalizado.py`):**
   * Simulação e carga automatizada de 4 tabelas normalizadas (`tb_chamados`, `tb_clientes`, `tb_areas_negocio` e `tb_custos_manutencao`) para o banco relacional **PostgreSQL** utilizando `pandas` e `SQLAlchemy`, contendo inconsistências reais de sistema (espaços extras em strings, chaves nulas e tempos negativos).

2. **Modelagem Relacional e Tratamento (`PostgreSQL` — `consultas_negocio.sql`):**
   * **Unificação e Limpeza (`vw_fato_chamados`):** Cruzamento das 4 tabelas via `LEFT JOIN` (preservando registros sem área atribuída), padronização textual com `TRIM`, tratamento de nulos com `COALESCE`, filtragem de anomalias (`WHERE tempo_atendimento_horas > 0`) e aplicação da regra de SLA de 24h com `CASE WHEN`.
   * **Análise Avançada (`vw_performance_operacoes`):** Construção de View analítica utilizando **CTE (`WITH`)** e **Window Function (`RANK() OVER`)** para ranquear os maiores centros de custo por cliente.

![Consultas e Views no PostgreSQL](print_postgres.png)

3. **Modelagem Dimensional e Indicadores (`Power BI` — `dashboard_operacoes.pbix`):**
   * **Star Schema:** Relacionamento `1:*` com direção única entre a tabela dimensão `dCalendario` e a tabela fato.
   * **Medidas DAX:** Cálculo dinâmico de **Total de Chamados**, **% SLA No Prazo**, **Tempo Médio de Atendimento (h)** e **Custo Total de Manutenção**.

![Modelagem Star Schema no Power BI](print_modelo.png)

---

## Dashboard Executivo

Painel desenvolvido em **Dark Mode** com foco na identificação rápida de gargalos operacionais (áreas abaixo da meta de SLA) e concentração de custos por cliente.

![Dashboard Executivo](print_dashboard.png)

---

## Como Executar o Projeto

1. Instale as dependências Python: `pip install pandas numpy sqlalchemy psycopg2-binary`
2. Configure sua senha do PostgreSQL no script `pipeline_normalizado.py` e execute para popular o banco `db_operacoes`.
3. Execute as queries do arquivo `consultas_negocio.sql` no **pgAdmin 4** para gerar as Views analíticas.
4. Abra o arquivo `dashboard_operacoes.pbix` no **Power BI Desktop** e atualize a fonte de dados conectada ao servidor local (`localhost`).
