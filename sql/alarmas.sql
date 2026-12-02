-- Varias alarmas por casa (reemplaza a la tabla despertador, que queda sin usar)
create table if not exists public.alarmas (
  id bigserial primary key,
  clave text not null,
  hora text not null check (hora ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  activo boolean not null default true,
  radio int not null default 0 check (radio between -1 and 20),     -- -1 = solo marimba
  dias text not null default '12345' check (dias ~ '^[0-6]{1,7}$'),   -- 0 = domingo
  cambiado timestamptz not null default now()
);
alter table public.alarmas enable row level security;

-- pasar la alarma que ya estaba
insert into public.alarmas (clave, hora, activo, radio, dias)
select d.clave, d.hora, d.activo, d.radio, d.dias from public.despertador d
where not exists (select 1 from public.alarmas a where a.clave = d.clave);

create or replace function public.listar_alarmas(p_clave text)
returns table (id bigint, hora text, activo boolean, radio int, dias text)
language sql stable security definer set search_path = public as $$
  select a.id, a.hora, a.activo, a.radio, a.dias from public.alarmas a
  where a.clave = p_clave order by a.hora, a.id;
$$;

-- p_id null = alarma nueva; devuelve el id
create or replace function public.guardar_alarma(p_clave text, p_id bigint, p_hora text, p_activo boolean, p_radio int, p_dias text)
returns bigint language plpgsql security definer set search_path = public as $$
declare nuevo bigint;
begin
  if not public.clave_valida(p_clave) then raise exception 'clave'; end if;
  if p_id is null then
    if (select count(*) from public.alarmas where clave = p_clave) >= 10 then raise exception 'muchas'; end if;
    insert into public.alarmas (clave, hora, activo, radio, dias) values (p_clave, p_hora, p_activo, p_radio, p_dias) returning id into nuevo;
    return nuevo;
  end if;
  update public.alarmas set hora = p_hora, activo = p_activo, radio = p_radio, dias = p_dias, cambiado = now()
  where id = p_id and clave = p_clave;
  return p_id;
end; $$;

create or replace function public.borrar_alarma(p_clave text, p_id bigint)
returns void language sql security definer set search_path = public as $$
  delete from public.alarmas where id = p_id and clave = p_clave;
$$;

grant execute on function public.listar_alarmas(text) to anon;
grant execute on function public.guardar_alarma(text, bigint, text, boolean, int, text) to anon;
grant execute on function public.borrar_alarma(text, bigint) to anon;
