-- AoE Forever: full schema + reference data after TAF db migrations V1..V126 (mysqldump of MySQL 5.7, DEFINERs stripped).
-- Used by deploy/proxmox on MySQL 8 / MariaDB, where some old migrations (e.g. V38) don't parse.

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `achievement_definitions` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The ID of the achievement.',
  `order` int(10) unsigned NOT NULL COMMENT 'The order in which the achievement is displayed to the user.',
  `name_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The message key for the name of the achievement.',
  `description_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The message key for the description of the achievement.',
  `type` enum('STANDARD','INCREMENTAL') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The type of the achievement. \nPossible values are:\n"STANDARD" - Achievement is either locked or unlocked.\n"INCREMENTAL" - Achievement is incremental.',
  `total_steps` int(10) unsigned DEFAULT NULL COMMENT 'The total steps for an incremental achievement, NULL for standard achievements.',
  `revealed_icon_url` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The image URL for the revealed achievement icon.',
  `unlocked_icon_url` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The image URL for the unlocked achievement icon.',
  `initial_state` enum('HIDDEN','REVEALED') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The initial state of the achievement. \nPossible values are:\n"HIDDEN" - Achievement is hidden.\n"REVEALED" - Achievement is revealed.\n"UNLOCKED" - Achievement is unlocked.',
  `experience_points` int(10) unsigned NOT NULL COMMENT 'Experience points which will be earned when unlocking this achievement. Multiple of 5. Reference:\n5 - Easy to achieve\n20 - Medium\n50 - Hard to achieve',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_UNIQUE` (`id`),
  UNIQUE KEY `name_key_UNIQUE` (`name_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `achievement_definitions` WRITE;
/*!40000 ALTER TABLE `achievement_definitions` DISABLE KEYS */;
INSERT INTO `achievement_definitions` VALUES ('02081bb0-3b7a-4a36-99ef-5ae5d92d7146',16,'achievement.rusher.title','achievement.rusher.description','STANDARD',NULL,'http://content.faforever.com/achievements/02081bb0-3b7a-4a36-99ef-5ae5d92d7146.png','http://content.faforever.com/achievements/02081bb0-3b7a-4a36-99ef-5ae5d92d7146.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('045342e1-ae0d-4ef6-98bc-0bb54ffe00b3',41,'achievement.whatASwarm.title','achievement.whatASwarm.description','INCREMENTAL',500,'http://content.faforever.com/achievements/045342e1-ae0d-4ef6-98bc-0bb54ffe00b3.png','http://content.faforever.com/achievements/045342e1-ae0d-4ef6-98bc-0bb54ffe00b3.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('06a39447-66a3-4160-93d5-d48337b0cbb5',24,'achievement.blaze.title','achievement.blaze.description','INCREMENTAL',25,'http://content.faforever.com/achievements/06a39447-66a3-4160-93d5-d48337b0cbb5.png','http://content.faforever.com/achievements/06a39447-66a3-4160-93d5-d48337b0cbb5.png','REVEALED',25,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('06b19364-5aab-4bce-883d-975f663d2091',38,'achievement.techie.title','achievement.techie.description','INCREMENTAL',5,'http://content.faforever.com/achievements/06b19364-5aab-4bce-883d-975f663d2091.png','http://content.faforever.com/achievements/06b19364-5aab-4bce-883d-975f663d2091.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('08629902-8e18-4d92-ad14-c8ecde4a8674',12,'achievement.hattrick.title','achievement.hattrick.description','STANDARD',NULL,'http://content.faforever.com/achievements/08629902-8e18-4d92-ad14-c8ecde4a8674.png','http://content.faforever.com/achievements/08629902-8e18-4d92-ad14-c8ecde4a8674.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('10f17c75-1154-447d-a4f7-6217add0407e',37,'achievement.fieldMarshal.title','achievement.fieldMarshal.description','INCREMENTAL',50,'http://content.faforever.com/achievements/10f17c75-1154-447d-a4f7-6217add0407e.png','http://content.faforever.com/achievements/10f17c75-1154-447d-a4f7-6217add0407e.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('1a3ad9e0-53eb-47d0-9404-14dbcefbed9b',17,'achievement.ma12Striker.title','achievement.ma12Striker.description','INCREMENTAL',5,'http://content.faforever.com/achievements/1a3ad9e0-53eb-47d0-9404-14dbcefbed9b.png','http://content.faforever.com/achievements/1a3ad9e0-53eb-47d0-9404-14dbcefbed9b.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('1c8fcb6f-a5b6-497f-8b0d-ac5ac6fef408',47,'achievement.incomingRobots.title','achievement.incomingRobots.description','INCREMENTAL',50,'http://content.faforever.com/achievements/1c8fcb6f-a5b6-497f-8b0d-ac5ac6fef408.png','http://content.faforever.com/achievements/1c8fcb6f-a5b6-497f-8b0d-ac5ac6fef408.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('1f140add-b0ae-4e02-91a0-45d62b988a22',51,'achievement.alienInvasion.title','achievement.alienInvasion.description','INCREMENTAL',50,'http://content.faforever.com/achievements/1f140add-b0ae-4e02-91a0-45d62b988a22.png','http://content.faforever.com/achievements/1f140add-b0ae-4e02-91a0-45d62b988a22.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('2103e0de-1c87-4fba-bc1b-0bba66669607',62,'achievement.dontMessWitHme.title','achievement.dontMessWitHme.description','INCREMENTAL',100,'http://content.faforever.com/achievements/2103e0de-1c87-4fba-bc1b-0bba66669607.png','http://content.faforever.com/achievements/2103e0de-1c87-4fba-bc1b-0bba66669607.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('290df67c-eb01-4fe7-9e32-caae1c10442f',13,'achievement.thatWasClose.title','achievement.thatWasClose.description','STANDARD',NULL,'http://content.faforever.com/achievements/290df67c-eb01-4fe7-9e32-caae1c10442f.png','http://content.faforever.com/achievements/290df67c-eb01-4fe7-9e32-caae1c10442f.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('2d5cd544-4fc8-47b9-8ebb-e72ed6423d51',30,'achievement.seaman.title','achievement.seaman.description','INCREMENTAL',25,'http://content.faforever.com/achievements/2d5cd544-4fc8-47b9-8ebb-e72ed6423d51.png','http://content.faforever.com/achievements/2d5cd544-4fc8-47b9-8ebb-e72ed6423d51.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('305a8d34-42fd-42f3-ba91-d9f5e437a9a6',14,'achievement.topScore.title','achievement.topScore.description','STANDARD',NULL,'http://content.faforever.com/achievements/305a8d34-42fd-42f3-ba91-d9f5e437a9a6.png','http://content.faforever.com/achievements/305a8d34-42fd-42f3-ba91-d9f5e437a9a6.png','REVEALED',10,'2016-10-10 06:00:00','2016-10-10 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('31a728f8-ace9-45fa-a3f2-57084bc9e461',57,'achievement.iHaveACannon.title','achievement.iHaveACannon.description','STANDARD',NULL,'http://content.faforever.com/achievements/31a728f8-ace9-45fa-a3f2-57084bc9e461.png','http://content.faforever.com/achievements/31a728f8-ace9-45fa-a3f2-57084bc9e461.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('326493d7-ce2c-4a43-bbc8-3e990e2685a1',18,'achievement.riptide.title','achievement.riptide.description','INCREMENTAL',25,'http://content.faforever.com/achievements/326493d7-ce2c-4a43-bbc8-3e990e2685a1.png','http://content.faforever.com/achievements/326493d7-ce2c-4a43-bbc8-3e990e2685a1.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('46a6e900-88bb-4eae-92d1-4f31b53faedc',59,'achievement.soMuchResources.title','achievement.soMuchResources.description','STANDARD',NULL,'http://content.faforever.com/achievements/46a6e900-88bb-4eae-92d1-4f31b53faedc.png','http://content.faforever.com/achievements/46a6e900-88bb-4eae-92d1-4f31b53faedc.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('50260d04-90ff-45c8-816b-4ad8d7b97ecd',56,'achievement.rainmaker.title','achievement.rainmaker.description','STANDARD',NULL,'http://content.faforever.com/achievements/50260d04-90ff-45c8-816b-4ad8d7b97ecd.png','http://content.faforever.com/achievements/50260d04-90ff-45c8-816b-4ad8d7b97ecd.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('53173f4d-450c-46f0-ac59-85834cc74972',29,'achievement.landLubber.title','achievement.landLubber.description','INCREMENTAL',5,'http://content.faforever.com/achievements/53173f4d-450c-46f0-ac59-85834cc74972.png','http://content.faforever.com/achievements/53173f4d-450c-46f0-ac59-85834cc74972.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('539da20b-5026-4c49-8e22-e4a305d58845',53,'achievement.deathFromAbove.title','achievement.deathFromAbove.description','INCREMENTAL',50,'http://content.faforever.com/achievements/539da20b-5026-4c49-8e22-e4a305d58845.png','http://content.faforever.com/achievements/539da20b-5026-4c49-8e22-e4a305d58845.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('5b7ec244-58c0-40ca-9d68-746b784f0cad',5,'achievement.firstSuccess.title','achievement.firstSuccess.description','STANDARD',NULL,'http://content.faforever.com/achievements/5b7ec244-58c0-40ca-9d68-746b784f0cad.png','http://content.faforever.com/achievements/5b7ec244-58c0-40ca-9d68-746b784f0cad.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('60d1e60d-036b-491e-a992-2b18321848c2',52,'achievement.assWasher.title','achievement.assWasher.description','INCREMENTAL',50,'http://content.faforever.com/achievements/60d1e60d-036b-491e-a992-2b18321848c2.png','http://content.faforever.com/achievements/60d1e60d-036b-491e-a992-2b18321848c2.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('6a37e2fc-1609-465e-9eca-91eeda4e63c4',3,'achievement.senior.title','achievement.senior.description','INCREMENTAL',250,'http://content.faforever.com/achievements/6a37e2fc-1609-465e-9eca-91eeda4e63c4.png','http://content.faforever.com/achievements/6a37e2fc-1609-465e-9eca-91eeda4e63c4.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('6acc8bc6-1fd3-4c33-97a1-85dfed6d167a',28,'achievement.suthanus.title','achievement.suthanus.description','INCREMENTAL',50,'http://content.faforever.com/achievements/6acc8bc6-1fd3-4c33-97a1-85dfed6d167a.png','http://content.faforever.com/achievements/6acc8bc6-1fd3-4c33-97a1-85dfed6d167a.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('7aa7fc88-48a2-4e49-9cd7-35e2f6ce4cec',27,'achievement.yenzyne.title','achievement.yenzyne.description','INCREMENTAL',25,'http://content.faforever.com/achievements/7aa7fc88-48a2-4e49-9cd7-35e2f6ce4cec.png','http://content.faforever.com/achievements/7aa7fc88-48a2-4e49-9cd7-35e2f6ce4cec.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('7d6d8c55-3e2a-41d0-a97e-d35513af1ec6',19,'achievement.demolisher.title','achievement.demolisher.description','INCREMENTAL',50,'http://content.faforever.com/achievements/7d6d8c55-3e2a-41d0-a97e-d35513af1ec6.png','http://content.faforever.com/achievements/7d6d8c55-3e2a-41d0-a97e-d35513af1ec6.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('7f993f98-dbec-41a5-9c9a-5f85edf30767',25,'achievement.serenity.title','achievement.serenity.description','INCREMENTAL',50,'http://content.faforever.com/achievements/7f993f98-dbec-41a5-9c9a-5f85edf30767.png','http://content.faforever.com/achievements/7f993f98-dbec-41a5-9c9a-5f85edf30767.png','REVEALED',50,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('805f268c-88aa-4073-aa2b-ea30700f70d6',4,'achievement.addict.title','achievement.addict.description','INCREMENTAL',1000,'http://content.faforever.com/achievements/805f268c-88aa-4073-aa2b-ea30700f70d6.png','http://content.faforever.com/achievements/805f268c-88aa-4073-aa2b-ea30700f70d6.png','REVEALED',50,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('987ca192-26e1-4b96-b593-40c115451cc0',58,'achievement.makeItHail.title','achievement.makeItHail.description','STANDARD',NULL,'http://content.faforever.com/achievements/987ca192-26e1-4b96-b593-40c115451cc0.png','http://content.faforever.com/achievements/987ca192-26e1-4b96-b593-40c115451cc0.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('9ad697bb-441e-45a5-b682-b9227e8eef3e',60,'achievement.nuclearWar.title','achievement.nuclearWar.description','STANDARD',NULL,'http://content.faforever.com/achievements/9ad697bb-441e-45a5-b682-b9227e8eef3e.png','http://content.faforever.com/achievements/9ad697bb-441e-45a5-b682-b9227e8eef3e.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('a1f87fb7-67ca-4a86-afc6-f23a41b40e9f',48,'achievement.arachnologist.title','achievement.arachnologist.description','INCREMENTAL',50,'http://content.faforever.com/achievements/a1f87fb7-67ca-4a86-afc6-f23a41b40e9f.png','http://content.faforever.com/achievements/a1f87fb7-67ca-4a86-afc6-f23a41b40e9f.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('a4ade3d4-d541-473f-9788-e92339446d75',33,'achievement.wingman.title','achievement.wingman.description','INCREMENTAL',25,'http://content.faforever.com/achievements/a4ade3d4-d541-473f-9788-e92339446d75.png','http://content.faforever.com/achievements/a4ade3d4-d541-473f-9788-e92339446d75.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('a6b7dfa1-1ebc-4c6d-9305-4a9d623e1b4f',61,'achievement.drEvil.title','achievement.drEvil.description','INCREMENTAL',500,'http://content.faforever.com/achievements/a6b7dfa1-1ebc-4c6d-9305-4a9d623e1b4f.png','http://content.faforever.com/achievements/a6b7dfa1-1ebc-4c6d-9305-4a9d623e1b4f.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('a909629f-46f5-469e-afd1-192d42f55e4d',55,'achievement.itAintACity.title','achievement.itAintACity.description','INCREMENTAL',50,'http://content.faforever.com/achievements/a909629f-46f5-469e-afd1-192d42f55e4d.png','http://content.faforever.com/achievements/a909629f-46f5-469e-afd1-192d42f55e4d.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('a98fcfaf-29ac-4526-84c2-44f284518f8c',46,'achievement.flyingDeath.title','achievement.flyingDeath.description','INCREMENTAL',50,'http://content.faforever.com/achievements/a98fcfaf-29ac-4526-84c2-44f284518f8c.png','http://content.faforever.com/achievements/a98fcfaf-29ac-4526-84c2-44f284518f8c.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('ab241de5-e773-412e-b073-090da8e38c4c',50,'achievement.fatterIsBetter.title','achievement.fatterIsBetter.description','INCREMENTAL',50,'http://content.faforever.com/achievements/ab241de5-e773-412e-b073-090da8e38c4c.png','http://content.faforever.com/achievements/ab241de5-e773-412e-b073-090da8e38c4c.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('af161922-3e52-4600-9161-d850ab0fae86',21,'achievement.wagner.title','achievement.wagner.description','INCREMENTAL',25,'http://content.faforever.com/achievements/af161922-3e52-4600-9161-d850ab0fae86.png','http://content.faforever.com/achievements/af161922-3e52-4600-9161-d850ab0fae86.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('bd12277a-6604-466a-9ee6-af6908573585',4,'achievement.veteran.title','achievement.veteran.description','INCREMENTAL',500,'http://content.faforever.com/achievements/bd12277a-6604-466a-9ee6-af6908573585.png','http://content.faforever.com/achievements/bd12277a-6604-466a-9ee6-af6908573585.png','REVEALED',30,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('bd77964b-c06b-4649-bf7c-d35cb7715854',31,'achievement.admiralOfTheFleet.title','achievement.admiralOfTheFleet.description','INCREMENTAL',50,'http://content.faforever.com/achievements/bd77964b-c06b-4649-bf7c-d35cb7715854.png','http://content.faforever.com/achievements/bd77964b-c06b-4649-bf7c-d35cb7715854.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('c1ccde26-8449-4625-b769-7d8f75fa8df3',32,'achievement.wrightBrother.title','achievement.wrightBrother.description','INCREMENTAL',5,'http://content.faforever.com/achievements/c1ccde26-8449-4625-b769-7d8f75fa8df3.png','http://content.faforever.com/achievements/c1ccde26-8449-4625-b769-7d8f75fa8df3.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('c6e6039f-c543-424e-ab5f-b34df1336e81',1,'achievement.novice.title','achievement.novice.description','INCREMENTAL',10,'http://content.faforever.com/achievements/c6e6039f-c543-424e-ab5f-b34df1336e81.png','http://content.faforever.com/achievements/c6e6039f-c543-424e-ab5f-b34df1336e81.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('c964ac69-b146-43d0-bd7a-cd22144f9983',26,'achievement.thaam.title','achievement.thaam.description','INCREMENTAL',5,'http://content.faforever.com/achievements/c964ac69-b146-43d0-bd7a-cd22144f9983.png','http://content.faforever.com/achievements/c964ac69-b146-43d0-bd7a-cd22144f9983.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('cd64c5e7-b063-4543-9f52-0e87883b33a9',39,'achievement.iLoveBigToys.title','achievement.iLoveBigToys.description','INCREMENTAL',25,'http://content.faforever.com/achievements/cd64c5e7-b063-4543-9f52-0e87883b33a9.png','http://content.faforever.com/achievements/cd64c5e7-b063-4543-9f52-0e87883b33a9.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('d1d50fbb-7fe9-41b0-b667-4433704b8a2c',20,'achievement.mantis.title','achievement.mantis.description','INCREMENTAL',5,'http://content.faforever.com/achievements/d1d50fbb-7fe9-41b0-b667-4433704b8a2c.png','http://content.faforever.com/achievements/d1d50fbb-7fe9-41b0-b667-4433704b8a2c.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('d38aec23-e487-4aa2-899e-418e29ffbd36',42,'achievement.theTransporter.title','achievement.theTransporter.description','INCREMENTAL',500,'http://content.faforever.com/achievements/d38aec23-e487-4aa2-899e-418e29ffbd36.png','http://content.faforever.com/achievements/d38aec23-e487-4aa2-899e-418e29ffbd36.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('d3d2c78b-d42d-4b65-99b8-a350f119f898',15,'achievement.unbeatable.title','achievement.unbeatable.description','INCREMENTAL',10,'http://content.faforever.com/achievements/d3d2c78b-d42d-4b65-99b8-a350f119f898.png','http://content.faforever.com/achievements/d3d2c78b-d42d-4b65-99b8-a350f119f898.png','REVEALED',20,'2016-10-10 06:00:00','2016-10-10 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('d5c759fe-a1a8-4103-888d-3ba319562867',2,'achievement.junior.title','achievement.junior.description','INCREMENTAL',50,'http://content.faforever.com/achievements/d5c759fe-a1a8-4103-888d-3ba319562867.png','http://content.faforever.com/achievements/d5c759fe-a1a8-4103-888d-3ba319562867.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('d656ade4-e054-415a-a2e9-5f4105f7d724',23,'achievement.aurora.title','achievement.aurora.description','INCREMENTAL',5,'http://content.faforever.com/achievements/d656ade4-e054-415a-a2e9-5f4105f7d724.png','http://content.faforever.com/achievements/d656ade4-e054-415a-a2e9-5f4105f7d724.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('db141e87-5818-435f-80a3-08cc6f1fdac6',49,'achievement.holyCrab.title','achievement.holyCrab.description','INCREMENTAL',50,'http://content.faforever.com/achievements/db141e87-5818-435f-80a3-08cc6f1fdac6.png','http://content.faforever.com/achievements/db141e87-5818-435f-80a3-08cc6f1fdac6.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('e220d5e6-481c-4347-ac69-b6b6f956bc0f',34,'achievement.kingOfTheSkies.title','achievement.kingOfTheSkies.description','INCREMENTAL',50,'http://content.faforever.com/achievements/e220d5e6-481c-4347-ac69-b6b6f956bc0f.png','http://content.faforever.com/achievements/e220d5e6-481c-4347-ac69-b6b6f956bc0f.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('e5c63aec-20a0-4263-841d-b7bc45209713',35,'achievement.militiaman.title','achievement.militiaman.description','INCREMENTAL',5,'http://content.faforever.com/achievements/e5c63aec-20a0-4263-841d-b7bc45209713.png','http://content.faforever.com/achievements/e5c63aec-20a0-4263-841d-b7bc45209713.png','REVEALED',5,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('e603f306-ba6b-4507-9556-37a308e5a722',54,'achievement.stormySea.title','achievement.stormySea.description','INCREMENTAL',50,'http://content.faforever.com/achievements/e603f306-ba6b-4507-9556-37a308e5a722.png','http://content.faforever.com/achievements/e603f306-ba6b-4507-9556-37a308e5a722.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('e7645e7c-7456-48a8-a562-d97521498e7e',44,'achievement.deadlyBugs.title','achievement.deadlyBugs.description','INCREMENTAL',500,'http://content.faforever.com/achievements/e7645e7c-7456-48a8-a562-d97521498e7e.png','http://content.faforever.com/achievements/e7645e7c-7456-48a8-a562-d97521498e7e.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('e8af7cc9-aaa6-4d0e-8e5a-481702a83a4e',40,'achievement.experimentalist.title','achievement.experimentalist.description','INCREMENTAL',50,'http://content.faforever.com/achievements/e8af7cc9-aaa6-4d0e-8e5a-481702a83a4e.png','http://content.faforever.com/achievements/e8af7cc9-aaa6-4d0e-8e5a-481702a83a4e.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('eb1ee9ab-4828-417b-b3e8-c8281ee7a353',43,'achievement.whoNeedsSupport.title','achievement.whoNeedsSupport.description','INCREMENTAL',10,'http://content.faforever.com/achievements/eb1ee9ab-4828-417b-b3e8-c8281ee7a353.png','http://content.faforever.com/achievements/eb1ee9ab-4828-417b-b3e8-c8281ee7a353.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('ec8faec7-e3e1-436e-a1ac-9f7adc3d0387',36,'achievement.grenadier.title','achievement.grenadier.description','INCREMENTAL',25,'http://content.faforever.com/achievements/ec8faec7-e3e1-436e-a1ac-9f7adc3d0387.png','http://content.faforever.com/achievements/ec8faec7-e3e1-436e-a1ac-9f7adc3d0387.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('f0cde5d8-4933-4074-a2fb-819074d21abd',45,'achievement.noMercy.title','achievement.noMercy.description','INCREMENTAL',500,'http://content.faforever.com/achievements/f0cde5d8-4933-4074-a2fb-819074d21abd.png','http://content.faforever.com/achievements/f0cde5d8-4933-4074-a2fb-819074d21abd.png','REVEALED',10,'2016-08-08 06:00:00','2016-08-08 06:00:00');
INSERT INTO `achievement_definitions` VALUES ('ff23024e-f533-4e23-8f8f-ecc21d5283f8',22,'achievement.trebuchet.title','achievement.trebuchet.description','INCREMENTAL',50,'http://content.faforever.com/achievements/ff23024e-f533-4e23-8f8f-ecc21d5283f8.png','http://content.faforever.com/achievements/ff23024e-f533-4e23-8f8f-ecc21d5283f8.png','REVEALED',20,'2016-08-08 06:00:00','2016-08-08 06:00:00');
/*!40000 ALTER TABLE `achievement_definitions` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `achievement_statistics` (
  `achievement_id` varchar(36) NOT NULL,
  `unlockers_count` bigint(20) DEFAULT NULL,
  `unlockers_percent` decimal(26,2) DEFAULT NULL,
  `unlockers_min_duration` bigint(20) DEFAULT NULL,
  `unlockers_avg_duration` decimal(21,0) DEFAULT NULL,
  `unlockers_max_duration` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`achievement_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `achievement_statistics` WRITE;
/*!40000 ALTER TABLE `achievement_statistics` DISABLE KEYS */;
INSERT INTO `achievement_statistics` VALUES ('02081bb0-3b7a-4a36-99ef-5ae5d92d7146',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('045342e1-ae0d-4ef6-98bc-0bb54ffe00b3',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('06a39447-66a3-4160-93d5-d48337b0cbb5',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('06b19364-5aab-4bce-883d-975f663d2091',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('08629902-8e18-4d92-ad14-c8ecde4a8674',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('10f17c75-1154-447d-a4f7-6217add0407e',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('1a3ad9e0-53eb-47d0-9404-14dbcefbed9b',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('1c8fcb6f-a5b6-497f-8b0d-ac5ac6fef408',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('1f140add-b0ae-4e02-91a0-45d62b988a22',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('2103e0de-1c87-4fba-bc1b-0bba66669607',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('290df67c-eb01-4fe7-9e32-caae1c10442f',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('2d5cd544-4fc8-47b9-8ebb-e72ed6423d51',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('305a8d34-42fd-42f3-ba91-d9f5e437a9a6',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('31a728f8-ace9-45fa-a3f2-57084bc9e461',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('326493d7-ce2c-4a43-bbc8-3e990e2685a1',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('46a6e900-88bb-4eae-92d1-4f31b53faedc',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('50260d04-90ff-45c8-816b-4ad8d7b97ecd',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('53173f4d-450c-46f0-ac59-85834cc74972',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('539da20b-5026-4c49-8e22-e4a305d58845',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('5b7ec244-58c0-40ca-9d68-746b784f0cad',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('60d1e60d-036b-491e-a992-2b18321848c2',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('6a37e2fc-1609-465e-9eca-91eeda4e63c4',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('6acc8bc6-1fd3-4c33-97a1-85dfed6d167a',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('7aa7fc88-48a2-4e49-9cd7-35e2f6ce4cec',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('7d6d8c55-3e2a-41d0-a97e-d35513af1ec6',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('7f993f98-dbec-41a5-9c9a-5f85edf30767',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('805f268c-88aa-4073-aa2b-ea30700f70d6',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('987ca192-26e1-4b96-b593-40c115451cc0',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('9ad697bb-441e-45a5-b682-b9227e8eef3e',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('a1f87fb7-67ca-4a86-afc6-f23a41b40e9f',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('a4ade3d4-d541-473f-9788-e92339446d75',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('a6b7dfa1-1ebc-4c6d-9305-4a9d623e1b4f',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('a909629f-46f5-469e-afd1-192d42f55e4d',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('a98fcfaf-29ac-4526-84c2-44f284518f8c',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('ab241de5-e773-412e-b073-090da8e38c4c',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('af161922-3e52-4600-9161-d850ab0fae86',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('bd12277a-6604-466a-9ee6-af6908573585',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('bd77964b-c06b-4649-bf7c-d35cb7715854',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('c1ccde26-8449-4625-b769-7d8f75fa8df3',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('c6e6039f-c543-424e-ab5f-b34df1336e81',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('c964ac69-b146-43d0-bd7a-cd22144f9983',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('cd64c5e7-b063-4543-9f52-0e87883b33a9',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('d1d50fbb-7fe9-41b0-b667-4433704b8a2c',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('d38aec23-e487-4aa2-899e-418e29ffbd36',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('d3d2c78b-d42d-4b65-99b8-a350f119f898',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('d5c759fe-a1a8-4103-888d-3ba319562867',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('d656ade4-e054-415a-a2e9-5f4105f7d724',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('db141e87-5818-435f-80a3-08cc6f1fdac6',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('e220d5e6-481c-4347-ac69-b6b6f956bc0f',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('e5c63aec-20a0-4263-841d-b7bc45209713',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('e603f306-ba6b-4507-9556-37a308e5a722',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('e7645e7c-7456-48a8-a562-d97521498e7e',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('e8af7cc9-aaa6-4d0e-8e5a-481702a83a4e',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('eb1ee9ab-4828-417b-b3e8-c8281ee7a353',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('ec8faec7-e3e1-436e-a1ac-9f7adc3d0387',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('f0cde5d8-4933-4074-a2fb-819074d21abd',0,0.00,NULL,NULL,NULL);
INSERT INTO `achievement_statistics` VALUES ('ff23024e-f533-4e23-8f8f-ecc21d5283f8',0,0.00,NULL,NULL,NULL);
/*!40000 ALTER TABLE `achievement_statistics` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `avatars` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `idUser` mediumint(8) unsigned NOT NULL,
  `idAvatar` int(10) unsigned NOT NULL,
  `selected` tinyint(1) NOT NULL DEFAULT '0',
  `expires_at` timestamp NULL DEFAULT NULL COMMENT 'If null the avatar is permanent',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `idUser` (`idUser`,`idAvatar`),
  KEY `friendCnst` (`idAvatar`),
  CONSTRAINT `avatars_ibfk_1` FOREIGN KEY (`idUser`) REFERENCES `login` (`id`),
  CONSTRAINT `avatars_ibfk_2` FOREIGN KEY (`idAvatar`) REFERENCES `avatars_list` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2483 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Assign avatars (avatars_list) to users (login)';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `avatars` WRITE;
/*!40000 ALTER TABLE `avatars` DISABLE KEYS */;
/*!40000 ALTER TABLE `avatars` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `avatars_list` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `tooltip` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `filename` varchar(212) COLLATE utf8mb4_unicode_ci NOT NULL,
  `url` varchar(255) COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS (concat('https://content.faforever.com/faf/avatars/',`filename`)) VIRTUAL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `filename` (`filename`,`tooltip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='List of all available avatars';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `avatars_list` WRITE;
/*!40000 ALTER TABLE `avatars_list` DISABLE KEYS */;
/*!40000 ALTER TABLE `avatars_list` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ban` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `player_id` mediumint(8) unsigned NOT NULL,
  `author_id` mediumint(8) unsigned NOT NULL,
  `reason` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expires_at` datetime DEFAULT NULL COMMENT 'If null, the ban is permanent',
  `level` enum('CHAT','GLOBAL','VAULT') COLLATE utf8mb4_unicode_ci NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `report_id` int(10) unsigned DEFAULT NULL COMMENT 'The report based on which the ban was issued, is NULL if ban was not issues due to a report',
  `revoke_reason` mediumtext COLLATE utf8mb4_unicode_ci,
  `revoke_author_id` mediumint(8) unsigned DEFAULT NULL,
  `revoke_time` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`),
  KEY `report_id` (`report_id`),
  KEY `ban_revoke_author` (`author_id`),
  CONSTRAINT `ban_ibfk_1` FOREIGN KEY (`player_id`) REFERENCES `login` (`id`),
  CONSTRAINT `ban_ibfk_2` FOREIGN KEY (`author_id`) REFERENCES `login` (`id`),
  CONSTRAINT `ban_ibfk_3` FOREIGN KEY (`report_id`) REFERENCES `moderation_report` (`id`),
  CONSTRAINT `ban_revoke_author` FOREIGN KEY (`author_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='ban can be revoked, see ban_revoke';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `ban` WRITE;
/*!40000 ALTER TABLE `ban` DISABLE KEYS */;
/*!40000 ALTER TABLE `ban` ENABLE KEYS */;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `chat_ban` AS SELECT 
 1 AS `idUser`,
 1 AS `reason`,
 1 AS `expires_at`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `clan` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tag` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `founder_id` mediumint(8) unsigned DEFAULT NULL COMMENT 'The initial creator of the clan',
  `leader_id` mediumint(8) unsigned DEFAULT NULL COMMENT 'Current leader/admin of the clan',
  `description` mediumtext COLLATE utf8mb4_unicode_ci,
  `tag_color` varchar(6) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'RGB color code for the clan''s tag in chat',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `requires_invitation` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `clan_tag_uindex` (`tag`),
  UNIQUE KEY `clan_name_uindex` (`name`),
  KEY `founder_id` (`founder_id`),
  KEY `leader_id` (`leader_id`),
  CONSTRAINT `clan_ibfk_1` FOREIGN KEY (`founder_id`) REFERENCES `login` (`id`),
  CONSTRAINT `clan_ibfk_2` FOREIGN KEY (`leader_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1000 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `clan` WRITE;
/*!40000 ALTER TABLE `clan` DISABLE KEYS */;
/*!40000 ALTER TABLE `clan` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `clan_membership` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `clan_id` mediumint(8) unsigned NOT NULL,
  `player_id` mediumint(8) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `player_id` (`player_id`),
  KEY `clan_id` (`clan_id`),
  CONSTRAINT `clan_membership_ibfk_1` FOREIGN KEY (`clan_id`) REFERENCES `clan` (`id`),
  CONSTRAINT `clan_membership_ibfk_2` FOREIGN KEY (`player_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `clan_membership` WRITE;
/*!40000 ALTER TABLE `clan_membership` DISABLE KEYS */;
/*!40000 ALTER TABLE `clan_membership` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `coop_leaderboard` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `mission` smallint(6) unsigned NOT NULL,
  `gameuid` int(10) unsigned DEFAULT NULL,
  `secondary` tinyint(3) unsigned NOT NULL,
  `time` time NOT NULL,
  `player_count` tinyint(2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `gameuid` (`gameuid`),
  CONSTRAINT `coop_leaderboard_ibfk_1` FOREIGN KEY (`gameuid`) REFERENCES `game_stats` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29189 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `coop_leaderboard` WRITE;
/*!40000 ALTER TABLE `coop_leaderboard` DISABLE KEYS */;
/*!40000 ALTER TABLE `coop_leaderboard` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `coop_map` (
  `type` tinyint(3) unsigned NOT NULL,
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `version` decimal(4,0) DEFAULT NULL,
  `filename` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `filename` (`filename`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `coop_map` WRITE;
/*!40000 ALTER TABLE `coop_map` DISABLE KEYS */;
/*!40000 ALTER TABLE `coop_map` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `email_domain_blacklist` (
  `domain` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  UNIQUE KEY `domain_index` (`domain`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `email_domain_blacklist` WRITE;
/*!40000 ALTER TABLE `email_domain_blacklist` DISABLE KEYS */;
/*!40000 ALTER TABLE `email_domain_blacklist` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `event_definitions` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The ID of the event.',
  `name_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The message key for the name of the event.',
  `image_url` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The base URL for the image that represents the event.',
  `type` enum('NUMERIC','TIME') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The type of the event.\nPossible values are:\n"NUMERIC" - Event is a plain number.\n"TIME" - Event is a measure of time.',
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_UNIQUE` (`id`),
  UNIQUE KEY `name_key_UNIQUE` (`name_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `event_definitions` WRITE;
/*!40000 ALTER TABLE `event_definitions` DISABLE KEYS */;
INSERT INTO `event_definitions` VALUES ('15b6c19a-6084-4e82-ada9-6c30e282191f','event.seraphimWins',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('1b900d26-90d2-43d0-a64e-ed90b74c3704','event.uefPlays',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('225e9b2e-ae09-4ae1-a198-eca8780b0fcd','event.lostAirUnits',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('3a7b3667-0f79-4ac7-be63-ba841fd5ef05','event.lostNavalUnits',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('3dd3ed78-ce78-4006-81fd-10926738fbf3','event.lostTech1Units',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('3ebb0c4d-5e92-4446-bf52-d17ba9c5cd3c','event.builtAirUnits',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('4a929def-e347-45b4-b26d-4325a3115859','event.ranked1v1GamesPlayed',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('56b06197-1890-42d0-8b59-25e1add8dc9a','event.cybranWins',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('60bb1fc0-601b-45cd-bd26-83b1a1ac979b','event.builtEngineers',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('701ca426-0943-4931-85af-6a08d36d9aaa','event.lostExperimentals',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('7be6fdc5-7867-4467-98ce-f7244a66625a','event.uefWins',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('7f15c2be-80b7-4573-8f41-135f84773e0f','event.lostTech3Units',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('89d4f391-ed2d-4beb-a1ca-6b93db623c04','event.builtTech2Units',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('92617974-8c1f-494d-ab86-65c2a95d1486','event.builtTech3Units',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('96ccc66a-c5a0-4f48-acaa-888b00778b57','event.aeonPlays',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('a1a3fd33-abe2-4e56-800a-b72f4c925825','event.lostLandUnits',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('a6b51c26-64e6-4e7a-bda7-ea1cfe771ebb','event.aeonWins',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('a8ee4f40-1e30-447b-bc2c-b03065219795','event.builtTech1Units',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('ad193982-e7ca-465c-80b0-5493f9739559','event.cybranPlays',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('aebd750b-770b-4869-8e37-4d4cfdc480d0','event.lostTech2Units',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('b5265b42-1747-4ba1-936c-292202637ce6','event.builtNavalUnits',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('cc791f00-343c-48d4-b5b3-8900b83209c0','event.secondsPlayed',NULL,'TIME');
INSERT INTO `event_definitions` VALUES ('cfa449a6-655b-48d5-9a27-6044804fe35c','event.customGamesPlayed',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('d6a699b7-99bc-4a7f-b128-15e1e289a7b3','event.lostAcus',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('e8e99a68-de1b-4676-860d-056ad2207119','event.lostEngineers',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('ea123d7f-bb2e-4a71-bd31-88859f0c3c00','event.builtLandUnits',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('ed9fd79d-5ec7-4243-9ccf-f18c4f5baef1','event.builtExperimentals',NULL,'NUMERIC');
INSERT INTO `event_definitions` VALUES ('fefcb392-848f-4836-9683-300b283bc308','event.seraphimPlays',NULL,'NUMERIC');
/*!40000 ALTER TABLE `event_definitions` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `faction` (
  `id` tinyint(3) unsigned DEFAULT NULL,
  `name` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `faction` WRITE;
/*!40000 ALTER TABLE `faction` DISABLE KEYS */;
/*!40000 ALTER TABLE `faction` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `featured_mods_owners` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `uid` mediumint(8) unsigned NOT NULL,
  `moduid` tinyint(3) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `uid` (`uid`),
  KEY `moduid` (`moduid`),
  CONSTRAINT `featured_mods_owners_ibfk_1` FOREIGN KEY (`moduid`) REFERENCES `game_featuredMods` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `featured_mods_owners_ibfk_2` FOREIGN KEY (`uid`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `featured_mods_owners` WRITE;
/*!40000 ALTER TABLE `featured_mods_owners` DISABLE KEYS */;
/*!40000 ALTER TABLE `featured_mods_owners` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `friends_and_foes` (
  `user_id` mediumint(8) unsigned NOT NULL,
  `subject_id` mediumint(8) unsigned NOT NULL,
  `status` enum('FRIEND','FOE') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `auto_foe` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`user_id`,`subject_id`),
  KEY `friends_and_foes_subject_login_id_fk` (`subject_id`),
  CONSTRAINT `friends_and_foes_subject_login_id_fk` FOREIGN KEY (`subject_id`) REFERENCES `login` (`id`),
  CONSTRAINT `friends_and_foes_user_login_id_fk` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `friends_and_foes` WRITE;
/*!40000 ALTER TABLE `friends_and_foes` DISABLE KEYS */;
/*!40000 ALTER TABLE `friends_and_foes` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_featuredMods` (
  `id` tinyint(3) unsigned NOT NULL COMMENT 'This table is managed by Flyway. Do not manually edit records.',
  `gamemod` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `publish` tinyint(1) NOT NULL DEFAULT '0',
  `order` smallint(4) unsigned NOT NULL DEFAULT '0' COMMENT 'Order in the featured mods list',
  `git_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The git repository URL to load this mod from',
  `git_branch` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The repository branch that contains the latest version',
  `file_extension` varchar(3) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `allow_override` tinyint(1) DEFAULT NULL COMMENT 'Whether overriding an existing version is allowed (1) or not (0).',
  `deployment_webhook` mediumtext COLLATE utf8mb4_unicode_ci COMMENT 'A webhook to be called after successfull deployment',
  `install_package` longtext COLLATE utf8mb4_unicode_ci,
  `website` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `gp3_filename` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT 'rev31.gp3',
  `trueskill_env` varchar(127) COLLATE utf8mb4_unicode_ci DEFAULT '{"mu":1500, "sigma":500, "beta":240, "tau":10, "draw_probability":0.1}',
  PRIMARY KEY (`id`),
  UNIQUE KEY `mod_name_idx` (`gamemod`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_featuredMods` WRITE;
/*!40000 ALTER TABLE `game_featuredMods` DISABLE KEYS */;
/*!40000 ALTER TABLE `game_featuredMods` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_featuredMods_version` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `game_featuredMods_id` tinyint(3) unsigned NOT NULL,
  `version` varchar(10) NOT NULL,
  `ta_hash` varchar(32) DEFAULT NULL COMMENT 'Hash code based on units CRCs assigned by TotalA.exe',
  `confirmed` tinyint(1) DEFAULT '0' COMMENT 'Set if the mod/version/ta_hash combination is considered a confirmed fact',
  `observation_count` int(10) unsigned DEFAULT '0' COMMENT 'Number of games observed with this mod/version/ta_hash combination',
  `git_branch` varchar(40) DEFAULT NULL,
  `display_name` varchar(40) DEFAULT NULL,
  `comment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `game_featuredMods_id_2` (`game_featuredMods_id`,`version`,`ta_hash`),
  KEY `game_featuredMods_id` (`game_featuredMods_id`,`ta_hash`),
  CONSTRAINT `game_featuredMods_version_ibfk_1` FOREIGN KEY (`game_featuredMods_id`) REFERENCES `game_featuredMods` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_featuredMods_version` WRITE;
/*!40000 ALTER TABLE `game_featuredMods_version` DISABLE KEYS */;
/*!40000 ALTER TABLE `game_featuredMods_version` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_launch_verifier` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `login_id` mediumint(8) unsigned NOT NULL,
  `game_id` int(10) unsigned NOT NULL,
  `data` text,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `login_id` (`login_id`),
  KEY `idx_create_time` (`create_time`),
  CONSTRAINT `game_launch_verifier_ibfk_1` FOREIGN KEY (`login_id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_launch_verifier` WRITE;
/*!40000 ALTER TABLE `game_launch_verifier` DISABLE KEYS */;
/*!40000 ALTER TABLE `game_launch_verifier` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_player_stats` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `gameId` int(10) unsigned NOT NULL,
  `playerId` mediumint(8) unsigned NOT NULL,
  `AI` tinyint(1) NOT NULL,
  `faction` tinyint(3) unsigned NOT NULL,
  `color` tinyint(4) NOT NULL,
  `team` tinyint(3) NOT NULL,
  `place` tinyint(3) unsigned NOT NULL,
  `mean` float NOT NULL,
  `deviation` float unsigned NOT NULL,
  `after_mean` float DEFAULT NULL,
  `after_deviation` float unsigned DEFAULT NULL,
  `score` tinyint(3) DEFAULT NULL,
  `scoreTime` timestamp NULL DEFAULT NULL,
  `result` enum('VICTORY','DEFEAT','DRAW','MUTUAL_DRAW','UNKNOWN','CONFLICTING') COLLATE utf8mb4_unicode_ci DEFAULT 'UNKNOWN',
  PRIMARY KEY (`id`),
  KEY `playerId` (`playerId`),
  KEY `gameIdIdx` (`gameId`),
  KEY `game_player_stats_AI_index` (`AI`),
  KEY `game_player_stats_faction_index` (`faction`),
  KEY `game_player_stats_scoreTime_index` (`scoreTime`),
  CONSTRAINT `fk_game_player_stats_player` FOREIGN KEY (`playerId`) REFERENCES `login` (`id`),
  CONSTRAINT `game_id_fk` FOREIGN KEY (`gameId`) REFERENCES `game_stats` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9609268 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_player_stats` WRITE;
/*!40000 ALTER TABLE `game_player_stats` DISABLE KEYS */;
/*!40000 ALTER TABLE `game_player_stats` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_review` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `game_id` int(10) unsigned NOT NULL,
  `user_id` mediumint(8) unsigned NOT NULL,
  `score` tinyint(4) NOT NULL,
  `text` mediumtext COLLATE utf8mb4_unicode_ci,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_game_user` (`game_id`,`user_id`),
  KEY `user_id_to_login` (`user_id`),
  CONSTRAINT `game_review_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`),
  CONSTRAINT `game_review_ibfk_2` FOREIGN KEY (`game_id`) REFERENCES `game_stats` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_review` WRITE;
/*!40000 ALTER TABLE `game_review` DISABLE KEYS */;
/*!40000 ALTER TABLE `game_review` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_game_reviews_summary_after_insert
AFTER INSERT ON game_review
FOR EACH ROW
  BEGIN
    CALL update_game_reviews_summary(NEW.game_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_game_reviews_summary_after_update
AFTER UPDATE ON game_review
FOR EACH ROW
  BEGIN
    CALL update_game_reviews_summary(NEW.game_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_game_reviews_summary_after_delete
AFTER DELETE ON game_review
FOR EACH ROW
  BEGIN
    CALL update_game_reviews_summary(OLD.game_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_reviews_summary` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `game_id` int(10) unsigned NOT NULL,
  `positive` float NOT NULL COMMENT 'The ''positive'' share of the rating',
  `negative` float NOT NULL COMMENT 'The ''negative'' share of the rating',
  `score` float NOT NULL COMMENT 'The sum of all scores',
  `reviews` int(11) NOT NULL COMMENT 'The sum of all ''negative'' and ''positive'' shares. Equals to the number of reviews.',
  `lower_bound` float NOT NULL COMMENT 'Lower bound of Wilson score confidence interval for a Bernoulli parameter',
  PRIMARY KEY (`id`),
  UNIQUE KEY `game_id` (`game_id`),
  CONSTRAINT `game_reviews_summary_game` FOREIGN KEY (`game_id`) REFERENCES `game_stats` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Summary of all game reviews. Entries are created and updated by triggers.';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_reviews_summary` WRITE;
/*!40000 ALTER TABLE `game_reviews_summary` DISABLE KEYS */;
/*!40000 ALTER TABLE `game_reviews_summary` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_stats` (
  `id` int(10) unsigned NOT NULL,
  `startTime` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `endTime` timestamp NULL DEFAULT NULL,
  `replay_ticks` int(10) unsigned DEFAULT NULL COMMENT 'The total number of ticks present in the replay. The SCFA tick rate is 10 ticks/second',
  `gameType` enum('0','1','2','3') COLLATE utf8mb4_unicode_ci NOT NULL,
  `gameMod` tinyint(3) unsigned NOT NULL,
  `host` mediumint(8) unsigned NOT NULL,
  `mapId` mediumint(8) unsigned DEFAULT NULL,
  `gameName` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `validity` tinyint(3) unsigned NOT NULL,
  `replay_available` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'If false, no replay is available for download. The replay server needs to set this field to true once replay is written to disk.',
  `replay_meta` longtext COLLATE utf8mb4_unicode_ci,
  `tada_available` tinyint(4) DEFAULT '0',
  `replay_hidden` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `startTime` (`startTime`),
  KEY `fk_game_stats_host` (`host`),
  KEY `game_stats_endTime_index` (`endTime`),
  KEY `game_stats_gameMod_index` (`gameMod`),
  KEY `game_stats_gameName_index` (`gameName`),
  KEY `game_stats_gameType_index` (`gameType`),
  KEY `game_stats_mapId_index` (`mapId`),
  KEY `game_stats_validity_index` (`validity`),
  KEY `validity_gameMod_endTime` (`validity`,`gameMod`,`endTime`),
  CONSTRAINT `fk_game_stats_host` FOREIGN KEY (`host`) REFERENCES `login` (`id`),
  CONSTRAINT `game_stats_game_featuredMods_id_fk` FOREIGN KEY (`gameMod`) REFERENCES `game_featuredMods` (`id`),
  CONSTRAINT `game_stats_game_validity_id_fk` FOREIGN KEY (`validity`) REFERENCES `game_validity` (`id`),
  CONSTRAINT `mapid_fkey` FOREIGN KEY (`mapId`) REFERENCES `map_version` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_stats` WRITE;
/*!40000 ALTER TABLE `game_stats` DISABLE KEYS */;
/*!40000 ALTER TABLE `game_stats` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER map_play_count AFTER INSERT ON faf.game_stats FOR EACH ROW
BEGIN
	IF NEW.mapId IS NOT NULL THEN
		INSERT INTO table_map_features(map_id,voters,times_played)
		VALUES (NEW.mapId, '', 1)
		ON DUPLICATE KEY UPDATE times_played = (times_played +1);
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `game_validity` (
  `id` tinyint(3) unsigned NOT NULL,
  `message` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_validity` WRITE;
/*!40000 ALTER TABLE `game_validity` DISABLE KEYS */;
INSERT INTO `game_validity` VALUES (0,'Valid');
INSERT INTO `game_validity` VALUES (1,'Too many desyncs');
INSERT INTO `game_validity` VALUES (2,'Only assassination mode is ranked');
INSERT INTO `game_validity` VALUES (3,'Fog of war was disabled');
INSERT INTO `game_validity` VALUES (4,'Cheats were enabled');
INSERT INTO `game_validity` VALUES (5,'Prebuilt units were enabled');
INSERT INTO `game_validity` VALUES (6,'No rush was enabled');
INSERT INTO `game_validity` VALUES (7,'Unacceptable unit restrictions were enabled');
INSERT INTO `game_validity` VALUES (8,'An unacceptable map was used');
INSERT INTO `game_validity` VALUES (9,'Game was too short (probably had a technical fault early on)');
INSERT INTO `game_validity` VALUES (10,'An unacceptable mod was used');
INSERT INTO `game_validity` VALUES (11,'Coop is not ranked');
INSERT INTO `game_validity` VALUES (12,'The players mutually agreed to a draw');
INSERT INTO `game_validity` VALUES (13,'The game was single player');
INSERT INTO `game_validity` VALUES (14,'The game was FFA');
INSERT INTO `game_validity` VALUES (15,'The game had unbalanced teams');
INSERT INTO `game_validity` VALUES (16,'No results were reported by peers');
INSERT INTO `game_validity` VALUES (17,'Team were unlocked');
INSERT INTO `game_validity` VALUES (18,'More than two teams. XvXvX+ games cannot possibly be ranked, for the same reason that FFA cannot');
INSERT INTO `game_validity` VALUES (19,'The game has at least one AI');
INSERT INTO `game_validity` VALUES (20,'Civilians were revealed');
INSERT INTO `game_validity` VALUES (21,'Difficulty was wrong');
INSERT INTO `game_validity` VALUES (22,'Expansion was disabled');
INSERT INTO `game_validity` VALUES (23,'Team spawn was not fixed');
INSERT INTO `game_validity` VALUES (24,'Unranked for another reason');
/*!40000 ALTER TABLE `game_validity` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `global_rating` (
  `id` mediumint(8) unsigned NOT NULL,
  `mean` float DEFAULT NULL,
  `deviation` float DEFAULT NULL,
  `numGames` smallint(4) unsigned NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `rating` float GENERATED ALWAYS AS ((`mean` - (3 * `deviation`))) STORED,
  PRIMARY KEY (`id`),
  KEY `rating` (`rating`),
  KEY `global_rating_idx_for_rating_distribution` (`is_active`,`numGames`,`mean`,`deviation`),
  CONSTRAINT `IdCnst` FOREIGN KEY (`id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `id_constraint` FOREIGN KEY (`id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `global_rating` WRITE;
/*!40000 ALTER TABLE `global_rating` DISABLE KEYS */;
/*!40000 ALTER TABLE `global_rating` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `global_rating_distribution` (
  `rating` double NOT NULL,
  `count` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`rating`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `global_rating_distribution` WRITE;
/*!40000 ALTER TABLE `global_rating_distribution` DISABLE KEYS */;
/*!40000 ALTER TABLE `global_rating_distribution` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `global_rating_rank_view` (
  `id` mediumint(8) unsigned NOT NULL COMMENT 'References to global_rating.id',
  `ranking` int(11) NOT NULL AUTO_INCREMENT,
  `mean` float DEFAULT NULL,
  `deviation` float DEFAULT NULL,
  `num_games` smallint(5) unsigned DEFAULT '0',
  `rating` float DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ranking` (`ranking`),
  CONSTRAINT `global_rating_rank_view_login_id_fk` FOREIGN KEY (`id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COMMENT='Materialized view including ranks (player position) for global_rating';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `global_rating_rank_view` WRITE;
/*!40000 ALTER TABLE `global_rating_rank_view` DISABLE KEYS */;
/*!40000 ALTER TABLE `global_rating_rank_view` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `group_permission` (
  `id` mediumint(8) unsigned NOT NULL COMMENT 'This table is managed by Flyway. Do not manually edit records.',
  `technical_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'hardcoded names to be used in code',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `name_key` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'name key of permission in translation table',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='List of all permissions, assigned over group assignments (group_permission_assignments)';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `group_permission` WRITE;
/*!40000 ALTER TABLE `group_permission` DISABLE KEYS */;
INSERT INTO `group_permission` VALUES (1,'READ_AUDIT_LOG','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.read_audit_log');
INSERT INTO `group_permission` VALUES (2,'READ_TEAMKILL_REPORT','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.read_teamkill_report');
INSERT INTO `group_permission` VALUES (3,'READ_ACCOUNT_PRIVATE_DETAILS','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.read_account_private_details');
INSERT INTO `group_permission` VALUES (4,'ADMIN_ACCOUNT_NOTE','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_account_note');
INSERT INTO `group_permission` VALUES (5,'ADMIN_MODERATION_REPORT','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_moderation_report');
INSERT INTO `group_permission` VALUES (6,'ADMIN_ACCOUNT_BAN','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_account_ban');
INSERT INTO `group_permission` VALUES (7,'ADMIN_CLAN','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_clan');
INSERT INTO `group_permission` VALUES (8,'WRITE_COOP_MISSION','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_coop_mission');
INSERT INTO `group_permission` VALUES (9,'WRITE_AVATAR','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_avatar');
INSERT INTO `group_permission` VALUES (10,'WRITE_MATCHMAKER_POOL','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_matchmaker_pool');
INSERT INTO `group_permission` VALUES (11,'WRITE_MATCHMAKER_MAP','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_matchmaker_map');
INSERT INTO `group_permission` VALUES (12,'WRITE_EMAIL_DOMAIN_BAN','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_email_domain_ban');
INSERT INTO `group_permission` VALUES (13,'ADMIN_VOTE','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_vote');
INSERT INTO `group_permission` VALUES (14,'WRITE_USER_GROUP','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_user_group');
INSERT INTO `group_permission` VALUES (15,'READ_USER_GROUP','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.read_user_group');
INSERT INTO `group_permission` VALUES (16,'WRITE_TUTORIAL','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_tutorial');
INSERT INTO `group_permission` VALUES (17,'WRITE_NEWS_POST','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_news_post');
INSERT INTO `group_permission` VALUES (18,'WRITE_OAUTH_CLIENT','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_oauth_client');
INSERT INTO `group_permission` VALUES (19,'ADMIN_MAP','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_map');
INSERT INTO `group_permission` VALUES (20,'ADMIN_MOD','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_mod');
INSERT INTO `group_permission` VALUES (21,'WRITE_MESSAGE','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.write_message');
INSERT INTO `group_permission` VALUES (22,'ADMIN_KICK_SERVER','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_kick_server');
INSERT INTO `group_permission` VALUES (23,'ADMIN_BROADCAST_MESSAGE','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_broadcast_message');
INSERT INTO `group_permission` VALUES (24,'ADMIN_JOIN_CHANNEL','2026-12-06 16:30:50','2026-12-06 16:30:50','permission_group.admin_join_channel');
/*!40000 ALTER TABLE `group_permission` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `group_permission_assignment` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `group_id` mediumint(8) unsigned NOT NULL,
  `permission_id` mediumint(8) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `group_id` (`group_id`),
  KEY `permission_id` (`permission_id`),
  CONSTRAINT `group_permission_assignment_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `user_group` (`id`),
  CONSTRAINT `group_permission_assignment_ibfk_2` FOREIGN KEY (`permission_id`) REFERENCES `group_permission` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=105 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Connects groups (user_group) and permissions (group_permission)';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `group_permission_assignment` WRITE;
/*!40000 ALTER TABLE `group_permission_assignment` DISABLE KEYS */;
INSERT INTO `group_permission_assignment` VALUES (1,2,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (2,3,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (3,4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (4,5,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (5,6,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (6,7,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (7,8,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (8,9,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (9,2,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (10,3,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (11,4,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (12,5,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (13,6,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (14,7,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (15,8,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (16,9,9,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (17,2,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (18,3,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (19,4,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (20,5,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (21,6,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (22,7,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (23,8,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (24,9,13,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (25,2,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (26,3,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (27,4,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (28,5,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (29,6,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (30,7,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (31,8,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (32,9,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (33,2,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (34,3,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (35,4,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (36,5,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (37,6,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (38,7,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (39,8,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (40,9,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (41,2,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (42,3,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (43,4,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (44,5,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (45,6,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (46,7,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (47,8,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (48,9,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (49,2,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (50,3,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (51,4,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (52,5,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (53,6,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (54,7,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (55,8,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (56,9,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (64,8,7,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (65,8,11,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (66,8,16,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (67,6,8,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (68,6,19,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (69,6,20,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (70,7,2,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (71,28,2,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (72,7,3,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (73,28,3,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (74,7,4,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (75,28,4,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (76,7,5,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (77,28,5,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (78,7,6,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (79,28,6,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (80,7,12,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (81,28,12,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (85,11,1,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (86,11,12,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (87,11,14,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (88,11,15,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (89,11,16,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (90,11,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (91,11,21,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (93,11,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (95,28,22,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (96,28,23,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (98,11,22,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (99,11,23,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (101,30,17,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (102,11,24,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (103,28,24,'2026-12-06 16:30:50','2026-12-06 16:30:50');
INSERT INTO `group_permission_assignment` VALUES (104,30,24,'2026-12-06 16:30:50','2026-12-06 16:30:50');
/*!40000 ALTER TABLE `group_permission_assignment` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `gw_game_player_stats` (
  `game_player_stats_id` bigint(20) unsigned NOT NULL,
  `gw_faction` varchar(16) NOT NULL,
  `gw_rank` tinyint(3) unsigned NOT NULL,
  PRIMARY KEY (`game_player_stats_id`),
  CONSTRAINT `fk_gw_game_player_stats_id` FOREIGN KEY (`game_player_stats_id`) REFERENCES `game_player_stats` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `gw_game_player_stats` WRITE;
/*!40000 ALTER TABLE `gw_game_player_stats` DISABLE KEYS */;
/*!40000 ALTER TABLE `gw_game_player_stats` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `gw_game_stats` (
  `game_id` int(10) unsigned NOT NULL,
  `galaxy` varchar(64) NOT NULL,
  `iteration` int(10) unsigned NOT NULL DEFAULT '1',
  `planet_id` int(11) NOT NULL,
  PRIMARY KEY (`game_id`),
  KEY `idx_gw_game_stats_planet` (`galaxy`,`iteration`,`planet_id`),
  CONSTRAINT `fk_gw_game_stats_game_id` FOREIGN KEY (`game_id`) REFERENCES `game_stats` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `gw_game_stats` WRITE;
/*!40000 ALTER TABLE `gw_game_stats` DISABLE KEYS */;
/*!40000 ALTER TABLE `gw_game_stats` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `jwt_users` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `public_key` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username_UNIQUE` (`username`),
  UNIQUE KEY `id_UNIQUE` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `jwt_users` WRITE;
/*!40000 ALTER TABLE `jwt_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `jwt_users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ladder1v1_rating` (
  `id` mediumint(8) unsigned NOT NULL,
  `mean` float DEFAULT NULL,
  `deviation` float DEFAULT NULL,
  `numGames` smallint(4) unsigned NOT NULL DEFAULT '0',
  `winGames` smallint(4) unsigned NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `rating` float GENERATED ALWAYS AS ((`mean` - (3 * `deviation`))) STORED,
  PRIMARY KEY (`id`),
  KEY `rating` (`rating`),
  KEY `ladder1v1_rating_idx_for_rating_distribution` (`is_active`,`numGames`,`mean`,`deviation`),
  CONSTRAINT `ladder1v1_rating_ibfk_1` FOREIGN KEY (`id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `ladder1v1_rating` WRITE;
/*!40000 ALTER TABLE `ladder1v1_rating` DISABLE KEYS */;
/*!40000 ALTER TABLE `ladder1v1_rating` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ladder1v1_rating_distribution` (
  `rating` double NOT NULL,
  `count` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`rating`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `ladder1v1_rating_distribution` WRITE;
/*!40000 ALTER TABLE `ladder1v1_rating_distribution` DISABLE KEYS */;
/*!40000 ALTER TABLE `ladder1v1_rating_distribution` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ladder1v1_rating_rank_view` (
  `id` mediumint(8) unsigned NOT NULL COMMENT 'References to ladder1v1_rating.id',
  `ranking` int(11) NOT NULL AUTO_INCREMENT,
  `mean` float DEFAULT NULL,
  `deviation` float DEFAULT NULL,
  `num_games` smallint(5) unsigned DEFAULT '0',
  `win_games` smallint(5) unsigned DEFAULT '0',
  `rating` float DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ranking` (`ranking`),
  CONSTRAINT `ladder1v1_rating_rank_view_login_id_fk` FOREIGN KEY (`id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COMMENT='Materialized view including ranks (player position) for ladder1v1_rating';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `ladder1v1_rating_rank_view` WRITE;
/*!40000 ALTER TABLE `ladder1v1_rating_rank_view` DISABLE KEYS */;
/*!40000 ALTER TABLE `ladder1v1_rating_rank_view` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ladder_division` (
  `id` int(10) unsigned NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `league` tinyint(3) unsigned NOT NULL,
  `threshold` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `ladder_division` WRITE;
/*!40000 ALTER TABLE `ladder_division` DISABLE KEYS */;
/*!40000 ALTER TABLE `ladder_division` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ladder_division_score` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `season` mediumint(8) unsigned NOT NULL,
  `user_id` mediumint(8) unsigned NOT NULL,
  `league` tinyint(1) unsigned NOT NULL,
  `score` float unsigned NOT NULL,
  `games` mediumint(8) unsigned DEFAULT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_for_season` (`season`,`user_id`),
  KEY `league` (`league`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `ladder_division_score_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `ladder_division_score` WRITE;
/*!40000 ALTER TABLE `ladder_division_score` DISABLE KEYS */;
/*!40000 ALTER TABLE `ladder_division_score` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ladder_map` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `idmap` mediumint(8) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idmap` (`idmap`),
  CONSTRAINT `ladder_map_ibfk_1` FOREIGN KEY (`idmap`) REFERENCES `map_version` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=357 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `ladder_map` WRITE;
/*!40000 ALTER TABLE `ladder_map` DISABLE KEYS */;
/*!40000 ALTER TABLE `ladder_map` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `leaderboard` (
  `id` smallint(5) unsigned NOT NULL COMMENT 'This table is managed by Flyway. Do not manually edit records.',
  `technical_name` varchar(255) NOT NULL,
  `name_key` varchar(255) NOT NULL,
  `description_key` varchar(255) NOT NULL COMMENT 'The leaderboard''s i18n description key',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `initializer_id` smallint(5) unsigned DEFAULT NULL COMMENT 'Initialize rating based on existing entries from another leaderboard.',
  `leaderboard_hidden` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `technical_name` (`technical_name`),
  KEY `initializer_id` (`initializer_id`),
  CONSTRAINT `leaderboard_ibfk_1` FOREIGN KEY (`initializer_id`) REFERENCES `leaderboard` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `leaderboard` WRITE;
/*!40000 ALTER TABLE `leaderboard` DISABLE KEYS */;
INSERT INTO `leaderboard` VALUES (1,'global','leaderboard.global.name','leaderboard.global.description','2026-12-06 16:30:50','2026-12-06 16:30:50',NULL,0);
INSERT INTO `leaderboard` VALUES (2,'ladder_1v1','leaderboard.ladder_1v1.name','leaderboard.ladder_1v1.description','2026-12-06 16:30:50','2026-12-06 16:30:50',NULL,0);
/*!40000 ALTER TABLE `leaderboard` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `leaderboard_rating` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `login_id` mediumint(8) unsigned NOT NULL,
  `mean` float NOT NULL,
  `deviation` float unsigned NOT NULL,
  `rating` float GENERATED ALWAYS AS ((`mean` - (3 * `deviation`))) STORED,
  `total_games` int(11) NOT NULL DEFAULT '0',
  `won_games` int(11) NOT NULL DEFAULT '0',
  `leaderboard_id` smallint(5) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `streak` smallint(6) DEFAULT NULL,
  `recent_scores` varchar(10) DEFAULT NULL COMMENT '0=loss, 1=draw, 2=win.  most recent first',
  `recent_mod` varchar(10) DEFAULT NULL,
  `drawn_games` int(11) DEFAULT '0',
  `lost_games` int(11) DEFAULT '0',
  `best_streak` smallint(6) DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `login_id` (`login_id`,`leaderboard_id`),
  KEY `leaderboard_id` (`leaderboard_id`),
  CONSTRAINT `leaderboard_rating_ibfk_1` FOREIGN KEY (`login_id`) REFERENCES `login` (`id`),
  CONSTRAINT `leaderboard_rating_ibfk_2` FOREIGN KEY (`leaderboard_id`) REFERENCES `leaderboard` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `leaderboard_rating` WRITE;
/*!40000 ALTER TABLE `leaderboard_rating` DISABLE KEYS */;
/*!40000 ALTER TABLE `leaderboard_rating` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `leaderboard_rating_journal` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `game_player_stats_id` bigint(20) unsigned NOT NULL,
  `leaderboard_id` smallint(5) unsigned NOT NULL,
  `rating_mean_before` float NOT NULL,
  `rating_deviation_before` float unsigned NOT NULL,
  `rating_mean_after` float NOT NULL,
  `rating_deviation_after` float unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `lookup_id` (`game_player_stats_id`,`leaderboard_id`),
  KEY `leaderboard_id` (`leaderboard_id`),
  CONSTRAINT `leaderboard_rating_journal_ibfk_1` FOREIGN KEY (`game_player_stats_id`) REFERENCES `game_player_stats` (`id`),
  CONSTRAINT `leaderboard_rating_journal_ibfk_2` FOREIGN KEY (`leaderboard_id`) REFERENCES `leaderboard` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `leaderboard_rating_journal` WRITE;
/*!40000 ALTER TABLE `leaderboard_rating_journal` DISABLE KEYS */;
/*!40000 ALTER TABLE `leaderboard_rating_journal` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `league` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `director_id` mediumint(8) unsigned NOT NULL COMMENT 'Login ID of the user who created this league',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `director_id_of_league` (`director_id`),
  CONSTRAINT `director_id_of_league` FOREIGN KEY (`director_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `league` WRITE;
/*!40000 ALTER TABLE `league` DISABLE KEYS */;
/*!40000 ALTER TABLE `league` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `league_rating_range` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `rating_from` smallint(6) DEFAULT NULL,
  `rating_to` smallint(6) DEFAULT NULL,
  `schedule_id` int(10) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `rating_schedule_of_league_rating_range` (`schedule_id`),
  CONSTRAINT `rating_schedule_of_league_rating_range` FOREIGN KEY (`schedule_id`) REFERENCES `league_schedule` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `league_rating_range` WRITE;
/*!40000 ALTER TABLE `league_rating_range` DISABLE KEYS */;
/*!40000 ALTER TABLE `league_rating_range` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `league_schedule` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `timeframe_from` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `timeframe_to` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'From when to when will the season take place',
  `director_id` mediumint(8) unsigned NOT NULL COMMENT 'Login ID of the user who''s organizing this season',
  `description` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `league_id` int(10) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `director_id_of_league_schedule` (`director_id`),
  KEY `league_of_league_schedule` (`league_id`),
  CONSTRAINT `director_id_of_league_schedule` FOREIGN KEY (`director_id`) REFERENCES `login` (`id`),
  CONSTRAINT `league_of_league_schedule` FOREIGN KEY (`league_id`) REFERENCES `league` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `league_schedule` WRITE;
/*!40000 ALTER TABLE `league_schedule` DISABLE KEYS */;
/*!40000 ALTER TABLE `league_schedule` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lobby_admin` (
  `user_id` int(11) NOT NULL,
  `group` tinyint(4) NOT NULL COMMENT '0 - no privileges; 1 - moderator, can delete/edit comments and approve broken maps reports; 2 - admin, same as moderator plus can add global bans',
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `lobby_admin` WRITE;
/*!40000 ALTER TABLE `lobby_admin` DISABLE KEYS */;
/*!40000 ALTER TABLE `lobby_admin` ENABLE KEYS */;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lobby_ban` AS SELECT 
 1 AS `idUser`,
 1 AS `reason`,
 1 AS `expires_at`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `login` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `login` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` char(77) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `steamid` bigint(20) unsigned DEFAULT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `user_agent` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_login` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_login` (`login`),
  UNIQUE KEY `unique_email` (`email`),
  UNIQUE KEY `steamid` (`steamid`)
) ENGINE=InnoDB AUTO_INCREMENT=187056 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='login';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `login` WRITE;
/*!40000 ALTER TABLE `login` DISABLE KEYS */;
/*!40000 ALTER TABLE `login` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER after_login_insert_auto_foe
AFTER INSERT ON login
FOR EACH ROW
BEGIN
    INSERT INTO friends_and_foes (user_id, subject_id, status, auto_foe)
    SELECT 
        NEW.id AS user_id, 
        faf.subject_id AS subject_id, 
        'FOE' AS status,
        1 AS auto_foe
    FROM 
        friends_and_foes faf
	JOIN
		login k ON k.id = faf.user_id
    WHERE 
        faf.status = 'FOE'
        AND faf.auto_foe=0
        AND k.update_time > NOW() - INTERVAL 100 DAY
    GROUP BY 
        faf.subject_id
    HAVING 
        COUNT(*) >= 8;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER after_login_insert_avatars
AFTER INSERT ON login
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM avatars_list WHERE id = 1) THEN
        INSERT INTO avatars (idUser, idAvatar) VALUES (NEW.id, 1);
    END IF;

    IF EXISTS (SELECT 1 FROM avatars_list WHERE id = 2) THEN
        INSERT INTO avatars (idUser, idAvatar) VALUES (NEW.id, 2);
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `login_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID for API/Elide compatibility',
  `login_id` mediumint(8) unsigned NOT NULL,
  `ip` varchar(45) NOT NULL,
  `attempts` mediumint(8) unsigned NOT NULL DEFAULT '1',
  `success` tinyint(1) NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`success`,`ip`,`login_id`),
  UNIQUE KEY `id` (`id`),
  KEY `login_id` (`login_id`),
  CONSTRAINT `login_log_ibfk_1` FOREIGN KEY (`login_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COMMENT='Log of logins to discover login attack attempts. Has to be cleaned up by the services.';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `login_log` WRITE;
/*!40000 ALTER TABLE `login_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `login_log` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `login_verifier` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `login_id` mediumint(8) unsigned NOT NULL,
  `verification_result` varchar(255) DEFAULT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `data_hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `login_id` (`login_id`),
  KEY `idx_create_time` (`create_time`),
  KEY `fk_login_verifier_data_hash` (`data_hash`),
  CONSTRAINT `fk_login_verifier_data_hash` FOREIGN KEY (`data_hash`) REFERENCES `login_verifier_datas` (`hash`),
  CONSTRAINT `login_verifier_ibfk_1` FOREIGN KEY (`login_id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `login_verifier` WRITE;
/*!40000 ALTER TABLE `login_verifier` DISABLE KEYS */;
/*!40000 ALTER TABLE `login_verifier` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `login_verifier_datas` (
  `hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `data` text NOT NULL,
  PRIMARY KEY (`hash`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `login_verifier_datas` WRITE;
/*!40000 ALTER TABLE `login_verifier_datas` DISABLE KEYS */;
/*!40000 ALTER TABLE `login_verifier_datas` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `map` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `display_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `map_type` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `battle_type` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `author` mediumint(8) unsigned DEFAULT NULL,
  `average_review_score` double NOT NULL DEFAULT '0',
  `reviews` int(11) NOT NULL DEFAULT '0',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was created.',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was updated',
  PRIMARY KEY (`id`),
  UNIQUE KEY `display_name` (`display_name`),
  KEY `author` (`author`),
  KEY `map_average_review_score_index` (`average_review_score`),
  CONSTRAINT `author` FOREIGN KEY (`author`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4466 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `map` WRITE;
/*!40000 ALTER TABLE `map` DISABLE KEYS */;
/*!40000 ALTER TABLE `map` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `map_pool` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL COMMENT 'Only to help admins with organization. Don''t show this to the user.',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COMMENT='A collection of maps, used by a matchmaker_pool for map selection';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `map_pool` WRITE;
/*!40000 ALTER TABLE `map_pool` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_pool` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `map_pool_map_version` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `map_pool_id` int(10) unsigned NOT NULL,
  `map_version_id` mediumint(8) unsigned DEFAULT NULL COMMENT 'When null the map_params will be used to generate the map',
  `weight` int(10) NOT NULL DEFAULT '1' COMMENT 'Integer relative weight to select the map. If all values equal there will be a uniform chance. Values default to 1',
  `map_params` text COMMENT 'json string which defines the type of map as well as the parameters for the map in the case of generated maps this would be the version, the generator type (e.g. neroxis), the size in pixels (e.g. 512) and the spawns',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `map_version_id` (`map_version_id`,`map_pool_id`),
  CONSTRAINT `map_pool_map_version_ibfk_1` FOREIGN KEY (`map_version_id`) REFERENCES `map_version` (`id`),
  CONSTRAINT `map_pool_map_version_ibfk_2` FOREIGN KEY (`map_version_id`) REFERENCES `map_version` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `map_pool_map_version` WRITE;
/*!40000 ALTER TABLE `map_pool_map_version` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_pool_map_version` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `map_reviews_summary` (
  `id` mediumint(8) unsigned NOT NULL,
  `map_id` mediumint(8) unsigned DEFAULT NULL,
  `positive` double DEFAULT NULL,
  `negative` double DEFAULT NULL,
  `score` double DEFAULT NULL,
  `reviews` decimal(32,0) DEFAULT NULL,
  `lower_bound` double DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `map_id` (`map_id`),
  CONSTRAINT `map_reviews_summary_ibfk_1` FOREIGN KEY (`map_id`) REFERENCES `map` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `map_reviews_summary` WRITE;
/*!40000 ALTER TABLE `map_reviews_summary` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_reviews_summary` ENABLE KEYS */;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `map_statistics` AS SELECT 
 1 AS `map_id`,
 1 AS `downloads`,
 1 AS `plays`,
 1 AS `draws`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `map_version` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `max_players` decimal(2,0) NOT NULL,
  `width` decimal(4,0) NOT NULL,
  `height` decimal(4,0) NOT NULL,
  `version` decimal(4,0) NOT NULL,
  `filename` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ranked` tinyint(1) NOT NULL DEFAULT '1',
  `hidden` tinyint(1) NOT NULL DEFAULT '0',
  `map_id` mediumint(8) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was created.',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was updated',
  `ta_hash` varchar(8) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'Hash code assigned by TotalA.exe',
  PRIMARY KEY (`id`),
  UNIQUE KEY `filename` (`filename`),
  UNIQUE KEY `map_id_version` (`map_id`,`version`),
  KEY `ta_hash` (`ta_hash`),
  CONSTRAINT `map` FOREIGN KEY (`map_id`) REFERENCES `map` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6446 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `map_version` WRITE;
/*!40000 ALTER TABLE `map_version` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_version` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `map_version_review` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `map_version_id` mediumint(8) unsigned NOT NULL,
  `user_id` mediumint(8) unsigned NOT NULL,
  `score` tinyint(4) NOT NULL,
  `text` mediumtext COLLATE utf8mb4_unicode_ci,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_map_version_user` (`map_version_id`,`user_id`),
  KEY `user_id_to_login` (`user_id`),
  CONSTRAINT `map_version_review_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`),
  CONSTRAINT `map_version_review_ibfk_2` FOREIGN KEY (`map_version_id`) REFERENCES `map_version` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `map_version_review` WRITE;
/*!40000 ALTER TABLE `map_version_review` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_version_review` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_map_version_reviews_summary_after_insert
AFTER INSERT ON map_version_review
FOR EACH ROW
  BEGIN
    CALL update_map_version_reviews_summary(NEW.map_version_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_map_version_reviews_summary_after_update
AFTER UPDATE ON map_version_review
FOR EACH ROW
  BEGIN
    CALL update_map_version_reviews_summary(NEW.map_version_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_map_version_reviews_summary_after_delete
AFTER DELETE ON map_version_review
FOR EACH ROW
  BEGIN
    CALL update_map_version_reviews_summary(OLD.map_version_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `map_version_reviews_summary` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `map_version_id` mediumint(8) unsigned NOT NULL,
  `positive` float NOT NULL COMMENT 'The ''positive'' share of the rating',
  `negative` float NOT NULL COMMENT 'The ''negative'' share of the rating',
  `score` float NOT NULL COMMENT 'The sum of all scores',
  `reviews` int(11) NOT NULL COMMENT 'The sum of all ''negative'' and ''positive'' shares. Equals to the number of reviews.',
  `lower_bound` float NOT NULL COMMENT 'Lower bound of Wilson score confidence interval for a Bernoulli parameter',
  PRIMARY KEY (`id`),
  UNIQUE KEY `map_version_id` (`map_version_id`),
  CONSTRAINT `map_version_reviews_summary_map_version` FOREIGN KEY (`map_version_id`) REFERENCES `map_version` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Summary of all map version reviews. Entries are created and updated by triggers.';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `map_version_reviews_summary` WRITE;
/*!40000 ALTER TABLE `map_version_reviews_summary` DISABLE KEYS */;
/*!40000 ALTER TABLE `map_version_reviews_summary` ENABLE KEYS */;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `map_version_statistics` AS SELECT 
 1 AS `map_version_id`,
 1 AS `downloads`,
 1 AS `plays`,
 1 AS `draws`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `matchmaker_queue` (
  `id` int(10) unsigned NOT NULL COMMENT 'This table is managed by Flyway. Do not manually edit records.',
  `technical_name` varchar(255) NOT NULL,
  `featured_mod_id` tinyint(3) unsigned NOT NULL,
  `leaderboard_id` smallint(5) unsigned NOT NULL,
  `name_key` varchar(255) NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `team_size` tinyint(3) unsigned NOT NULL DEFAULT '1',
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `technical_name` (`technical_name`),
  KEY `featured_mod_id` (`featured_mod_id`),
  KEY `leaderboard_id` (`leaderboard_id`),
  CONSTRAINT `matchmaker_queue_ibfk_1` FOREIGN KEY (`featured_mod_id`) REFERENCES `game_featuredMods` (`id`),
  CONSTRAINT `matchmaker_queue_ibfk_2` FOREIGN KEY (`leaderboard_id`) REFERENCES `leaderboard` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COMMENT='A matchmaker queue specifying which featured mod will be played, which map pools will be drawn from, and which leaderboard will be used to look up and update a player''''s rating.';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `matchmaker_queue` WRITE;
/*!40000 ALTER TABLE `matchmaker_queue` DISABLE KEYS */;
/*!40000 ALTER TABLE `matchmaker_queue` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `matchmaker_queue_game` (
  `matchmaker_queue_id` int(10) unsigned NOT NULL,
  `game_stats_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`game_stats_id`,`matchmaker_queue_id`),
  KEY `matchmaker_queue_id` (`matchmaker_queue_id`),
  CONSTRAINT `matchmaker_queue_game_ibfk_1` FOREIGN KEY (`matchmaker_queue_id`) REFERENCES `matchmaker_queue` (`id`),
  CONSTRAINT `matchmaker_queue_game_ibfk_2` FOREIGN KEY (`game_stats_id`) REFERENCES `game_stats` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `matchmaker_queue_game` WRITE;
/*!40000 ALTER TABLE `matchmaker_queue_game` DISABLE KEYS */;
/*!40000 ALTER TABLE `matchmaker_queue_game` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `matchmaker_queue_map_pool` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `matchmaker_queue_id` int(10) unsigned NOT NULL,
  `map_pool_id` int(10) unsigned NOT NULL,
  `min_rating` int(11) DEFAULT NULL,
  `max_rating` int(11) DEFAULT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `map_pool_id` (`map_pool_id`,`matchmaker_queue_id`),
  KEY `matchmaker_queue_map_pool_matchmaker_queue_id_fk` (`matchmaker_queue_id`),
  CONSTRAINT `matchmaker_queue_map_pool_map_pool_id_fk` FOREIGN KEY (`map_pool_id`) REFERENCES `map_pool` (`id`),
  CONSTRAINT `matchmaker_queue_map_pool_matchmaker_queue_id_fk` FOREIGN KEY (`matchmaker_queue_id`) REFERENCES `matchmaker_queue` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='Map sub pool of a rating range for a matchmaker queue';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `matchmaker_queue_map_pool` WRITE;
/*!40000 ALTER TABLE `matchmaker_queue_map_pool` DISABLE KEYS */;
/*!40000 ALTER TABLE `matchmaker_queue_map_pool` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `messages` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID of this entry.',
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The message resource key that identifies this entry along with language and region.',
  `language` char(2) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The language that identifies this entry along with key and region.',
  `region` char(2) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The region that identifies this entry along with key and language.',
  `value` mediumtext COLLATE utf8mb4_unicode_ci COMMENT 'The message value.',
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_UNIQUE` (`id`),
  UNIQUE KEY `key_language_region_UNIQUE` (`key`,`language`,`region`)
) ENGINE=InnoDB AUTO_INCREMENT=147 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `messages` WRITE;
/*!40000 ALTER TABLE `messages` DISABLE KEYS */;
INSERT INTO `messages` VALUES (1,'achievement.rusher.title','en','US','Rusher');
INSERT INTO `messages` VALUES (2,'achievement.rusher.description','en','US','Win a ranked 1v1 game in under 10 minutes');
INSERT INTO `messages` VALUES (3,'achievement.whatASwarm.title','en','US','What a swarm');
INSERT INTO `messages` VALUES (4,'achievement.whatASwarm.description','en','US','Build 500 Air Superiority Fighter in a single game');
INSERT INTO `messages` VALUES (5,'achievement.blaze.title','en','US','Blaze');
INSERT INTO `messages` VALUES (6,'achievement.blaze.description','en','US','Win 25 games with Aeon');
INSERT INTO `messages` VALUES (7,'achievement.techie.title','en','US','Techie');
INSERT INTO `messages` VALUES (8,'achievement.techie.description','en','US','Win 5 games with high usage of experimentals (3 or more)');
INSERT INTO `messages` VALUES (9,'achievement.hattrick.title','en','US','Hattrick');
INSERT INTO `messages` VALUES (10,'achievement.hattrick.description','en','US','Kill 3 enemies in one game and survive');
INSERT INTO `messages` VALUES (11,'achievement.fieldMarshal.title','en','US','Field marshal');
INSERT INTO `messages` VALUES (12,'achievement.fieldMarshal.description','en','US','Win 50 games with land dominant army');
INSERT INTO `messages` VALUES (13,'achievement.ma12Striker.title','en','US','MA12 Striker');
INSERT INTO `messages` VALUES (14,'achievement.ma12Striker.description','en','US','Win 5 games with UEF');
INSERT INTO `messages` VALUES (15,'achievement.incomingRobots.title','en','US','Incoming robots');
INSERT INTO `messages` VALUES (16,'achievement.incomingRobots.description','en','US','Build 50 Galactic Colossus in total');
INSERT INTO `messages` VALUES (17,'achievement.alienInvasion.title','en','US','Alien invasion');
INSERT INTO `messages` VALUES (18,'achievement.alienInvasion.description','en','US','Build 50 Ythothas in total');
INSERT INTO `messages` VALUES (19,'achievement.dontMessWitHme.title','en','US','Don\'t mess with me');
INSERT INTO `messages` VALUES (20,'achievement.dontMessWitHme.description','en','US','Kill 100 ACUs in total');
INSERT INTO `messages` VALUES (21,'achievement.thatWasClose.title','en','US','That was close');
INSERT INTO `messages` VALUES (22,'achievement.thatWasClose.description','en','US','Survive despite your ACU\'s health got below 500hp');
INSERT INTO `messages` VALUES (23,'achievement.seaman.title','en','US','Seaman');
INSERT INTO `messages` VALUES (24,'achievement.seaman.description','en','US','Win 25 games with navy dominant army');
INSERT INTO `messages` VALUES (25,'achievement.topScore.title','en','US','Top score');
INSERT INTO `messages` VALUES (26,'achievement.topScore.description','en','US','Be the top scoring player in a game with at least 8 players');
INSERT INTO `messages` VALUES (27,'achievement.iHaveACannon.title','en','US','I have a cannon');
INSERT INTO `messages` VALUES (28,'achievement.iHaveACannon.description','en','US','Win a game building a Mavor');
INSERT INTO `messages` VALUES (29,'achievement.riptide.title','en','US','Riptide');
INSERT INTO `messages` VALUES (30,'achievement.riptide.description','en','US','Win 25 games with UEF');
INSERT INTO `messages` VALUES (31,'achievement.soMuchResources.title','en','US','So much resources');
INSERT INTO `messages` VALUES (32,'achievement.soMuchResources.description','en','US','Win a game building a Paragon');
INSERT INTO `messages` VALUES (33,'achievement.rainmaker.title','en','US','Rainmaker');
INSERT INTO `messages` VALUES (34,'achievement.rainmaker.description','en','US','Win a game building a Salvation');
INSERT INTO `messages` VALUES (35,'achievement.landLubber.title','en','US','Landlubber');
INSERT INTO `messages` VALUES (36,'achievement.landLubber.description','en','US','Win 5 games with navy dominant army');
INSERT INTO `messages` VALUES (37,'achievement.deathFromAbove.title','en','US','Death from above');
INSERT INTO `messages` VALUES (38,'achievement.deathFromAbove.description','en','US','Build 50 CZARs in total');
INSERT INTO `messages` VALUES (39,'achievement.firstSuccess.title','en','US','First success');
INSERT INTO `messages` VALUES (40,'achievement.firstSuccess.description','en','US','Win a 1v1 ranked game');
INSERT INTO `messages` VALUES (41,'achievement.assWasher.title','en','US','Ass washer');
INSERT INTO `messages` VALUES (42,'achievement.assWasher.description','en','US','Build 50 Ahwassas in total');
INSERT INTO `messages` VALUES (43,'achievement.senior.title','en','US','Senior');
INSERT INTO `messages` VALUES (44,'achievement.senior.description','en','US','Play 250 games');
INSERT INTO `messages` VALUES (45,'achievement.suthanus.title','en','US','Suthanus');
INSERT INTO `messages` VALUES (46,'achievement.suthanus.description','en','US','Win 50 games with Seraphim');
INSERT INTO `messages` VALUES (47,'achievement.yenzyne.title','en','US','Yenzyne');
INSERT INTO `messages` VALUES (48,'achievement.yenzyne.description','en','US','Win 25 games with Seraphim');
INSERT INTO `messages` VALUES (49,'achievement.demolisher.title','en','US','Demolisher');
INSERT INTO `messages` VALUES (50,'achievement.demolisher.description','en','US','Win 50 games with UEF');
INSERT INTO `messages` VALUES (51,'achievement.serenity.title','en','US','Serenity');
INSERT INTO `messages` VALUES (52,'achievement.serenity.description','en','US','Win 50 games with Aeon');
INSERT INTO `messages` VALUES (53,'achievement.makeItHail.title','en','US','Make it hail');
INSERT INTO `messages` VALUES (54,'achievement.makeItHail.description','en','US','Win a game building a Scathis');
INSERT INTO `messages` VALUES (55,'achievement.nuclearWar.title','en','US','Nuclear war');
INSERT INTO `messages` VALUES (56,'achievement.nuclearWar.description','en','US','Win a game building a Yolona Oss');
INSERT INTO `messages` VALUES (57,'achievement.arachnologist.title','en','US','Arachnologist');
INSERT INTO `messages` VALUES (58,'achievement.arachnologist.description','en','US','Build 50 Monkeylords in total');
INSERT INTO `messages` VALUES (59,'achievement.wingman.title','en','US','Wingman');
INSERT INTO `messages` VALUES (60,'achievement.wingman.description','en','US','Win 25 games with air dominant army');
INSERT INTO `messages` VALUES (61,'achievement.drEvil.title','en','US','Dr. Evil');
INSERT INTO `messages` VALUES (62,'achievement.drEvil.description','en','US','Build 500 experimentals in total');
INSERT INTO `messages` VALUES (63,'achievement.itAintACity.title','en','US','It ain\'t a city');
INSERT INTO `messages` VALUES (64,'achievement.itAintACity.description','en','US','Build 50 Atlantis in total');
INSERT INTO `messages` VALUES (65,'achievement.flyingDeath.title','en','US','Flying death');
INSERT INTO `messages` VALUES (66,'achievement.flyingDeath.description','en','US','Build 50 soul rippers in total');
INSERT INTO `messages` VALUES (67,'achievement.fatterIsBetter.title','en','US','Fatter is better');
INSERT INTO `messages` VALUES (68,'achievement.fatterIsBetter.description','en','US','Build 50 Fatboys in total');
INSERT INTO `messages` VALUES (69,'achievement.wagner.title','en','US','Wagner');
INSERT INTO `messages` VALUES (70,'achievement.wagner.description','en','US','Win 25 games with Cybran');
INSERT INTO `messages` VALUES (71,'achievement.veteran.title','en','US','Veteran');
INSERT INTO `messages` VALUES (72,'achievement.veteran.description','en','US','Play 500 games');
INSERT INTO `messages` VALUES (73,'achievement.addict.title','en','US','Addict');
INSERT INTO `messages` VALUES (74,'achievement.addict.description','en','US','Play 1000 games');
INSERT INTO `messages` VALUES (75,'achievement.admiralOfTheFleet.title','en','US','Admiral of the fleet');
INSERT INTO `messages` VALUES (76,'achievement.admiralOfTheFleet.description','en','US','Win 50 games with navy dominant army');
INSERT INTO `messages` VALUES (77,'achievement.wrightBrother.title','en','US','Wright brother');
INSERT INTO `messages` VALUES (78,'achievement.wrightBrother.description','en','US','Win 5 games with air dominant army');
INSERT INTO `messages` VALUES (79,'achievement.novice.title','en','US','Novice');
INSERT INTO `messages` VALUES (80,'achievement.novice.description','en','US','Play 10 games');
INSERT INTO `messages` VALUES (81,'achievement.thaam.title','en','US','Thaam');
INSERT INTO `messages` VALUES (82,'achievement.thaam.description','en','US','Win 5 games with Seraphim');
INSERT INTO `messages` VALUES (83,'achievement.iLoveBigToys.title','en','US','I love big toys');
INSERT INTO `messages` VALUES (84,'achievement.iLoveBigToys.description','en','US','Win 25 games with high usage of experimentals (3 or more)');
INSERT INTO `messages` VALUES (85,'achievement.mantis.title','en','US','Mantis');
INSERT INTO `messages` VALUES (86,'achievement.mantis.description','en','US','Win 5 games with Cybran');
INSERT INTO `messages` VALUES (87,'achievement.theTransporter.title','en','US','The transporter');
INSERT INTO `messages` VALUES (88,'achievement.theTransporter.description','en','US','Build 500 transporters in total');
INSERT INTO `messages` VALUES (89,'achievement.unbeatable.title','en','US','Unbeatable');
INSERT INTO `messages` VALUES (90,'achievement.unbeatable.description','en','US','Be the top scoring player 10 times in games with at least 8 players');
INSERT INTO `messages` VALUES (91,'achievement.junior.title','en','US','Junior');
INSERT INTO `messages` VALUES (92,'achievement.junior.description','en','US','Play 50 games');
INSERT INTO `messages` VALUES (93,'achievement.aurora.title','en','US','Aurora');
INSERT INTO `messages` VALUES (94,'achievement.aurora.description','en','US','Win 5 games with Aeon');
INSERT INTO `messages` VALUES (95,'achievement.holyCrab.title','en','US','Holy crab');
INSERT INTO `messages` VALUES (96,'achievement.holyCrab.description','en','US','Build 50 Megaliths in total');
INSERT INTO `messages` VALUES (97,'achievement.kingOfTheSkies.title','en','US','King of the skies');
INSERT INTO `messages` VALUES (98,'achievement.kingOfTheSkies.description','en','US','Win 50 games with air dominant army');
INSERT INTO `messages` VALUES (99,'achievement.militiaman.title','en','US','Militiaman');
INSERT INTO `messages` VALUES (100,'achievement.militiaman.description','en','US','Win 5 games with land dominant army');
INSERT INTO `messages` VALUES (101,'achievement.stormySea.title','en','US','Stormy sea');
INSERT INTO `messages` VALUES (102,'achievement.stormySea.description','en','US','Build 50 Tempests in total');
INSERT INTO `messages` VALUES (103,'achievement.deadlyBugs.title','en','US','Deadly bugs');
INSERT INTO `messages` VALUES (104,'achievement.deadlyBugs.description','en','US','Build 500 fire beetles in total');
INSERT INTO `messages` VALUES (105,'achievement.experimentalist.title','en','US','Experimentalist');
INSERT INTO `messages` VALUES (106,'achievement.experimentalist.description','en','US','Win 50 games with high usage of experimentals (3 or more)');
INSERT INTO `messages` VALUES (107,'achievement.whoNeedsSupport.title','en','US','Who needs support?');
INSERT INTO `messages` VALUES (108,'achievement.whoNeedsSupport.description','en','US','Build 10 Support Command Units in a single game');
INSERT INTO `messages` VALUES (109,'achievement.grenadier.title','en','US','Grenadier');
INSERT INTO `messages` VALUES (110,'achievement.grenadier.description','en','US','Win 25 games with land dominant army');
INSERT INTO `messages` VALUES (111,'achievement.noMercy.title','en','US','No mercy');
INSERT INTO `messages` VALUES (112,'achievement.noMercy.description','en','US','Build 500 Mercies in total');
INSERT INTO `messages` VALUES (113,'achievement.trebuchet.title','en','US','Trebuchet');
INSERT INTO `messages` VALUES (114,'achievement.trebuchet.description','en','US','Win 50 games with Cybran');
INSERT INTO `messages` VALUES (115,'event.seraphimWins','en','US','Seraphim wins');
INSERT INTO `messages` VALUES (116,'event.uefPlays','en','US','UEF plays');
INSERT INTO `messages` VALUES (117,'event.lostAirUnits','en','US','Lost air units');
INSERT INTO `messages` VALUES (118,'event.lostNavalUnits','en','US','Lost naval units');
INSERT INTO `messages` VALUES (119,'event.lostTech1Units','en','US','Lost tech 1 units');
INSERT INTO `messages` VALUES (120,'event.builtAirUnits','en','US','Built air units');
INSERT INTO `messages` VALUES (121,'event.ranked1v1GamesPlayed','en','US','Ranked 1v1 games played');
INSERT INTO `messages` VALUES (122,'event.cybranWins','en','US','Cybran wins');
INSERT INTO `messages` VALUES (123,'event.builtEngineers','en','US','Built engineers');
INSERT INTO `messages` VALUES (124,'event.lostExperimentals','en','US','Lost experimentals');
INSERT INTO `messages` VALUES (125,'event.uefWins','en','US','UEF wins');
INSERT INTO `messages` VALUES (126,'event.lostTech3Units','en','US','Lost tech 3 units');
INSERT INTO `messages` VALUES (127,'event.builtTech2Units','en','US','Built tech 2 units');
INSERT INTO `messages` VALUES (128,'event.builtTech3Units','en','US','Built tech 3 units');
INSERT INTO `messages` VALUES (129,'event.aeonPlays','en','US','Aeon plays');
INSERT INTO `messages` VALUES (130,'event.lostLandUnits','en','US','Lost land units');
INSERT INTO `messages` VALUES (131,'event.aeonWins','en','US','Aeon wins');
INSERT INTO `messages` VALUES (132,'event.builtTech1Units','en','US','Built tech 1 units');
INSERT INTO `messages` VALUES (133,'event.cybranPlays','en','US','Cybran plays');
INSERT INTO `messages` VALUES (134,'event.lostTech2Units','en','US','Lost tech 2 units');
INSERT INTO `messages` VALUES (135,'event.builtNavalUnits','en','US','Built naval units');
INSERT INTO `messages` VALUES (136,'event.secondsPlayed','en','US','Seconds played');
INSERT INTO `messages` VALUES (137,'event.customGamesPlayed','en','US','Custom games played');
INSERT INTO `messages` VALUES (138,'event.lostAcus','en','US','Lost ACUs');
INSERT INTO `messages` VALUES (139,'event.lostEngineers','en','US','Lost engineers');
INSERT INTO `messages` VALUES (140,'event.builtLandUnits','en','US','Built land units');
INSERT INTO `messages` VALUES (141,'event.builtExperimentals','en','US','Built experimentals');
INSERT INTO `messages` VALUES (142,'event.seraphimPlays','en','US','Seraphim plays');
INSERT INTO `messages` VALUES (143,'leaderboard.global.name','en','US','Global Rating');
INSERT INTO `messages` VALUES (144,'leaderboard.global.description','en','US','Rating used for custom games');
INSERT INTO `messages` VALUES (145,'leaderboard.ladder_1v1.name','en','US','Ladder 1v1 Rating');
INSERT INTO `messages` VALUES (146,'leaderboard.ladder_1v1.description','en','US','Rating used for 1v1 matchmaker games');
/*!40000 ALTER TABLE `messages` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mod` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `display_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `author` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `uploader` mediumint(8) unsigned DEFAULT NULL,
  `average_review_score` double NOT NULL DEFAULT '0',
  `reviews` int(11) NOT NULL DEFAULT '0',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was created.',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was updated',
  PRIMARY KEY (`id`),
  UNIQUE KEY `display_name` (`display_name`),
  KEY `uploader` (`uploader`),
  KEY `mod_average_review_score_index` (`average_review_score`),
  CONSTRAINT `mod_ibfk_1` FOREIGN KEY (`uploader`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4466 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `mod` WRITE;
/*!40000 ALTER TABLE `mod` DISABLE KEYS */;
/*!40000 ALTER TABLE `mod` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mod_reviews_summary` (
  `id` mediumint(8) unsigned NOT NULL,
  `mod_id` mediumint(8) unsigned DEFAULT NULL,
  `positive` double DEFAULT NULL,
  `negative` double DEFAULT NULL,
  `score` double DEFAULT NULL,
  `reviews` decimal(32,0) DEFAULT NULL,
  `lower_bound` double DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `mod_id` (`mod_id`),
  CONSTRAINT `mod_reviews_summary_ibfk_1` FOREIGN KEY (`mod_id`) REFERENCES `mod` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `mod_reviews_summary` WRITE;
/*!40000 ALTER TABLE `mod_reviews_summary` DISABLE KEYS */;
/*!40000 ALTER TABLE `mod_reviews_summary` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mod_stats` (
  `mod_id` mediumint(8) unsigned NOT NULL,
  `likes` float NOT NULL DEFAULT '0',
  `likers` longblob NOT NULL,
  `downloads` mediumint(8) NOT NULL DEFAULT '0',
  `times_played` mediumint(8) NOT NULL DEFAULT '0',
  PRIMARY KEY (`mod_id`),
  CONSTRAINT `mod_stats_ibfk_1` FOREIGN KEY (`mod_id`) REFERENCES `mod` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `mod_stats` WRITE;
/*!40000 ALTER TABLE `mod_stats` DISABLE KEYS */;
/*!40000 ALTER TABLE `mod_stats` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mod_version` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `uid` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` enum('UI','SIM') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'This field can be defined for every version because maybe the author finds a way to turn his SIM mod into an UI mod.',
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `version` smallint(5) NOT NULL,
  `filename` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ranked` tinyint(1) NOT NULL DEFAULT '0',
  `hidden` tinyint(1) NOT NULL DEFAULT '0',
  `mod_id` mediumint(8) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was created.',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'When this entry was updated',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uid` (`uid`),
  UNIQUE KEY `filename` (`filename`),
  UNIQUE KEY `mod_id_version` (`mod_id`,`version`),
  CONSTRAINT `mod_version_ibfk_1` FOREIGN KEY (`mod_id`) REFERENCES `mod` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6446 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `mod_version` WRITE;
/*!40000 ALTER TABLE `mod_version` DISABLE KEYS */;
/*!40000 ALTER TABLE `mod_version` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mod_version_review` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `mod_version_id` mediumint(8) unsigned NOT NULL,
  `user_id` mediumint(8) unsigned NOT NULL,
  `score` tinyint(4) NOT NULL,
  `text` mediumtext COLLATE utf8mb4_unicode_ci,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_mod_version_user` (`mod_version_id`,`user_id`),
  KEY `user_id_to_login` (`user_id`),
  CONSTRAINT `mod_version_review_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`),
  CONSTRAINT `mod_version_review_ibfk_2` FOREIGN KEY (`mod_version_id`) REFERENCES `mod_version` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `mod_version_review` WRITE;
/*!40000 ALTER TABLE `mod_version_review` DISABLE KEYS */;
/*!40000 ALTER TABLE `mod_version_review` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_mod_version_reviews_summary_after_insert
AFTER INSERT ON mod_version_review
FOR EACH ROW
  BEGIN
    CALL update_mod_version_reviews_summary(NEW.mod_version_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_mod_version_reviews_summary_after_update
AFTER UPDATE ON mod_version_review
FOR EACH ROW
  BEGIN
    CALL update_mod_version_reviews_summary(NEW.mod_version_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER update_mod_version_reviews_summary_after_delete
AFTER DELETE ON mod_version_review
FOR EACH ROW
  BEGIN
    CALL update_mod_version_reviews_summary(OLD.mod_version_id);
  END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mod_version_reviews_summary` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `mod_version_id` mediumint(8) unsigned NOT NULL,
  `positive` float NOT NULL COMMENT 'The ''positive'' share of the rating',
  `negative` float NOT NULL COMMENT 'The ''negative'' share of the rating',
  `score` float NOT NULL COMMENT 'The sum of all scores',
  `reviews` int(11) NOT NULL COMMENT 'The sum of all ''negative'' and ''positive'' shares. Equals to the number of reviews.',
  `lower_bound` float NOT NULL COMMENT 'Lower bound of Wilson score confidence interval for a Bernoulli parameter',
  PRIMARY KEY (`id`),
  UNIQUE KEY `mod_version_id` (`mod_version_id`),
  CONSTRAINT `mod_version_reviews_summary_mod_version` FOREIGN KEY (`mod_version_id`) REFERENCES `mod_version` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COMMENT='Summary of all mod version reviews. Entries are created and updated by triggers.';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `mod_version_reviews_summary` WRITE;
/*!40000 ALTER TABLE `mod_version_reviews_summary` DISABLE KEYS */;
/*!40000 ALTER TABLE `mod_version_reviews_summary` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `moderation_report` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `reporter_id` mediumint(8) unsigned NOT NULL,
  `report_description` mediumtext COLLATE utf8mb4_unicode_ci,
  `game_id` int(10) unsigned DEFAULT NULL COMMENT 'If equal to NULL, the offense did not happen ingame',
  `report_status` enum('AWAITING','PROCESSING','COMPLETED','DISCARDED') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The current status of the report. This will be accessable by the concerned user.',
  `game_incident_timecode` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The timecode of the incident ingame, indicated by the user in their own terms',
  `moderator_notice` mediumtext COLLATE utf8mb4_unicode_ci COMMENT 'A public notice left by the moderator which will be addressed to the reporter once the report is marked as either COMPLETED or DISCARDED',
  `moderator_private_note` mediumtext COLLATE utf8mb4_unicode_ci COMMENT 'A private notice left by the moderator which any other moderator accessing the record will be able to see.',
  `last_moderator` mediumint(8) unsigned DEFAULT NULL COMMENT 'Last moderator to have updated the report',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `game_id_of_moderation_report` (`game_id`),
  KEY `reporter_id_of_moderation_report` (`reporter_id`),
  KEY `last_moderator` (`last_moderator`),
  CONSTRAINT `game_id_of_moderation_report` FOREIGN KEY (`game_id`) REFERENCES `game_stats` (`id`),
  CONSTRAINT `moderation_report_ibfk_1` FOREIGN KEY (`last_moderator`) REFERENCES `login` (`id`),
  CONSTRAINT `reporter_id_of_moderation_report` FOREIGN KEY (`reporter_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `moderation_report` WRITE;
/*!40000 ALTER TABLE `moderation_report` DISABLE KEYS */;
/*!40000 ALTER TABLE `moderation_report` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `name_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `change_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `user_id` mediumint(8) unsigned NOT NULL,
  `previous_name` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `name_history_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `name_history` WRITE;
/*!40000 ALTER TABLE `name_history` DISABLE KEYS */;
/*!40000 ALTER TABLE `name_history` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `oauth_clients` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'A string that identifies the client, preferably a UUID.',
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Human readable client name.',
  `client_secret` varchar(55) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The client''s secret, a random string.',
  `client_type` enum('confidential','public') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'public' COMMENT 'A string represents if the client is confidential or public.',
  `redirect_uris` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'A space delimited list of redirect URIs.',
  `default_redirect_uri` varchar(2000) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'One of the redirect uris.',
  `default_scope` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'A space delimited list of default scopes of the client.',
  `icon_url` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'URL to a square image representing the client.',
  `auto_approve_scopes` mediumtext COLLATE utf8mb4_unicode_ci COMMENT 'A space delimited list of scopes that don''t need to be approved by the user.',
  UNIQUE KEY `name_UNIQUE` (`name`),
  UNIQUE KEY `client_id_UNIQUE` (`id`),
  UNIQUE KEY `client_secret_UNIQUE` (`client_secret`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `oauth_clients` WRITE;
/*!40000 ALTER TABLE `oauth_clients` DISABLE KEYS */;
INSERT INTO `oauth_clients` VALUES ('83891c0c-feab-42e1-9ca7-515f94f808ef','Clan App','{noop}83891c0c-feab-42e1-9ca7-515f94f808ef','public','','','public_profile',NULL,NULL);
INSERT INTO `oauth_clients` VALUES ('3bc8282c-7730-11e5-8bcf-feff819cdc9f','Downlord\'s FAF Client','{noop}6035bd78-7730-11e5-8bcf-feff819cdc9f','public','http://localhost','http://localhost','read_events read_achievements upload_map','',NULL);
INSERT INTO `oauth_clients` VALUES ('b12b21c9-7f65-11e7-87b2-0242ac110004','FAF Client','{noop}b288f3f9-7f65-11e7-87b2-0242ac110004','public','http://localhost https://localhost','http://localhost','read_events read_achievements upload_map upload_mod write_account_data',NULL,NULL);
INSERT INTO `oauth_clients` VALUES ('postman','Postman','{noop}postman','public','https://www.getpostman.com/oauth2/callback','https://www.getpostman.com/oauth2/callback','public_profile read_events read_achievements upload_map upload_mod',NULL,NULL);
/*!40000 ALTER TABLE `oauth_clients` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `oauth_tokens` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'Auto incremented, technical ID.',
  `token_type` varchar(45) NOT NULL,
  `access_token` varchar(36) NOT NULL COMMENT 'A string token (UUID).',
  `refresh_token` varchar(36) DEFAULT NULL COMMENT 'A string token (UUID).',
  `client_id` varchar(36) NOT NULL COMMENT 'ID of the client (FK).',
  `scope` text NOT NULL COMMENT 'A space delimited list of scopes.',
  `expires` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Expiration time of the token.',
  `user_id` int(10) unsigned NOT NULL COMMENT 'ID of the user (FK).',
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_UNIQUE` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2165 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `oauth_tokens` WRITE;
/*!40000 ALTER TABLE `oauth_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `oauth_tokens` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `patchs_table` (
  `idpatchs_table` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fromMd5` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `toMd5` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `patchFile` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`idpatchs_table`)
) ENGINE=InnoDB AUTO_INCREMENT=7752 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `patchs_table` WRITE;
/*!40000 ALTER TABLE `patchs_table` DISABLE KEYS */;
/*!40000 ALTER TABLE `patchs_table` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `player_achievements` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'The ID of the player achievement.',
  `player_id` mediumint(8) unsigned NOT NULL,
  `achievement_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The ID of the referenced achievement (FK).',
  `current_steps` int(10) unsigned DEFAULT NULL COMMENT 'The current steps for an incremental achievement.',
  `state` enum('HIDDEN','REVEALED','UNLOCKED') COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The state of the achievement. \nPossible values are:\n"HIDDEN" - Achievement is hidden.\n"REVEALED" - Achievement is revealed.\n"UNLOCKED" - Achievement is unlocked.',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_UNIQUE` (`id`),
  UNIQUE KEY `player_achievement_UNIQUE` (`player_id`,`achievement_id`),
  KEY `fk_achievement` (`achievement_id`),
  CONSTRAINT `fk_achievement` FOREIGN KEY (`achievement_id`) REFERENCES `achievement_definitions` (`id`),
  CONSTRAINT `fk_login` FOREIGN KEY (`player_id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1421659 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `player_achievements` WRITE;
/*!40000 ALTER TABLE `player_achievements` DISABLE KEYS */;
/*!40000 ALTER TABLE `player_achievements` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `player_events` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID of this entry.',
  `player_id` mediumint(8) unsigned NOT NULL COMMENT 'The ID of the player that triggered this event.',
  `event_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The ID of the event definition.',
  `count` int(10) unsigned NOT NULL COMMENT 'The current number of times this event has occurred.',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_UNIQUE` (`id`),
  UNIQUE KEY `event_player_UNIQUE` (`player_id`,`event_id`),
  CONSTRAINT `player_events_login_id_fk` FOREIGN KEY (`player_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1763549 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `player_events` WRITE;
/*!40000 ALTER TABLE `player_events` DISABLE KEYS */;
/*!40000 ALTER TABLE `player_events` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `reported_user` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `player_id` mediumint(8) unsigned NOT NULL,
  `report_id` int(10) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `player_id_of_reported_user` (`player_id`),
  KEY `report_id_of_reported_user` (`report_id`),
  CONSTRAINT `player_id_of_reported_user` FOREIGN KEY (`player_id`) REFERENCES `login` (`id`),
  CONSTRAINT `report_id_of_reported_user` FOREIGN KEY (`report_id`) REFERENCES `moderation_report` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `reported_user` WRITE;
/*!40000 ALTER TABLE `reported_user` DISABLE KEYS */;
/*!40000 ALTER TABLE `reported_user` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `schema_version` (
  `installed_rank` int(11) NOT NULL,
  `version` varchar(50) DEFAULT NULL,
  `description` varchar(200) NOT NULL,
  `type` varchar(20) NOT NULL,
  `script` varchar(1000) NOT NULL,
  `checksum` int(11) DEFAULT NULL,
  `installed_by` varchar(100) NOT NULL,
  `installed_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `execution_time` int(11) NOT NULL,
  `success` tinyint(1) NOT NULL,
  PRIMARY KEY (`installed_rank`),
  KEY `schema_version_s_idx` (`success`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `schema_version` WRITE;
/*!40000 ALTER TABLE `schema_version` DISABLE KEYS */;
INSERT INTO `schema_version` VALUES (1,'1','base','SQL','V1__base.sql',158045919,'root','2026-12-06 16:30:47',654,1);
INSERT INTO `schema_version` VALUES (2,'2','add-clan-tag-colors','SQL','V2__add-clan-tag-colors.sql',-34913044,'root','2026-12-06 16:30:47',9,1);
INSERT INTO `schema_version` VALUES (3,'3','achievement-create-time','SQL','V3__achievement-create-time.sql',983488670,'root','2026-12-06 16:30:47',79,1);
INSERT INTO `schema_version` VALUES (4,'4','achievements-foreign-keys','SQL','V4__achievements-foreign-keys.sql',1380574216,'root','2026-12-06 16:30:47',31,1);
INSERT INTO `schema_version` VALUES (5,'5','mod migration','SQL','V5__mod_migration.sql',967369306,'root','2026-12-06 16:30:47',24,1);
INSERT INTO `schema_version` VALUES (6,'6','hide-hidden-mods','SQL','V6__hide-hidden-mods.sql',1013226594,'root','2026-12-06 16:30:48',4,1);
INSERT INTO `schema_version` VALUES (7,'7','coop-leaderboard','SQL','V7__coop-leaderboard.sql',-1006532038,'root','2026-12-06 16:30:48',13,1);
INSERT INTO `schema_version` VALUES (8,'8','git-patcher','SQL','V8__git-patcher.sql',-659604101,'root','2026-12-06 16:30:48',11,1);
INSERT INTO `schema_version` VALUES (9,'9','user-agent','SQL','V9__user-agent.sql',2137142826,'root','2026-12-06 16:30:48',11,1);
INSERT INTO `schema_version` VALUES (10,'10','surveys','SQL','V10__surveys.sql',1638942055,'root','2026-12-06 16:30:48',20,1);
INSERT INTO `schema_version` VALUES (11,'11','auto approve scopes','SQL','V11__auto_approve_scopes.sql',379907992,'root','2026-12-06 16:30:48',36,1);
INSERT INTO `schema_version` VALUES (12,'12','host-foreign-key','SQL','V12__host-foreign-key.sql',-1425713967,'root','2026-12-06 16:30:48',11,1);
INSERT INTO `schema_version` VALUES (13,'13','player-id-foreign-key','SQL','V13__player-id-foreign-key.sql',1773298975,'root','2026-12-06 16:30:48',12,1);
INSERT INTO `schema_version` VALUES (14,'14','remove-obsolete-tables','SQL','V14__remove-obsolete-tables.sql',-1618799566,'root','2026-12-06 16:30:48',43,1);
INSERT INTO `schema_version` VALUES (15,'15','fix-clan-structure','SQL','V15__fix-clan-structure.sql',-201813298,'root','2026-12-06 16:30:48',16,1);
INSERT INTO `schema_version` VALUES (16,'16','teamkills-constraints','SQL','V16__teamkills-constraints.sql',56842380,'root','2026-12-06 16:30:48',38,1);
INSERT INTO `schema_version` VALUES (17,'17','achievement-statistics-view','SQL','V17__achievement-statistics-view.sql',-80186190,'root','2026-12-06 16:30:48',6,1);
INSERT INTO `schema_version` VALUES (18,'18','game-foreign-key','SQL','V18__game-foreign-key.sql',-427051799,'root','2026-12-06 16:30:48',15,1);
INSERT INTO `schema_version` VALUES (19,'19','rating-stats','SQL','V19__rating-stats.sql',-1538666744,'root','2026-12-06 16:30:48',4,1);
INSERT INTO `schema_version` VALUES (20,'20','map-statistics','SQL','V20__map-statistics.sql',149712396,'root','2026-12-06 16:30:48',3,1);
INSERT INTO `schema_version` VALUES (21,'21','null-mapid','SQL','V21__null-mapid.sql',-1295724257,'root','2026-12-06 16:30:48',11,1);
INSERT INTO `schema_version` VALUES (22,'22','avatar-expiration','SQL','V22__avatar-expiration.sql',-332730177,'root','2026-12-06 16:30:48',26,1);
INSERT INTO `schema_version` VALUES (23,'23','reviews','SQL','V23__reviews.sql',150238840,'root','2026-12-06 16:30:48',18,1);
INSERT INTO `schema_version` VALUES (24,'24','map statistics zero values','SQL','V24__map_statistics_zero_values.sql',926982076,'root','2026-12-06 16:30:48',5,1);
INSERT INTO `schema_version` VALUES (25,'25','utf8 clans','SQL','V25__utf8_clans.sql',-1846398982,'root','2026-12-06 16:30:48',42,1);
INSERT INTO `schema_version` VALUES (26,'26','resurrect-game-endtime','SQL','V26__resurrect-game-endtime.sql',-2028716535,'root','2026-12-06 16:30:48',10,1);
INSERT INTO `schema_version` VALUES (27,'27','restore-game-baks','SQL','V27__restore-game-baks.sql',-606259399,'root','2026-12-06 16:30:48',7,1);
INSERT INTO `schema_version` VALUES (28,'28','game-indices','SQL','V28__game-indices.sql',-1280797128,'root','2026-12-06 16:30:48',27,1);
INSERT INTO `schema_version` VALUES (29,'29','review-score','SQL','V29__review-score.sql',1297023613,'root','2026-12-06 16:30:48',4,1);
INSERT INTO `schema_version` VALUES (30,'30','game stats-starttime-timestamp','SQL','V30__game_stats-starttime-timestamp.sql',2064885745,'root','2026-12-06 16:30:48',3,1);
INSERT INTO `schema_version` VALUES (31,'31','allow-null-score','SQL','V31__allow-null-score.sql',2126050103,'root','2026-12-06 16:30:48',11,1);
INSERT INTO `schema_version` VALUES (32,'32','featured-mod-constraint','SQL','V32__featured-mod-constraint.sql',-175599716,'root','2026-12-06 16:30:48',15,1);
INSERT INTO `schema_version` VALUES (33,'33','ban-system-ng','SQL','V33__ban-system-ng.sql',1265814645,'root','2026-12-06 16:30:48',11,1);
INSERT INTO `schema_version` VALUES (34,'34','auto-increment-teamkill-id','SQL','V34__auto-increment-teamkill-id.sql',-1470628413,'root','2026-12-06 16:30:48',11,1);
INSERT INTO `schema_version` VALUES (35,'35','fix-bans','SQL','V35__fix-bans.sql',10808764,'root','2026-12-06 16:30:48',9,1);
INSERT INTO `schema_version` VALUES (36,'36','uid-constraints','SQL','V36__uid-constraints.sql',-1901874504,'root','2026-12-06 16:30:48',29,1);
INSERT INTO `schema_version` VALUES (37,'37','remove-ai-tables','SQL','V37__remove-ai-tables.sql',2059777691,'root','2026-12-06 16:30:48',5,1);
INSERT INTO `schema_version` VALUES (38,'38','refactor-reviews','SQL','V38__refactor-reviews.sql',-1887158248,'root','2026-12-06 16:30:48',188,1);
INSERT INTO `schema_version` VALUES (39,'39','division-merge','SQL','V39__division-merge.sql',-2074889094,'root','2026-12-06 16:30:48',20,1);
INSERT INTO `schema_version` VALUES (40,'40','featured-mod-deployment','SQL','V40__featured-mod-deployment.sql',-77826215,'root','2026-12-06 16:30:48',9,1);
INSERT INTO `schema_version` VALUES (41,'41','unique-clan-name-and-tag','SQL','V41__unique-clan-name-and-tag.sql',-620097877,'root','2026-12-06 16:30:48',8,1);
INSERT INTO `schema_version` VALUES (42,'42','remove-unique-id-users-old','SQL','V42__remove-unique-id-users-old.sql',1275675033,'root','2026-12-06 16:30:48',4,1);
INSERT INTO `schema_version` VALUES (43,'43','coop-leaderboard-player-count-not-null','SQL','V43__coop-leaderboard-player-count-not-null.sql',-2093361707,'root','2026-12-06 16:30:48',9,1);
INSERT INTO `schema_version` VALUES (44,'44','new-id-for-name history','SQL','V44__new-id-for-name_history.sql',1962425977,'root','2026-12-06 16:30:49',9,1);
INSERT INTO `schema_version` VALUES (45,'45','update-achievement-texts','SQL','V45__update-achievement-texts.sql',-1708650162,'root','2026-12-06 16:30:49',2,1);
INSERT INTO `schema_version` VALUES (46,'46','add-postman-oauth-client','SQL','V46__add-postman-oauth-client.sql',-1246223721,'root','2026-12-06 16:30:49',2,1);
INSERT INTO `schema_version` VALUES (47,'47','review-wilson-interval','SQL','V47__review-wilson-interval.sql',-763424898,'root','2026-12-06 16:30:49',106,1);
INSERT INTO `schema_version` VALUES (48,'48','notes-per-user','SQL','V48__notes-per-user.sql',281604826,'root','2026-12-06 16:30:49',18,1);
INSERT INTO `schema_version` VALUES (49,'49','tutorial-maps','SQL','V49__tutorial-maps.sql',-1584522277,'root','2026-12-06 16:30:49',12,1);
INSERT INTO `schema_version` VALUES (50,'50','tutorial-featured-mod','SQL','V50__tutorial-featured-mod.sql',1667219724,'root','2026-12-06 16:30:49',9,1);
INSERT INTO `schema_version` VALUES (51,'51','voting','SQL','V51__voting.sql',603513345,'root','2026-12-06 16:30:49',25,1);
INSERT INTO `schema_version` VALUES (52,'52','moderation report','SQL','V52__moderation_report.sql',-2030430370,'root','2026-12-06 16:30:49',23,1);
INSERT INTO `schema_version` VALUES (53,'53','permission-system','SQL','V53__permission-system.sql',823582861,'root','2026-12-06 16:30:49',17,1);
INSERT INTO `schema_version` VALUES (54,'54','achievement-statistics-fix','SQL','V54__achievement-statistics-fix.sql',112446069,'root','2026-12-06 16:30:49',3,1);
INSERT INTO `schema_version` VALUES (55,'55','teamkill-constraints','SQL','V55__teamkill-constraints.sql',1572987288,'root','2026-12-06 16:30:49',12,1);
INSERT INTO `schema_version` VALUES (56,'56','leagues','SQL','V56__leagues.sql',854164942,'root','2026-12-06 16:30:49',14,1);
INSERT INTO `schema_version` VALUES (57,'57','oauth client secret noop','SQL','V57__oauth_client_secret_noop.sql',-2119473332,'root','2026-12-06 16:30:49',2,1);
INSERT INTO `schema_version` VALUES (58,'58','multi team invalidity','SQL','V58__multi_team_invalidity.sql',186774775,'root','2026-12-06 16:30:49',23,1);
INSERT INTO `schema_version` VALUES (59,'59','updatetime on login','SQL','V59__updatetime_on_login.sql',-800654339,'root','2026-12-06 16:30:49',9,1);
INSERT INTO `schema_version` VALUES (60,'60','has ai unrank','SQL','V60__has_ai_unrank.sql',1901459802,'root','2026-12-06 16:30:49',1,1);
INSERT INTO `schema_version` VALUES (61,'61','ipv6','SQL','V61__ipv6.sql',215907712,'root','2026-12-06 16:30:49',10,1);
INSERT INTO `schema_version` VALUES (62,'62','ban revoke restructuring','SQL','V62__ban_revoke_restructuring.sql',-97222055,'root','2026-12-06 16:30:49',17,1);
INSERT INTO `schema_version` VALUES (63,'63','coop-validity-states','SQL','V63__coop-validity-states.sql',2052485417,'root','2026-12-06 16:30:49',2,1);
INSERT INTO `schema_version` VALUES (64,'64','deployment-webhook','SQL','V64__deployment-webhook.sql',100473833,'root','2026-12-06 16:30:49',9,1);
INSERT INTO `schema_version` VALUES (65,'65','fix-ladder-win-ratio','SQL','V65__fix-ladder-win-ratio.sql',-1441228646,'root','2026-12-06 16:30:49',2,1);
INSERT INTO `schema_version` VALUES (66,'66','speedup query','SQL','V66__speedup_query.sql',1207284750,'root','2026-12-06 16:30:49',4,1);
INSERT INTO `schema_version` VALUES (67,'67','add-old-ladder-games-to-winratio','SQL','V67__add-old-ladder-games-to-winratio.sql',2116805059,'root','2026-12-06 16:30:49',1,1);
INSERT INTO `schema_version` VALUES (68,'68','add foreign keys','SQL','V68__add_foreign_keys.sql',2101878219,'root','2026-12-06 16:30:49',51,1);
INSERT INTO `schema_version` VALUES (69,'69','drop legacy tables','SQL','V69__drop_legacy_tables.sql',1180695836,'root','2026-12-06 16:30:49',22,1);
INSERT INTO `schema_version` VALUES (70,'70','convert to unicode','SQL','V70__convert_to_unicode.sql',-247584491,'root','2026-12-06 16:30:50',490,1);
INSERT INTO `schema_version` VALUES (71,'71','game durations','SQL','V71__game_durations.sql',-533803462,'root','2026-12-06 16:30:50',15,1);
INSERT INTO `schema_version` VALUES (72,'72','rating as generated column','SQL','V72__rating_as_generated_column.sql',-2038131166,'root','2026-12-06 16:30:50',23,1);
INSERT INTO `schema_version` VALUES (73,'73','leaderboards and map pools','SQL','V73__leaderboards_and_map_pools.sql',1123941636,'root','2026-12-06 16:30:50',15,1);
INSERT INTO `schema_version` VALUES (74,'74','drop matchmaker ban','SQL','V74__drop_matchmaker_ban.sql',-942580497,'root','2026-12-06 16:30:50',4,1);
INSERT INTO `schema_version` VALUES (75,'75','coop leaderboard foreign key','SQL','V75__coop_leaderboard_foreign_key.sql',564337044,'root','2026-12-06 16:30:50',15,1);
INSERT INTO `schema_version` VALUES (76,'76','updates fafdevelop','SQL','V76__updates_fafdevelop.sql',1794674931,'root','2026-12-06 16:30:50',9,1);
INSERT INTO `schema_version` VALUES (77,'77','permission refinement','SQL','V77__permission_refinement.sql',-888153560,'root','2026-12-06 16:30:50',28,1);
INSERT INTO `schema_version` VALUES (78,'78','permission roles and groups','SQL','V78__permission_roles_and_groups.sql',-1697988345,'root','2026-12-06 16:30:50',12,1);
INSERT INTO `schema_version` VALUES (79,'79','open clans','SQL','V79__open_clans.sql',-621391723,'root','2026-12-06 16:30:50',14,1);
INSERT INTO `schema_version` VALUES (80,'80','store game outcomes','SQL','V80__store_game_outcomes.sql',-753012367,'root','2026-12-06 16:30:50',12,1);
INSERT INTO `schema_version` VALUES (81,'81','permissions server','SQL','V81__permissions_server.sql',315235806,'root','2026-12-06 16:30:50',4,1);
INSERT INTO `schema_version` VALUES (82,'82','map pools','SQL','V82__map_pools.sql',937909674,'root','2026-12-06 16:30:50',20,1);
INSERT INTO `schema_version` VALUES (83,'83','invalid map ids in games','SQL','V83__invalid_map_ids_in_games.sql',60059382,'root','2026-12-06 16:30:50',14,1);
INSERT INTO `schema_version` VALUES (84,'84','add leaderboard entries','SQL','V84__add_leaderboard_entries.sql',-1471513721,'root','2026-12-06 16:30:50',3,1);
INSERT INTO `schema_version` VALUES (85,'85','ban level vault','SQL','V85__ban_level_vault.sql',-1589899656,'root','2026-12-06 16:30:50',3,1);
INSERT INTO `schema_version` VALUES (86,'86','achievement statistics speedup','SQL','V86__achievement_statistics_speedup.sql',436847078,'root','2026-12-06 16:30:50',7,1);
INSERT INTO `schema_version` VALUES (87,'87','fix lobby ban view','SQL','V87__fix_lobby_ban_view.sql',1492360586,'root','2026-12-06 16:30:50',3,1);
INSERT INTO `schema_version` VALUES (88,'88','permissions join channel','SQL','V88__permissions_join_channel.sql',1856424508,'root','2026-12-06 16:30:50',2,1);
INSERT INTO `schema_version` VALUES (89,'89','global rating distribution view to event','SQL','V89__global_rating_distribution_view_to_event.sql',994364765,'root','2026-12-06 16:30:50',9,1);
INSERT INTO `schema_version` VALUES (90,'90','map reviews summary view to event','SQL','V90__map_reviews_summary_view_to_event.sql',2098248015,'root','2026-12-06 16:30:50',6,1);
INSERT INTO `schema_version` VALUES (91,'91','ladder1v1 rating distribution view to event','SQL','V91__ladder1v1_rating_distribution_view_to_event.sql',-694113690,'root','2026-12-06 16:30:50',8,1);
INSERT INTO `schema_version` VALUES (92,'92','mod review summary view to event','SQL','V92__mod_review_summary_view_to_event.sql',1943059186,'root','2026-12-06 16:30:50',6,1);
INSERT INTO `schema_version` VALUES (93,'93','matchmaker enhancements','SQL','V93__matchmaker_enhancements.sql',-385228632,'root','2026-12-06 16:30:50',7,1);
INSERT INTO `schema_version` VALUES (94,'94','login log','SQL','V94__login_log.sql',-112185459,'root','2026-12-06 16:30:50',6,1);
INSERT INTO `schema_version` VALUES (95,'95','leaderboard id and foreign keys','SQL','V95__leaderboard_id_and_foreign_keys.sql',-663925183,'root','2026-12-06 16:30:50',152,1);
INSERT INTO `schema_version` VALUES (96,'96','avatar-enhancements','SQL','V96__avatar-enhancements.sql',-1960785405,'root','2026-12-06 16:30:50',34,1);
INSERT INTO `schema_version` VALUES (97,'97','rating materialized view','SQL','V97__rating_materialized_view.sql',824862259,'root','2026-12-06 16:30:50',12,1);
INSERT INTO `schema_version` VALUES (98,'98','migrate to new leaderboard rating','SQL','V98__migrate_to_new_leaderboard_rating.sql',1653298447,'root','2026-12-06 16:30:50',2,1);
INSERT INTO `schema_version` VALUES (99,'99','player rating unique key fix','SQL','V99__player_rating_unique_key_fix.sql',1145714940,'root','2026-12-06 16:30:50',6,1);
INSERT INTO `schema_version` VALUES (100,'100','promote mmq mappool to entity','SQL','V100__promote_mmq_mappool_to_entity.sql',948137720,'root','2026-12-06 16:30:50',25,1);
INSERT INTO `schema_version` VALUES (101,'101','consider ban in rating tables','SQL','V101__consider_ban_in_rating_tables.sql',1748237788,'root','2026-12-06 16:30:50',4,1);
INSERT INTO `schema_version` VALUES (102,'102','leaderboards fix auto increment reset','SQL','V102__leaderboards_fix_auto_increment_reset.sql',-139196725,'root','2026-12-06 16:30:50',3,1);
INSERT INTO `schema_version` VALUES (103,'103','laddermod cleanup','SQL','V103__laddermod_cleanup.sql',1265429588,'root','2026-12-06 16:30:50',4,1);
INSERT INTO `schema_version` VALUES (104,'104','link matchmaker games to originating queue','SQL','V104__link_matchmaker_games_to_originating_queue.sql',-1927637524,'root','2026-12-06 16:30:50',7,1);
INSERT INTO `schema_version` VALUES (105,'105','fix rating signedness','SQL','V105__fix_rating_signedness.sql',-2133128416,'root','2026-12-06 16:30:50',36,1);
INSERT INTO `schema_version` VALUES (106,'106','drop obsolete tables','SQL','V106__drop_obsolete_tables.sql',-1059733331,'root','2026-12-06 16:30:50',36,1);
INSERT INTO `schema_version` VALUES (107,'107','migrate to new leaderboards','SQL','V107__migrate_to_new_leaderboards.sql',465734239,'root','2026-12-06 16:30:50',2,1);
INSERT INTO `schema_version` VALUES (108,'108','disable auto increment','SQL','V108__disable_auto_increment.sql',62814759,'root','2026-12-06 16:30:50',44,1);
INSERT INTO `schema_version` VALUES (109,'109','add weight and other params to map pool map version','SQL','V109__add_weight_and_other_params_to_map_pool_map_version.sql',-1331876313,'root','2026-12-06 16:30:50',20,1);
INSERT INTO `schema_version` VALUES (110,'110','replay available flag','SQL','V110__replay_available_flag.sql',343358681,'root','2026-12-06 16:30:50',11,1);
INSERT INTO `schema_version` VALUES (111,'111','leaderboard initialization','SQL','V111__leaderboard_initialization.sql',58652368,'root','2026-12-06 16:30:51',11,1);
INSERT INTO `schema_version` VALUES (112,'112','map pool map version timestamp','SQL','V112__map_pool_map_version_timestamp.sql',648997993,'root','2026-12-06 16:30:51',10,1);
INSERT INTO `schema_version` VALUES (113,'113','ranking table indices','SQL','V113__ranking_table_indices.sql',1686937651,'root','2026-12-06 16:30:51',24,1);
INSERT INTO `schema_version` VALUES (114,'114','replay available default false','SQL','V114__replay_available_default_false.sql',1679448144,'root','2026-12-06 16:30:51',3,1);
INSERT INTO `schema_version` VALUES (115,'115','ta map and mod ids','SQL','V115__ta_map_and_mod_ids.sql',-668373687,'root','2026-12-06 16:30:51',25,1);
INSERT INTO `schema_version` VALUES (116,'116','cumulative loss draw stats','SQL','V116__cumulative_loss_draw_stats.sql',-1623882462,'root','2026-12-06 16:30:51',15,1);
INSERT INTO `schema_version` VALUES (117,'117','player best streak','SQL','V117__player_best_streak.sql',-90151666,'root','2026-12-06 16:30:51',28,1);
INSERT INTO `schema_version` VALUES (118,'118','featured mod versioning','SQL','V118__featured_mod_versioning.sql',1948118899,'root','2026-12-06 16:30:51',51,1);
INSERT INTO `schema_version` VALUES (119,'119','hidden replays','SQL','V119__hidden_replays.sql',491026788,'root','2026-12-06 16:30:51',23,1);
INSERT INTO `schema_version` VALUES (120,'120','hidden leaderboards','SQL','V120__hidden_leaderboards.sql',-1305645298,'root','2026-12-06 16:30:51',35,1);
INSERT INTO `schema_version` VALUES (121,'121','add featured mod gp3 filename','SQL','V121__add_featured_mod_gp3_filename.sql',-1447975121,'root','2026-12-06 16:30:51',12,1);
INSERT INTO `schema_version` VALUES (122,'122','json fields to longtext','SQL','V122__json_fields_to_longtext.sql',852734369,'root','2026-12-06 16:30:51',22,1);
INSERT INTO `schema_version` VALUES (123,'123','auto foe and avatortrigger','SQL','V123__auto_foe_and_avatortrigger.sql',1428377919,'root','2026-12-06 16:30:51',14,1);
INSERT INTO `schema_version` VALUES (124,'124','login parent process verifier','SQL','V124__login_parent_process_verifier.sql',-1579732937,'root','2026-12-06 16:30:51',22,1);
INSERT INTO `schema_version` VALUES (125,'125','','SQL','V125__.sql',-99130633,'root','2026-12-06 16:30:51',60,1);
INSERT INTO `schema_version` VALUES (126,'126','galactic war game stats','SQL','V126__galactic_war_game_stats.sql',408394421,'root','2026-12-06 16:30:51',10,1);
/*!40000 ALTER TABLE `schema_version` ENABLE KEYS */;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `table_map` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `description`,
 1 AS `max_players`,
 1 AS `map_type`,
 1 AS `battle_type`,
 1 AS `map_sizeX`,
 1 AS `map_sizeY`,
 1 AS `version`,
 1 AS `filename`,
 1 AS `hidden`,
 1 AS `mapuid`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `table_map_comments` (
  `comment_id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `map_id` mediumint(8) unsigned NOT NULL,
  `user_id` mediumint(8) unsigned NOT NULL,
  `comment_text` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `comment_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`comment_id`),
  KEY `map_id` (`map_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `table_map_comments_ibfk_1` FOREIGN KEY (`map_id`) REFERENCES `map_version` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `table_map_comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3118 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `table_map_comments` WRITE;
/*!40000 ALTER TABLE `table_map_comments` DISABLE KEYS */;
/*!40000 ALTER TABLE `table_map_comments` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `table_map_features` (
  `map_id` mediumint(8) unsigned NOT NULL,
  `rating` float NOT NULL DEFAULT '0',
  `voters` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `downloads` int(11) NOT NULL DEFAULT '0',
  `times_played` int(11) NOT NULL DEFAULT '0',
  `num_draws` int(11) NOT NULL DEFAULT '0',
  PRIMARY KEY (`map_id`),
  CONSTRAINT `table_map_features_ibfk_1` FOREIGN KEY (`map_id`) REFERENCES `map_version` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `table_map_features` WRITE;
/*!40000 ALTER TABLE `table_map_features` DISABLE KEYS */;
/*!40000 ALTER TABLE `table_map_features` ENABLE KEYS */;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `table_mod` AS SELECT 
 1 AS `id`,
 1 AS `uid`,
 1 AS `name`,
 1 AS `version`,
 1 AS `author`,
 1 AS `ui`,
 1 AS `date`,
 1 AS `downloads`,
 1 AS `likes`,
 1 AS `played`,
 1 AS `description`,
 1 AS `likers`,
 1 AS `filename`,
 1 AS `icon`,
 1 AS `ranked`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `teamkills` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `teamkiller` mediumint(8) unsigned NOT NULL COMMENT 'login of the player who performed the teamkill',
  `victim` mediumint(8) unsigned NOT NULL COMMENT 'login of the player who got teamkilled and reported the tk',
  `game_id` int(10) unsigned NOT NULL COMMENT 'game-id where teamkill was performed',
  `gametime` mediumint(8) unsigned NOT NULL COMMENT 'time of game in seconds when tk was performed',
  `reported_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `game_id` (`game_id`),
  KEY `teamkiller_fk` (`teamkiller`),
  KEY `victim_fk` (`victim`),
  CONSTRAINT `teamkiller_fk` FOREIGN KEY (`teamkiller`) REFERENCES `login` (`id`),
  CONSTRAINT `teamkills_game_stats_id_fk` FOREIGN KEY (`game_id`) REFERENCES `game_stats` (`id`),
  CONSTRAINT `victim_fk` FOREIGN KEY (`victim`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `teamkills` WRITE;
/*!40000 ALTER TABLE `teamkills` DISABLE KEYS */;
/*!40000 ALTER TABLE `teamkills` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tutorial` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `map_version_id` mediumint(8) unsigned DEFAULT NULL,
  `title_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The key for the title of the tutorial shown in client',
  `description_key` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The key for the description of the tutorial, the text in the messages table must be in HTML',
  `category` int(10) unsigned NOT NULL,
  `image` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The ''image''-path for to a preview image of the tutorial, relative to the base url defined in the api',
  `ordinal` int(11) NOT NULL COMMENT 'The ''ordinal'' which defines in which order the tutorials are shown in the client (within their category)',
  `launchable` tinyint(1) NOT NULL COMMENT 'Boolean that defines whether or not the tutorial can be launched',
  `technical_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The ''technical_name'' of the tutorial given to the tutorial mod to decide what tutorial to start, when implemented',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `tutorial_map_version` (`map_version_id`),
  KEY `tutorial_category` (`category`),
  CONSTRAINT `tutorial_category` FOREIGN KEY (`category`) REFERENCES `tutorial_category` (`id`),
  CONSTRAINT `tutorial_map_version` FOREIGN KEY (`map_version_id`) REFERENCES `map_version` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `tutorial` WRITE;
/*!40000 ALTER TABLE `tutorial` DISABLE KEYS */;
/*!40000 ALTER TABLE `tutorial` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tutorial_category` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `category_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `tutorial_category` WRITE;
/*!40000 ALTER TABLE `tutorial_category` DISABLE KEYS */;
/*!40000 ALTER TABLE `tutorial_category` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tutorial_sections` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `section` varchar(45) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `tutorial_sections` WRITE;
/*!40000 ALTER TABLE `tutorial_sections` DISABLE KEYS */;
/*!40000 ALTER TABLE `tutorial_sections` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tutorials` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `section` int(10) unsigned NOT NULL,
  `name` varchar(45) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `url` varchar(45) COLLATE utf8mb4_unicode_ci NOT NULL,
  `map` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sectionIdx` (`section`),
  CONSTRAINT `tutorials_ibfk_1` FOREIGN KEY (`section`) REFERENCES `tutorial_sections` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `tutorials` WRITE;
/*!40000 ALTER TABLE `tutorials` DISABLE KEYS */;
/*!40000 ALTER TABLE `tutorials` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `unique_id_users` (
  `user_id` mediumint(8) unsigned NOT NULL,
  `uniqueid_hash` char(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`,`uniqueid_hash`),
  KEY `FK_user_hash_to_uid` (`uniqueid_hash`),
  CONSTRAINT `FK_unique_id_users_user_id_to_login` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`),
  CONSTRAINT `FK_user_hash_to_uid` FOREIGN KEY (`uniqueid_hash`) REFERENCES `uniqueid` (`hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `unique_id_users` WRITE;
/*!40000 ALTER TABLE `unique_id_users` DISABLE KEYS */;
/*!40000 ALTER TABLE `unique_id_users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `uniqueid` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `hash` char(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mem_SerialNumber` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `deviceID` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `manufacturer` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `processorId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `SMBIOSBIOSVersion` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `serialNumber` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `volumeSerialNumber` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uid_hash_index` (`hash`)
) ENGINE=InnoDB AUTO_INCREMENT=289563 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `uniqueid` WRITE;
/*!40000 ALTER TABLE `uniqueid` DISABLE KEYS */;
/*!40000 ALTER TABLE `uniqueid` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `uniqueid_exempt` (
  `user_id` mediumint(8) unsigned DEFAULT NULL,
  `reason` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `idUser` (`user_id`),
  CONSTRAINT `FK_uniqueid_exempt_user_id_to_login` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `uniqueid_exempt` WRITE;
/*!40000 ALTER TABLE `uniqueid_exempt` DISABLE KEYS */;
/*!40000 ALTER TABLE `uniqueid_exempt` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_balancetesting` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_balancetesting` WRITE;
/*!40000 ALTER TABLE `updates_balancetesting` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_balancetesting` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_balancetesting_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=1128 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_balancetesting_files` WRITE;
/*!40000 ALTER TABLE `updates_balancetesting_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_balancetesting_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_blackops` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_blackops` WRITE;
/*!40000 ALTER TABLE `updates_blackops` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_blackops` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_blackops_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_blackops_files` WRITE;
/*!40000 ALTER TABLE `updates_blackops_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_blackops_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_civilians` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_civilians` WRITE;
/*!40000 ALTER TABLE `updates_civilians` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_civilians` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_civilians_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_civilians_files` WRITE;
/*!40000 ALTER TABLE `updates_civilians_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_civilians_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_claustrophobia` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_claustrophobia` WRITE;
/*!40000 ALTER TABLE `updates_claustrophobia` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_claustrophobia` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_claustrophobia_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_claustrophobia_files` WRITE;
/*!40000 ALTER TABLE `updates_claustrophobia_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_claustrophobia_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_coop` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_coop` WRITE;
/*!40000 ALTER TABLE `updates_coop` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_coop` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_coop_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=83 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_coop_files` WRITE;
/*!40000 ALTER TABLE `updates_coop_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_coop_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_diamond` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_diamond` WRITE;
/*!40000 ALTER TABLE `updates_diamond` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_diamond` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_diamond_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_diamond_files` WRITE;
/*!40000 ALTER TABLE `updates_diamond_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_diamond_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_faf` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_faf` WRITE;
/*!40000 ALTER TABLE `updates_faf` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_faf` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_faf_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=746 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_faf_files` WRITE;
/*!40000 ALTER TABLE `updates_faf_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_faf_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_fafbeta` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_fafbeta` WRITE;
/*!40000 ALTER TABLE `updates_fafbeta` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_fafbeta` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_fafbeta_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=324 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_fafbeta_files` WRITE;
/*!40000 ALTER TABLE `updates_fafbeta_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_fafbeta_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_fafdevelop` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_fafdevelop` WRITE;
/*!40000 ALTER TABLE `updates_fafdevelop` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_fafdevelop` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_fafdevelop_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_fafdevelop_files` WRITE;
/*!40000 ALTER TABLE `updates_fafdevelop_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_fafdevelop_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_gw` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_gw` WRITE;
/*!40000 ALTER TABLE `updates_gw` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_gw` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_gw_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_gw_files` WRITE;
/*!40000 ALTER TABLE `updates_gw_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_gw_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_koth` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_koth` WRITE;
/*!40000 ALTER TABLE `updates_koth` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_koth` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_koth_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_koth_files` WRITE;
/*!40000 ALTER TABLE `updates_koth_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_koth_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_labwars` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_labwars` WRITE;
/*!40000 ALTER TABLE `updates_labwars` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_labwars` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_labwars_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_labwars_files` WRITE;
/*!40000 ALTER TABLE `updates_labwars_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_labwars_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_murderparty` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_murderparty` WRITE;
/*!40000 ALTER TABLE `updates_murderparty` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_murderparty` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_murderparty_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_murderparty_files` WRITE;
/*!40000 ALTER TABLE `updates_murderparty_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_murderparty_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_nomads` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_nomads` WRITE;
/*!40000 ALTER TABLE `updates_nomads` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_nomads` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_nomads_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_nomads_files` WRITE;
/*!40000 ALTER TABLE `updates_nomads_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_nomads_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_phantomx` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_phantomx` WRITE;
/*!40000 ALTER TABLE `updates_phantomx` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_phantomx` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_phantomx_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=95 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_phantomx_files` WRITE;
/*!40000 ALTER TABLE `updates_phantomx_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_phantomx_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_tutorials` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_tutorials` WRITE;
/*!40000 ALTER TABLE `updates_tutorials` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_tutorials` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_tutorials_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_tutorials_files` WRITE;
/*!40000 ALTER TABLE `updates_tutorials_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_tutorials_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_vanilla` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_vanilla` WRITE;
/*!40000 ALTER TABLE `updates_vanilla` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_vanilla` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_vanilla_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_vanilla_files` WRITE;
/*!40000 ALTER TABLE `updates_vanilla_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_vanilla_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_xtremewars` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `filename` varchar(45) NOT NULL,
  `path` varchar(45) NOT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_xtremewars` WRITE;
/*!40000 ALTER TABLE `updates_xtremewars` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_xtremewars` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `updates_xtremewars_files` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fileId` smallint(5) unsigned NOT NULL,
  `version` int(11) NOT NULL,
  `name` varchar(45) NOT NULL,
  `md5` varchar(45) NOT NULL,
  `obselete` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fileId` (`fileId`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `updates_xtremewars_files` WRITE;
/*!40000 ALTER TABLE `updates_xtremewars_files` DISABLE KEYS */;
/*!40000 ALTER TABLE `updates_xtremewars_files` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_group` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `technical_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'hardcoded names to be used in code',
  `parent_group_id` mediumint(8) unsigned DEFAULT NULL,
  `public` tinyint(1) NOT NULL COMMENT 'Public groups are visible for everyone, the rest only for internal permissions',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `name_key` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'name key of user group in translation table',
  PRIMARY KEY (`id`),
  KEY `parent_group_key` (`parent_group_id`),
  CONSTRAINT `user_group_ibfk_1` FOREIGN KEY (`parent_group_id`) REFERENCES `user_group` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='List of all user groups. Some of them are only informative  (i.e. council of setons on website), others for permissions system.';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `user_group` WRITE;
/*!40000 ALTER TABLE `user_group` DISABLE KEYS */;
INSERT INTO `user_group` VALUES (1,'faf_organisation',NULL,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.organisation');
INSERT INTO `user_group` VALUES (2,'faf_councilor_administration',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.administration');
INSERT INTO `user_group` VALUES (3,'faf_councilor_balance',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.balance');
INSERT INTO `user_group` VALUES (4,'faf_councilor_devops',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.devops');
INSERT INTO `user_group` VALUES (5,'faf_councilor_game',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.game');
INSERT INTO `user_group` VALUES (6,'faf_councilor_maps_mods',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.maps_mods');
INSERT INTO `user_group` VALUES (7,'faf_councilor_moderation',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.moderation');
INSERT INTO `user_group` VALUES (8,'faf_councilor_player',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.player');
INSERT INTO `user_group` VALUES (9,'faf_councilor_promotion',1,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.councilor.promotion');
INSERT INTO `user_group` VALUES (10,'faf_balance_team',3,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.balance_team');
INSERT INTO `user_group` VALUES (11,'faf_server_administrators',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.server_administrators');
INSERT INTO `user_group` VALUES (12,'faf_devs_java_client',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.devs.java_client');
INSERT INTO `user_group` VALUES (13,'faf_devs_java_api',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.java_api');
INSERT INTO `user_group` VALUES (14,'faf_devs_java_lobby_server',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.java_server');
INSERT INTO `user_group` VALUES (15,'faf_devs_java_ice_adapter',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.java.ice_adapter');
INSERT INTO `user_group` VALUES (16,'faf_devs_python_client',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.python_client');
INSERT INTO `user_group` VALUES (17,'faf_devs_python_lobby_server',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.python_lobby_server');
INSERT INTO `user_group` VALUES (18,'faf_devs_python_replay_server',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.python_replay_server');
INSERT INTO `user_group` VALUES (19,'faf_devs_website',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.website');
INSERT INTO `user_group` VALUES (20,'faf_devs_unitdb',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.unitdb');
INSERT INTO `user_group` VALUES (21,'faf_devs_galactic_war',4,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.galactic_war');
INSERT INTO `user_group` VALUES (22,'faf_devs_game_lua',5,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.game_lua');
INSERT INTO `user_group` VALUES (23,'faf_devs_game_exe',5,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.game_exe');
INSERT INTO `user_group` VALUES (24,'faf_devs_game_coop',5,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.devs.game_coop');
INSERT INTO `user_group` VALUES (25,'faf_testers_game_exe',5,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.testers.game_exe');
INSERT INTO `user_group` VALUES (26,'faf_mapper',6,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.mapper');
INSERT INTO `user_group` VALUES (27,'faf_modder',6,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.modder');
INSERT INTO `user_group` VALUES (28,'faf_moderators_global',7,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.moderators.global');
INSERT INTO `user_group` VALUES (29,'faf_moderators_discord',7,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.moderators.discord');
INSERT INTO `user_group` VALUES (30,'faf_tournament_directors',8,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.tournament_directors');
INSERT INTO `user_group` VALUES (31,'faf_casters',9,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.casters');
INSERT INTO `user_group` VALUES (32,'faf_streamer',9,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.streamers');
INSERT INTO `user_group` VALUES (33,'faf_wiki_editors',9,1,'2026-12-06 16:30:50','2026-12-06 16:30:50','user_group.faf.wiki_editors');
/*!40000 ALTER TABLE `user_group` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_group_assignment` (
  `id` mediumint(8) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` mediumint(8) unsigned NOT NULL,
  `group_id` mediumint(8) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `group_id` (`group_id`),
  CONSTRAINT `user_group_assignment_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`),
  CONSTRAINT `user_group_assignment_ibfk_2` FOREIGN KEY (`group_id`) REFERENCES `user_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Assign users (login) to a role (a bunch of permissions)';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `user_group_assignment` WRITE;
/*!40000 ALTER TABLE `user_group_assignment` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_group_assignment` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_notes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` mediumint(9) unsigned NOT NULL,
  `author` mediumint(9) unsigned NOT NULL,
  `watched` tinyint(4) NOT NULL DEFAULT '0' COMMENT 'boolean that marks notes that should be reviewed at a later time (i.e. gather facts before applying a ban)',
  `note` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_notes_user_login_id_fk` (`user_id`),
  KEY `user_notes_author_login_id_fk` (`author`),
  KEY `user_notes_watched_index` (`watched`),
  CONSTRAINT `user_notes_author_login_id_fk` FOREIGN KEY (`author`) REFERENCES `login` (`id`),
  CONSTRAINT `user_notes_user_login_id_fk` FOREIGN KEY (`user_id`) REFERENCES `login` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Notes taken by moderators';
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `user_notes` WRITE;
/*!40000 ALTER TABLE `user_notes` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_notes` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `version_lobby` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `file` varchar(100) DEFAULT NULL,
  `version` varchar(100) NOT NULL COMMENT 'Current version of the official client',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `version_lobby` WRITE;
/*!40000 ALTER TABLE `version_lobby` DISABLE KEYS */;
/*!40000 ALTER TABLE `version_lobby` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vm_exempt` (
  `idUser` mediumint(8) unsigned DEFAULT NULL,
  `reason` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  UNIQUE KEY `idUser` (`idUser`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `vm_exempt` WRITE;
/*!40000 ALTER TABLE `vm_exempt` DISABLE KEYS */;
/*!40000 ALTER TABLE `vm_exempt` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vote` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `player_id` mediumint(8) unsigned NOT NULL,
  `voting_subject_id` int(10) unsigned NOT NULL,
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `one_vote_only` (`player_id`,`voting_subject_id`),
  KEY `voting_subject_of_vote` (`voting_subject_id`),
  CONSTRAINT `player_of_vote` FOREIGN KEY (`player_id`) REFERENCES `login` (`id`),
  CONSTRAINT `voting_subject_of_vote` FOREIGN KEY (`voting_subject_id`) REFERENCES `voting_subject` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `vote` WRITE;
/*!40000 ALTER TABLE `vote` DISABLE KEYS */;
/*!40000 ALTER TABLE `vote` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `voting_answer` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `vote_id` int(10) unsigned NOT NULL,
  `voting_choice_id` int(10) unsigned NOT NULL,
  `alternative_ordinal` tinyint(3) unsigned DEFAULT NULL COMMENT 'Defines what preference for alternative voting this answer is',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `one_answer_only` (`vote_id`,`voting_choice_id`),
  KEY `voting_choice_of_voting_answer` (`voting_choice_id`),
  CONSTRAINT `vote_of_voting_answer` FOREIGN KEY (`vote_id`) REFERENCES `vote` (`id`),
  CONSTRAINT `voting_choice_of_voting_answer` FOREIGN KEY (`voting_choice_id`) REFERENCES `voting_choice` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `voting_answer` WRITE;
/*!40000 ALTER TABLE `voting_answer` DISABLE KEYS */;
/*!40000 ALTER TABLE `voting_answer` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `voting_choice` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `choice_text_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'With this key the ''choice_text'' can be loaded from the messages table',
  `voting_question_id` int(10) unsigned NOT NULL,
  `description_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'The ''description-key'' of the voting choice, with it additional information (HTML) can be loaded from the messages table',
  `ordinal` int(10) unsigned NOT NULL DEFAULT '0' COMMENT 'The ''ordinal'' of the voting choice, in the client choices are shown according to their ordinal value',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `voting_question_of_voting_choice` (`voting_question_id`),
  CONSTRAINT `voting_question_of_voting_choice` FOREIGN KEY (`voting_question_id`) REFERENCES `voting_question` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `voting_choice` WRITE;
/*!40000 ALTER TABLE `voting_choice` DISABLE KEYS */;
/*!40000 ALTER TABLE `voting_choice` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `voting_question` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `max_answers` int(10) unsigned NOT NULL DEFAULT '1',
  `question_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'With this key the ''question'' can be loaded from the messages table',
  `voting_subject_id` int(10) unsigned NOT NULL,
  `description_key` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The ''description-key'' of the voting question, with it additional information (HTML) can be loaded from the messages table',
  `ordinal` int(10) unsigned NOT NULL DEFAULT '0' COMMENT 'The ''ordinal'' of the voting question, in the client questions are shown according to their ordinal value',
  `alternative_voting` tinyint(3) unsigned NOT NULL DEFAULT '0' COMMENT 'Defines whether alternative voting applies to this question',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `voting_subject_of_voting_question` (`voting_subject_id`),
  CONSTRAINT `voting_subject_of_voting_question` FOREIGN KEY (`voting_subject_id`) REFERENCES `voting_subject` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `voting_question` WRITE;
/*!40000 ALTER TABLE `voting_question` DISABLE KEYS */;
/*!40000 ALTER TABLE `voting_question` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `voting_subject` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `subject_key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'With this key the ''subject'' can be loaded from the messages table',
  `begin_of_vote_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `end_of_vote_time` datetime NOT NULL,
  `min_games_to_vote` int(10) unsigned NOT NULL DEFAULT '0' COMMENT 'The number of games a player must have to in order to vote',
  `description_key` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'The ''description-key'' of the voting subject with it additional information (HTML) can be loaded from the messages table',
  `topic_url` mediumtext COLLATE utf8mb4_unicode_ci COMMENT 'An URL to a page with additional information, e.g. a forum post.',
  `reveal_winner` tinyint(3) unsigned NOT NULL DEFAULT '0' COMMENT 'When set to true after voting ended the winner is calculated and shown publicly',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `voting_subject` WRITE;
/*!40000 ALTER TABLE `voting_subject` DISABLE KEYS */;
/*!40000 ALTER TABLE `voting_subject` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `winner_for_voting_question` (
  `voting_question_id` int(10) unsigned NOT NULL,
  `voting_choice_id` int(10) unsigned NOT NULL,
  KEY `voting_question_of_winner` (`voting_question_id`),
  KEY `voting_choice_of_winner` (`voting_choice_id`),
  CONSTRAINT `voting_choice_of_winner` FOREIGN KEY (`voting_choice_id`) REFERENCES `voting_choice` (`id`),
  CONSTRAINT `voting_question_of_winner` FOREIGN KEY (`voting_question_id`) REFERENCES `voting_question` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `winner_for_voting_question` WRITE;
/*!40000 ALTER TABLE `winner_for_voting_question` DISABLE KEYS */;
/*!40000 ALTER TABLE `winner_for_voting_question` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `update_game_reviews_summary`(p_game_id INT UNSIGNED)
    MODIFIES SQL DATA
BEGIN
    SELECT
      IFNULL(sum((score - 1) * 0.25), 0),
      IFNULL(sum(1 - (score - 1) * 0.25), 0),
      IFNULL(sum(score), 0),
      IFNULL(count(*), 0)
    INTO @new_positive, @new_negative, @new_score, @new_reviews
    FROM game_review
    WHERE game_id = p_game_id;

    -- See https://onextrapixel.com/how-to-build-a-5-star-rating-system-with-wilson-interval-in-mysql/
    SET @new_lower_bound = IFNULL(
        ((@new_positive + 1.9208) / IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1) -
         1.96 * SQRT((@new_positive * @new_negative) / (@new_positive + @new_negative) + 0.9604) /
         IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1)) /
        (1 + 3.8416 / IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1)), 0);

    INSERT INTO game_reviews_summary (game_id, positive, negative, score, reviews, lower_bound)
    VALUES (p_game_id, @new_positive, @new_negative, @new_score, @new_reviews, @new_lower_bound)
    ON DUPLICATE KEY UPDATE
      positive    = @new_positive,
      negative    = @new_negative,
      score       = @new_score,
      reviews     = @new_reviews,
      lower_bound = @new_lower_bound;
  END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `update_game_review_summary`(IN game_id INT)
    READS SQL DATA
BEGIN
    -- Update average review score and number of reviews in table `game_stats`
    SELECT
      COALESCE(AVG(score), 0),
      COALESCE(count(*), 0)
    INTO @averageScore, @reviews
    FROM game_review
    WHERE game_review.game_id = game_id;

    UPDATE game_stats
    SET game_stats.average_review_score = @averageScore,
      game_stats.reviews                = @reviews
    WHERE id = game_id;
  END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `update_map_review_summary`(IN map_version_id INT)
    READS SQL DATA
BEGIN
    -- Update average review score and number of reviews in table `map_version`
    SELECT
      COALESCE(AVG(score), 0),
      COALESCE(count(*), 0)
    INTO @averageScore, @reviews
    FROM map_version_review
    WHERE map_version_review.map_version_id = map_version_id;

    UPDATE map_version
    SET map_version.average_review_score = @averageScore,
      map_version.reviews                = @reviews
    WHERE id = map_version_id;

    -- Update average review score and number of reviews of all other map versions belonging to the same map
    SELECT
      COALESCE(AVG(score), 0),
      COALESCE(count(*), 0)
    INTO @averageScore, @reviews
    FROM map_version_review
      JOIN map_version ON map_version_review.map_version_id = map_version.id
    WHERE map_version.map_id =
          (SELECT new_version.map_id
           FROM map_version new_version
           WHERE new_version.id = map_version_id);

    UPDATE map
      JOIN map_version ON map.id = map_version.map_id
    SET map.average_review_score = @averageScore,
      map.reviews                = @reviews
    WHERE map_version.id = map_version_id;
  END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `update_map_version_reviews_summary`(p_map_version_id INT UNSIGNED)
    MODIFIES SQL DATA
BEGIN
    SELECT
      IFNULL(sum((score - 1) * 0.25), 0),
      IFNULL(sum(1 - (score - 1) * 0.25), 0),
      IFNULL(sum(score), 0),
      IFNULL(count(*), 0)
    INTO @new_positive, @new_negative, @new_score, @new_reviews
    FROM map_version_review
    WHERE map_version_id = p_map_version_id;

    -- See https://onextrapixel.com/how-to-build-a-5-star-rating-system-with-wilson-interval-in-mysql/
    SET @new_lower_bound = IFNULL(
        ((@new_positive + 1.9208) / IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1) -
         1.96 * SQRT((@new_positive * @new_negative) / (@new_positive + @new_negative) + 0.9604) /
         IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1)) /
        (1 + 3.8416 / IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1)), 0);

    INSERT INTO map_version_reviews_summary (map_version_id, positive, negative, score, reviews, lower_bound)
    VALUES (p_map_version_id, @new_positive, @new_negative, @new_score, @new_reviews, @new_lower_bound)
    ON DUPLICATE KEY UPDATE
      positive    = @new_positive,
      negative    = @new_negative,
      score       = @new_score,
      reviews     = @new_reviews,
      lower_bound = @new_lower_bound;
  END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `update_mod_review_summary`(IN mod_version_id INT)
    READS SQL DATA
BEGIN
    -- Update average review score and number of reviews in table `mod_version`
    SELECT
      COALESCE(AVG(score), 0),
      COALESCE(count(*), 0)
    INTO @averageScore, @reviews
    FROM mod_version_review
    WHERE mod_version_review.mod_version_id = mod_version_id;

    UPDATE mod_version
    SET mod_version.average_review_score = @averageScore,
      mod_version.reviews                = @reviews
    WHERE id = mod_version_id;

    -- Update average review score and number of reviews of all other mod versions belonging to the same mod
    SELECT
      COALESCE(AVG(score), 0),
      COALESCE(count(*), 0)
    INTO @averageScore, @reviews
    FROM mod_version_review
      JOIN mod_version ON mod_version_review.mod_version_id = mod_version.id
    WHERE mod_version.mod_id =
          (SELECT new_version.mod_id
           FROM mod_version new_version
           WHERE new_version.id = mod_version_id);

    UPDATE `mod`
      JOIN mod_version ON `mod`.id = mod_version.mod_id
    SET `mod`.average_review_score = @averageScore,
      `mod`.reviews                = @reviews
    WHERE mod_version.id = mod_version_id;
  END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'IGNORE_SPACE,ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE PROCEDURE `update_mod_version_reviews_summary`(p_mod_version_id INT UNSIGNED)
    MODIFIES SQL DATA
BEGIN
    SELECT
      IFNULL(sum((score - 1) * 0.25), 0),
      IFNULL(sum(1 - (score - 1) * 0.25), 0),
      IFNULL(sum(score), 0),
      IFNULL(count(*), 0)
    INTO @new_positive, @new_negative, @new_score, @new_reviews
    FROM mod_version_review
    WHERE mod_version_id = p_mod_version_id;

    -- See https://onextrapixel.com/how-to-build-a-5-star-rating-system-with-wilson-interval-in-mysql/
    SET @new_lower_bound = IFNULL(
        ((@new_positive + 1.9208) / IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1) -
         1.96 * SQRT((@new_positive * @new_negative) / (@new_positive + @new_negative) + 0.9604) /
         IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1)) /
        (1 + 3.8416 / IF(@new_positive + @new_negative != 0, @new_positive + @new_negative, 1)), 0);

    INSERT INTO mod_version_reviews_summary (mod_version_id, positive, negative, score, reviews, lower_bound)
    VALUES (p_mod_version_id, @new_positive, @new_negative, @new_score, @new_reviews, @new_lower_bound)
    ON DUPLICATE KEY UPDATE
      positive    = @new_positive,
      negative    = @new_negative,
      score       = @new_score,
      reviews     = @new_reviews,
      lower_bound = @new_lower_bound;
  END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50001 DROP VIEW IF EXISTS `chat_ban`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `chat_ban` AS select `ban`.`player_id` AS `idUser`,`ban`.`reason` AS `reason`,coalesce(`ban`.`revoke_time`,`ban`.`expires_at`,cast('2999-12-31' as date)) AS `expires_at` from `ban` where (`ban`.`level` = 'CHAT') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `lobby_ban`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `lobby_ban` AS select `ban`.`player_id` AS `idUser`,`ban`.`reason` AS `reason`,coalesce(`ban`.`revoke_time`,`ban`.`expires_at`,cast('2999-12-31' as date)) AS `expires_at` from `ban` where (`ban`.`level` = 'GLOBAL') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `map_statistics`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `map_statistics` AS select `map_version`.`map_id` AS `map_id`,coalesce(sum(`table_map_features`.`downloads`),0) AS `downloads`,coalesce(sum(`table_map_features`.`times_played`),0) AS `plays`,coalesce(sum(`table_map_features`.`num_draws`),0) AS `draws` from (`map_version` left join `table_map_features` on((`map_version`.`id` = `table_map_features`.`map_id`))) group by `map_version`.`map_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `map_version_statistics`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `map_version_statistics` AS select `map_version`.`id` AS `map_version_id`,coalesce(`table_map_features`.`downloads`,0) AS `downloads`,coalesce(`table_map_features`.`times_played`,0) AS `plays`,coalesce(`table_map_features`.`num_draws`,0) AS `draws` from (`map_version` left join `table_map_features` on((`table_map_features`.`map_id` = `map_version`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `table_map`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `table_map` AS (select `v`.`id` AS `id`,`m`.`display_name` AS `name`,`v`.`description` AS `description`,`v`.`max_players` AS `max_players`,`m`.`map_type` AS `map_type`,`m`.`battle_type` AS `battle_type`,`v`.`width` AS `map_sizeX`,`v`.`height` AS `map_sizeY`,`v`.`version` AS `version`,`v`.`filename` AS `filename`,`v`.`hidden` AS `hidden`,`m`.`id` AS `mapuid` from (`map` `m` join `map_version` `v` on((`m`.`id` = `v`.`map_id`)))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `table_mod`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 SQL SECURITY DEFINER */
/*!50001 VIEW `table_mod` AS select `v`.`id` AS `id`,`v`.`uid` AS `uid`,`m`.`display_name` AS `name`,`v`.`version` AS `version`,`m`.`author` AS `author`,(case `v`.`type` when 'UI' then 1 when 'SIM' then 0 end) AS `ui`,`v`.`create_time` AS `date`,coalesce(`s`.`downloads`,0) AS `downloads`,coalesce(`s`.`likes`,0) AS `likes`,coalesce(`s`.`times_played`,0) AS `played`,`v`.`description` AS `description`,`s`.`likers` AS `likers`,`v`.`filename` AS `filename`,`v`.`icon` AS `icon`,`v`.`ranked` AS `ranked` from ((`mod` `m` join `mod_version` `v` on((`m`.`id` = `v`.`mod_id`))) left join `mod_stats` `s` on((`m`.`id` = `s`.`mod_id`))) where (`v`.`hidden` = 0) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

