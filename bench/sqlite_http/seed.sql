WITH RECURSIVE ids(i) AS (
  VALUES(1)
  UNION ALL SELECT i + 1 FROM ids WHERE i < 20
)
INSERT INTO posts (id, title, body)
SELECT i, 'Meeting ' || i, 'Open to members' FROM ids;
