-- 学习摆摊 · Supabase 建表脚本
-- 使用方法：打开 Supabase 项目 xuexi-baitan → SQL Editor → 新建查询 → 粘贴本文件 → Run。
-- 说明：浏览器端只使用可公开的 Publishable key，不需要任何高权限服务端密钥。
-- 本应用不做第三方登录，device_id 存在浏览器本地，players.id 直接使用这个 device_id（UUID）。

create extension if not exists pgcrypto;

-- 玩家表：一台设备一条记录
create table if not exists public.players (
  id uuid primary key,
  nickname text not null check (char_length(nickname) between 1 and 12),
  device_id text not null unique,
  coins integer not null default 0 check (coins >= 0),
  c_stars numeric(6,1) not null default 0 check (c_stars >= 0),
  python_stars numeric(6,1) not null default 0 check (python_stars >= 0),
  streak_days integer not null default 0 check (streak_days >= 0),
  pet_name text not null default '小橘',
  pet_skin text not null default 'default',
  avatar text not null default 'scholar',
  avatar_frame text not null default 'none',
  updated_at timestamptz not null default now()
);

-- 已有 players 表补外观字段：排行榜展示当前装备的皮肤与头像框
alter table public.players add column if not exists pet_name text not null default '小橘';
alter table public.players add column if not exists pet_skin text not null default 'default';
alter table public.players add column if not exists avatar text not null default 'scholar';
alter table public.players add column if not exists avatar_frame text not null default 'none';

-- 好友对战称号：首页、排行榜昵称下方展示
alter table public.players add column if not exists battle_title text not null default '';
alter table public.players add column if not exists battle_wins integer not null default 0;
alter table public.players add column if not exists battle_losses integer not null default 0;

-- 账号：8 位数字，跨设备登录用；唯一，不能重复
alter table public.players add column if not exists account_no text;
create unique index if not exists players_account_no_key on public.players (account_no);

-- 当前出战宠物的经验：换设备登录后恢复宠物等级
alter table public.players add column if not exists pet_exp integer not null default 0;

-- 星数改为支持 0.5 星（简单题 +0.5 星）。已有表必须执行这两句，否则小数星同步会失败。
alter table public.players alter column c_stars type numeric(6,1) using c_stars::numeric(6,1);
alter table public.players alter column python_stars type numeric(6,1) using python_stars::numeric(6,1);

-- 周榜表：同一玩家、同一语言、同一周只有一条记录
create table if not exists public.weekly_scores (
  player_id uuid not null references public.players(id) on delete cascade,
  language text not null check (language in ('c', 'python')),
  week_start date not null,
  weekly_coins integer not null default 0 check (weekly_coins >= 0),
  updated_at timestamptz not null default now(),
  primary key (player_id, language, week_start)
);

create index if not exists weekly_scores_board_idx
  on public.weekly_scores (language, week_start, weekly_coins desc);

-- 番茄坚持榜：同一玩家同一周只有一条记录
create table if not exists public.pomodoro_scores (
  player_id uuid not null references public.players(id) on delete cascade,
  week_start date not null,
  weekly_minutes integer not null default 0 check (weekly_minutes >= 0),
  streak_days integer not null default 0 check (streak_days >= 0),
  updated_at timestamptz not null default now(),
  primary key (player_id, week_start)
);

create index if not exists pomodoro_scores_board_idx
  on public.pomodoro_scores (week_start, streak_days desc, weekly_minutes desc);

-- 好友对战：异步对战，双方不需要同时在线
create table if not exists public.battles (
  invite_code text primary key check (char_length(invite_code) = 6),
  creator_id uuid not null references public.players(id) on delete cascade,
  opponent_id uuid references public.players(id) on delete set null,
  language text not null check (language in ('c', 'python')),
  question_ids jsonb not null,
  creator_score integer not null default 0 check (creator_score >= 0),
  creator_correct integer not null default 0 check (creator_correct >= 0),
  creator_time integer not null default 0 check (creator_time >= 0),
  opponent_score integer,
  opponent_correct integer,
  opponent_time integer,
  creator_done boolean not null default false,
  opponent_done boolean not null default false,
  status text not null default 'waiting' check (status in ('waiting', 'completed', 'expired')),
  creator_claimed boolean not null default false,
  opponent_claimed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  completed_at timestamptz
);

create index if not exists battles_status_idx
  on public.battles (status, created_at desc);

alter table public.battles add column if not exists creator_done boolean not null default false;
alter table public.battles add column if not exists opponent_done boolean not null default false;
alter table public.battles add column if not exists creator_claimed boolean not null default false;
alter table public.battles add column if not exists opponent_claimed boolean not null default false;
alter table public.battles add column if not exists updated_at timestamptz not null default now();

-- 行级安全：本应用无登录，允许 anon 读写；如需更严格可改为接入 Supabase Auth。
alter table public.players enable row level security;
alter table public.weekly_scores enable row level security;
alter table public.pomodoro_scores enable row level security;
alter table public.battles enable row level security;

drop policy if exists "players_anon_select" on public.players;
drop policy if exists "players_anon_insert" on public.players;
drop policy if exists "players_anon_update" on public.players;
drop policy if exists "weekly_anon_select" on public.weekly_scores;
drop policy if exists "weekly_anon_insert" on public.weekly_scores;
drop policy if exists "weekly_anon_update" on public.weekly_scores;
drop policy if exists "pomodoro_anon_select" on public.pomodoro_scores;
drop policy if exists "pomodoro_anon_insert" on public.pomodoro_scores;
drop policy if exists "pomodoro_anon_update" on public.pomodoro_scores;
drop policy if exists "battles_anon_select" on public.battles;
drop policy if exists "battles_anon_insert" on public.battles;
drop policy if exists "battles_anon_update" on public.battles;

create policy "players_anon_select" on public.players
  for select to anon, authenticated using (true);

create policy "players_anon_insert" on public.players
  for insert to anon, authenticated with check (true);

create policy "players_anon_update" on public.players
  for update to anon, authenticated using (true) with check (true);

create policy "weekly_anon_select" on public.weekly_scores
  for select to anon, authenticated using (true);

create policy "weekly_anon_insert" on public.weekly_scores
  for insert to anon, authenticated with check (true);

create policy "weekly_anon_update" on public.weekly_scores
  for update to anon, authenticated using (true) with check (true);

create policy "pomodoro_anon_select" on public.pomodoro_scores
  for select to anon, authenticated using (true);

create policy "pomodoro_anon_insert" on public.pomodoro_scores
  for insert to anon, authenticated with check (true);

create policy "pomodoro_anon_update" on public.pomodoro_scores
  for update to anon, authenticated using (true) with check (true);

create policy "battles_anon_select" on public.battles
  for select to anon, authenticated using (true);

create policy "battles_anon_insert" on public.battles
  for insert to anon, authenticated with check (true);

create policy "battles_anon_update" on public.battles
  for update to anon, authenticated using (true) with check (true);

grant usage on schema public to anon, authenticated;
grant select, insert, update on public.players to anon, authenticated;
grant select, insert, update on public.weekly_scores to anon, authenticated;
grant select, insert, update on public.pomodoro_scores to anon, authenticated;
grant select, insert, update on public.battles to anon, authenticated;

-- 让 PostgREST 立即刷新表缓存（建表后必须执行，否则 REST 可能仍报 PGRST205）
notify pgrst, 'reload schema';

-- 自检：执行后应返回 players、weekly_scores、pomodoro_scores、battles 四行
select table_name
from information_schema.tables
where table_schema = 'public'
  and table_name in ('players', 'weekly_scores', 'pomodoro_scores', 'battles')
order by table_name;
