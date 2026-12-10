-- digg.one (owner request 2026-12-10): members follow members (classes/sevenxdiggclonememberfollow.php).
-- One row per follower and followed member; the Follow buttons of /users/members and the profiles write here.
CREATE TABLE IF NOT EXISTS sevenx_digg_member_follow (
  id INT NOT NULL AUTO_INCREMENT,
  follower_id INT NOT NULL DEFAULT 0,
  member_id INT NOT NULL DEFAULT 0,
  created INT NOT NULL DEFAULT 0,
  PRIMARY KEY ( id ),
  UNIQUE KEY sevenx_digg_member_follow_pair ( follower_id, member_id ),
  KEY sevenx_digg_member_follow_member ( member_id )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
