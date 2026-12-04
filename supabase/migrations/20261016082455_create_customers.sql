-- Les clients du garage.

create table public.customers (
  id         bigint generated always as identity primary key,
  full_name  text not null,
  email      text not null unique,
  user_id    uuid references auth.users (id),
  created_at timestamptz not null default now()
);
