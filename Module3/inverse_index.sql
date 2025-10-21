-- Active: 1760457671571@@localhost@5432@testdb
DROP TABLE IF EXISTS docs;
DROP TABLE IF EXISTS docs_gin;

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

-- Populate inverse index using text to string and unnest 
INSERT INTO docs_gin(keyword, doc_id)
SELECT DISTINCT unnest(string_to_array(doc,' ')), id FROM docs;


-- Select statements 
SELECT * from docs_gin;

-- Ejemplo clase 

-- Descompone los textos en keywords y ids relacionadas al texto donde estan 
-- pero sin eliminar duplicados a menos que agrege el DISTINCT
-- aca arma toda la tabla como una temporal view 
SELECT DISTINCT id, s.keyword AS keyword
FROM docs AS D, unnest(string_to_array(doc,' ')) s(keyword)
ORDER BY id;

-- Find all the documents that contain the keyword 'SQL'
SELECT DISTINCT doc FROM docs AS D
JOIN docs_gin AS G ON D.id = G.doc_id
WHERE G.keyword = 'SQL';


--Para match more than one keyword si matches any of the keywords
SELECT DISTINCT doc FROM docs AS D
JOIN docs_gin AS G ON D.id = G.doc_id
WHERE G.keyword IN ('SQL', 'UMSI');

-- Match a phrase 

SELECT DISTINCT doc FROM docs AS D
JOIN docs_gin AS G ON D.id = G.doc_id
WHERE G.keyword = ANY (string_to_array('I wanna learn', ' '));


-- Si quiero solo la ID de esos documentos 
SELECT doc_id AS document_id FROM docs_gin
WHERE keyword = 'SQL' ORDER BY doc_id;