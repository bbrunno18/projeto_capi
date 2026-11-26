-- Mundo do Capi: funções dos amigos online.
-- As tabelas já foram criadas. Cole este arquivo inteiro no Supabase:
-- projeto "Mundo do Capi" > SQL Editor > New query > colar > Run.

create or replace function public._capi_me(p_secret text) returns uuid
language plpgsql stable security definer set search_path = public, extensions as $$
declare v uuid;
begin
  if p_secret is null or length(p_secret) < 32 then raise exception 'segredo invalido'; end if;
  select id into v from capis where secret_hash = encode(extensions.digest(p_secret, 'sha256'), 'hex');
  if v is null then raise exception 'capi nao registrado'; end if;
  return v;
end $$;
revoke execute on function public._capi_me(text) from public, anon, authenticated;

create or replace function public.capi_register(p_secret text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare h text; c text; tries int := 0;
begin
  if p_secret is null or length(p_secret) < 32 or length(p_secret) > 128 then raise exception 'segredo invalido'; end if;
  h := encode(extensions.digest(p_secret, 'sha256'), 'hex');
  select code into c from capis where secret_hash = h;
  if c is not null then return c; end if;
  loop
    c := 'CAPI-' || lpad((floor(random() * 1000000))::int::text, 6, '0');
    begin
      insert into capis (code, secret_hash) values (c, h);
      return c;
    exception when unique_violation then
      tries := tries + 1;
      if tries > 20 then raise; end if;
    end;
  end loop;
end $$;

create or replace function public.capi_sync(p_secret text, p_look jsonb) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare me uuid := _capi_me(p_secret); w jsonb;
begin
  select coalesce(jsonb_agg(x), '[]'::jsonb) into w
  from (select distinct x from jsonb_array_elements_text(coalesce(p_look->'worn', '[]'::jsonb)) x
        where x in ('laco','oculos','chapeu','capa','coroa','aura','flores','gorro')) t;
  update capis set last_seen = now(), look = jsonb_build_object(
    'xp', least(greatest(coalesce((p_look->>'xp')::int, 0), 0), 100000),
    'gp', least(greatest(coalesce((p_look->>'gp')::int, 0), 0), 1000000),
    'fur', case when p_look->>'fur' in ('natural','chocolate','neve','dourada','galaxia','aurora','caramelo','estelar','perola','lavanda','cappuccino','noite','oceano') then p_look->>'fur' else 'natural' end,
    'deco', coalesce((select jsonb_agg(distinct x) from jsonb_array_elements_text(coalesce(p_look->'deco', '[]'::jsonb)) x
        where x in ('flores','boia','cerca','luzes','pier','arvore','patos','rede','casinha','arvnatal','confete','bandeirinhas','baloes')), '[]'::jsonb),
    'alegria', least(greatest(coalesce((p_look->>'alegria')::int, 50), 0), 100),
    'worn', w)
  where id = me;
end $$;

create or replace function public.capi_request(p_secret text, p_code text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare me uuid := _capi_me(p_secret); other uuid;
begin
  select id into other from capis where code = upper(trim(p_code));
  if other is null then return 'nao_encontrado'; end if;
  if other = me then return 'proprio'; end if;
  if exists (select 1 from friendships where a = me and b = other) then return 'ja_amigos'; end if;
  if (select count(*) from friend_requests where from_id = me and created_at > now() - interval '1 day') >= 20 then return 'limite'; end if;
  insert into friend_requests (from_id, to_id) values (me, other)
  on conflict (from_id, to_id) do update set status = 'pending', created_at = now()
    where friend_requests.status = 'rejected' and friend_requests.created_at < now() - interval '1 day';
  return 'enviado';
end $$;

create or replace function public.capi_inbox(p_secret text)
returns table (id bigint, code text, created_at timestamptz)
language sql security definer set search_path = public, extensions as $$
  select r.id, c.code, r.created_at from friend_requests r join capis c on c.id = r.from_id
  where r.to_id = _capi_me(p_secret) and r.status = 'pending' order by r.created_at;
$$;

create or replace function public.capi_answer(p_secret text, p_id bigint, p_accept boolean) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare me uuid := _capi_me(p_secret); f uuid;
begin
  update friend_requests set status = case when p_accept then 'accepted' else 'rejected' end
  where id = p_id and to_id = me and status = 'pending' returning from_id into f;
  if f is null then return 'nao_encontrado'; end if;
  if p_accept then
    insert into friendships (a, b) values (me, f), (f, me) on conflict do nothing;
  end if;
  return 'ok';
end $$;

create or replace function public.capi_friends(p_secret text)
returns table (code text, look jsonb, last_seen timestamptz)
language sql security definer set search_path = public, extensions as $$
  select c.code, c.look, c.last_seen from friendships f join capis c on c.id = f.b
  where f.a = _capi_me(p_secret) order by f.created_at;
$$;

create or replace function public.capi_unfriend(p_secret text, p_code text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare me uuid := _capi_me(p_secret); other uuid;
begin
  select id into other from capis where code = upper(trim(p_code));
  delete from friendships where (a = me and b = other) or (a = other and b = me);
  return 'ok';
end $$;

create or replace function public.capi_gift(p_secret text, p_code text, p_kind text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare me uuid := _capi_me(p_secret); other uuid;
begin
  if p_kind not in ('fruta','flor','abraco') then return 'invalido'; end if;
  select id into other from capis where code = upper(trim(p_code));
  if other is null or not exists (select 1 from friendships where a = me and b = other) then return 'nao_amigo'; end if;
  if (select count(*) from gifts where from_id = me and to_id = other and created_at > now() - interval '1 day') >= 3 then return 'limite'; end if;
  insert into gifts (from_id, to_id, kind) values (me, other, p_kind);
  return 'enviado';
end $$;

create or replace function public.capi_gifts(p_secret text)
returns table (id bigint, code text, kind text, created_at timestamptz)
language plpgsql security definer set search_path = public, extensions as $$
declare me uuid := _capi_me(p_secret);
begin
  return query
  with g as (
    update gifts set claimed = true where gifts.to_id = me and gifts.claimed = false
    returning gifts.id, gifts.from_id, gifts.kind, gifts.created_at
  )
  select g.id, c.code, g.kind, g.created_at from g join capis c on c.id = g.from_id order by g.created_at;
end $$;

revoke execute on function public.capi_register(text), public.capi_sync(text, jsonb), public.capi_request(text, text),
  public.capi_inbox(text), public.capi_answer(text, bigint, boolean), public.capi_friends(text),
  public.capi_unfriend(text, text), public.capi_gift(text, text, text), public.capi_gifts(text) from public;
grant execute on function public.capi_register(text), public.capi_sync(text, jsonb), public.capi_request(text, text),
  public.capi_inbox(text), public.capi_answer(text, bigint, boolean), public.capi_friends(text),
  public.capi_unfriend(text, text), public.capi_gift(text, text, text), public.capi_gifts(text) to anon, authenticated;
