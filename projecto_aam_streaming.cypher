
//Criação da Estrutura do Modelo


CREATE
  (n1:Series {seriesId: "", title: ""})<-[:WATCHED {rating: 0}]-
  (u:User {userId: "", name: ""})-[:WATCHED {rating: 0}]->
  (n3:Movie {movieId: "", title: ""})-[:IN_GENRE]->
  (g:Genre {name: ""}),
  (n1)-[:IN_GENRE]->(g),
  (n0:Person {personId: "", name: ""})-[:ACTED_IN]->(n1),
  (n0)-[:DIRECTED]->(n3);



// =====================================================
// 1) CONSTRAINTS
// =====================================================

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


// =====================================================
// 2) POPULA DADOS
// =====================================================

// ---------- Genres ----------
UNWIND [
  "Action","Drama","Sci-Fi","Comedy","Thriller","Crime","Romance","Fantasy","Animation","Documentary"
] AS genreName
MERGE (:Genre {name: genreName});

// ---------- Users (10) ----------
UNWIND [
  {userId:"U001", name:"Bezix"},
  {userId:"U002", name:"Tereza"},
  {userId:"U003", name:"Belizário"},
  {userId:"U004", name:"Luís"},
  {userId:"U005", name:"Adelson"},
  {userId:"U006", name:"Carla"},
  {userId:"U007", name:"Mário"},
  {userId:"U008", name:"Sofia"},
  {userId:"U009", name:"Nelson"},
  {userId:"U010", name:"Amélia"}
] AS u
MERGE (x:User {userId:u.userId})
SET x.name = u.name;

// ---------- People (12) ----------
UNWIND [
  {personId:"P001", name:"Ana Mucavele"},
  {personId:"P002", name:"Carlos Jamisse"},
  {personId:"P003", name:"Dina Nhachungue"},
  {personId:"P004", name:"Edson Matsinhe"},
  {personId:"P005", name:"Fátima Cossa"},
  {personId:"P006", name:"Guilherme Langa"},
  {personId:"P007", name:"Helena Mafuiane"},
  {personId:"P008", name:"Ismael Manjate"},
  {personId:"P009", name:"Joana Sitoe"},
  {personId:"P010", name:"Kito Chissano"},
  {personId:"P011", name:"Lurdes Nhampossa"},
  {personId:"P012", name:"Mateus Mabote"}
] AS p
MERGE (x:Person {personId:p.personId})
SET x.name = p.name;

// ---------- Movies (6) ----------
UNWIND [
  {movieId:"M001", title:"Rua de Maputo", year:2022, genres:["Drama","Crime"]},
  {movieId:"M002", title:"Código do Oceano", year:2021, genres:["Thriller","Action"]},
  {movieId:"M003", title:"Lua sobre Xai-Xai", year:2020, genres:["Romance","Drama"]},
  {movieId:"M004", title:"O Último Debug", year:2023, genres:["Comedy"]},
  {movieId:"M005", title:"Fronteira Zero", year:2019, genres:["Sci-Fi","Action"]},
  {movieId:"M006", title:"Sons da Baía", year:2018, genres:["Documentary"]}
] AS m
MERGE (mv:Movie {movieId:m.movieId})
SET mv.title = m.title,
    mv.year  = m.year
WITH mv, m
UNWIND m.genres AS gname
MATCH (g:Genre {name:gname})
MERGE (mv)-[:IN_GENRE]->(g);

// ---------- Series (4) ----------
UNWIND [
  {seriesId:"S001", title:"Campus", startYear:2021, genres:["Comedy","Drama"]},
  {seriesId:"S002", title:"Linha de Fogo", startYear:2020, genres:["Action","Thriller"]},
  {seriesId:"S003", title:"Além do Rio", startYear:2019, genres:["Drama","Romance"]},
  {seriesId:"S004", title:"Mentes em Rede", startYear:2022, genres:["Sci-Fi","Crime"]}
] AS s
MERGE (sr:Series {seriesId:s.seriesId})
SET sr.title     = s.title,
    sr.startYear = s.startYear
WITH sr, s
UNWIND s.genres AS gname
MATCH (g:Genre {name:gname})
MERGE (sr)-[:IN_GENRE]->(g);


// =====================================================
// 3) DEFINE RELACIONAMENTOS NOS DADOS
// =====================================================

// ---------- DIRECTED (Person -> Movie/Series) ----------
UNWIND [
  {personId:"P011", type:"Movie",  id:"M001"},
  {personId:"P012", type:"Movie",  id:"M002"},
  {personId:"P011", type:"Movie",  id:"M003"},
  {personId:"P012", type:"Movie",  id:"M004"},
  {personId:"P011", type:"Movie",  id:"M005"},
  {personId:"P012", type:"Movie",  id:"M006"},
  {personId:"P011", type:"Series", id:"S001"},
  {personId:"P012", type:"Series", id:"S002"},
  {personId:"P011", type:"Series", id:"S003"},
  {personId:"P012", type:"Series", id:"S004"}
] AS d
MATCH (p:Person {personId:d.personId})
CALL {
  WITH d
  WITH d WHERE d.type = "Movie"
  MATCH (t:Movie {movieId:d.id})
  RETURN t
  UNION
  WITH d
  WITH d WHERE d.type = "Series"
  MATCH (t:Series {seriesId:d.id})
  RETURN t
}
MERGE (p)-[:DIRECTED]->(t);

// ---------- ACTED_IN (Person -> Movie/Series) ----------
UNWIND [
  {personId:"P001", type:"Movie",  id:"M001", roleName:"Rita"},
  {personId:"P002", type:"Movie",  id:"M001", roleName:"Joel"},
  {personId:"P003", type:"Movie",  id:"M002", roleName:"Mário"},
  {personId:"P004", type:"Movie",  id:"M002", roleName:"Sofia"},
  {personId:"P005", type:"Movie",  id:"M003", roleName:"Amélia"},
  {personId:"P006", type:"Movie",  id:"M004", roleName:"Dev Lead"},
  {personId:"P007", type:"Movie",  id:"M005", roleName:"Piloto"},
  {personId:"P008", type:"Movie",  id:"M006", roleName:"Narrador"},
  {personId:"P009", type:"Series", id:"S001", roleName:"Professora"},
  {personId:"P010", type:"Series", id:"S002", roleName:"Agente"},
  {personId:"P001", type:"Series", id:"S003", roleName:"Médica"},
  {personId:"P002", type:"Series", id:"S004", roleName:"Analista"},
  {personId:"P003", type:"Series", id:"S004", roleName:"Detetive"}
] AS a
MATCH (p:Person {personId:a.personId})
CALL {
  WITH a
  WITH a WHERE a.type = "Movie"
  MATCH (t:Movie {movieId:a.id})
  RETURN t
  UNION
  WITH a
  WITH a WHERE a.type = "Series"
  MATCH (t:Series {seriesId:a.id})
  RETURN t
}
MERGE (p)-[r:ACTED_IN]->(t)
SET r.roleName = a.roleName;

// ---------- WATCHED (User -> Movie/Series) ----------
UNWIND [
  {userId:"U001", type:"Movie",  id:"M001", rating:9},
  {userId:"U001", type:"Series", id:"S001", rating:8},
  {userId:"U002", type:"Movie",  id:"M002", rating:7},
  {userId:"U002", type:"Series", id:"S002", rating:8},
  {userId:"U003", type:"Movie",  id:"M003", rating:9},
  {userId:"U003", type:"Series", id:"S003", rating:7},
  {userId:"U004", type:"Movie",  id:"M004", rating:8},
  {userId:"U004", type:"Series", id:"S004", rating:9},
  {userId:"U005", type:"Movie",  id:"M005", rating:6},
  {userId:"U006", type:"Movie",  id:"M006", rating:8},
  {userId:"U007", type:"Series", id:"S001", rating:7},
  {userId:"U008", type:"Series", id:"S002", rating:8},
  {userId:"U009", type:"Movie",  id:"M001", rating:8},
  {userId:"U010", type:"Movie",  id:"M002", rating:7},
  {userId:"U007", type:"Movie",  id:"M004", rating:7},
  {userId:"U008", type:"Movie",  id:"M005", rating:8}
] AS w
MATCH (u:User {userId:w.userId})
CALL {
  WITH w
  WITH w WHERE w.type = "Movie"
  MATCH (t:Movie {movieId:w.id})
  RETURN t
  UNION
  WITH w
  WITH w WHERE w.type = "Series"
  MATCH (t:Series {seriesId:w.id})
  RETURN t
}
MERGE (u)-[rw:WATCHED]->(t)
SET rw.rating = w.rating,
    rw.watchedAt = datetime();
