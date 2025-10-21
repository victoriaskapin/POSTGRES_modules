CREATE TABLE state (
  id SERIAL,
  name VARCHAR(128) UNIQUE,
  PRIMARY KEY(id)
);

CREATE TABLE iso (
  id SERIAL,
  name VARCHAR(128) UNIQUE,
  PRIMARY KEY(id)
);

CREATE TABLE region (
  id SERIAL,
  name VARCHAR(128) UNIQUE,
  PRIMARY KEY(id)
);

CREATE TABLE unesco (
    id SERIAL,
    name VARCHAR(256) UNIQUE,
    year INTEGER,
    category_id INTEGER REFERENCES category(id),
    state_id INTEGER REFERENCES state(id),
    iso_id INTEGER REFERENCES iso(id),
    region_id INTEGER REFERENCES region(id),
    PRIMARY KEY(id)
);

INSERT INTO category(name) SELECT DISTINCT category FROM unesco_raw;
INSERT INTO state(name) SELECT DISTINCT state FROM unesco_raw;
INSERT INTO iso(name) SELECT DISTINCT iso FROM unesco_raw;
INSERT INTO region(name) SELECT DISTINCT region FROM unesco_raw;

UPDATE unesco_raw SET category_id = (SELECT id FROM category WHERE category.name = unesco_raw.category);

UPDATE unesco_raw SET state_id = (SELECT id FROM state WHERE state.name = unesco_raw.state);

UPDATE unesco_raw SET iso_id = (SELECT id FROM iso WHERE iso.name = unesco_raw.iso);

UPDATE unesco_raw SET region_id = (SELECT id FROM region WHERE region.name = unesco_raw.region);

--INSERT INTO unesco(name, year, category_id, state_id, iso_id, region_id) SELECT (name, year, category_id, state_id, iso_id, region_id) FROM unesco_raw;

SELECT unesco.name, year, category.name, state.name, region.name, iso.name
  FROM unesco
  JOIN category ON unesco.category_id = category.id
  JOIN iso ON unesco.iso_id = iso.id
  JOIN state ON unesco.state_id = state.id
  JOIN region ON unesco.region_id = region.id
  ORDER BY iso.name, unesco.name
  LIMIT 3;



-- DOUBLE JOIN FOR A VIEW 

CREATE OR REPLACE VIEW full_library_view AS
SELECT 
    l.id,
    l.title,
    a.name AS author,
    l.year_of_publication,
    s.label AS status,
    l.rating
FROM library l
JOIN authors a ON l.author_id = a.id
JOIN status s ON l.status_id = s.id;