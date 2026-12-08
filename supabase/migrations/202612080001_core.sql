-- First production schema. Apply to a NEW staging Supabase project first.
begin;
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null default '' check(char_length(display_name)<=120),
 created_at timestamptz not null default now()
);
create table public.categories (
 id uuid primary key default gen_random_uuid(), name text not null, active boolean not null default false
);
create table public.products (
 id uuid primary key default gen_random_uuid(), sku text unique not null,
 category_id uuid references public.categories(id), name text not null,
 description text not null default '', price_minor bigint not null check(price_minor between 1 and 1000000000),
 stock integer not null default 0 check(stock>=0), requires_prescription boolean not null default true,
 active boolean not null default false, image_url text,
 created_at timestamptz not null default now()
);
create table public.addresses (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 label text not null check(char_length(label) between 1 and 400),
 created_at timestamptz not null default now()
);
create table public.checkout_config (
 singleton boolean primary key default true check(singleton),
 enabled boolean not null default false, delivery_enabled boolean not null default false,
 delivery_minor bigint not null default 0 check(delivery_minor>=0)
);
insert into public.checkout_config(singleton) values(true);
create table public.orders (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id),
 request_id uuid not null, status text not null default 'received' check(status in ('received','confirmed','preparing','out_for_delivery','delivered','cancelled')),
 address_snapshot text, delivery_minor bigint not null check(delivery_minor>=0),
 subtotal_minor bigint not null check(subtotal_minor>=0),
 total_minor bigint generated always as (subtotal_minor+delivery_minor) stored,
 currency text not null default 'YER' check(currency='YER'),
 payment_method text not null default 'cash_on_delivery' check(payment_method='cash_on_delivery'),
 created_at timestamptz not null default now(),
 unique(user_id,request_id)
);
create table public.order_items (
 order_id uuid not null references public.orders(id), product_id uuid not null references public.products(id),
 sku_snapshot text not null, name_snapshot text not null,
 unit_price_minor bigint not null check(unit_price_minor>0), quantity integer not null check(quantity between 1 and 99),
 primary key(order_id,product_id)
);
create table public.prescriptions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id),
 object_path text unique not null, status text not null default 'pending' check(status in ('pending','approved','rejected')),
 created_at timestamptz not null default now()
);
create index addresses_owner on public.addresses(user_id);
create index orders_owner_created on public.orders(user_id,created_at desc);
create index prescriptions_owner on public.prescriptions(user_id);
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.addresses enable row level security;
alter table public.checkout_config enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.prescriptions enable row level security;

revoke all on public.profiles,public.categories,public.products,public.addresses,public.checkout_config,public.orders,public.order_items,public.prescriptions from anon,authenticated;
grant select on public.categories,public.products to anon,authenticated;
grant select,insert,update on public.profiles to authenticated;
grant select,insert,update,delete on public.addresses to authenticated;
grant select on public.orders,public.order_items,public.prescriptions to authenticated;
create policy profiles_read on public.profiles for select to authenticated using(id=(select auth.uid()));
create policy profiles_create on public.profiles for insert to authenticated with check(id=(select auth.uid()));
create policy profiles_update on public.profiles for update to authenticated using(id=(select auth.uid())) with check(id=(select auth.uid()));
create policy categories_read on public.categories for select to anon,authenticated using(active);
create policy products_read on public.products for select to anon,authenticated using(active);
create policy addresses_owner on public.addresses for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy orders_read on public.orders for select to authenticated using(user_id=(select auth.uid()));
create policy order_items_read on public.order_items for select to authenticated using(exists(select 1 from public.orders o where o.id=order_id and o.user_id=(select auth.uid())));
create policy prescriptions_read on public.prescriptions for select to authenticated using(user_id=(select auth.uid()));

-- Private uploads. No public URLs, no client approval, no client deletion.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('prescriptions','prescriptions',false,10485760,array['image/jpeg','image/png','application/pdf']);
create policy rx_object_insert on storage.objects for insert to authenticated with check(
 bucket_id='prescriptions' and (storage.foldername(name))[1]=(select auth.uid())::text
);
create policy rx_object_read on storage.objects for select to authenticated using(
 bucket_id='prescriptions' and (storage.foldername(name))[1]=(select auth.uid())::text
);
-- Only a server-side review service may approve. No approval bypass in checkout.
create function public.submit_prescription(p_object_path text) returns uuid
language plpgsql security definer set search_path='' as $$
declare v_uid uuid:=auth.uid(); v_id uuid;
begin
 if v_uid is null or split_part(p_object_path,'/',1)<>v_uid::text then raise exception 'not authorized'; end if;
 if not exists(select 1 from storage.objects where bucket_id='prescriptions' and name=p_object_path) then raise exception 'file missing'; end if;
 insert into public.prescriptions(user_id,object_path) values(v_uid,p_object_path)
 on conflict(object_path) do nothing returning id into v_id;
 if v_id is null then select id into v_id from public.prescriptions where object_path=p_object_path and user_id=v_uid; end if;
 return v_id;
end; $$;
revoke all on function public.submit_prescription(text) from public,anon,authenticated;
grant execute on function public.submit_prescription(text) to authenticated;

-- Cash checkout: price & stock controlled on the server, not by the client.
-- items is an array of {product_id,quantity}. The whole transaction is atomic.
create function public.place_order(p_request_id uuid,p_items jsonb,p_expected_total_minor bigint,p_address_id uuid default null) returns uuid
language plpgsql security definer set search_path='' as $$
declare
 v_uid uuid:=auth.uid(); v_id uuid; v_address text; v_fee bigint:=0; v_subtotal bigint:=0;
 v_cfg public.checkout_config%rowtype; v_row record; v_product public.products%rowtype;
begin
 if v_uid is null or p_request_id is null then raise exception 'not authorized'; end if;
 perform pg_advisory_xact_lock(hashtextextended(v_uid::text||':'||p_request_id::text,0));
 select id into v_id from public.orders where user_id=v_uid and request_id=p_request_id;
 if found then return v_id; end if;
 select * into v_cfg from public.checkout_config where singleton;
 if not found or not v_cfg.enabled then raise exception 'checkout disabled'; end if;
 if p_address_id is not null then
  if not v_cfg.delivery_enabled then raise exception 'delivery disabled'; end if;
  select label into v_address from public.addresses where id=p_address_id and user_id=v_uid;
  if not found then raise exception 'invalid address'; end if;
  v_fee:=v_cfg.delivery_minor;
 end if;
 if p_items is null or jsonb_typeof(p_items)<>'array' then raise exception 'invalid cart'; end if;
 if jsonb_array_length(p_items) not between 1 and 50 then raise exception 'invalid cart size'; end if;
 if exists(select 1 from jsonb_to_recordset(p_items) as i(product_id uuid,quantity integer)
 where i.product_id is null or i.quantity is null or i.quantity not between 1 and 99) then raise exception 'invalid quantity'; end if;
 if (select count(distinct product_id) from jsonb_to_recordset(p_items) as i(product_id uuid,quantity integer))<>jsonb_array_length(p_items) then raise exception 'duplicate product'; end if;
 -- Deterministic row lock ordering prevents concurrent oversell.
 for v_row in select * from jsonb_to_recordset(p_items) as i(product_id uuid,quantity integer) order by product_id loop
  select * into v_product from public.products where id=v_row.product_id for update;
  if not found or not v_product.active or v_product.requires_prescription or v_product.stock<v_row.quantity then raise exception 'product unavailable'; end if;
  v_subtotal:=v_subtotal+v_product.price_minor*v_row.quantity;
 end loop;
 if p_expected_total_minor is null or p_expected_total_minor<>v_subtotal+v_fee then raise exception 'price changed'; end if;
 insert into public.orders(user_id,request_id,address_snapshot,delivery_minor,subtotal_minor)
 values(v_uid,p_request_id,v_address,v_fee,v_subtotal) returning id into v_id;
 for v_row in select * from jsonb_to_recordset(p_items) as i(product_id uuid,quantity integer) order by product_id loop
  select * into strict v_product from public.products where id=v_row.product_id;
  insert into public.order_items values(v_id,v_product.id,v_product.sku,v_product.name,v_product.price_minor,v_row.quantity);
  update public.products set stock=stock-v_row.quantity where id=v_product.id;
 end loop;
 return v_id;
end; $$;
revoke all on function public.place_order(uuid,jsonb,bigint,uuid) from public,anon,authenticated;
grant execute on function public.place_order(uuid,jsonb,bigint,uuid) to authenticated;
commit;
