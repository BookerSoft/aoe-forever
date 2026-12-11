-- AoE Forever dev/test data. DUMMY DATA ONLY: wipes and refills test tables.
-- Adapted from ta-forever/db totala-bootstrap.sql.
-- Test logins: Host / Guest, password 'ananab' (the client sends sha256 of the password).


SET FOREIGN_KEY_CHECKS=0;

DELETE FROM player_events;
DELETE FROM reported_user;
DELETE FROM moderation_report;
DELETE FROM teamkills;
DELETE FROM unique_id_users;
DELETE FROM uniqueid;
DELETE FROM global_rating;
DELETE FROM ladder1v1_rating;
DELETE FROM uniqueid_exempt;
DELETE FROM version_lobby;
DELETE FROM friends_and_foes;
DELETE FROM ladder_map;
DELETE FROM tutorial;
DELETE FROM map_version_review;
DELETE FROM map_version_reviews_summary;
DELETE FROM map_version;
DELETE FROM `map`;
DELETE FROM coop_map;
DELETE FROM mod_version_review;
DELETE FROM mod_version_reviews_summary;
DELETE FROM mod_version;
DELETE FROM `mod`;
DELETE FROM mod_stats;
DELETE FROM oauth_clients;
DELETE FROM updates_faf;
DELETE FROM updates_faf_files;
DELETE FROM avatars;
DELETE FROM avatars_list;
DELETE FROM ban;
DELETE FROM clan_membership;
DELETE FROM clan;
DELETE FROM game_player_stats;
DELETE FROM game_review;
DELETE FROM game_reviews_summary;
DELETE FROM game_stats;
DELETE FROM game_featuredMods;
DELETE FROM ladder_division_score;
DELETE FROM ladder_division;
DELETE FROM lobby_admin;
DELETE FROM name_history;
DELETE FROM user_group_assignment;
DELETE FROM login;
DELETE FROM email_domain_blacklist;
DELETE FROM leaderboard;
DELETE FROM matchmaker_queue;
DELETE FROM matchmaker_queue_map_pool;
DELETE FROM map_pool;
DELETE FROM map_pool_map_version;

SET FOREIGN_KEY_CHECKS=1;

-- Login table
-- Most accounts get a creation time in the past so that they pass account
-- age check.
insert into login (id, login, email, password, create_time) values (1, 'Host', 'host@example.invalid', SHA2('ananab', 256), '2000-01-01 00:00:00');
insert into login (id, login, email, password, create_time) values (2, 'Guest', 'guest@example.invalid', SHA2('ananab', 256), '2000-01-01 00:00:00');


-- Permissions
insert into lobby_admin (user_id, `group`) values (1,2);
insert into user_group_assignment(user_id, group_id)  values (1, (SELECT id from user_group WHERE technical_name = 'faf_server_administrators'));
insert into user_group_assignment(user_id, group_id)  values (2, (SELECT id from user_group WHERE technical_name = 'faf_moderators_global'));

-- UniqueID_exempt
insert into uniqueid_exempt (user_id, reason) values (1, 'Because test');
insert into uniqueid_exempt (user_id, reason) values (2, 'Because test');

-- Map types. AoE/RoR maps are random-generated from a type; these are the
-- built-in types (verify list against the game). No map files are distributed.
insert into map (id, display_name, map_type, battle_type, author)
values
(1, 'Small Islands', 'FFA', 'skirmish', 1),
(2, 'Large Islands', 'FFA', 'skirmish', 1),
(3, 'Coastal', 'FFA', 'skirmish', 1),
(4, 'Continental', 'FFA', 'skirmish', 1),
(5, 'Narrows', 'FFA', 'skirmish', 1),
(6, 'Inland', 'FFA', 'skirmish', 1),
(7, 'Highland', 'FFA', 'skirmish', 1),
(8, 'Mediterranean', 'FFA', 'skirmish', 1),
(9, 'Hill Country', 'FFA', 'skirmish', 1);

insert into map_version (id, description, max_players, width, height, version, filename, hidden, map_id)
values
(1, 'Small Islands (random map)', 8, 0, 0, 1, 'aoe/small_islands', 0, 1),
(2, 'Large Islands (random map)', 8, 0, 0, 1, 'aoe/large_islands', 0, 2),
(3, 'Coastal (random map)', 8, 0, 0, 1, 'aoe/coastal', 0, 3),
(4, 'Continental (random map)', 8, 0, 0, 1, 'aoe/continental', 0, 4),
(5, 'Narrows (random map)', 8, 0, 0, 1, 'aoe/narrows', 0, 5),
(6, 'Inland (random map)', 8, 0, 0, 1, 'aoe/inland', 0, 6),
(7, 'Highland (random map)', 8, 0, 0, 1, 'aoe/highland', 0, 7),
(8, 'Mediterranean (random map)', 8, 0, 0, 1, 'aoe/mediterranean', 0, 8),
(9, 'Hill Country (random map)', 8, 0, 0, 1, 'aoe/hill_country', 0, 9);

-- Featured mods = game types. Technical names match launcher --gamemod (lower case).
insert into game_featuredMods (id, gamemod, name, description, publish, git_url, git_branch, file_extension, allow_override)
values (1, 'ror', 'Rise of Rome', 'Age of Empires: The Rise of Rome', 1, NULL, NULL, NULL, FALSE),
       (2, 'aoe', 'Age of Empires', 'Age of Empires (1997)', 1, NULL, NULL, NULL, FALSE),
       (3, 'aok', 'Age of Empires II', 'Age of Empires II: The Age of Kings', 1, NULL, NULL, NULL, FALSE),
       (4, 'aoc', 'The Conquerors', 'Age of Empires II: The Conquerors', 1, NULL, NULL, NULL, FALSE);

insert into leaderboard (id, technical_name, name_key, description_key)
values (1, "global", "leaderboard.global.name", "leaderboard.global.desc"),
       (2, "ladder1v1_ror", "leaderboard.ladder1v1_ror.name", "leaderboard.ladder1v1_ror.desc"),
       (3, "ladder1v1_aoe", "leaderboard.ladder1v1_aoe.name", "leaderboard.ladder1v1_aoe.desc");

insert into matchmaker_queue (id, technical_name, featured_mod_id, leaderboard_id, name_key)
values (1, "ladder1v1_ror", 1, 2, "matchmaker.queue.ladder1v1_ror"),
       (2, "ladder1v1_aoe", 2, 3, "matchmaker.queue.ladder1v1_aoe");

insert into map_pool (id, name)
values (1, "Ladder1v1 season 1");

insert into map_pool_map_version (map_pool_id, map_version_id)
values
(1,1),
(1,2),
(1,3),
(1,4),
(1,5),
(1,6),
(1,7),
(1,8),
(1,9);

insert into matchmaker_queue_map_pool (matchmaker_queue_id, map_pool_id, min_rating, max_rating)
values
(1, 1, NULL, NULL),
(2, 1, NULL, NULL);

insert into oauth_clients (id, name, client_secret, redirect_uris, default_redirect_uri, default_scope) VALUES
  ('3bc8282c-7730-11e5-8bcf-feff819cdc9f ', 'AoE Forever Client', '{noop}6035bd78-7730-11e5-8bcf-feff819cdc9f', '', '', 'read_events read_achievements upload_map');

INSERT INTO ladder_division VALUES
(1, 'League 1 - Division A', 1, 10.0),
(2, 'League 1 - Division B', 1, 30.0),
(3, 'League 1 - Division C', 1, 50.0),
(4, 'League 2 - Division D', 2, 20.0),
(5, 'League 2 - Division E', 2, 60.0),
(6, 'League 2 - Division F', 2, 100.0),
(7, 'League 3 - Division D', 3, 100.0),
(8, 'League 3 - Division E', 3, 200.0),
(9, 'League 3 - Division F', 3, 9999.0);
