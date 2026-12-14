-- Supabase SQL Editorで一度実行してください。
create table if not exists public.posts (
  id bigint generated always as identity primary key,
  game text not null check (char_length(game) between 1 and 60),
  title text not null check (char_length(title) between 1 and 80),
  body text not null check (char_length(body) between 1 and 3000),
  created_at timestamptz not null default now()
);

alter table public.posts enable row level security;

drop policy if exists "Anyone can read posts" on public.posts;
create policy "Anyone can read posts" on public.posts
  for select to anon, authenticated using (true);

drop policy if exists "Anyone can submit posts" on public.posts;
create policy "Anyone can submit posts" on public.posts
  for insert to anon, authenticated with check (
    char_length(game) between 1 and 60 and
    char_length(title) between 1 and 80 and
    char_length(body) between 1 and 3000
  );

grant select, insert on public.posts to anon, authenticated;
grant usage, select on sequence public.posts_id_seq to anon, authenticated;

-- いいね・バッドの共有カウント用テーブル。1ブラウザにつき各投稿1票で、後から変更できます。
create table if not exists public.post_votes (
  post_id bigint not null references public.posts(id) on delete cascade,
  voter_id text not null check (char_length(voter_id) between 1 and 80),
  vote smallint not null check (vote in (-1, 1)),
  created_at timestamptz not null default now(),
  primary key (post_id, voter_id)
);

alter table public.post_votes enable row level security;

drop policy if exists "Anyone can read post votes" on public.post_votes;
create policy "Anyone can read post votes" on public.post_votes
  for select to anon, authenticated using (true);

drop policy if exists "Anyone can cast a vote" on public.post_votes;
create policy "Anyone can cast a vote" on public.post_votes
  for insert to anon, authenticated with check (
    char_length(voter_id) between 1 and 80 and vote in (-1, 1)
  );

drop policy if exists "Anyone can change their vote" on public.post_votes;
create policy "Anyone can change their vote" on public.post_votes
  for update to anon, authenticated using (true) with check (
    char_length(voter_id) between 1 and 80 and vote in (-1, 1)
  );

grant select, insert, update on public.post_votes to anon, authenticated;
