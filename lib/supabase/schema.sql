
create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  role text not null check (role in ('admin','kasir','mekanik'))
);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone text,
  address text,
  created_at timestamptz default now()
);

create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references public.customers(id),
  plate text not null,
  brand text,
  model text,
  year int
);

create table public.suppliers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone text,
  address text
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  name text not null,
  stock int not null default 0 check(stock >= 0),
  buy_price numeric(14,2) not null default 0,
  sell_price numeric(14,2) not null default 0,
  min_stock int not null default 5,
  created_at timestamptz default now()
);

create table public.services (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  price numeric(14,2) not null default 0
);

create table public.work_orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references public.customers(id),
  vehicle_id uuid references public.vehicles(id),
  mechanic_id uuid references public.profiles(id),
  description text not null,
  status text not null default 'menunggu'
    check(status in ('menunggu','dikerjakan','selesai','diambil')),
  labor_cost numeric(14,2) not null default 0,
  created_at timestamptz default now()
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  invoice text unique not null,
  customer_id uuid references public.customers(id),
  work_order_id uuid references public.work_orders(id),
  payment_method text not null default 'tunai',
  total numeric(14,2) not null default 0,
  paid numeric(14,2) not null default 0,
  created_at timestamptz default now()
);

create table public.transaction_items (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references public.transactions(id),
  product_id uuid references public.products(id),
  description text not null,
  quantity int not null check(quantity > 0),
  unit_price numeric(14,2) not null,
  unit_cost numeric(14,2) not null default 0
);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  description text not null,
  amount numeric(14,2) not null,
  created_at timestamptz default now()
);

create table public.stock_movements (
  id uuid primary key default gen_random_uuid(),
  product_id uuid references public.products(id),
  quantity int not null,
  movement_type text not null
    check(movement_type in ('masuk','keluar')),
  note text,
  created_at timestamptz default now()
);

-- Aktifkan RLS untuk seluruh tabel
do $$
declare t text;
begin
  foreach t in array array[
    'profiles','customers','vehicles','suppliers',
    'products','services','work_orders','transactions',
    'transaction_items','expenses','stock_movements'
  ]
  loop
    execute format('alter table public.%I enable row level security',t);
    execute format(
      'create policy "authenticated access" on public.%I
       for all to authenticated using (true) with check (true)',t
    );
  end loop;
end $$;
