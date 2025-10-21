-- Active: 1760457671571@@localhost@5432@testdb
DROP TABLE IF EXISTS jtrack CASCADE;
;
CREATE TABLE IF NOT EXISTS jtrack (id SERIAL, body JSONB);

-- \copy jtrack(body) FROM 'library.jstxt' WITH (FORMAT CSV) QUOTE E'\x01' DELIMITER E'\x02'
-- ES UN COMANDO DE psql PARA IMPORTAR DATOS DESDE UN ARCHIVO EXTERNO solo se puede ejecutar en psql, en la terminal


SELECT * FROM jtrack LIMIT 5;
SELECT pg_typeof(body) FROM jtrack LIMIT 1;
SELECT body->>'name' FROM jtrack LIMIT 5;

-- Could we use parenthesis and cast to convert to text?
SELECT pg_typeof(body->'name') FROM jtrack LIMIT 1;
SELECT pg_typeof(body->'name'::text) FROM jtrack LIMIT 1;
SELECT pg_typeof(body->'name')::text FROM jtrack LIMIT 1;

-- ESTE ES EL UNICO QUE CASTEA EL RESULTADO A TEXT 
SELECT pg_typeof((body->'name')::text) FROM jtrack LIMIT 1;

-- Yes we could, but why even try?
SELECT pg_typeof(body->>'name') FROM jtrack LIMIT 1;

SELECT MAX((body->>'count')::int) FROM jtrack;

SELECT body->>'name' AS name FROM jtrack ORDER BY (body->>'count')::int DESC LIMIT 5;

-- Yes you need the cast even though it is an integer in the JSON :(
SELECT pg_typeof(body->'count') FROM jtrack LIMIT 1;
SELECT pg_typeof(body->>'count') FROM jtrack LIMIT 1;

-- Look into JSON for a value
SELECT COUNT(*) FROM jtrack WHERE body->>'name' = 'Summer Nights';

-- Ask if the body contains a key/value pair
SELECT COUNT(*) FROM jtrack WHERE body @> '{"name": "Summer Nights"}';
SELECT COUNT(*) FROM jtrack WHERE body @> ('{"name": "Summer Nights"}'::jsonb);

-- Adding something to the JSONB column
UPDATE jtrack SET body = body || '{"favorite": "yes"}' WHERE (body->'count')::int > 200;

-- Should see some with and without "favorite"
SELECT body FROM jtrack WHERE (body->'count')::int > 160 LIMIT 5;

-- We have an operator to check is a tag is present
SELECT COUNT(*) FROM jtrack WHERE body ? 'favorite';

-- Lets throw some bulk into the table
INSERT INTO jtrack (body) 
SELECT ('{ "type": "Neon", "series": "24 Hours of Lemons", "number": ' || generate_series(1000,5000) || '}')::jsonb;

-- Prepare three indexes...
DROP INDEX jtrack_btree;
DROP INDEX jtrack_gin;
DROP INDEX jtrack_gin_path_ops;

CREATE INDEX jtrack_btree ON jtrack USING BTREE ((body->>'name'));
CREATE INDEX jtrack_gin ON jtrack USING gin (body);
CREATE INDEX jtrack_gin_path_ops ON jtrack USING gin (body jsonb_path_ops);

-- See which query uses which index
EXPLAIN SELECT COUNT(*) FROM jtrack WHERE body->>'artist' = 'Queen';
EXPLAIN SELECT COUNT(*) FROM jtrack WHERE body->>'name' = 'Summer Nights';
EXPLAIN SELECT COUNT(*) FROM jtrack WHERE body ? 'favorite';
EXPLAIN SELECT COUNT(*) FROM jtrack WHERE body @> '{"name": "Summer Nights"}';
EXPLAIN SELECT COUNT(*) FROM jtrack WHERE body @> '{"artist": "Queen"}';
EXPLAIN SELECT COUNT(*) FROM jtrack WHERE body @> '{"name": "Folsom Prison Blues", "artist": "Johnny Cash"}';


-- Updating a numeric field in JSONB

-- Failure and then success :)
SELECT (body->'count') + 1 FROM jtrack LIMIT 1;
SELECT (body->'count')::int + 1 FROM jtrack LIMIT 1;

SELECT (body->>'count')::int FROM jtrack WHERE body->>'name' = 'Summer Nights';
SELECT ( (body->>'count')::int + 1 ) FROM jtrack WHERE body->>'name' = 'Summer Nights';

UPDATE jtrack SET body = jsonb_set(body, '{ count }', ( (body->>'count')::int + 1 )::text::jsonb )
WHERE body->>'name' = 'Summer Nights';