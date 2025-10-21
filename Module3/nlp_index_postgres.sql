-- Active: 1760457671571@@localhost@5432@testdb
DROP INDEX IF EXISTS gin1;

CREATE INDEX gin1 ON docs USING gin(to_tsvector('english',doc));

EXPLAIN ANALYZE SELECT id, doc 
FROM docs
WHERE to_tsquery('english', 'process & language') @@ to_tsvector('english', doc);