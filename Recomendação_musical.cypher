// ======================================================
// SISTEMA DE RECOMENDAÇÃO MUSICAL COM GRAFOS - NEO4J
// ======================================================



// ======================================================
// LIMPAR BANCO (OPCIONAL)
// ======================================================
MATCH (n)
DETACH DELETE n;



// ======================================================
// CRIAÇÃO DOS NÓS
// ======================================================

CREATE
(u1:User {id: 1, nome: "Luan"}),
(u2:User {id: 2, nome: "Ana"}),
(u3:User {id: 3, nome: "Carlos"}),

(a1:Artista {id: 101, nome: "Artista Rock"}),
(a2:Artista {id: 102, nome: "Artista Pop"}),

(g1:Genero {id: 201, nome: "Rock"}),
(g2:Genero {id: 202, nome: "Pop"}),

(m1:Musica {id: 301, titulo: "Rock Song 1"}),
(m2:Musica {id: 302, titulo: "Rock Song 2"}),
(m3:Musica {id: 303, titulo: "Pop Song 1"}),
(m4:Musica {id: 304, titulo: "Pop Song 2"});



// ======================================================
// RELACIONAMENTOS - ARTISTA / GÊNERO
// ======================================================

MATCH (a1:Artista {id: 101}), (g1:Genero {id: 201})
CREATE (a1)-[:CANTA_UM]->(g1);

MATCH (a2:Artista {id: 102}), (g2:Genero {id: 202})
CREATE (a2)-[:CANTA_UM]->(g2);



// ======================================================
// RELACIONAMENTOS - MÚSICA / GÊNERO
// ======================================================

MATCH (m1:Musica {id: 301}), (g1:Genero {id: 201})
CREATE (m1)-[:POSSUI]->(g1);

MATCH (m2:Musica {id: 302}), (g1:Genero {id: 201})
CREATE (m2)-[:POSSUI]->(g1);

MATCH (m3:Musica {id: 303}), (g2:Genero {id: 202})
CREATE (m3)-[:POSSUI]->(g2);

MATCH (m4:Musica {id: 304}), (g2:Genero {id: 202})
CREATE (m4)-[:POSSUI]->(g2);



// ======================================================
// RELACIONAMENTOS - ARTISTA / MÚSICA
// ======================================================

MATCH (a1:Artista {id: 101}), (m1:Musica {id: 301})
CREATE (a1)-[:INTERPRETA]->(m1);

MATCH (a1:Artista {id: 101}), (m2:Musica {id: 302})
CREATE (a1)-[:INTERPRETA]->(m2);

MATCH (a2:Artista {id: 102}), (m3:Musica {id: 303})
CREATE (a2)-[:INTERPRETA]->(m3);

MATCH (a2:Artista {id: 102}), (m4:Musica {id: 304})
CREATE (a2)-[:INTERPRETA]->(m4);



// ======================================================
// RELACIONAMENTOS - USUÁRIO / MÚSICA (OUVE)
// ======================================================

MATCH (u1:User {id: 1}), (m1:Musica {id: 301})
CREATE (u1)-[:OUVE {vezes: 15}]->(m1);

MATCH (u1:User {id: 1}), (m3:Musica {id: 303})
CREATE (u1)-[:OUVE {vezes: 5}]->(m3);

MATCH (u2:User {id: 2}), (m1:Musica {id: 301})
CREATE (u2)-[:OUVE {vezes: 8}]->(m1);

MATCH (u2:User {id: 2}), (m2:Musica {id: 302})
CREATE (u2)-[:OUVE {vezes: 12}]->(m2);

MATCH (u3:User {id: 3}), (m3:Musica {id: 303})
CREATE (u3)-[:OUVE {vezes: 20}]->(m3);



// ======================================================
// RELACIONAMENTOS - USUÁRIO / ARTISTA (SEGUE)
// ======================================================

MATCH (u1:User {id: 1}), (a1:Artista {id: 101})
CREATE (u1)-[:SEGUE]->(a1);

MATCH (u2:User {id: 2}), (a1:Artista {id: 101})
CREATE (u2)-[:SEGUE]->(a1);

MATCH (u3:User {id: 3}), (a2:Artista {id: 102})
CREATE (u3)-[:SEGUE]->(a2);



// ======================================================
// AVALIAÇÕES - USUÁRIO / MÚSICA
// ======================================================

MATCH (u1:User {id: 1}), (m1:Musica {id: 301})
CREATE (u1)-[:AVALIOU {nota: 5, comentario: "Excelente música!"}]->(m1);

MATCH (u1:User {id: 1}), (m3:Musica {id: 303})
CREATE (u1)-[:AVALIOU {nota: 3, comentario: "Boa, mas não é meu estilo"}]->(m3);

MATCH (u2:User {id: 2}), (m2:Musica {id: 302})
CREATE (u2)-[:AVALIOU {nota: 4, comentario: "Muito boa!"}]->(m2);

MATCH (u3:User {id: 3}), (m3:Musica {id: 303})
CREATE (u3)-[:AVALIOU {nota: 5, comentario: "Viciante!"}]->(m3);



// ======================================================
// CONSULTAS DE RECOMENDAÇÃO
// ======================================================

// Ranking de músicas por média de avaliação
MATCH (:User)-[a:AVALIOU]->(m:Musica)
RETURN m.titulo AS Musica, avg(a.nota) AS Media
ORDER BY Media DESC;


// Recomendar músicas do mesmo gênero que o usuário avaliou
MATCH (u:User {id: 1})-[:AVALIOU]->(:Musica)-[:POSSUI]->(g:Genero)
MATCH (rec:Musica)-[:POSSUI]->(g)
WHERE NOT (u)-[:OUVE]->(rec)
RETURN DISTINCT rec.titulo AS Recomendacao;


// Recomendação colaborativa
MATCH (u:User {id: 1})-[:OUVE]->(:Musica)-[:POSSUI]->(g:Genero)<-[:POSSUI]-(:Musica)<-[:OUVE]-(outro:User)
MATCH (outro)-[:OUVE]->(rec:Musica)
WHERE outro <> u
RETURN DISTINCT rec.titulo AS Recomendacao;
