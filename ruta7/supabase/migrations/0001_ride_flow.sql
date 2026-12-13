do $$
begin
  create type public.ride_status as enum (
    'searching', 'accepted', 'on_the_way', 'arrived', 'completed', 'cancelled'
  );
exception
  when duplicate_object then null;
end
$$;

do $$
begin
  create type public.vehicle_type as enum ('taxi', 'pickup');
exception
  when duplicate_object then null;
end
$$;

create table if not exists public.driver_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  phone text,
  is_available boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references public.profiles(id) on delete cascade,
  plate text not null,
  type public.vehicle_type not null,
  model text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.ride_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  driver_id uuid references public.profiles(id) on delete set null,
  vehicle_type public.vehicle_type not null,
  pickup_lat double precision not null check (pickup_lat between -90 and 90),
  pickup_lng double precision not null check (pickup_lng between -180 and 180),
  destination text,
  status public.ride_status not null default 'searching',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  accepted_at timestamptz,
  completed_at timestamptz,
  cancelled_at timestamptz,
  constraint ride_requests_driver_required_for_assigned_status
    check (status = 'searching' or status = 'cancelled' or driver_id is not null)
);

create table if not exists public.driver_locations (
  driver_id uuid primary key references public.profiles(id) on delete cascade,
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  accuracy double precision,
  heading double precision,
  updated_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  ride_id uuid references public.ride_requests(id) on delete set null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

do $$
declare
  v_policy record;
  v_constraint record;
  v_added_is_active boolean := false;
begin
  for v_policy in
    select tablename, policyname
    from pg_policies
    where schemaname = 'public'
      and tablename in (
        'driver_profiles', 'vehicles', 'ride_requests',
        'driver_locations', 'notifications'
      )
  loop
    execute format(
      'drop policy %I on public.%I',
      v_policy.policyname,
      v_policy.tablename
    );
  end loop;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'client_id'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'customer_id'
  ) then
    alter table public.ride_requests rename column client_id to customer_id;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'pickup_latitude'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'pickup_lat'
  ) then
    alter table public.ride_requests
      rename column pickup_latitude to pickup_lat;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'pickup_longitude'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'pickup_lng'
  ) then
    alter table public.ride_requests
      rename column pickup_longitude to pickup_lng;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'destination_address'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'destination'
  ) then
    alter table public.ride_requests
      rename column destination_address to destination;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'requested_at'
  ) then
    if not exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'ride_requests'
        and column_name = 'created_at'
    ) then
      alter table public.ride_requests
        rename column requested_at to created_at;
    else
      update public.ride_requests
      set created_at = requested_at
      where requested_at is not null;
    end if;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'plate_number'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'plate'
  ) then
    alter table public.vehicles rename column plate_number to plate;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'vehicle_type'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'type'
  ) then
    alter table public.vehicles rename column vehicle_type to type;
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'is_active'
  ) then
    alter table public.vehicles
      add column is_active boolean not null default false;
    v_added_is_active := true;
  end if;

  if v_added_is_active and exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'approval_status'
  ) then
    update public.vehicles
    set is_active = (approval_status = 'approved');
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_locations'
      and column_name = 'latitude'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_locations'
      and column_name = 'lat'
  ) then
    alter table public.driver_locations rename column latitude to lat;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_locations'
      and column_name = 'longitude'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_locations'
      and column_name = 'lng'
  ) then
    alter table public.driver_locations rename column longitude to lng;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_locations'
      and column_name = 'accuracy_meters'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_locations'
      and column_name = 'accuracy'
  ) then
    alter table public.driver_locations
      rename column accuracy_meters to accuracy;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'notifications'
      and column_name = 'notification_type'
  ) then
    alter table public.notifications
      alter column notification_type drop not null;
  end if;

  for v_constraint in
    select conrelid::regclass as table_name, conname
    from pg_constraint
    where contype = 'c'
      and conrelid in (
        'public.ride_requests'::regclass,
        'public.vehicles'::regclass
      )
      and (
        pg_get_constraintdef(oid) ilike '%status%'
        or pg_get_constraintdef(oid) ilike '%vehicle_type%'
        or (
          conrelid = 'public.vehicles'::regclass
          and pg_get_constraintdef(oid) ilike '%type%'
        )
      )
  loop
    execute format(
      'alter table %s drop constraint %I',
      v_constraint.table_name,
      v_constraint.conname
    );
  end loop;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'status' and udt_name <> 'ride_status'
  ) then
    alter table public.ride_requests alter column status drop default;
    alter table public.ride_requests
      alter column status type public.ride_status
      using status::text::public.ride_status;
  end if;
  alter table public.ride_requests
    alter column status set default 'searching';

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'vehicle_type' and udt_name <> 'vehicle_type'
  ) then
    alter table public.ride_requests alter column vehicle_type drop default;
    alter table public.ride_requests
      alter column vehicle_type type public.vehicle_type
      using vehicle_type::text::public.vehicle_type;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'type' and udt_name <> 'vehicle_type'
  ) then
    alter table public.vehicles alter column "type" drop default;
    alter table public.vehicles
      alter column "type" type public.vehicle_type
      using "type"::text::public.vehicle_type;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'pickup_lat' and data_type = 'numeric'
  ) then
    alter table public.ride_requests
      alter column pickup_lat type double precision
      using pickup_lat::double precision;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'pickup_lng' and data_type = 'numeric'
  ) then
    alter table public.ride_requests
      alter column pickup_lng type double precision
      using pickup_lng::double precision;
  end if;

  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'ride_requests'
      and column_name = 'customer_id'
  ) then
    if exists (
      select 1 from information_schema.columns
      where table_schema = 'public' and table_name = 'ride_requests'
        and column_name = 'client_id'
    ) then
      update public.ride_requests
      set customer_id = client_id
      where customer_id is null;
    end if;
    if exists (
      select 1 from public.ride_requests
      where customer_id is null
    ) then
      raise exception
        'ride_requests.customer_id tiene filas sin cliente; completa ese dato antes de aplicar la migración';
    end if;
    alter table public.ride_requests
      alter column customer_id set not null;
  end if;

  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.ride_requests'::regclass
      and conname = 'ride_requests_customer_id_fkey'
  ) then
    alter table public.ride_requests
      add constraint ride_requests_customer_id_fkey
      foreign key (customer_id) references public.profiles(id) on delete cascade;
  end if;

  alter table public.ride_requests
    alter column id set default gen_random_uuid();
  alter table public.vehicles
    alter column id set default gen_random_uuid();
  alter table public.notifications
    alter column id set default gen_random_uuid();

  alter table public.driver_profiles
    add column if not exists created_at timestamptz not null default now();
  alter table public.vehicles
    add column if not exists created_at timestamptz not null default now();
  alter table public.ride_requests
    add column if not exists created_at timestamptz not null default now();
  alter table public.notifications
    add column if not exists created_at timestamptz not null default now();
end
$$;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.ride_requests'::regclass
      and conname = 'ride_requests_driver_required_for_assigned_status'
  ) then
    alter table public.ride_requests
      add constraint ride_requests_driver_required_for_assigned_status
      check (
        status = 'searching'
        or status = 'cancelled'
        or driver_id is not null
      );
  end if;
end
$$;

create index if not exists ride_requests_search_idx
  on public.ride_requests (vehicle_type, status, created_at desc);
create index if not exists ride_requests_customer_active_idx
  on public.ride_requests (customer_id, status, created_at desc);
create index if not exists ride_requests_driver_active_idx
  on public.ride_requests (driver_id, status, created_at desc);
create index if not exists notifications_user_created_idx
  on public.notifications (user_id, created_at desc);

create or replace function public.set_ride_request_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists ride_requests_updated_at on public.ride_requests;
create trigger ride_requests_updated_at
before update on public.ride_requests
for each row execute function public.set_ride_request_updated_at();

alter table public.driver_profiles enable row level security;
alter table public.vehicles enable row level security;
alter table public.ride_requests enable row level security;
alter table public.driver_locations enable row level security;
alter table public.notifications enable row level security;

drop policy if exists driver_profiles_owner_read on public.driver_profiles;
create policy driver_profiles_owner_read on public.driver_profiles
for select to authenticated
using (
  (
    user_id = auth.uid()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'driver'
    )
  )
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
);
drop policy if exists driver_profiles_owner_manage on public.driver_profiles;
create policy driver_profiles_owner_manage on public.driver_profiles
for all to authenticated
using (
  (
    user_id = auth.uid()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'driver'
    )
  )
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
)
with check (
  (
    user_id = auth.uid()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'driver'
    )
  )
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
);

drop policy if exists vehicles_owner_manage on public.vehicles;
create policy vehicles_owner_manage on public.vehicles
for all to authenticated
using (
  (
    driver_id = auth.uid()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'driver'
    )
  )
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
)
with check (
  (
    driver_id = auth.uid()
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'driver'
    )
  )
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
);

drop policy if exists ride_requests_select on public.ride_requests;
create policy ride_requests_select on public.ride_requests
for select to authenticated
using (
  customer_id = auth.uid()
  or (
    status = 'searching'
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid()
        and p.role = 'driver'
        and p.driver_approval_status = 'approved'
    )
  )
  or driver_id = auth.uid()
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
);
drop policy if exists ride_requests_customer_insert on public.ride_requests;
create policy ride_requests_customer_insert on public.ride_requests
for insert to authenticated
with check (
  customer_id = auth.uid()
  and status = 'searching'
  and driver_id is null
  and exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'customer'
  )
);

drop policy if exists driver_locations_read on public.driver_locations;
create policy driver_locations_read on public.driver_locations
for select to authenticated
using (
  driver_id = auth.uid()
  or exists (
    select 1 from public.ride_requests r
    where r.driver_id = driver_locations.driver_id
      and r.customer_id = auth.uid()
      and r.status in ('accepted', 'on_the_way', 'arrived')
  )
  or exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
);
drop policy if exists driver_locations_owner_write on public.driver_locations;
create policy driver_locations_owner_write on public.driver_locations
for all to authenticated
using (driver_id = auth.uid())
with check (
  driver_id = auth.uid()
  and exists (
    select 1 from public.profiles p
    where p.id = auth.uid()
      and p.role = 'driver'
      and p.driver_approval_status = 'approved'
  )
);

drop policy if exists notifications_owner_read on public.notifications;
create policy notifications_owner_read on public.notifications
for select to authenticated
using (user_id = auth.uid());
drop policy if exists notifications_owner_update on public.notifications;
create policy notifications_owner_update on public.notifications
for update to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

revoke all on public.ride_requests from anon, authenticated;
grant select, insert on public.ride_requests to authenticated;
revoke all on public.driver_profiles from anon, authenticated;
grant select, insert, update, delete on public.driver_profiles to authenticated;
revoke all on public.vehicles from anon, authenticated;
grant select, insert, update, delete on public.vehicles to authenticated;
revoke all on public.driver_locations from anon, authenticated;
grant select, insert, update, delete on public.driver_locations to authenticated;
revoke all on public.notifications from anon, authenticated;
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;

drop view if exists public.ride_details;
drop function if exists public.ride_driver_details(uuid);

create function public.ride_driver_details(p_ride_id uuid)
returns table (
  driver_name text,
  driver_phone text,
  vehicle_plate text,
  assigned_vehicle_type public.vehicle_type,
  customer_name text
)
language sql
stable
security definer
set search_path = public
as $$
  select
    nullif(concat_ws(' ', p.first_name, p.last_name), ''),
    dp.phone,
    v.plate,
    v.type,
    nullif(concat_ws(' ', customer.first_name, customer.last_name), '')
  from public.ride_requests r
  join public.profiles p on p.id = r.driver_id
  join public.profiles customer on customer.id = r.customer_id
  left join public.driver_profiles dp on dp.user_id = r.driver_id
  left join lateral (
    select vehicle.plate, vehicle.type
    from public.vehicles vehicle
    where vehicle.driver_id = r.driver_id and vehicle.is_active
    order by vehicle.created_at desc
    limit 1
  ) v on true
  where r.id = p_ride_id
    and r.driver_id is not null
    and (
      r.customer_id = auth.uid()
      or r.driver_id = auth.uid()
      or exists (
        select 1 from public.profiles admin
        where admin.id = auth.uid() and admin.role = 'admin'
      )
    );
$$;

create or replace view public.ride_details
with (security_invoker = true)
as
select
  r.*,
  details.driver_name,
  details.driver_phone,
  details.vehicle_plate,
  details.assigned_vehicle_type,
  details.customer_name
from public.ride_requests r
left join lateral public.ride_driver_details(r.id) details on true;

grant select on public.ride_details to authenticated;

create or replace function public.accept_ride_request(p_ride_id uuid)
returns public.ride_requests
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ride public.ride_requests;
begin
  perform dp.user_id
  from public.profiles p
    join public.driver_profiles dp on dp.user_id = p.id
  where p.id = auth.uid()
    and p.role = 'driver'
    and p.driver_approval_status = 'approved'
    and dp.is_available
  for update of dp;

  if not found then
    raise exception 'El conductor debe estar aprobado y disponible';
  end if;

  if exists (
    select 1 from public.ride_requests active
    where active.driver_id = auth.uid()
      and active.status in ('accepted', 'on_the_way', 'arrived')
  ) then
    raise exception 'Ya tienes un servicio activo';
  end if;

  update public.ride_requests r
  set driver_id = auth.uid(),
      status = 'accepted',
      accepted_at = now()
  where r.id = p_ride_id
    and r.status = 'searching'
    and r.driver_id is null
    and exists (
      select 1 from public.vehicles v
      where v.driver_id = auth.uid()
        and v.is_active
        and v.type = r.vehicle_type
    )
  returning r.* into v_ride;

  if not found then
    raise exception 'La solicitud ya no está disponible o no tienes un vehículo activo compatible';
  end if;

  insert into public.notifications (user_id, title, body, ride_id)
  values (v_ride.customer_id, 'Conductor asignado', 'Un conductor aceptó tu solicitud.', v_ride.id);

  return v_ride;
end;
$$;

create or replace function public.cancel_ride_request(p_ride_id uuid)
returns public.ride_requests
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ride public.ride_requests;
begin
  update public.ride_requests r
  set status = 'cancelled', cancelled_at = now()
  where r.id = p_ride_id
    and r.customer_id = auth.uid()
    and r.status in ('searching', 'accepted')
  returning r.* into v_ride;

  if not found then
    raise exception 'No se puede cancelar esta solicitud';
  end if;

  if v_ride.driver_id is not null then
    insert into public.notifications (user_id, title, body, ride_id)
    values (v_ride.driver_id, 'Servicio cancelado', 'El cliente canceló la solicitud.', v_ride.id);
  end if;

  return v_ride;
end;
$$;

create or replace function public.update_ride_status(
  p_ride_id uuid,
  p_status public.ride_status
)
returns public.ride_requests
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ride public.ride_requests;
begin
  update public.ride_requests r
  set status = p_status,
      completed_at = case when p_status = 'completed' then now() else r.completed_at end
  where r.id = p_ride_id
    and r.driver_id = auth.uid()
    and (
      (r.status = 'accepted' and p_status = 'on_the_way')
      or (r.status = 'on_the_way' and p_status = 'arrived')
      or (r.status = 'arrived' and p_status = 'completed')
    )
  returning r.* into v_ride;

  if not found then
    raise exception 'La transición de estado no está permitida';
  end if;

  insert into public.notifications (user_id, title, body, ride_id)
  values (
    v_ride.customer_id,
    'Actualización de tu servicio',
    case p_status
      when 'on_the_way' then 'Tu conductor está en camino.'
      when 'arrived' then 'Tu conductor llegó al punto de recogida.'
      else 'Tu servicio fue completado.'
    end,
    v_ride.id
  );

  return v_ride;
end;
$$;

create or replace function public.set_driver_availability(p_is_available boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (
    select 1 from public.profiles p
    where p.id = auth.uid()
      and p.role = 'driver'
      and p.driver_approval_status = 'approved'
  ) then
    raise exception 'Solo un conductor aprobado puede cambiar su disponibilidad';
  end if;

  insert into public.driver_profiles (user_id, is_available)
  values (auth.uid(), p_is_available)
  on conflict (user_id)
  do update set is_available = excluded.is_available;
end;
$$;

revoke all on function public.ride_driver_details(uuid) from public;
revoke all on function public.accept_ride_request(uuid) from public;
revoke all on function public.cancel_ride_request(uuid) from public;
revoke all on function public.update_ride_status(uuid, public.ride_status) from public;
revoke all on function public.set_driver_availability(boolean) from public;
grant execute on function public.ride_driver_details(uuid) to authenticated;
grant execute on function public.accept_ride_request(uuid) to authenticated;
grant execute on function public.cancel_ride_request(uuid) to authenticated;
grant execute on function public.update_ride_status(uuid, public.ride_status) to authenticated;
grant execute on function public.set_driver_availability(boolean) to authenticated;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'ride_requests'
    ) then
      execute 'alter publication supabase_realtime add table public.ride_requests';
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'driver_locations'
    ) then
      execute 'alter publication supabase_realtime add table public.driver_locations';
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications'
    ) then
      execute 'alter publication supabase_realtime add table public.notifications';
    end if;
  end if;
end
$$;
