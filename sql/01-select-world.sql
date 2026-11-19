-- ============================================================
-- 01 · SELECT from WORLD（单表筛选）
-- 数据源：SQLZOO 的 world 表
-- 覆盖：WHERE / LIKE / OR / AND / ROUND / LENGTH / LEFT / NOT LIKE
-- 每条都附「这题在考什么」，方便以后复习时只看注释就能想
-- ============================================================


-- Q6 名字里包含 United 的国家
-- 考点：LIKE + % 通配。包含 = '%X%'，开头 = 'X%'，结尾 = '%X'，完全相等 = 'X'
SELECT name
FROM world
WHERE name LIKE '%United%';


-- Q7 面积 > 300 万 或 人口 > 2.5 亿
-- 考点：OR 是「或」（满足一个就算），跟 AND 区分；「超过」不含等于，用 >
SELECT name, population, area
FROM world
WHERE area > 3000000
   OR population > 250000000;


-- Q8 面积大或人口多，但不能两者都满足（异或）
-- 考点：SQL 没有 xor，拆成两种情况用 OR 连；括号必须加，否则 AND 优先级高于 OR 会退化成 Q7
SELECT name, population, area
FROM world
WHERE (area > 3000000 AND population <= 250000000)
   OR (area <= 3000000 AND population > 250000000);


-- Q9 南美各国的人均 GDP 和人口（百万），保留 2 位小数
-- 考点：ROUND(值, 小数位)；单位换算靠除以零；中文题目 vs 英文数据值（南美 = 'South America'）
SELECT name,
       ROUND(population / 1000000, 2) AS population_million,
       ROUND(gdp / 1000000000, 2)     AS gdp_billion
FROM world
WHERE continent = 'South America';


-- Q10 人均 GDP 至少 1 万亿的国家，四舍五入到 1000
-- 考点：ROUND 第二位可以是负数，-3 = 精确到千位；「至少」含等号，用 >=
SELECT name,
       ROUND(gdp / population, -3) AS per_capita_gdp
FROM world
WHERE gdp >= 1000000000000;


-- Q11 国家名和首都名字符数一样长
-- 考点：LENGTH()；条件的左右两边都可以放函数，不一定是列 vs 常数
SELECT name, capital
FROM world
WHERE LENGTH(name) = LENGTH(capital);


-- Q12 名字和首都首字母相同，且两者不是同一个词
-- 考点：LEFT(字符串, 1) 取首字母；<> 是不等于；「并且」用 AND
SELECT name, capital
FROM world
WHERE LEFT(name, 1) = LEFT(capital, 1)
  AND name <> capital;


-- Q13 名字里五个元音都有，且不含空格
-- 考点：多个 LIKE 用 AND 连接（不是 OR）；NOT LIKE '% %' 表示不含空格
SELECT name
FROM world
WHERE name LIKE '%a%'
  AND name LIKE '%e%'
  AND name LIKE '%i%'
  AND name LIKE '%o%'
  AND name LIKE '%u%'
  AND name NOT LIKE '% %';
