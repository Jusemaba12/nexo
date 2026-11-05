-- NEXO, fase 1: perfiles, hogares, miembros, invitaciones y auditoría.
--
-- El hogar es el tenant financiero (especificación §10): todo lo que sea del
-- hogar lleva household_id y solo lo ven sus miembros activos. La app solo
-- lee; crear un hogar, invitar y unirse pasan por funciones que comprueban
-- los permisos (security definer, search_path vacío y nombres completos).

-- Perfil de cada persona -----------------------------------------------------

create table public.profiles (
  user_id uuid primary key references auth.users on delete cascade,
  display_name text not null default ''
    check (char_length(display_name) <= 60),
  -- Aviso de privacidad (Ley 1581 de 2012): se acepta una vez por cuenta.
  privacy_accepted_at timestamptz,
  created_at timestamptz not null default now()
);

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (user_id) values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Cuentas creadas antes de esta migración.
insert into public.profiles (user_id)
select id from auth.users
on conflict (user_id) do nothing;

-- Hogares y miembros -----------------------------------------------------------

create type public.household_role as enum ('owner', 'member');
create type public.member_status as enum ('active', 'left');

create table public.households (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 1 and 60),
  -- Una sola moneda en el MVP (§19).
  currency text not null default 'COP' check (currency = 'COP'),
  created_by uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now()
);

create table public.household_members (
  household_id uuid not null references public.households on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  role public.household_role not null,
  status public.member_status not null default 'active',
  joined_at timestamptz not null default now(),
  primary key (household_id, user_id)
);

-- Por ahora cada persona pertenece a un solo hogar activo.
create unique index household_members_one_active
  on public.household_members (user_id)
  where status = 'active';

-- Invitaciones: del código solo se guarda el hash SHA-256.
create table public.household_invitations (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  code_hash text not null unique,
  created_by uuid not null references auth.users on delete cascade,
  expires_at timestamptz not null,
  accepted_by uuid references auth.users on delete set null,
  accepted_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);

create index household_invitations_household
  on public.household_invitations (household_id);

-- Auditoría: quién hizo qué en el hogar. Solo la escriben las funciones.
create table public.audit_logs (
  id bigint generated always as identity primary key,
  household_id uuid not null references public.households on delete cascade,
  actor_id uuid references auth.users on delete set null,
  action text not null,
  details jsonb not null default '{}',
  created_at timestamptz not null default now()
);

create index audit_logs_household on public.audit_logs (household_id, created_at);

-- Pertenencia ------------------------------------------------------------------

-- Si quien llama es miembro activo de [hid]. La usan todas las políticas de
-- las tablas del hogar.
create function public.is_household_member(hid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.household_members m
    where m.household_id = hid
      and m.user_id = (select auth.uid())
      and m.status = 'active'
  );
$$;

-- Si quien llama comparte un hogar activo con [other] (para ver su nombre).
create function public.shares_household(other uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.household_members mine
    join public.household_members theirs
      on theirs.household_id = mine.household_id
    where mine.user_id = (select auth.uid())
      and theirs.user_id = other
      and mine.status = 'active'
      and theirs.status = 'active'
  );
$$;

-- Seguridad por fila -------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.households enable row level security;
alter table public.household_members enable row level security;
alter table public.household_invitations enable row level security;
alter table public.audit_logs enable row level security;

create policy "profiles: el propio y los del hogar"
  on public.profiles for select to authenticated
  using (user_id = (select auth.uid()) or public.shares_household(user_id));

create policy "profiles: solo el propio"
  on public.profiles for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "households: miembros"
  on public.households for select to authenticated
  using (public.is_household_member(id));

create policy "household_members: miembros"
  on public.household_members for select to authenticated
  using (public.is_household_member(household_id));

create policy "household_invitations: miembros"
  on public.household_invitations for select to authenticated
  using (public.is_household_member(household_id));

create policy "audit_logs: miembros"
  on public.audit_logs for select to authenticated
  using (public.is_household_member(household_id));

-- La app no escribe directamente en estas tablas: solo con las funciones.
revoke insert, update, delete on public.households,
  public.household_members, public.household_invitations, public.audit_logs
  from anon, authenticated;
revoke insert, delete on public.profiles from anon, authenticated;
revoke all on public.profiles, public.households, public.household_members,
  public.household_invitations, public.audit_logs from anon;
grant update (display_name, privacy_accepted_at) on public.profiles
  to authenticated;

-- Funciones del hogar -------------------------------------------------------------
-- Los errores se lanzan con un código en el mensaje que la app traduce:
-- not_signed_in, already_in_household, invalid_name, not_a_member,
-- household_full, invalid_invitation.

-- Miembros activos que admite un hogar en esta etapa (§3: dos personas).
create function public.household_member_limit()
returns int
language sql
immutable
set search_path = ''
as $$ select 2 $$;

-- Crea un hogar con quien llama como dueño.
create function public.create_household(p_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid;
begin
  if uid is null then
    raise exception 'not_signed_in';
  end if;
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  if exists (
    select 1 from public.household_members
    where user_id = uid and status = 'active'
  ) then
    raise exception 'already_in_household';
  end if;

  insert into public.households (name, created_by)
  values (trim(p_name), uid)
  returning id into hid;

  insert into public.household_members (household_id, user_id, role)
  values (hid, uid, 'owner');

  insert into public.audit_logs (household_id, actor_id, action)
  values (hid, uid, 'household_created');

  return hid;
end;
$$;

-- Crea un código de invitación de 8 caracteres válido 48 horas y anula los
-- anteriores sin usar. Devuelve el código en claro una sola vez.
create function public.create_household_invitation()
returns table (code text, expires_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  uid uuid := (select auth.uid());
  hid uuid;
  -- Sin O, 0, I ni 1, que se confunden al dictarlos. 32 símbolos: cada
  -- byte aleatorio da un símbolo sin sesgo.
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  random_bytes bytea := extensions.gen_random_bytes(8);
  new_code text := '';
  until timestamptz := now() + interval '48 hours';
begin
  if uid is null then
    raise exception 'not_signed_in';
  end if;
  select m.household_id into hid
  from public.household_members m
  where m.user_id = uid and m.status = 'active';
  if hid is null then
    raise exception 'not_a_member';
  end if;
  if (
    select count(*) from public.household_members m
    where m.household_id = hid and m.status = 'active'
  ) >= public.household_member_limit() then
    raise exception 'household_full';
  end if;

  for i in 0..7 loop
    new_code := new_code
      || substr(alphabet, (get_byte(random_bytes, i) % 32) + 1, 1);
  end loop;

  update public.household_invitations pending
  set revoked_at = now()
  where pending.household_id = hid
    and pending.accepted_at is null
    and pending.revoked_at is null;

  insert into public.household_invitations
    (household_id, code_hash, created_by, expires_at)
  values (
    hid,
    encode(extensions.digest(new_code, 'sha256'), 'hex'),
    uid,
    until
  );

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (
    hid, uid, 'invitation_created',
    jsonb_build_object('expires_at', until)
  );

  return query select new_code, until;
end;
$$;

-- Se une al hogar del código. Acepta el código con o sin guion y en
-- minúsculas.
create function public.accept_household_invitation(p_code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  normalized text := upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'));
  invitation public.household_invitations;
begin
  if uid is null then
    raise exception 'not_signed_in';
  end if;

  select * into invitation
  from public.household_invitations i
  where i.code_hash = encode(extensions.digest(normalized, 'sha256'), 'hex')
    and i.accepted_at is null
    and i.revoked_at is null
    and i.expires_at > now()
  for update;
  if invitation.id is null then
    raise exception 'invalid_invitation';
  end if;

  if exists (
    select 1 from public.household_members
    where user_id = uid and status = 'active'
  ) then
    raise exception 'already_in_household';
  end if;
  if (
    select count(*) from public.household_members m
    where m.household_id = invitation.household_id and m.status = 'active'
  ) >= public.household_member_limit() then
    raise exception 'household_full';
  end if;

  insert into public.household_members (household_id, user_id, role)
  values (invitation.household_id, uid, 'member')
  on conflict (household_id, user_id)
    do update set status = 'active', joined_at = now();

  update public.household_invitations
  set accepted_by = uid, accepted_at = now()
  where id = invitation.id;

  insert into public.audit_logs (household_id, actor_id, action)
  values (invitation.household_id, uid, 'member_joined');

  return invitation.household_id;
end;
$$;

-- El hogar de quien llama con sus miembros, en una sola consulta; nulo si
-- todavía no tiene.
create function public.my_household()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', h.id,
    'name', h.name,
    'currency', h.currency,
    'members', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'user_id', m.user_id,
        'display_name', coalesce(p.display_name, ''),
        'role', m.role,
        'joined_at', m.joined_at
      ) order by m.joined_at), '[]'::jsonb)
      from public.household_members m
      left join public.profiles p on p.user_id = m.user_id
      where m.household_id = h.id and m.status = 'active'
    )
  )
  from public.household_members me
  join public.households h on h.id = me.household_id
  where me.user_id = (select auth.uid()) and me.status = 'active';
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.is_household_member(uuid) from public, anon;
revoke execute on function public.shares_household(uuid) from public, anon;
revoke execute on function public.create_household(text) from public, anon;
revoke execute on function public.create_household_invitation() from public, anon;
revoke execute on function public.accept_household_invitation(text) from public, anon;
revoke execute on function public.my_household() from public, anon;
grant execute on function public.is_household_member(uuid) to authenticated;
grant execute on function public.shares_household(uuid) to authenticated;
grant execute on function public.create_household(text) to authenticated;
grant execute on function public.create_household_invitation() to authenticated;
grant execute on function public.accept_household_invitation(text) to authenticated;
grant execute on function public.my_household() to authenticated;
