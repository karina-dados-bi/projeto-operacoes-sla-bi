import pandas as pd
import numpy as np
from sqlalchemy import create_engine

SENHA = 'SUA_SENHA'
engine = create_engine(f'postgresql+psycopg2://postgres:{SENHA}@localhost:5432/db_operacoes')

df_clientes = pd.DataFrame({
 'id_cliente': list(range(1, 5)),
    'nome_cliente': ['  Indústria Alfa ', 'Farmacêutica Beta', ' Logística Delta  ', 'Alimentos Gama']
})

df_areas = pd.DataFrame({
  'id_area': list(range(10, 40, 10)),
    'nome_area': ['Operações', 'Manutenção Preventiva', 'Emergencial']
})

np.random.seed(42)
n = 300
df_chamados = pd.DataFrame({
    'id_chamado': range(1001, 1001 + n),
    'data_abertura': pd.date_range('2026-01-01', periods=n, freq='18h'),
    'id_cliente': np.random.choice([1, 2, 3, 4], size=n),
    'id_area': np.random.choice([10, 20, 30, None], size=n, p=[0.35, 0.30, 0.25, 0.10]),
    'tempo_atendimento_horas': np.round(np.random.normal(18, 10, size=n), 1),
    'status': np.random.choice(['Concluído', 'Em Andamento', 'Cancelado'], size=n, p=[0.80, 0.10, 0.10])
})
df_chamados.loc[0:9, 'tempo_atendimento_horas'] = -5.0

df_custos = pd.DataFrame({
    'id_chamado': range(1001, 1001 + n),
    'valor_custo': np.round(np.random.uniform(300, 3500, size=n), 2)
})

df_clientes.to_sql('tb_clientes', engine, if_exists='replace', index=False)
df_areas.to_sql('tb_areas_negocio', engine, if_exists='replace', index=False)
df_chamados.to_sql('tb_chamados', engine, if_exists='replace', index=False)
df_custos.to_sql('tb_custos_manutencao', engine, if_exists='replace', index=False)

print("4 tabelas normalizadas enviadas para o PostgreSQL com sucesso!")
