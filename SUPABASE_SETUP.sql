-- ============================================================
-- SPOTTER LOCAL — Script SQL completo
-- Executa no Supabase: SQL Editor → New Query → Cola tudo → Run
-- ============================================================

-- TABELA: profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  profile_type text check (profile_type in ('personal','business')),
  name text,
  email text,
  city text,
  country text,
  phone text,
  created_at timestamptz default now()
);
alter table public.profiles enable row level security;
create policy "Utilizador vê o seu perfil" on public.profiles
  for all using (auth.uid() = id);

-- TABELA: businesses
create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete cascade,
  business_name text not null,
  category text,
  city text,
  country text,
  address text,
  phone text,
  description text,
  website text,
  hours_open text default '08:00',
  hours_close text default '18:00',
  always_open boolean default false,
  cover_image text,
  gallery text[] default '{}',
  verified boolean default false,
  plan_id text check (plan_id in ('starter','pro','premium')) default 'starter',
  plan_status text check (plan_status in ('active','trial','overdue','blocked')) default 'trial',
  plan_renews_at timestamptz,
  payment_method text,
  last_payment_at timestamptz,
  lat double precision,
  lng double precision,
  rating numeric(3,2) default 0,
  reviews_count int default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.businesses enable row level security;
create policy "Dono gere o seu negócio" on public.businesses
  for all using (auth.uid() = owner_id);
create policy "Todos vêem negócios activos" on public.businesses
  for select using (plan_status in ('active','trial'));

-- TABELA: products
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references public.businesses(id) on delete cascade,
  name text not null,
  description text,
  price numeric(10,2) default 0,
  currency text default 'MZN',
  category text,
  image_url text,
  available boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.products enable row level security;
create policy "Dono gere produtos" on public.products
  for all using (
    auth.uid() = (select owner_id from public.businesses where id = business_id)
  );
create policy "Todos vêem produtos disponíveis" on public.products
  for select using (available = true);

-- TABELA: reviews
create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references public.businesses(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  rating int check (rating between 1 and 5),
  comment text,
  created_at timestamptz default now()
);
alter table public.reviews enable row level security;
create policy "Utilizador gere as suas reviews" on public.reviews
  for all using (auth.uid() = user_id);
create policy "Todos vêem reviews" on public.reviews
  for select using (true);

-- TABELA: messages
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references public.businesses(id) on delete cascade,
  sender_id uuid references auth.users(id) on delete cascade,
  receiver_id uuid references auth.users(id) on delete cascade,
  text text not null,
  read boolean default false,
  created_at timestamptz default now()
);
alter table public.messages enable row level security;
create policy "Apenas participantes vêem mensagens" on public.messages
  for all using (
    auth.uid() = sender_id or auth.uid() = receiver_id
  );

-- TABELA: subscriptions
create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references public.businesses(id) on delete cascade,
  plan_id text not null,
  amount numeric(10,2),
  currency text default 'MZN',
  payment_method text,
  payment_ref text,
  status text check (status in ('pending','confirmed','failed')) default 'pending',
  paid_at timestamptz,
  period_start timestamptz,
  period_end timestamptz,
  created_at timestamptz default now()
);
alter table public.subscriptions enable row level security;
create policy "Dono vê as suas subscrições" on public.subscriptions
  for all using (
    auth.uid() = (select owner_id from public.businesses where id = business_id)
  );

-- TABELA: analytics_events
create table if not exists public.analytics_events (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references public.businesses(id) on delete cascade,
  event_type text not null,
  user_id uuid references auth.users(id) on delete set null,
  metadata jsonb,
  created_at timestamptz default now()
);
alter table public.analytics_events enable row level security;
create policy "Dono vê os seus analytics" on public.analytics_events
  for select using (
    auth.uid() = (select owner_id from public.businesses where id = business_id)
  );
create policy "Qualquer um insere evento" on public.analytics_events
  for insert with check (true);

-- REALTIME
alter publication supabase_realtime add table public.messages;
alter publication supabase_realtime add table public.businesses;

-- ============================================================
-- FIM DO SCRIPT
-- ============================================================
