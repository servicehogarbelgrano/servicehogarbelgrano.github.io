-- Despertador y mensaje grande para el iPad (pegar una vez en Supabase > SQL Editor > Run)
-- Usa public.clave_valida(p_clave) de recordatorios.sql

-- ===== Mensaje grande =====
create table if not exists public.mensajes (
  id bigserial primary key,
  clave text not null,
  texto text not null check (char_length(texto) between 1 and 120),
  creado timestamptz not null default now(),
  visto timestamptz
);
alter table public.mensajes enable row level security;

create or replace function public.enviar_mensaje(p_clave text, p_texto text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.clave_valida(p_clave) then raise exception 'clave'; end if;
  insert into public.mensajes (clave, texto) values (p_clave, left(trim(p_texto), 120));
end; $$;

-- el último mensaje sin ver de las últimas 24 h
create or replace function public.mensaje_actual(p_clave text)
returns table (id bigint, texto text, creado timestamptz)
language sql stable security definer set search_path = public as $$
  select m.id, m.texto, m.creado from public.mensajes m
  where m.clave = p_clave and m.visto is null and m.creado > now() - interval '24 hours'
  order by m.creado desc limit 1;
$$;

create or replace function public.marcar_visto(p_clave text, p_id bigint)
returns void language sql security definer set search_path = public as $$
  update public.mensajes set visto = now() where id = p_id and clave = p_clave and visto is null;
$$;

create or replace function public.mensajes_recientes(p_clave text)
returns table (id bigint, texto text, creado timestamptz, visto timestamptz)
language sql stable security definer set search_path = public as $$
  select m.id, m.texto, m.creado, m.visto from public.mensajes m
  where m.clave = p_clave order by m.creado desc limit 5;
$$;

grant execute on function public.enviar_mensaje(text, text) to anon;
grant execute on function public.mensaje_actual(text) to anon;
grant execute on function public.marcar_visto(text, bigint) to anon;
grant execute on function public.mensajes_recientes(text) to anon;

-- ===== Despertador (uno por casa) =====
create table if not exists public.despertador (
  clave text primary key,
  hora text not null check (hora ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  activo boolean not null default true,
  radio int not null default 0 check (radio between -1 and 20),   -- -1 = pitido
  dias text not null default '0123456' check (dias ~ '^[0-6]{1,7}$'), -- 0 = domingo
  cambiado timestamptz not null default now()
);
alter table public.despertador enable row level security;

create or replace function public.guardar_despertador(p_clave text, p_hora text, p_activo boolean, p_radio int, p_dias text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.clave_valida(p_clave) then raise exception 'clave'; end if;
  insert into public.despertador (clave, hora, activo, radio, dias, cambiado)
  values (p_clave, p_hora, p_activo, p_radio, p_dias, now())
  on conflict (clave) do update set hora = excluded.hora, activo = excluded.activo,
    radio = excluded.radio, dias = excluded.dias, cambiado = now();
end; $$;

create or replace function public.ver_despertador(p_clave text)
returns table (hora text, activo boolean, radio int, dias text, cambiado timestamptz)
language sql stable security definer set search_path = public as $$
  select d.hora, d.activo, d.radio, d.dias, d.cambiado from public.despertador d where d.clave = p_clave;
$$;

grant execute on function public.guardar_despertador(text, text, boolean, int, text) to anon;
grant execute on function public.ver_despertador(text) to anon;
