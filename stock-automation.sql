-- HADI DECOR WORLD: deduct stock on confirmation and restore it on cancellation.
-- Run this in Supabase SQL Editor. Safe to re-run.

alter table public.hdw_products
  add column if not exists stock integer not null default 1;

alter table public.hdw_products
  drop constraint if exists hdw_products_stock_nonnegative;

alter table public.hdw_products
  add constraint hdw_products_stock_nonnegative check (stock >= 0);

create or replace function public.hdw_decrease_stock_on_order_confirm()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  item jsonb;
  product_id bigint;
  quantity integer;
begin
  -- Deduct once when an order first enters Confirmed.
  if new.status = 'Confirmed' and old.status is distinct from 'Confirmed' then
    for item in
      select value from jsonb_array_elements(coalesce(new.items, '[]'::jsonb))
    loop
      product_id := nullif(item->>'id', '')::bigint;
      quantity := greatest(coalesce(nullif(item->>'qty', '')::integer, 1), 1);

      if product_id is not null then
        update public.hdw_products
        set stock = greatest(stock - quantity, 0),
            active = case when stock - quantity <= 0 then false else active end
        where id = product_id;
      end if;
    end loop;

  -- Restore stock if a previously confirmed order is cancelled.
  elsif new.status = 'Cancelled'
        and old.status in ('Confirmed', 'Delivery', 'Delivered') then
    for item in
      select value from jsonb_array_elements(coalesce(new.items, '[]'::jsonb))
    loop
      product_id := nullif(item->>'id', '')::bigint;
      quantity := greatest(coalesce(nullif(item->>'qty', '')::integer, 1), 1);

      if product_id is not null then
        update public.hdw_products
        set stock = stock + quantity,
            active = case when stock = 0 then true else active end
        where id = product_id;
      end if;
    end loop;
  end if;

  return new;
end;
$$;

drop trigger if exists hdw_order_confirm_stock_trigger on public.hdw_orders;

create trigger hdw_order_confirm_stock_trigger
after update of status on public.hdw_orders
for each row
execute function public.hdw_decrease_stock_on_order_confirm();
