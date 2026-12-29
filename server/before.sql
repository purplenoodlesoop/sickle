-- What an earlier relay left behind after a few calls with invented data.
PRAGMA user_version = 1;
PRAGMA journal_mode = WAL;
BEGIN TRANSACTION;
CREATE TABLE IF NOT EXISTS "devices"("group_id" VARCHAR NOT NULL , "id" VARCHAR NOT NULL , "public_key" BLOB NOT NULL , "sealed_name" BLOB NOT NULL , "last_seen" BIGINT NOT NULL , PRIMARY KEY("group_id", "id"));
INSERT INTO devices VALUES('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','mac',x'6b65792d6d6163',x'6e616d652d6d6163',1798507132406),
  ('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','phone',x'6b65792d70686f6e65',x'6e616d652d70686f6e65',1798507131954),
  ('bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb','mac',x'',x'',1798507132823),
  ('cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc','mac',x'',x'',1798507132253);
CREATE TABLE IF NOT EXISTS "groups"("id" VARCHAR NOT NULL , "head_seq" BIGINT NOT NULL , "closed" BOOLEAN NOT NULL , "rotate" BOOLEAN NOT NULL , PRIMARY KEY("id"));
INSERT INTO "groups" VALUES('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',5,0,0),
  ('bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',0,0,1),
  ('cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc',1,1,0);
CREATE TABLE IF NOT EXISTS "changes"("group_id" VARCHAR NOT NULL , "seq" BIGINT NOT NULL , "change_id" VARCHAR NOT NULL , "sealed" BLOB NOT NULL , PRIMARY KEY("group_id", "seq"));
INSERT INTO changes VALUES('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',4,'four',x'34'),
  ('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',5,'five',x'35');
CREATE TABLE IF NOT EXISTS "snapshots"("group_id" VARCHAR NOT NULL , "seq" BIGINT NOT NULL , "sealed" BLOB NOT NULL , PRIMARY KEY("group_id"));
INSERT INTO snapshots VALUES('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',3,x'7374617465');
CREATE TABLE IF NOT EXISTS "notices"("group_id" VARCHAR NOT NULL , "device_id" VARCHAR NOT NULL , "sealed_key" BLOB NOT NULL , PRIMARY KEY("group_id", "device_id"));
INSERT INTO notices VALUES('cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc','phone',x'6e657874');
COMMIT;
