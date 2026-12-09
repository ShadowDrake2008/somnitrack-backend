begin;
create table public.sleep_logs (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 bed_at timestamptz not null, wake_at timestamptz not null, quality integer not null check (quality between 1 and 5),
 note text not null default '' check (char_length(note)<=500),
 duration_minutes integer generated always as (round(extract(epoch from (wake_at-bed_at))/60)::integer) stored,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check (wake_at>bed_at and wake_at-bed_at<=interval '24 hours'), unique(user_id,bed_at,wake_at)
);
create index sleep_logs_user_wake_idx on public.sleep_logs(user_id,wake_at);
create index sleep_logs_wake_idx on public.sleep_logs(wake_at);
create index sleep_logs_user_duration_idx on public.sleep_logs(user_id,duration_minutes);
create table public.preferences (
 user_id uuid primary key references auth.users(id) on delete cascade,
 target_minutes integer not null default 480 check(target_minutes between 240 and 720),
 reminder_time time not null default '22:30' check(reminder_time < time '24:00'),
 timezone text not null default 'Asia/Kolkata', updated_at timestamptz not null default now()
);
create function public.validate_sleep() returns trigger language plpgsql set search_path='' as $$begin
 if new.wake_at>now() then raise exception 'Future sleep is not permitted' using errcode='23514'; end if;
 new.updated_at=now(); return new; end;$$;
create trigger validate_sleep before insert or update on public.sleep_logs for each row execute function public.validate_sleep();
create function public.validate_preferences() returns trigger language plpgsql set search_path='' as $$begin
 if not exists(select 1 from pg_catalog.pg_timezone_names where name=new.timezone) then raise exception 'Invalid timezone' using errcode='23514'; end if;
 new.updated_at=now(); return new; end;$$;
create trigger validate_preferences before insert or update on public.preferences for each row execute function public.validate_preferences();
alter table public.sleep_logs enable row level security;
alter table public.preferences enable row level security;
revoke all on public.sleep_logs,public.preferences from anon,public;
grant select,insert,update,delete on public.sleep_logs,public.preferences to authenticated;
create policy logs_read on public.sleep_logs for select to authenticated using ((select auth.uid())=user_id);
create policy logs_insert on public.sleep_logs for insert to authenticated with check ((select auth.uid())=user_id);
create policy logs_update on public.sleep_logs for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy logs_delete on public.sleep_logs for delete to authenticated using ((select auth.uid())=user_id);
create policy prefs_read on public.preferences for select to authenticated using ((select auth.uid())=user_id);
create policy prefs_insert on public.preferences for insert to authenticated with check ((select auth.uid())=user_id);
create policy prefs_update on public.preferences for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy prefs_delete on public.preferences for delete to authenticated using ((select auth.uid())=user_id);
create function public.initialize_preferences() returns trigger language plpgsql security definer set search_path='' as $$begin
 insert into public.preferences(user_id) values(new.id) on conflict(user_id) do nothing; return new; end;$$;
revoke all on function public.initialize_preferences() from public,anon,authenticated;
create trigger somni_new_user after insert on auth.users for each row execute function public.initialize_preferences();
insert into public.preferences(user_id) select id from auth.users on conflict(user_id) do nothing;
commit;
