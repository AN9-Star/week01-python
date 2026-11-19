-- ============================================================
-- 02 · SUM and COUNT（聚合 / 分组 / 分组后筛选）
-- 数据源：SQLZOO 的 world 表
-- 一句话总结：聚合 = 把多行压成一行；GROUP BY = 先切堆，再对每堆各算一次
-- ============================================================


-- Q1 全世界总人口
-- 考点：SUM 把一列所有值加起来，输出只有 1 行 1 列（239 行塌成 1 行）
SELECT SUM(population)
FROM world;


-- Q2 列出所有大洲，每个只出现一次
-- 考点：DISTINCT 紧跟在 SELECT 后面
-- 结果 8 行：除了七大洲，数据里还混了 Caribbean / Eurasia
-- → 经验：列名叫 continent 不代表值只有那几个洲，先 DISTINCT 看一眼再分组
SELECT DISTINCT continent
FROM world;


-- Q3 非洲的总 GDP
-- 考点：聚合 + WHERE，WHERE 决定「加哪些行」
SELECT SUM(gdp)
FROM world
WHERE continent = 'Africa';


-- Q4 面积至少 100 万平方公里的国家有几个
-- 考点：COUNT(*) 数行数；「至少」用 >=
SELECT COUNT(*)
FROM world
WHERE area >= 1000000;


-- Q5 爱沙尼亚、拉脱维亚、立陶宛三国的总人口
-- 考点：IN (...) 一次挑多个值，等价于一串 OR，但短得多
SELECT SUM(population)
FROM world
WHERE name IN ('Estonia', 'Latvia', 'Lithuania');


-- Q6 每个大洲各有多少国家
-- 考点：GROUP BY 切堆 + 每堆 COUNT 一次
-- 规则：SELECT 里只能放「分组列」和「聚合函数」，不能放别的列
-- 自检：8 个数字加起来应该等于全表行数，不等就说明分组有问题
SELECT continent, COUNT(*) AS country_count
FROM world
GROUP BY continent;


-- Q7 每个大洲里，人口不少于 1000 万的国家有几个
-- 考点：WHERE 在 GROUP BY 之前执行，先筛行再分组
-- 执行顺序：FROM → WHERE → GROUP BY → HAVING → SELECT
SELECT continent, COUNT(*) AS big_country_count
FROM world
WHERE population >= 10000000
GROUP BY continent;


-- Q8 总人口至少一亿的大洲
-- 考点：HAVING 筛「算出来的结果」
-- 判断标准：条件里有 SUM / COUNT / AVG → 用 HAVING；只有列名和数字 → 用 WHERE
-- 结果 6 行（加勒比海、大洋洲总人口不到一亿，被挡掉）
SELECT continent
FROM world
GROUP BY continent
HAVING SUM(population) >= 100000000;
