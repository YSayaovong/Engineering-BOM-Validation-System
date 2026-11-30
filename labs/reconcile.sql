-- SQLite lab; synthetic single-level BOM exports. Run against a fresh database.
CREATE TABLE engineering(part TEXT, revision TEXT, qty INTEGER CHECK(qty>0));
CREATE TABLE manufacturing(part TEXT, revision TEXT, qty INTEGER CHECK(qty>0));
INSERT INTO engineering VALUES ('P100','A',2),('P200','B',1),('P300','A',4);
INSERT INTO manufacturing VALUES ('P100','B',3),('P200','B',1),('P400','A',1),('P400','A',1);
WITH counts AS (SELECT 'engineering' AS source,part,count(*) AS n FROM engineering GROUP BY part UNION ALL SELECT 'manufacturing',part,count(*) FROM manufacturing GROUP BY part)
SELECT * FROM counts WHERE n>1;
SELECT e.part,'MISSING_IN_MANUFACTURING' AS issue FROM engineering e WHERE NOT EXISTS(SELECT 1 FROM manufacturing m WHERE m.part=e.part) GROUP BY e.part
UNION ALL SELECT m.part,'MISSING_IN_ENGINEERING' FROM manufacturing m WHERE NOT EXISTS(SELECT 1 FROM engineering e WHERE e.part=m.part) GROUP BY m.part;
WITH e AS (SELECT part,min(revision) revision,min(qty) qty FROM engineering GROUP BY part HAVING count(*)=1), m AS (SELECT part,min(revision) revision,min(qty) qty FROM manufacturing GROUP BY part HAVING count(*)=1)
SELECT e.part,e.revision AS engineering_revision,m.revision AS manufacturing_revision,e.qty AS engineering_qty,m.qty AS manufacturing_qty FROM e JOIN m USING(part) WHERE e.revision<>m.revision OR e.qty<>m.qty;
-- Expected: duplicate P400; missing P300 and P400; mismatch P100 (revision and quantity).
