-- Jour 3 · démo agent : les rendez-vous d'atelier. Un véhicule a plusieurs rendez-vous (1 → n).
create table public.appointments (
  id         bigint generated always as identity primary key,
  vehicle_id bigint not null references public.vehicles (id) on delete cascade,
  starts_at  timestamptz not null,
  service    text not null
);

create index on public.appointments (vehicle_id);
