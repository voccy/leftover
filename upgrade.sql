begin;
alter table public.businesses add column if not exists contact text, add column if not exists address text, add column if not exists verification_note text, add column if not exists rejected boolean not null default false;
create table if not exists public.admins (id uuid primary key references auth.users on delete cascade);
alter table public.admins enable row level security;
revoke all on public.admins from anon, authenticated;
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.admins where id=auth.uid()) $$;
revoke all on function public.is_admin() from public; grant execute on function public.is_admin() to authenticated;
drop policy if exists admin_business_read on public.businesses;
create policy admin_business_read on public.businesses for select to authenticated using(public.is_admin());
-- Prevent applicants from supplying their own approval or rejection metadata.
drop policy business_insert on public.businesses;
create policy business_insert on public.businesses for insert to authenticated with check(owner=auth.uid() and not verified and not rejected and verification_note is null);
create or replace function public.review_business(p_id bigint,p_approve boolean,p_note text) returns void language plpgsql security definer set search_path='' as $$ begin if not public.is_admin() then raise exception 'Not permitted'; end if; update public.businesses set verified=p_approve,rejected=not p_approve,verification_note=p_note where id=p_id; end $$;
revoke all on function public.review_business(bigint,boolean,text) from public; grant execute on function public.review_business(bigint,boolean,text) to authenticated;
-- Contact and address are deliberately not collected as private documents; existing public business read policy exposes approved business rows.
create or replace function public.manage_listing(p_id bigint,p_qty integer,p_active boolean) returns void language plpgsql security definer set search_path='' as $$ begin if p_qty is null or p_qty<0 or p_active is null then raise exception 'Invalid stock'; end if; update public.food_listings l set qty=p_qty,active=p_active where l.id=p_id and exists(select 1 from public.businesses b where b.id=l.business_id and b.owner=auth.uid() and b.verified); if not found then raise exception 'Not permitted'; end if; end $$;
revoke all on function public.manage_listing(bigint,integer,boolean) from public; grant execute on function public.manage_listing(bigint,integer,boolean) to authenticated;
commit;
