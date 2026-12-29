-- И98 · Каникулы промежутком: «+ Добавить» праздник на дни с p_from по p_to одним действием.
-- Каждый день идёт через save_holiday (0028) — те же правила: админ, прошедший день — с причиной,
-- закрытый месяц — отказ, запланированные занятия отменяются (holiday), проведённые остаются.
-- Одна транзакция: отказ на любом дне отменяет весь промежуток. Returns the lessons cancelled.
create or replace function public.save_holiday_range(
  p_from date,
  p_to date,
  p_name text,
  p_reason text default null
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_day date;
  v_cancelled integer := 0;
begin
  perform public.assert_admin();
  if p_from is null or p_to is null or p_to < p_from then
    raise exception 'holiday range is invalid' using errcode = 'check_violation';
  end if;
  if p_to - p_from > 61 then
    raise exception 'holiday range is longer than 62 days' using errcode = 'check_violation';
  end if;
  for v_day in select d::date from generate_series(p_from, p_to, interval '1 day') d loop
    v_cancelled := v_cancelled + public.save_holiday(v_day, p_name, p_reason);
  end loop;
  return v_cancelled;
end;
$$;

revoke execute on function public.save_holiday_range(date, date, text, text) from public, anon;
grant execute on function public.save_holiday_range(date, date, text, text) to authenticated;
