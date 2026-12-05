-- Rode no Supabase: SQL Editor > New query > Run
create table admins(user_id uuid primary key references auth.users on delete cascade);
create table bookings(
  id uuid primary key default gen_random_uuid(),
  token uuid not null default gen_random_uuid(),
  name text not null check(length(name) between 2 and 80),
  phone text not null check(length(phone) between 8 and 20),
  visit_date date not null,
  visit_time time not null,
  guests int not null check(guests between 1 and 30),
  note text check(length(note)<=300),
  status text not null default 'pending' check(status in('pending','approved','rejected','cancelled')),
  created_at timestamptz not null default now());
create unique index one_visit_per_slot on bookings(visit_date,visit_time) where status in('pending','approved');
create table blocked_dates(day date primary key, reason text);

alter table admins enable row level security;
alter table bookings enable row level security;
alter table blocked_dates enable row level security;

create function is_admin() returns boolean language sql security definer stable set search_path=public
as $$ select exists(select 1 from admins where user_id=auth.uid()) $$;

-- Só o admin lê/edita as tabelas. Visitantes (anon) não têm política = não enxergam NADA.
create policy adm_self on admins for select using(user_id=auth.uid());
create policy adm_bookings on bookings for all using(is_admin()) with check(is_admin());
create policy adm_blocked on blocked_dates for all using(is_admin()) with check(is_admin());

-- Visitantes só usam estas funções (sem expor nomes/telefones):
create function availability(d1 date,d2 date) returns table(kind text,day date,t time)
language sql security definer stable set search_path=public as $$
  select 'blocked'::text,b.day,null::time from blocked_dates b where b.day between d1 and d2
  union all
  select 'booked'::text,x.visit_date,x.visit_time from bookings x
  where x.status in('pending','approved') and x.visit_date between d1 and d2 $$;

create function create_booking(p_name text,p_phone text,p_date date,p_time time,p_guests int,p_note text default null)
returns table(id uuid,token uuid) language plpgsql security definer set search_path=public as $$
declare r bookings;
begin
  if p_date < (now() at time zone 'America/Sao_Paulo')::date then raise exception 'past_date'; end if;
  if exists(select 1 from blocked_dates where day=p_date) then raise exception 'blocked'; end if;
  begin
    insert into bookings(name,phone,visit_date,visit_time,guests,note)
    values(trim(p_name),trim(p_phone),p_date,p_time,p_guests,nullif(trim(coalesce(p_note,'')),''))
    returning * into r;
  exception when unique_violation then raise exception 'slot_taken'; end;
  return query select r.id,r.token;
end $$;

create function my_booking(p_token uuid) returns table(visit_date date,visit_time time,guests int,status text,name text)
language sql security definer stable set search_path=public as $$
  select visit_date,visit_time,guests,status,name from bookings where token=p_token $$;

create function cancel_booking(p_token uuid) returns boolean language plpgsql security definer set search_path=public as $$
begin
  update bookings set status='cancelled' where token=p_token and status in('pending','approved');
  return found;
end $$;

grant execute on function availability,create_booking,my_booking,cancel_booking to anon,authenticated;
