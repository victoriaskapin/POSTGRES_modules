-- Active: 1760457671571@@localhost@5432@testdb
DROP TABLE IF EXISTS docs CASCADE;
CREATE TABLE docs (id SERIAL, doc TEXT, PRIMARY KEY(id));

DROP INDEX IF EXISTS gin1;

CREATE INDEX gin1 ON docs USING gin(string_to_array(doc,' ')array_ops);

INSERT INTO docs (doc) VALUES
('process to translate the highlevel source code into machine language'),
('and then the compiler puts the resulting machine language into a file'),
('If you have a Windows system often these executable machine language'),
('programs have a suffix of exe or dll which stand for executable'),
('and dynamic link library respectively In Linux and Macintosh there'),
('is no suffix that uniquely marks a file as executable'),
('If you were to open an executable file in a text editor it would look'),
('completely crazy and be unreadable'),
('It is not easy to read or write machine language so it is nice that we'),
('have interpreters and compilers that');

-- agrego mas docs para hacer mas interesante la busqueda
INSERT INTO docs(doc) SELECT 'Neon' || generate_series(10000,20000);

-- SELECT id, doc FROM docs WHERE to_tsvector('process') @@ to_tsquery('process');

EXPLAIN SELECT id, doc FROM docs WHERE '{ language }'<@ string_to_array(doc, ' ');