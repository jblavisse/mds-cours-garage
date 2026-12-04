-- Garage des Trois Ponts : données fictives de démonstration.

-- 1. Les clients.
insert into public.customers (full_name, email) values
  ('Camille Martin', 'camille@exemple.fr'),
  ('Karim Benali',   'karim@exemple.fr');

-- 2. Les véhicules, retrouvés par l'e-mail de leur propriétaire.
insert into public.vehicles (customer_id, plate, model) values
  ((select id from public.customers where email = 'camille@exemple.fr'), 'AA-123-BB', 'Clio 3'),
  ((select id from public.customers where email = 'karim@exemple.fr'),   'CC-456-DD', '208'),
  ((select id from public.customers where email = 'karim@exemple.fr'),   'EE-789-FF', 'Kangoo');

-- 3. Les rendez-vous d'atelier (jour 3).
insert into public.appointments (vehicle_id, starts_at, service) values
  ((select id from public.vehicles where plate = 'AA-123-BB'), '2026-11-26T10:00:00+01:00', 'révision des 60 000 km'),
  ((select id from public.vehicles where plate = 'CC-456-DD'), '2026-12-02T14:00:00+01:00', 'contrôle technique'),
  ((select id from public.vehicles where plate = 'EE-789-FF'), '2026-11-24T09:00:00+01:00', 'vidange et filtres'),
  ((select id from public.vehicles where plate = 'EE-789-FF'), '2026-12-15T08:30:00+01:00', 'pneus hiver');
