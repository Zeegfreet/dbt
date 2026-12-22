<div align="center">

# 🧱 Engenharia de Dados com dbt

### Transformações modernas de dados com arquitetura em camadas

Pipeline analítico construído com **dbt + PostgreSQL** que leva dados brutos e "sujos" de um e-commerce fictício até um **modelo dimensional** pronto para análise, com testes de qualidade, histórico de alterações e documentação.

<br>

![dbt](https://img.shields.io/badge/dbt-1.11-FF694B?style=for-the-badge&logo=dbt&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.11-3776AB?style=for-the-badge&logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Jinja-4479A1?style=for-the-badge&logo=databricks&logoColor=white)

<br>

[Sobre](#-sobre-o-projeto) •
[Arquitetura](#%EF%B8%8F-arquitetura) •
[Camadas](#-as-camadas-do-data-warehouse) •
[Recursos do dbt](#-recursos-do-dbt-utilizados) •
[Como executar](#-como-executar) •
[Aprendizados](#-aprendizados)

</div>

---

## 📌 Sobre o projeto

Este projeto foi desenvolvido durante o curso **Engenharia de Dados: dbt** da [Alura](https://www.alura.com.br/). O objetivo é aplicar na prática o ciclo completo de transformação de dados com o **dbt (data build tool)**:

- 🚀 **Iniciar e configurar** um projeto dbt conectado a um banco PostgreSQL;
- 🏗️ **Modelar** os dados seguindo a arquitetura recomendada de Data Warehouse: **raw → staging → intermediate → mart**;
- 🌱 Usar **seeds** para carregar tabelas de referência;
- 📸 Registrar o histórico de mudanças com **snapshots** (SCD Tipo 2);
- 🧩 Reaproveitar lógica SQL com **macros** em Jinja;
- ✅ Garantir a qualidade dos dados com **testes**;
- 📚 Documentar cada modelo e coluna em arquivos `schema.yml`.

> [!NOTE]
> Todos os dados utilizados são **fictícios** e foram criados de propósito com problemas de qualidade (datas em formatos diferentes, preços como texto com `R$`, status inconsistentes, e-mails vazios, quantidades inválidas…) para simular um cenário real.

---

## 🏛️ Arquitetura

```mermaid
flowchart LR
    subgraph SRC["📂 Fonte"]
        CSV["Arquivos CSV<br/><i>dados/</i>"]
    end

    subgraph DB["🐘 PostgreSQL"]
        direction LR
        RAW["🥉 <b>RAW</b><br/>dados brutos<br/>(COPY)"]
        STG["🧹 <b>STAGING</b><br/>limpeza e<br/>padronização"]
        INT["⚙️ <b>INTERMEDIATE</b><br/>joins e regras<br/>de negócio"]
        MART["🏆 <b>MART</b><br/>fatos e<br/>dimensões"]
        SNAP["📸 <b>SNAPSHOTS</b><br/>histórico<br/>(SCD 2)"]
        SEED["🌱 <b>SEEDS</b><br/>tabelas de<br/>referência"]
    end

    CSV -- "COPY" --> RAW
    RAW --> STG --> INT --> MART
    STG --> SNAP
    SEED --> MART

    style RAW fill:#cd7f32,color:#fff,stroke:#8b5a2b
    style STG fill:#4a90d9,color:#fff,stroke:#2c5f8a
    style INT fill:#7b68ee,color:#fff,stroke:#4b3bbd
    style MART fill:#2e8b57,color:#fff,stroke:#1d5c39
    style SNAP fill:#e67e22,color:#fff,stroke:#a35716
    style SEED fill:#27ae60,color:#fff,stroke:#1b7a43
```

### 🔗 Linhagem dos modelos (DAG)

```mermaid
flowchart LR
    rc[(raw.clientes)] --> stg_clientes
    rp[(raw.produtos)] --> stg_produtos
    rpe[(raw.pedidos)] --> stg_pedidos
    ri[(raw.itens_pedido)] --> stg_itens_pedido

    stg_pedidos --> int_pedidos_itens_pedido
    stg_itens_pedido --> int_pedidos_itens_pedido
    int_pedidos_itens_pedido --> int_pedidos

    stg_clientes --> dim_clientes
    stg_produtos --> dim_produtos
    int_pedidos --> fct_pedidos
    int_pedidos_itens_pedido --> fct_itens_pedido
    fct_pedidos --> dim_status
    seed[/status_mapeamento/] --> dim_status

    stg_clientes --> snap_clientes{{snap_clientes}}

    classDef stg fill:#4a90d9,color:#fff,stroke:#2c5f8a
    classDef int fill:#7b68ee,color:#fff,stroke:#4b3bbd
    classDef mart fill:#2e8b57,color:#fff,stroke:#1d5c39
    classDef other fill:#e67e22,color:#fff,stroke:#a35716
    class stg_clientes,stg_produtos,stg_pedidos,stg_itens_pedido stg
    class int_pedidos_itens_pedido,int_pedidos int
    class dim_clientes,dim_produtos,dim_status,fct_pedidos,fct_itens_pedido mart
    class snap_clientes,seed other
```

---

## 📁 Estrutura do repositório

```text
dbt/
├── 📂 dados/                      # CSVs brutos (fonte dos dados)
│   ├── clientes.csv
│   ├── produtos.csv
│   ├── pedidos.csv
│   └── itens_pedido.csv
│
├── 📂 sql/                        # Scripts de preparação da camada RAW
│   ├── 01_criar_tabelas_raw.sql   # cria o schema raw e as tabelas
│   ├── 02_carregar_csv_raw.sql    # carrega os CSVs via COPY
│   └── 03_verificar_dados_raw.sql # investiga os problemas de qualidade
│
├── 📂 dbt_curso/                  # 🧠 Projeto dbt
│   ├── dbt_project.yml
│   ├── 📂 models/
│   │   ├── 📂 staging/            # stg_* — limpeza e padronização
│   │   ├── 📂 intermediate/       # int_* — joins e cálculos
│   │   └── 📂 mart/               # dim_* e fct_* — modelo dimensional
│   ├── 📂 seeds/                  # status_mapeamento.csv
│   ├── 📂 snapshots/              # snap_clientes.sql
│   ├── 📂 macros/                 # calculo_dois_valores.sql
│   ├── 📂 tests/
│   └── 📂 analyses/
│
├── 📂 schemas/                    # Arquivos schema.yml de referência
├── 📂 projeto/                    # Versão de referência do projeto
├── 🐳 docker-compose.yaml         # PostgreSQL 17 + pgAdmin
└── 🐍 environment.yaml            # Ambiente conda (dbt-core + dbt-postgres)
```

---

## 🗃️ Os dados

O cenário é um **e-commerce** com quatro entidades:

| Arquivo | Descrição | Principais colunas |
|---|---|---|
| 👤 `clientes.csv` | Cadastro de clientes | `id_cliente`, `nome_completo`, `email`, `data_cadastro`, `cidade`, `estado` |
| 📦 `produtos.csv` | Catálogo de produtos | `id_produto`, `nome_produto`, `categoria`, `preco_unitario`, `ativo` |
| 🧾 `pedidos.csv` | Cabeçalho dos pedidos | `id_pedido`, `id_cliente`, `data_pedido`, `status`, `forma_pagamento` |
| 🛒 `itens_pedido.csv` | Itens de cada pedido | `id_item_pedido`, `id_pedido`, `id_produto`, `quantidade`, `preco_unitario`, `desconto` |

### 🐛 Problemas de qualidade encontrados

O script [`03_verificar_dados_raw.sql`](sql/03_verificar_dados_raw.sql) investiga os dados brutos antes de qualquer transformação e revela:

| Problema | Exemplo | Tratamento no dbt |
|---|---|---|
| Datas em formatos diferentes | `2024-01-10`, `2024/01/10`, `10-01-2024` | Regex + `TO_DATE` com o formato certo para cada padrão |
| Preços armazenados como texto | `R$ 1299.90`, `R$ 89.90` | `REGEXP_REPLACE` + `CAST` para `NUMERIC`, nulos viram `0` |
| Status inconsistentes | `Completed`, `complete`, `cancelled`, vazios | Normalização para um valor único (`completed`, `canceled`) |
| Formas de pagamento variadas | `Credit Card`, `credit_card`, vazios | Padronização para `credit_card` |
| E-mails vazios ou duplicados | `''`, `NULL` | `NULLIF` + flag `fl_email_nulo` |
| Quantidades inválidas | `0`, `-1` | Flag `fl_quantidade_invalida` e filtro na camada intermediate |
| Booleanos em texto | `true`, `false` (o modelo também aceita `sim`, `s`, `1`, `não`…) | `CASE` convertendo para `BOOLEAN` |
| Integridade referencial | pedidos sem cliente, itens sem produto | Testes `relationships` |

---

## 🥇 As camadas do Data Warehouse

### 🥉 1. RAW — os dados como chegaram

A camada RAW guarda os dados **exatamente como vieram da fonte**, sem nenhuma transformação. Todas as colunas problemáticas são criadas como `VARCHAR` para que nada seja rejeitado na carga.

A carga é feita com o comando **`COPY`** do PostgreSQL, que lê os CSVs direto do sistema de arquivos do servidor. A pasta `dados/` é montada dentro do container em `/var/dados`:

```sql
COPY raw.clientes(id_cliente, nome_completo, email, data_cadastro, cidade, estado)
FROM '/var/dados/clientes.csv'
DELIMITER ',' CSV HEADER;
```

### 🧹 2. STAGING — limpeza e padronização

Um modelo `stg_` para cada tabela de origem, **um para um**. Aqui os dados são limpos, tipados e padronizados, mas não há joins nem regras de negócio.

| Modelo | O que faz |
|---|---|
| `stg_clientes` | `TRIM` nos textos, e-mail em minúsculas, 3 formatos de data convertidos, estado em maiúsculas, flag de e-mail nulo |
| `stg_produtos` | Remove `R$` e converte o preço para numérico, categoria padronizada, `ativo` convertido para booleano |
| `stg_pedidos` | Datas convertidas, status e forma de pagamento normalizados, nulos viram `'undefined'` |
| `stg_itens_pedido` | Preço e desconto limpos com regex, flags `fl_quantidade_invalida` e `fl_preco_unitario_nulo` |

<details>
<summary>👀 <b>Exemplo: normalização do status em <code>stg_pedidos</code></b></summary>

```sql
CASE
    WHEN status IS NULL OR TRIM(status) = '' THEN 'undefined'
    WHEN LOWER(TRIM(status)) IN ('canceled', 'cancelled') THEN 'canceled'
    WHEN LOWER(TRIM(status)) IN ('completed', 'complete') THEN 'completed'
    ELSE LOWER(TRIM(status))
END AS status
```

</details>

### ⚙️ 3. INTERMEDIATE — regras de negócio

Combina modelos de staging e aplica cálculos. Os modelos se referenciam com `{{ ref() }}`, e é assim que o dbt monta o grafo de dependências e decide a ordem de execução.

| Modelo | Granularidade | O que faz |
|---|---|---|
| `int_pedidos_itens_pedido` | 1 linha por item | Join de pedidos com itens, cálculo de `valor_bruto` e `valor_liquido`, remove itens inválidos |
| `int_pedidos` | 1 linha por pedido | Soma os valores dos itens em `valor_bruto_total` e `valor_liquido_total` |

### 🏆 4. MART — modelo dimensional

A camada de consumo, organizada em **fatos e dimensões** (modelo estrela) e materializada como **tabelas** para leitura rápida por ferramentas de BI.

```mermaid
erDiagram
    dim_clientes ||--o{ fct_pedidos : "id_cliente"
    dim_clientes ||--o{ fct_itens_pedido : "id_cliente"
    dim_produtos ||--o{ fct_itens_pedido : "id_produto"
    dim_status   ||--o{ fct_pedidos : "status"
    fct_pedidos  ||--|{ fct_itens_pedido : "id_pedido"

    fct_pedidos {
        int id_pedido PK
        int id_cliente FK
        date data_pedido
        text status FK
        numeric valor_bruto_total
        numeric valor_liquido_total
    }
    fct_itens_pedido {
        int id_pedido FK
        int id_produto FK
        int id_cliente FK
        date data_pedido
        int quantidade
        numeric preco_unitario
        numeric desconto
        numeric valor_bruto
        numeric valor_liquido
    }
    dim_clientes {
        int id_cliente PK
        text nome_completo
        text email
        text cidade
        text estado
    }
    dim_produtos {
        int id_produto PK
        text nome_produto
        text categoria
        numeric preco_unitario
        bool ativo
    }
    dim_status {
        text status PK
        text descricao
    }
```

---

## 🧰 Recursos do dbt utilizados

<table>
<tr>
<td width="50%" valign="top">

### 🌱 Seeds

Arquivos CSV pequenos e estáticos, versionados junto com o código e carregados no banco com `dbt seed`. Servem para tabelas de referência e de-para.

Aqui, o `status_mapeamento.csv` traduz o código técnico do status para uma descrição em português, usada na `dim_status`:

| status | descricao |
|---|---|
| `paid` | Pago |
| `shipped` | Enviado |
| `completed` | Finalizado |
| `refunded` | Reembolsado |

</td>
<td width="50%" valign="top">

### 📸 Snapshots

Registram **como um dado mudou ao longo do tempo** (Slowly Changing Dimension Tipo 2). A cada `dbt snapshot`, o dbt compara as colunas monitoradas e, se algo mudou, fecha a versão antiga e abre uma nova.

```sql
{% snapshot snap_clientes %}
  {{ config(
      target_schema='snapshots',
      unique_key='id_cliente',
      strategy='check',
      check_cols=['nome_completo',
                  'cidade', 'estado']
  ) }}
  SELECT * FROM {{ ref('stg_clientes') }}
{% endsnapshot %}
```

O dbt adiciona as colunas `dbt_valid_from`, `dbt_valid_to`, `dbt_scd_id` e `dbt_updated_at`.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 🧩 Macros

Funções reutilizáveis escritas em **Jinja**, que geram SQL na hora da compilação. Evitam repetir a mesma lógica em vários modelos.

```sql
{% macro calculo_dois_valores(valor1, valor2) %}
    ({{ valor1 }} * {{ valor2 }})
{% endmacro %}
```

Uso no modelo intermediate:

```sql
{{ calculo_dois_valores('i.quantidade',
                        'i.preco_unitario') }}
    AS valor_bruto
```

</td>
<td width="50%" valign="top">

### ✅ Tests

Testes declarados nos arquivos `schema.yml`, executados com `dbt test`. Cada teste vira uma consulta que procura registros que violam a regra.

| Teste | O que valida |
|---|---|
| `not_null` | A coluna não tem nulos |
| `unique` | Não há valores duplicados |
| `relationships` | Toda chave estrangeira existe na tabela de origem |
| `accepted_values` | Só existem valores de uma lista permitida |

```yaml
- name: status
  tests:
    - accepted_values:
        values: ['paid', 'shipped',
                 'completed', 'canceled', ...]
```

</td>
</tr>
</table>

### 🎛️ Materializações

Cada modelo define como vai existir no banco com `{{ config(materialized='...') }}`:

| Materialização | Quando usar | Onde aparece no projeto |
|---|---|---|
| `view` | Transformações leves, sempre atualizadas | padrão do dbt (staging e intermediate) |
| `table` | Dados consultados com frequência | `stg_clientes`, `stg_pedidos` e toda a camada mart |

### 📚 Documentação

Todos os modelos, colunas e snapshots têm descrição nos arquivos `schema.yml`. Com `dbt docs generate` e `dbt docs serve`, o dbt gera um site navegável com o catálogo de dados e o **grafo de linhagem** interativo.

---

## 🚀 Como executar

### Pré-requisitos

- [Docker](https://www.docker.com/) e Docker Compose
- [Conda](https://docs.conda.io/) (Miniconda ou Anaconda)

### 1️⃣ Subir o banco de dados

```bash
docker compose up -d
```

Isso sobe dois serviços:

| Serviço | Endereço | Credenciais padrão |
|---|---|---|
| 🐘 PostgreSQL 17 | `localhost:5432` | `postgres` / `postgres`, banco `dbt_curso` |
| 🖥️ pgAdmin | [http://localhost:5050](http://localhost:5050) | `admin@local.dev` / `admin123` |

> [!TIP]
> Os valores podem ser sobrescritos com variáveis de ambiente (`POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_PORT` etc.) ou com um arquivo `.env`.

### 2️⃣ Criar e carregar a camada RAW

```bash
docker exec -i postgres_db psql -U postgres -d dbt_curso < sql/01_criar_tabelas_raw.sql
docker exec -i postgres_db psql -U postgres -d dbt_curso < sql/02_carregar_csv_raw.sql

# opcional: investigar os problemas nos dados brutos
docker exec -i postgres_db psql -U postgres -d dbt_curso < sql/03_verificar_dados_raw.sql
```

### 3️⃣ Preparar o ambiente Python

```bash
conda env create -f environment.yaml
conda activate alura-dbt
```

### 4️⃣ Configurar a conexão do dbt

Crie ou edite o arquivo `~/.dbt/profiles.yml`:

```yaml
dbt_curso:
  target: dev
  outputs:
    dev:
      type: postgres
      host: localhost
      port: 5432
      user: postgres
      password: postgres
      dbname: dbt_curso
      schema: public
      threads: 4
```

Valide a conexão:

```bash
cd dbt_curso
dbt debug
```

### 5️⃣ Rodar o pipeline

```bash
dbt seed        # 🌱 carrega as tabelas de referência
dbt run         # 🏗️ executa todos os modelos na ordem do DAG
dbt snapshot    # 📸 registra o histórico dos clientes
dbt test        # ✅ executa os testes de qualidade
```

Ou tudo de uma vez, na ordem correta:

```bash
dbt build
```

### 6️⃣ Gerar a documentação

```bash
dbt docs generate
dbt docs serve   # abre em http://localhost:8080
```

<details>
<summary>📋 <b>Outros comandos úteis</b></summary>

| Comando | Descrição |
|---|---|
| `dbt run --select staging` | Executa só os modelos de uma pasta |
| `dbt run --select +fct_pedidos` | Executa um modelo e tudo o que vem antes dele |
| `dbt run --select stg_clientes+` | Executa um modelo e tudo o que depende dele |
| `dbt test --select dim_clientes` | Testa um modelo específico |
| `dbt compile` | Gera o SQL final (com Jinja resolvido) em `target/` |
| `dbt clean` | Remove as pastas `target/` e `dbt_packages/` |

</details>

---

## 💡 Aprendizados

<table>
<tr>
<td>🧠</td>
<td><b>Como o dbt funciona:</b> o dbt não move dados. Ele compila modelos SQL + Jinja e executa as transformações <b>dentro do próprio banco</b> (o "T" do ELT), cuidando da ordem de execução a partir das dependências declaradas com <code>ref()</code>.</td>
</tr>
<tr>
<td>🏗️</td>
<td><b>Arquitetura em camadas:</b> separar raw, staging, intermediate e mart deixa cada etapa com uma responsabilidade clara, facilita a manutenção e permite rastrear de onde vem cada número.</td>
</tr>
<tr>
<td>🔍</td>
<td><b>Qualidade de dados:</b> investigar os dados brutos antes de transformar e transformar regras de qualidade em testes automatizados que rodam a cada execução.</td>
</tr>
<tr>
<td>⭐</td>
<td><b>Modelagem dimensional:</b> construção de tabelas fato e dimensão em esquema estrela, pensadas para consumo analítico.</td>
</tr>
<tr>
<td>📸</td>
<td><b>Histórico com snapshots:</b> manter versões de registros que mudam (SCD Tipo 2) sem escrever a lógica de controle à mão.</td>
</tr>
<tr>
<td>♻️</td>
<td><b>Código reutilizável:</b> macros Jinja para evitar repetição e seeds para versionar dados de referência junto com o código.</td>
</tr>
<tr>
<td>🐳</td>
<td><b>Ambiente reproduzível:</b> banco em Docker e dependências Python fixadas com conda, para que o projeto rode igual em qualquer máquina.</td>
</tr>
</table>

---

## 🛠️ Tecnologias

| Tecnologia | Uso |
|---|---|
| **dbt-core 1.11** + **dbt-postgres** | Transformação, testes, snapshots e documentação |
| **PostgreSQL 17** | Data Warehouse |
| **pgAdmin 4** | Interface gráfica para consultar o banco |
| **Docker Compose** | Orquestração dos containers |
| **Conda / Python 3.11** | Ambiente isolado para o dbt |
| **SQL + Jinja** | Linguagem dos modelos e macros |

---

<div align="center">

Desenvolvido como projeto de estudo no curso **Engenharia de Dados: dbt** da **Alura** 🎓

⭐ Se este projeto foi útil para você, deixe uma estrela!

</div>
