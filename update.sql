alter table products add column if not exists category text;
alter table orders add column if not exists status text not null default 'جديد';

grant usage on schema public to anon, authenticated;
grant select on products to anon, authenticated;
grant insert, update, delete on products to authenticated;
grant insert on orders to anon, authenticated;
grant select, update on orders to authenticated;
grant execute on function is_admin() to anon, authenticated;

drop policy if exists o_update on orders;
create policy o_update on orders for update using (is_admin()) with check (is_admin());

-- السيرفر هو اللي بيحسب الأسعار والإجمالي
create or replace function price_order() returns trigger language plpgsql security definer set search_path=public as $$
begin
  select jsonb_agg(jsonb_build_object('name',p.name,'qty',x.qty,'price',p.price)), sum(p.price*x.qty)
  into new.items, new.total
  from jsonb_to_recordset(new.items) as x(id bigint, qty int)
  join products p on p.id=x.id and p.available
  where x.qty between 1 and 50;
  if new.total is null then raise exception 'empty order'; end if;
  new.status := 'جديد';
  new.created_at := now();
  return new;
end $$;
drop trigger if exists price_order on orders;
create trigger price_order before insert on orders for each row execute function price_order();

insert into storage.buckets(id,name,public) values('food','food',true) on conflict do nothing;
drop policy if exists food_add on storage.objects;
create policy food_add on storage.objects for insert to authenticated with check (bucket_id='food' and public.is_admin());
