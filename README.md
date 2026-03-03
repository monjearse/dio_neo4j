# 🎬 Streaming Graph Database – Neo4j

## 📌 Descrição do Projeto

Este projeto implementa um modelo de base de dados orientado a grafos utilizando **Neo4j**, simulando um sistema de streaming de filmes e séries.

O objetivo é demonstrar boas práticas de modelagem em grafos, incluindo:

- Utilizadores que assistem conteúdos
- Filmes e séries organizados por género
- Pessoas que atuam ou dirigem conteúdos
- Relacionamentos com propriedades (ex: rating)

O projeto foi desenvolvido utilizando **Neo4j AuraDB** e modelado visualmente com **Arrows.app**.

------

## 🧠 Modelo de Dados

### 🔹 Nós (Nodes)

**User**

- `userId` (UNIQUE)
- `name`

**Movie**

- `movieId` (UNIQUE)
- `title`
- `year`

**Series**

- `seriesId` (UNIQUE)
- `title`
- `startYear`

**Person**

- `personId` (UNIQUE)
- `name`

**Genre**

- `name` (UNIQUE)

------

### 🔹 Relacionamentos

- `(:User)-[:WATCHED {rating, watchedAt}]->(:Movie)`
- `(:User)-[:WATCHED {rating, watchedAt}]->(:Series)`
- `(:Person)-[:ACTED_IN {roleName}]->(:Movie|:Series)`
- `(:Person)-[:DIRECTED]->(:Movie|:Series)`
- `(:Movie)-[:IN_GENRE]->(:Genre)`
- `(:Series)-[:IN_GENRE]->(:Genre)`

------

## 📊 Estrutura do Grafo

```
(:User)
   ├── WATCHED ───► (:Movie)
   └── WATCHED ───► (:Series)

(:Person)
   ├── ACTED_IN ──► (:Movie)
   ├── ACTED_IN ──► (:Series)
   ├── DIRECTED ──► (:Movie)
   └── DIRECTED ──► (:Series)

(:Movie) ─── IN_GENRE ───► (:Genre)
(:Series) ── IN_GENRE ───► (:Genre)
```

------

## ⚙️ Tecnologias Utilizadas

- Neo4j AuraDB
- Cypher Query Language
- Arrows.app
- GitHub

------

## 🚀 Como Executar

### 1️⃣ Criar uma instância no Neo4j Aura

Acesse:

https://console.neo4j.io

Crie uma instância **AuraDB Free**.

------

### 2️⃣ Criar Constraints

```
CREATE CONSTRAINT user_userId_unique IF NOT EXISTS
FOR (u:User) REQUIRE u.userId IS UNIQUE;

CREATE CONSTRAINT movie_movieId_unique IF NOT EXISTS
FOR (m:Movie) REQUIRE m.movieId IS UNIQUE;

CREATE CONSTRAINT series_seriesId_unique IF NOT EXISTS
FOR (s:Series) REQUIRE s.seriesId IS UNIQUE;

CREATE CONSTRAINT person_personId_unique IF NOT EXISTS
FOR (p:Person) REQUIRE p.personId IS UNIQUE;

CREATE CONSTRAINT genre_name_unique IF NOT EXISTS
FOR (g:Genre) REQUIRE g.name IS UNIQUE;
```

------

### 3️⃣ Executar Script Seed

Execute o ficheiro:

```
seed_streaming_graph.cypher
```

O script irá:

- Criar 10 utilizadores
- Criar 10 títulos (filmes + séries)
- Criar pessoas (atores/diretores)
- Criar géneros
- Criar relacionamentos com avaliações (rating)

------

## 🔎 Exemplos de Queries

### 🎯 Top Títulos por Avaliação Média

```
MATCH (:User)-[w:WATCHED]->(t)
RETURN t.title AS title,
       avg(w.rating) AS avgRating,
       count(w) AS views
ORDER BY avgRating DESC;
```

------

### 🎭 Conteúdos por Pessoa

```
MATCH (p:Person {name:"Ana Mucavele"})-[:ACTED_IN|DIRECTED]->(t)
RETURN p.name, t.title;
```

------

### 🎬 Recomendações por Género

```
MATCH (u:User {userId:"U001"})-[:WATCHED]->(t)-[:IN_GENRE]->(g)<-[:IN_GENRE]-(rec)
WHERE NOT (u)-[:WATCHED]->(rec)
RETURN DISTINCT rec.title;
```

------

## 📈 Possíveis Extensões

- Adicionar Season e Episode
- Implementar algoritmo de recomendação colaborativa
- Integrar com backend (Node.js, Python ou .NET)
- Utilizar Neo4j Graph Data Science

------

## 🎯 Objetivo

Este projeto demonstra:

- Modelagem correta em grafos
- Uso de constraints em Neo4j
- Relacionamentos com propriedades
- Estrutura escalável para sistemas de recomendação

------

## 👨‍💻 Autor

Projeto desenvolvido para estudo e arquitetura de grafos com Neo4j como parte prática do ***Bootcamp Neo4j Análise de Dados com Gráfos***

Arsénio António Monjane

https://www.linkedin.com/in/arsenioamonjane/

https://github.com/monjearse/dio_neo4j



03 de Março 2026