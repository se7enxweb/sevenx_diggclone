-- digg.one (owner request 2026-12-09): members follow categories (classes/sevenxdiggclonecategoryfollow.php).
-- One row per member and category node; the follow and unfollow of /c and /diggcat/my write here.
CREATE TABLE IF NOT EXISTS sevenx_digg_category_follow (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL DEFAULT 0,
  node_id INT NOT NULL DEFAULT 0,
  created INT NOT NULL DEFAULT 0,
  PRIMARY KEY ( id ),
  UNIQUE KEY sevenx_digg_category_follow_user_node ( user_id, node_id ),
  KEY sevenx_digg_category_follow_node ( node_id )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
