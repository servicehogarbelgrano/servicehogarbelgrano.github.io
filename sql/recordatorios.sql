-- Recordatorios para el iPad (pegar una sola vez en Supabase > SQL Editor > Run)
create table if not exists public.recordatorios (
  id bigserial primary key,
  clave text not null,
  texto text not null check (char_length(texto) between 1 and 200),
  vence date,
  creado timestamptz not null default now()
);
alter table public.recordatorios enable row level security;
-- sin políticas: nadie la lee directo, solo por las funciones de abajo

-- La clave vale si ya hay fotos subidas con esa clave
create or replace function public.clave_valida(p_clave text) returns boolean
language sql stable security definer set search_path = public, storage as $$
  select exists (
    select 1 from storage.objects
    where bucket_id = 'fotos' and left(name, char_length(p_clave) + 1) = p_clave || '/'
  );
$$;

create or replace function public.agregar_recordatorio(p_clave text, p_texto text, p_vence date default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.clave_valida(p_clave) then raise exception 'clave'; end if;
  insert into public.recordatorios (clave, texto, vence) values (p_clave, left(trim(p_texto), 200), p_vence);
end; $$;

create or replace function public.listar_recordatorios(p_clave text)
returns table (id bigint, texto text, vence date, creado timestamptz)
language sql stable security definer set search_path = public as $$
  select r.id, r.texto, r.vence, r.creado from public.recordatorios r
  where r.clave = p_clave
    and (r.vence is null or r.vence >= (now() at time zone 'America/Argentina/Buenos_Aires')::date)
  order by r.creado desc limit 10;
$$;

create or replace function public.borrar_recordatorio(p_clave text, p_id bigint)
returns void language sql security definer set search_path = public as $$
  delete from public.recordatorios where id = p_id and clave = p_clave;
$$;

revoke all on function public.clave_valida(text) from public, anon;
grant execute on function public.agregar_recordatorio(text, text, date) to anon;
grant execute on function public.listar_recordatorios(text) to anon;
grant execute on function public.borrar_recordatorio(text, bigint) to anon;

-- ===== Cumpleaños (para el calendario del iPad) =====
create table if not exists public.cumpleanos (
  id bigserial primary key,
  clave text not null,
  nombre text not null check (char_length(nombre) between 1 and 40),
  dia int not null check (dia between 1 and 31),
  mes int not null check (mes between 1 and 12)
);
alter table public.cumpleanos enable row level security;

create or replace function public.agregar_cumple(p_clave text, p_nombre text, p_dia int, p_mes int)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.clave_valida(p_clave) then raise exception 'clave'; end if;
  insert into public.cumpleanos (clave, nombre, dia, mes) values (p_clave, left(trim(p_nombre), 40), p_dia, p_mes);
end; $$;

create or replace function public.listar_cumples(p_clave text)
returns table (id bigint, nombre text, dia int, mes int)
language sql stable security definer set search_path = public as $$
  select c.id, c.nombre, c.dia, c.mes from public.cumpleanos c
  where c.clave = p_clave order by c.mes, c.dia;
$$;

create or replace function public.borrar_cumple(p_clave text, p_id bigint)
returns void language sql security definer set search_path = public as $$
  delete from public.cumpleanos where id = p_id and clave = p_clave;
$$;

grant execute on function public.agregar_cumple(text, text, int, int) to anon;
grant execute on function public.listar_cumples(text) to anon;
grant execute on function public.borrar_cumple(text, bigint) to anon;
