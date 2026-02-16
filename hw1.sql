
--Датасет: https://www.kaggle.com/datasets/bourdier/all-tv-series-details-dataset?select=tvs.json
create or replace table df as(
with cte as (select *
             from
                 read_json_auto("C:\Users\aboic\Downloads\tvs.json\tvs.json",
                                ignore_errors = true))
select id, name, original_name, in_production,
       status, original_language, unnest(origin_country) as origin_country,
       unnest(created_by).id as creator_id,
       unnest(created_by).name as creator_name,
       cast(case when first_air_date == '' then '2999-10-10' else first_air_date end as date) as first_air_date, cast(last_air_date as date) as last_air_date, number_of_episodes,
       number_of_seasons,
       unnest(production_companies).id as prod_id,
       unnest(production_companies).name as prod_name,
       unnest(genres).id as genre_id,
       unnest(genres).name as genre
from cte);


select * from df;

--До кожного жанру виводжу 3 серіала з найбільшою кількістю епізодів на сезон
with e_per_s as(
    select distinct name, genre, number_of_episodes, number_of_seasons,
                    case
                        when isnan(number_of_episodes/number_of_seasons) then 0
                        else (number_of_episodes/number_of_seasons)
                        end as episodes_per_season
    from df
)
select name, genre, number_of_episodes, number_of_seasons, episodes_per_season,
       row_number() over (partition by genre order by episodes_per_season desc) as rank
from e_per_s
qualify rank <=3
order by genre asc, rank asc;



--Кількість відмінених, завершених, продовжуючихся серіалів у кожної студії
select prod_name, status, count(status) as count_ from df
group by prod_name, status
order by prod_name, count_;

--До кодного жанру виводжу найдовший і найкоротший серіал за протяжністю виходу його серій
with cte as(
    select name, genre, first_air_date, last_air_date, last_air_date - first_air_date as duration, number_of_seasons,
        duration/number_of_seasons as average_time_between_seasons,
        row_number() over
        (partition by genre order by average_time_between_seasons desc) as largest_rank,
        row_number() over
        (partition by genre order by average_time_between_seasons asc) as lowest_rank
    from df
    where duration >=0
    qualify largest_rank = 1 or lowest_rank = 1)
            select * from cte
            order by genre, average_time_between_seasons;
