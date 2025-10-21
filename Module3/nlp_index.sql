-- Active: 1760457671571@@localhost@5432@testdb
DROP TABLE IF EXISTS docs_gin;
DROP TABLE IF EXISTS docs;

DROP TABLE IF EXISTS stopWords;
DROP TABLE IF EXISTS docs_stems;


-- CREATE TABLES 
CREATE TABLE docs (
    id SERIAL PRIMARY KEY,
    doc TEXT NOT NULL
);
INSERT INTO docs (doc) VALUES
('This is SQL and Python and other fun teaching stuff'),
('More people should learn SQL from UMSI'),
('UMSI also teaches Python and also SQL');

CREATE TABLE docs_gin (
    keyword TEXT,
    doc_id INTEGER REFERENCES docs(id) ON DELETE CASCADE
);

CREATE TABLE  stopWords(
    word TEXT UNIQUE
);
INSERT INTO stopWords(word) VALUES 
('is'), ('and'), ('the'), ('also'), ('from'), ('should'), ('more');


-- Populate inverse index using text to string and unnest 
--INSERT INTO docs_gin(doc_id,keyword)
SELECT DISTINCT id, s.keyword AS keyword
FROM docs AS D, unnest(string_to_array(doc,' ')) s(keyword)
WHERE s.keyword NOT IN (SELECT word FROM stopWords)
ORDER BY id;
-- s(keyword) es un alias para la tabla generada por el unnest cuando uso la sintaxis FROM docs AS D, unnest(...) se crea una tabla temporal con una sola columna llamada keyword

CREATE TABLE docs_stems(
    word TEXT,
    stem TEXT
);
INSERT INTO docs_stems(word, stem) VALUES
('learning', 'learn'),
('learns', 'learn'),
('learned', 'learn'),
('teaches', 'teach'),
('teaching', 'teach'),
('taught', 'teach');

-- Armar una tabla provisoria con los stems como tercer columna 
SELECT id, keyword , stem FROM (
    SELECT DISTINCT id, s.keyword AS keyword
    FROM docs AS D, unnest(string_to_array(lower(doc),' ')) s(keyword)
    WHERE s.keyword NOT IN (SELECT word FROM stopWords)
) AS K 
LEFT JOIN docs_stems AS S ON K.keyword = S.word;

-- lo mismo pero con un CASE STATEMENT
SELECT id,
    CASE WHEN stem IS NOT NULL THEN stem ELSE keyword END AS awesome, keyword, stem
FROM (
    SELECT DISTINCT id, s.keyword AS keyword
    FROM docs AS D, unnest(string_to_array(lower(doc),' ')) s(keyword)
    WHERE s.keyword NOT IN (SELECT word FROM stopWords)
) AS K 
LEFT JOIN docs_stems AS S ON K.keyword = S.word;

-- USANDO COALESCE (funcion que devuelve el primer valor no nulo)
INSERT INTO docs_gin(doc_id, keyword)
SELECT id,
    COALESCE(stem, keyword) AS keyword
FROM (
    SELECT DISTINCT id, s.keyword AS keyword
    FROM docs AS D, unnest(string_to_array(lower(doc),' ')) s(keyword)
    WHERE s.keyword NOT IN (SELECT word FROM stopWords)
) AS K 
LEFT JOIN docs_stems AS S ON K.keyword = S.word;

-- Select statements 
SELECT * from docs_gin;

SELECT COALESCE((SELECT stem FROM docs_stems WHERE word = lower('SQL')),lower('SQL'));

-- Find all the documents that contain the keyword 'SQL'
SELECT DISTINCT doc FROM docs AS D
JOIN docs_gin AS G ON D.id = G.doc_id
WHERE G.keyword = (SELECT COALESCE((SELECT stem FROM docs_stems WHERE word = lower('SQL')),lower('SQL')));


--Para match more than one keyword si matches any of the keywords
SELECT DISTINCT doc FROM docs AS D
JOIN docs_gin AS G ON D.id = G.doc_id
WHERE G.keyword IN ('SQL', 'UMSI');

-- Match a phrase 

SELECT DISTINCT doc FROM docs AS D
JOIN docs_gin AS G ON D.id = G.doc_id
WHERE G.keyword = ANY (string_to_array(lower('I wanna teacher'), ' '));


-- Si quiero solo la ID de esos documentos 
SELECT doc_id AS document_id FROM docs_gin
WHERE keyword = 'SQL' ORDER BY doc_id;