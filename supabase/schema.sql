-- Textmart production database foundation. Run in a NEW Supabase project, never FuelTrack.
create extension if not exists pgcrypto;
create type public.app_role as enum ('supplier_management','supplier_accounts','textmart_head_office','branch');
create type public.order_status as enum ('pending_supplier_review','approved','dispatched','delivered','rejected');
create table public.branches(id uuid primary key default gen_random_uuid(),name text unique not null,active boolean not null default true);
create table public.profiles(id uuid primary key references auth.users(id) on delete cascade,full_name text not null,role public.app_role not null,branch_id uuid references public.branches(id));
create table public.products(id uuid primary key default gen_random_uuid(),category text not null,name text not null,variant text not null,pack_size text not null,units_per_carton integer not null check(units_per_carton>0),price_per_carton numeric(14,2),active boolean not null default true,unique(category,name,variant));
create table public.requisitions(id uuid primary key default gen_random_uuid(),branch_id uuid not null references public.branches(id),reference text unique not null,requested_by text not null,order_type text not null check(order_type in ('Regular','Additional')),reason text,status public.order_status not null default 'pending_supplier_review',created_at timestamptz not null default now());
create table public.requisition_items(id uuid primary key default gen_random_uuid(),requisition_id uuid not null references public.requisitions(id),product_id uuid not null references public.products(id),quantity_cartons integer not null check(quantity_cartons>0),unit_price numeric(14,2),line_total numeric(14,2));
create table public.deliveries(id uuid primary key default gen_random_uuid(),requisition_id uuid not null references public.requisitions(id),branch_id uuid not null references public.branches(id),delivery_note_number text,delivered_by text not null,delivery_date timestamptz not null default now(),confirmed_total numeric(14,2) not null default 0,original_note_path text);
create table public.delivery_items(id uuid primary key default gen_random_uuid(),delivery_id uuid not null references public.deliveries(id),product_id uuid not null references public.products(id),quantity_cartons integer not null check(quantity_cartons>=0),unit_price numeric(14,2) not null,line_total numeric(14,2) not null);
create table public.central_payments(id uuid primary key default gen_random_uuid(),payment_date date not null,amount numeric(14,2) not null check(amount>0),method text not null,reference text not null unique,remarks text,recorded_by uuid not null references public.profiles(id),proof_path text,created_at timestamptz not null default now());
create table public.audit_log(id uuid primary key default gen_random_uuid(),actor uuid references public.profiles(id),action text not null,record_type text not null,record_id uuid not null,reason text,created_at timestamptz not null default now());
insert into public.branches(name) values
('Texmart Pinnacle'),('Texmart Katwe'),('Texmart Mtundwe'),('Texmart Lubiri'),('Texmart Mengo'),('Texmart Lugala in Tosha'),('Texmart Bukesa'),('Texmart Sir Apollo'),('Texmart Kyebando'),('Texmart Maganjo in Tosha'),('Texmart Gayaza in Tosha'),('Texmart Kireka Namugongo Road'),('Texmart Kireka Kinawataka Road'),('Texmart Nakawa'),('Texmart Namusera'),('Krehmart Naluvule'),('Texmart Capital'),('Textmart Jinja')
on conflict(name) do nothing;
-- Apply RLS policies before production use. Branch users must only read/write rows for their assigned branch.
-- Financial access: supplier_management, supplier_accounts and textmart_head_office only.
-- Branch role must never receive access to central_payments or company balance views.
