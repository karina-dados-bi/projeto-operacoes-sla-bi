-- 1. Unificação das 4 tabelas normalizadas, limpeza e regra de SLA (View Fato)
CREATE OR REPLACE VIEW vw_fato_chamados AS
SELECT 
    c.id_chamado,
    CAST(c.data_abertura AS DATE) AS data_abertura,
    TRIM(cli.nome_cliente) AS cliente,
    COALESCE(a.nome_area, 'Não Classificado') AS area_negocio,
    c.tempo_atendimento_horas,
    COALESCE(fin.valor_custo, 0) AS custo_manutencao,
    c.status,
    CASE 
        WHEN c.tempo_atendimento_horas <= 24 THEN 'Sim' 
        ELSE 'Não' 
    END AS dentro_sla
FROM tb_chamados c
LEFT JOIN tb_clientes cli ON c.id_cliente = cli.id_cliente
LEFT JOIN tb_areas_negocio a ON c.id_area = a.id_area
LEFT JOIN tb_custos_manutencao fin ON c.id_chamado = fin.id_chamado
WHERE c.tempo_atendimento_horas > 0;

-- 2. View Analítica com CTE e Window Function (Ranking de custos por cliente)
CREATE OR REPLACE VIEW vw_performance_operacoes AS
WITH metricas_base AS (
    SELECT 
        cliente,
        area_negocio,
        COUNT(id_chamado) AS total_chamados,
        ROUND(AVG(tempo_atendimento_horas)::numeric, 1) AS tempo_medio_horas,
        ROUND((SUM(CASE WHEN dentro_sla = 'Sim' THEN 1 ELSE 0 END) * 100.0) / COUNT(*), 2) AS percentual_sla,
        ROUND(COALESCE(SUM(custo_manutencao), 0)::numeric, 2) AS custo_total
    FROM vw_fato_chamados
    WHERE status <> 'Cancelado'
    GROUP BY cliente, area_negocio
)
SELECT 
    *,
    RANK() OVER (PARTITION BY cliente ORDER BY custo_total DESC) AS ranking_custo_cliente
FROM metricas_base;

-- 3. Consulta de validação da View consolidada
SELECT * FROM vw_performance_operacoes;

-- 4. Identificação de Gargalos (Chamados críticos acima de 48h e custo alto)
SELECT 
    id_chamado,
    data_abertura,
    cliente,
    area_negocio,
    tempo_atendimento_horas,
    custo_manutencao
FROM vw_fato_chamados
WHERE tempo_atendimento_horas > 48
  AND custo_manutencao > 2500
  AND status = 'Concluído'
ORDER BY tempo_atendimento_horas DESC;
