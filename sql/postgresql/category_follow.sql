-- digg.one (PostgreSQL): members follow categories (classes/sevenxdiggclonecategoryfollow.php). Install once:
--   psql <database> -f extension/sevenx_diggclone/sql/postgresql/category_follow.sql
-- The statements the kernel's eZDbSchema generates from sql/mysql/category_follow.sql, with the primary key in
-- CREATE TABLE and IF NOT EXISTS, so every statement can run again.

CREATE SEQUENCE IF NOT EXISTS sevenx_digg_category_follow_id_seq
  START 1
  INCREMENT 1
  MAXVALUE 9223372036854775807
  MINVALUE 1
  CACHE 1;

CREATE TABLE IF NOT EXISTS sevenx_digg_category_follow (
  created integer DEFAULT 0 NOT NULL,
  id integer DEFAULT nextval('sevenx_digg_category_follow_id_seq'::text) NOT NULL,
  node_id integer DEFAULT 0 NOT NULL,
  user_id integer DEFAULT 0 NOT NULL,
  PRIMARY KEY ( id )
);

CREATE INDEX IF NOT EXISTS sevenx_digg_category_follow_node ON sevenx_digg_category_follow USING btree ( node_id );

CREATE UNIQUE INDEX IF NOT EXISTS sevenx_digg_category_follow_user_node ON sevenx_digg_category_follow USING btree ( user_id, node_id );
