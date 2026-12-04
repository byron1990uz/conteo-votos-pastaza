-- =====================================================================
-- 07. Cierre de digitación para el rol DIGITADOR
-- Los digitadores ya no pueden ingresar ni corregir actas; solo pueden
-- ver lo ingresado. Los administradores sí pueden seguir corrigiendo.
-- Se aplica con un trigger sobre la tabla acta, así que cubre cualquier
-- vía de escritura (incluida la RPC guardar_acta). Idempotente.
-- =====================================================================
create or replace function public.acta_bloquear_digitador()
returns trigger language plpgsql set search_path = public as $$
begin
  if public.rol_actual() = 'DIGITADOR' then
    raise exception 'La digitación de actas está cerrada. Su usuario solo puede consultar las actas ingresadas.';
  end if;
  return coalesce(new, old);
end $$;

drop trigger if exists trg_acta_bloquear_digitador on public.acta;
create trigger trg_acta_bloquear_digitador
  before insert or update or delete on public.acta
  for each row execute function public.acta_bloquear_digitador();

-- Para volver a habilitar la digitación, ejecute:
--   drop trigger if exists trg_acta_bloquear_digitador on public.acta;
