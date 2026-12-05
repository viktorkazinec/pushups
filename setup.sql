-- Push-up tracker: run once in Supabase SQL Editor

create table public.ticks (
  day        date     not null,
  person     text     not null check (person in ('aleksandr','eva','jadvyga','marzena','tadeusz','viktor')),
  state      smallint not null default 0 check (state between 0 and 2),  -- 0 none, 1 some, 2 full 30
  updated_by text     check (updated_by in ('aleksandr','eva','jadvyga','marzena','tadeusz','viktor')),
  updated_at timestamptz not null default now(),
  primary key (day, person)
);

create table public.tick_log (
  id         bigint generated always as identity primary key,
  day        date     not null,
  person     text     not null,
  old_state  smallint,
  new_state  smallint not null,
  changed_by text,
  changed_at timestamptz not null default now()
);

alter table public.ticks    enable row level security;
alter table public.tick_log enable row level security;  -- no anon policies: page cannot read or edit the log

grant select, insert, update on public.ticks to anon;

create policy "anyone can read" on public.ticks
  for select to anon using (true);

create policy "add from start date to today (Vilnius)" on public.ticks
  for insert to anon
  with check (day >= date '2026-12-04'
          and day <= (now() at time zone 'Europe/Vilnius')::date);

create policy "change from start date to today (Vilnius)" on public.ticks
  for update to anon
  using (true)
  with check (day >= date '2026-12-04'
          and day <= (now() at time zone 'Europe/Vilnius')::date);

-- Server sets the timestamp and writes the log; the page cannot skip it
create function public.ticks_before_write() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.updated_at := now();
  if tg_op = 'INSERT' or new.state is distinct from old.state then
    insert into public.tick_log (day, person, old_state, new_state, changed_by)
    values (new.day, new.person,
            case when tg_op = 'UPDATE' then old.state end,
            new.state, new.updated_by);
  end if;
  return new;
end $$;

create trigger ticks_before_write
  before insert or update on public.ticks
  for each row execute function public.ticks_before_write();
