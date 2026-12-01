-- ============================================================
-- 03 · The JOIN operation（多表连接）—— 已完成 Q1~Q12（全节）
-- 数据源：SQLZOO 中文版「The JOIN operation」
-- 一句话总结：JOIN 用「两表共有的值」把行对起来；ON 写的是「凭什么对」
--
-- 中文版真实表结构（机翻过，列名跟英文原版不一样，务必以这里为准）：
--   goal   : game(比赛号), team(球队短码), player(球员名), gtime(第几分钟)
--   team   : id(短码), teamname(队名), coach(教练)
--   game   : id, played(日期), city(城市/球场), team1, team2
--   player : team(所属球队), playername(姓名), pos(位置)
--
-- 记录：Q1–Q3 于 11.21 完成；Q4–Q12 于 12.01 完成。
-- ============================================================


-- ---------- 起点：Q3 第一个 JOIN（11.21）----------
-- 题目：第 8 分钟之前的进球，显示球员、球队名
-- 要点：goal 里只有球队短码，要连 team 表才拿得到队名
SELECT player, gtime, teamname
FROM goal JOIN team ON goal.team = team.id
WHERE gtime < 8;


-- ---------- A 组：两表 JOIN + WHERE 筛选 ----------

-- Q4 教练是「塞巴斯蒂安…」的球队，列出进球球员、队名、教练
-- 要点：LIKE '前缀%' 匹配「塞巴斯蒂安」开头（后面还接姓氏）
SELECT player, teamname, coach
FROM goal JOIN team ON goal.team = team.id
WHERE coach LIKE 'Sébastien%';

-- Q5 Harry Edward Kane 每个进球：球员、比赛号、城市
-- 要点：城市在 game 表 → 再连一张 game；列名是 city 不是 stadium
SELECT goal.player, goal.game, game.city
FROM goal JOIN game ON goal.game = game.id
WHERE player = 'Harry Edward Kane';

-- Q6 温哥华地区每粒进球：球员 + 球队短码
-- 要点：题目要「简代码」→ 直接取 goal.team，不用连 team 表拿全称
-- 坑：city 值是英文 Vancouver；中文写法可能只匹配到一部分，用 LIKE 兜住两种
SELECT player, team
FROM goal JOIN game ON goal.game = game.id
WHERE city LIKE '%温哥华%' OR city LIKE '%ancouver%';

-- Q7 温哥华地区每粒进球：球员 + 球队全称
-- 要点：跟 Q6 只差「再连 team 表、把 team 换成 teamname」
SELECT player, teamname
FROM goal
JOIN game ON goal.game = game.id
JOIN team ON goal.team = team.id
WHERE city = 'Vancouver';

-- Q8 2026-07-01 每场比赛的两支球队：城市 + 队名
-- 要点：一场比赛要出两行（每个参赛队一行）→ ON 后面用 OR 双条件
--       team1、team2 都指向 team.id，谁匹配上都算
SELECT city, teamname
FROM game
JOIN team ON team.id = game.team1 OR team.id = game.team2
WHERE played = '2026-07-01';

-- Q9 2026-07-02 每粒进球：队名 + 得分球员
-- 要点：goal→game 拿日期，goal→team 拿队名
SELECT teamname, goal.player
FROM game
JOIN goal ON goal.game = game.id
JOIN team ON goal.team = team.id
WHERE played = '2026-07-02';


-- ---------- B 组：三表 JOIN（这次连到 player 表）----------

-- Q10 墨西哥城每粒进球：日期、球员、位置
-- 要点：pos 只在 player 表；连接键两表叫法不同（goal.player = player.playername）
SELECT played, goal.player, POS
FROM goal
JOIN game ON goal.game = game.id
JOIN player ON playername = goal.player
WHERE city = 'Mexico City';

-- Q11 防守球员的每粒进球：球员 + 他所在球队的队名
-- 要点：连 team 必须用 player.team（球员自己的队），不能用 goal.team
--       乌龙球时 goal.team 记的是对手 —— 这是「提示」，不是筛选条件
SELECT player, teamname
FROM goal
JOIN player ON goal.player = playername
JOIN team ON team.id = player.team
WHERE pos = 'DEF';

-- Q12 加时赛每粒进球：球员、位置、队名、城市（四表连接）
-- 要点：四张表各取所需 —— goal(球员/分钟) + player(位置) + team(队名) + game(城市)
SELECT player, pos, teamname, city
FROM goal
JOIN player ON goal.player = playername
JOIN team ON team.id = player.team
JOIN game ON goal.game = game.id
WHERE gtime BETWEEN 91 AND 120;


-- ============================================================
-- 这一节踩过的坑（下次直接避开）
-- 1. 中文版把列名也机翻了：stadium→city、matchid→game、teamid→team、eteam→team
--    → 报「没有这一列」时，先 SELECT * FROM 表 LIMIT 3 看真实表头
-- 2. 数据值是「半翻译」的：队名翻成中文（瑞士/澳大利亚），球员名翻成中文，
--    但城市值是英文（Vancouver / Mexico City），位置值里 DEF/MID 和 前驱/门将 混着
--    → 值对不上时，用 SELECT DISTINCT 列 FROM 表 看真实取值
-- 3. FROM 后面不能直接跟 JOIN，必须「表A JOIN 表B」，左边那张表不能省
-- 4. SELECT 里写的是列名，不是表名（写 game 会报错，要写 game.city）
-- 5. 题目里的「注意」「提示」是在告诉你哪一列容易连错，不是要你加进 WHERE
-- ============================================================
