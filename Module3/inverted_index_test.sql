DROP TABLE IF EXISTS invert02;
DROP TABLE IF EXISTS docs02;
DROP TABLE IF EXISTS stop_words;
CREATE TABLE docs02 (id SERIAL, doc TEXT, PRIMARY KEY(id));

CREATE TABLE invert02 (
  keyword TEXT,
  doc_id INTEGER REFERENCES docs02(id) ON DELETE CASCADE
);
DELETE FROM invert02;

INSERT INTO docs02 (doc) VALUES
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

CREATE TABLE stop_words (word TEXT unique);

INSERT INTO stop_words (word) VALUES 
('i'), ('a'), ('about'), ('an'), ('are'), ('as'), ('at'), ('be'), 
('by'), ('com'), ('for'), ('from'), ('how'), ('in'), ('is'), ('it'), ('of'), 
('on'), ('or'), ('that'), ('the'), ('this'), ('to'), ('was'), ('what'), 
('when'), ('where'), ('who'), ('will'), ('with');


INSERT INTO invert02(doc_id,keyword)
SELECT DISTINCT id, s.keyword AS keyword
FROM docs02 AS D, unnest(string_to_array(lower(doc),' ')) s(keyword)
WHERE s.keyword NOT IN (SELECT word FROM stop_words)
ORDER BY id;

SELECT keyword, doc_id FROM invert02 ORDER BY keyword, doc_id LIMIT 10;