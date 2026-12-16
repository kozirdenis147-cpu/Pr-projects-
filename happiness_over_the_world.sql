CREATE OR REPLACE VIEW v_happiness_18_19 AS
WITH happiness_18_19 AS (
    SELECT
        2018 AS report_year,
        "Country or region" AS country,
        "Overall rank"::INT AS rank,
        "Score"::NUMERIC AS score,
        "GDP per capita"::NUMERIC AS gdp_per_capita,
        "Social support"::NUMERIC AS social_support,
        "Healthy life expectancy"::NUMERIC AS healthy_life_expectancy,
        "Freedom to make life choices"::NUMERIC AS freedom,
        "Generosity"::NUMERIC AS generosity,
        NULLIF("Perceptions of corruption"::text, 'N/A')::NUMERIC AS corruption_score
    FROM "2018_World_Happiness_Report"
    WHERE "Country or region" IS NOT NULL

    UNION ALL

    SELECT
        2019 AS report_year,
        "Country or region" AS country,
        "Overall rank"::INT AS rank,
        "Score"::NUMERIC AS score,
        "GDP per capita"::NUMERIC AS gdp_per_capita,
        "Social support"::NUMERIC AS social_support,
        "Healthy life expectancy"::NUMERIC AS healthy_life_expectancy,
        "Freedom to make life choices"::NUMERIC AS freedom,
        "Generosity"::NUMERIC AS generosity,
        "Perceptions of corruption"::NUMERIC AS corruption_score
    FROM "2019_World_Happiness_Report"
    WHERE "Country or region" IS NOT NULL
),
happiness_enriched AS (
    SELECT
        report_year,
        country,
        rank,
        ROUND(score, 3) AS score,
        ROUND(score - LAG(score) OVER (
            PARTITION BY country
            ORDER BY report_year
        ), 3) AS score_diff,
        LAG(rank) OVER (
            PARTITION BY country
            ORDER BY report_year
        ) - rank AS rank_diff,
        gdp_per_capita,
        social_support,
        healthy_life_expectancy,
        freedom,
        generosity,
        corruption_score,
        CASE
            WHEN rank <= 20 THEN 'Top 20'
            WHEN rank <= 50 THEN '21-50'
            WHEN rank <= 100 THEN '51-100'
            ELSE '100+'
        END AS happiness_tier,
        ROUND(AVG(score) OVER (PARTITION BY report_year), 3) AS world_avg_score,
        ROUND(MAX(score) OVER (PARTITION BY report_year), 3) AS world_max_score
    FROM happiness_18_19
)
SELECT
    report_year,
    country,
    happiness_tier,
    rank,
    rank_diff,
    score,
    score_diff,
    world_avg_score,
    world_max_score,
    ROUND(score - world_avg_score, 3) AS diff_vs_world_avg,
    gdp_per_capita,
    social_support,
    healthy_life_expectancy,
    freedom,
    generosity,
    corruption_score
FROM happiness_enriched;
