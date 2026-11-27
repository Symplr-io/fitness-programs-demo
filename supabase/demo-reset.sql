-- The fitness-programs demo's backend, on the demo Supabase project. Run it once in the SQL editor
-- as postgres, on a project where the shared demo account demo@symplr.io already exists.
--
-- 1. The app's schema, with row-level security on every table: the public anon key reads
--    only rows marked is_sample, and a signed-in user reads only their own rows.
-- 2. The sample rows, kept in demo_admin.
-- 3. demo_admin.reset_fitness_programs(), which puts the tables back to the sample every 30 minutes.
--
-- Afterwards, add symplr_40e052eb_ddad_4cb4_8511_14277574b27e to PostgREST's exposed schemas (Settings > API).

create extension if not exists pg_cron with schema pg_catalog;

create schema if not exists symplr_40e052eb_ddad_4cb4_8511_14277574b27e;
grant usage on schema symplr_40e052eb_ddad_4cb4_8511_14277574b27e to anon, authenticated, service_role;
create table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes (
  "id" uuid default gen_random_uuid() not null,
  "image_url" character varying(255),
  "name" character varying(255),
  "subtitle" character varying(255),
  "category" character varying(255),
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null,
  "auth_user_id" uuid not null,
  "is_sample" boolean default false not null,
  constraint "homes_pkey" PRIMARY KEY (id)
);
alter table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes enable row level security;
create policy "owner_delete" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes as permissive for delete to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_insert" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes as permissive for insert to authenticated with check ((auth.uid() = auth_user_id));
create policy "owner_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes as permissive for select to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_update" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes as permissive for update to authenticated using ((auth.uid() = auth_user_id)) with check ((auth.uid() = auth_user_id));
create policy "sample_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes as permissive for select to anon,authenticated using (is_sample);
grant select, insert, update, delete on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes to anon, authenticated, service_role;
create table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls (
  "id" uuid default gen_random_uuid() not null,
  "image_url" character varying(255),
  "name" character varying(255),
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null,
  "auth_user_id" uuid not null,
  "is_sample" boolean default false not null,
  constraint "paywalls_pkey" PRIMARY KEY (id)
);
alter table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls enable row level security;
create policy "owner_delete" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls as permissive for delete to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_insert" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls as permissive for insert to authenticated with check ((auth.uid() = auth_user_id));
create policy "owner_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls as permissive for select to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_update" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls as permissive for update to authenticated using ((auth.uid() = auth_user_id)) with check ((auth.uid() = auth_user_id));
create policy "sample_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls as permissive for select to anon,authenticated using (is_sample);
grant select, insert, update, delete on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls to anon, authenticated, service_role;
create table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles (
  "id" uuid default gen_random_uuid() not null,
  "image_url" character varying(255),
  "name" character varying(255),
  "photo_url" character varying(255),
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null,
  "auth_user_id" uuid not null,
  "is_sample" boolean default false not null,
  "display_name" character varying(255),
  "email" character varying(255),
  "avatar_url" character varying(255),
  constraint "profiles_pkey" PRIMARY KEY (id)
);
alter table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles enable row level security;
create policy "owner_delete" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles as permissive for delete to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_insert" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles as permissive for insert to authenticated with check ((auth.uid() = auth_user_id));
create policy "owner_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles as permissive for select to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_update" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles as permissive for update to authenticated using ((auth.uid() = auth_user_id)) with check ((auth.uid() = auth_user_id));
create policy "sample_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles as permissive for select to anon,authenticated using (is_sample);
grant select, insert, update, delete on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles to anon, authenticated, service_role;
create table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs (
  "id" uuid default gen_random_uuid() not null,
  "overload" character varying(255),
  "image_url" character varying(255),
  "duration" character varying(255),
  "name" character varying(255),
  "subtitle" character varying(255),
  "category" character varying(255),
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null,
  "auth_user_id" uuid not null,
  "is_sample" boolean default false not null,
  constraint "programs_pkey" PRIMARY KEY (id)
);
alter table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs enable row level security;
create policy "owner_delete" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs as permissive for delete to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_insert" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs as permissive for insert to authenticated with check ((auth.uid() = auth_user_id));
create policy "owner_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs as permissive for select to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_update" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs as permissive for update to authenticated using ((auth.uid() = auth_user_id)) with check ((auth.uid() = auth_user_id));
create policy "sample_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs as permissive for select to anon,authenticated using (is_sample);
grant select, insert, update, delete on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs to anon, authenticated, service_role;
create table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses (
  "id" uuid default gen_random_uuid() not null,
  "name" character varying(255),
  "subtitle" character varying(255),
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null,
  "auth_user_id" uuid not null,
  "is_sample" boolean default false not null,
  constraint "progresses_pkey" PRIMARY KEY (id)
);
alter table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses enable row level security;
create policy "owner_delete" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses as permissive for delete to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_insert" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses as permissive for insert to authenticated with check ((auth.uid() = auth_user_id));
create policy "owner_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses as permissive for select to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_update" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses as permissive for update to authenticated using ((auth.uid() = auth_user_id)) with check ((auth.uid() = auth_user_id));
create policy "sample_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses as permissive for select to anon,authenticated using (is_sample);
grant select, insert, update, delete on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses to anon, authenticated, service_role;
create table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions (
  "id" uuid default gen_random_uuid() not null,
  "payment_method" character varying(255),
  "name" character varying(255),
  "date" character varying(255),
  "price" character varying(255),
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null,
  "auth_user_id" uuid not null,
  "is_sample" boolean default false not null,
  constraint "subscriptions_pkey" PRIMARY KEY (id)
);
alter table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions enable row level security;
create policy "owner_delete" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions as permissive for delete to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_insert" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions as permissive for insert to authenticated with check ((auth.uid() = auth_user_id));
create policy "owner_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions as permissive for select to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_update" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions as permissive for update to authenticated using ((auth.uid() = auth_user_id)) with check ((auth.uid() = auth_user_id));
create policy "sample_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions as permissive for select to anon,authenticated using (is_sample);
grant select, insert, update, delete on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions to anon, authenticated, service_role;
create table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts (
  "id" uuid default gen_random_uuid() not null,
  "program" character varying(255) not null,
  "name" character varying(255),
  "image_url" character varying(255),
  "photo_url" character varying(255),
  "subtitle" character varying(255),
  "category" character varying(255),
  "status" character varying(255),
  "icon_url" character varying(255),
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null,
  "auth_user_id" uuid not null,
  "is_sample" boolean default false not null,
  constraint "workouts_pkey" PRIMARY KEY (id)
);
alter table symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts enable row level security;
create policy "owner_delete" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts as permissive for delete to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_insert" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts as permissive for insert to authenticated with check ((auth.uid() = auth_user_id));
create policy "owner_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts as permissive for select to authenticated using ((auth.uid() = auth_user_id));
create policy "owner_update" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts as permissive for update to authenticated using ((auth.uid() = auth_user_id)) with check ((auth.uid() = auth_user_id));
create policy "sample_select" on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts as permissive for select to anon,authenticated using (is_sample);
grant select, insert, update, delete on symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_homes_set_auth_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
       BEGIN
         IF NEW.auth_user_id IS NULL THEN
           NEW.auth_user_id := auth.uid();
         END IF;
         RETURN NEW;
       END;
       $function$;
CREATE OR REPLACE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_paywalls_set_auth_u()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
       BEGIN
         IF NEW.auth_user_id IS NULL THEN
           NEW.auth_user_id := auth.uid();
         END IF;
         RETURN NEW;
       END;
       $function$;
CREATE OR REPLACE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_profiles_set_auth_u()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
       BEGIN
         IF NEW.auth_user_id IS NULL THEN
           NEW.auth_user_id := auth.uid();
         END IF;
         RETURN NEW;
       END;
       $function$;
CREATE OR REPLACE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_programs_set_auth_u()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
       BEGIN
         IF NEW.auth_user_id IS NULL THEN
           NEW.auth_user_id := auth.uid();
         END IF;
         RETURN NEW;
       END;
       $function$;
CREATE OR REPLACE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_progresses_set_auth()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
       BEGIN
         IF NEW.auth_user_id IS NULL THEN
           NEW.auth_user_id := auth.uid();
         END IF;
         RETURN NEW;
       END;
       $function$;
CREATE OR REPLACE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_subscriptions_set_a()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
       BEGIN
         IF NEW.auth_user_id IS NULL THEN
           NEW.auth_user_id := auth.uid();
         END IF;
         RETURN NEW;
       END;
       $function$;
CREATE OR REPLACE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_workouts_set_auth_u()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
       BEGIN
         IF NEW.auth_user_id IS NULL THEN
           NEW.auth_user_id := auth.uid();
         END IF;
         RETURN NEW;
       END;
       $function$;
CREATE TRIGGER trg_set_auth_user_id BEFORE INSERT ON symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes FOR EACH ROW EXECUTE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_homes_set_auth_user();
CREATE TRIGGER trg_set_auth_user_id BEFORE INSERT ON symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls FOR EACH ROW EXECUTE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_paywalls_set_auth_u();
CREATE TRIGGER trg_set_auth_user_id BEFORE INSERT ON symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles FOR EACH ROW EXECUTE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_profiles_set_auth_u();
CREATE TRIGGER trg_set_auth_user_id BEFORE INSERT ON symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs FOR EACH ROW EXECUTE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_programs_set_auth_u();
CREATE TRIGGER trg_set_auth_user_id BEFORE INSERT ON symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses FOR EACH ROW EXECUTE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_progresses_set_auth();
CREATE TRIGGER trg_set_auth_user_id BEFORE INSERT ON symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions FOR EACH ROW EXECUTE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_subscriptions_set_a();
CREATE TRIGGER trg_set_auth_user_id BEFORE INSERT ON symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts FOR EACH ROW EXECUTE FUNCTION symplr_40e052eb_ddad_4cb4_8511_14277574b27e.symplr_40e052eb_ddad_4cb4_8511_14277574b27e_workouts_set_auth_u();
create schema if not exists demo_admin;
revoke all on schema demo_admin from anon, authenticated, public;
create table demo_admin.fitness_programs_seed_homes as select * from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes with no data;
insert into demo_admin.fitness_programs_seed_homes ("id", "name", "category", "subtitle", "image_url", "is_sample", "created_at", "updated_at", "auth_user_id") values ('0f33e539-5921-4a9d-9a53-a4f183cc6ac6', '4-Week Fat Loss', 'Premium', '4 weeks · Beg-Int', 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/a1a4767cf70d4c5124c4da1f705459d5ba11175b0dbf38f1a46f77dd7543fd46.png', true, '2026-11-24T01:05:24.289698+00:00', '2026-11-24T01:05:24.289698+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
insert into demo_admin.fitness_programs_seed_homes ("id", "name", "category", "subtitle", "image_url", "is_sample", "created_at", "updated_at", "auth_user_id") values ('519157e9-52d1-4a03-a34f-010650a29632', 'Muscle Building Split', 'Premium', '8 weeks · Intermediate', 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/4b526f81744760b9d05e24240a2c8b8ce79a9db1936c2e4907123dbf6006523d.png', true, '2026-11-24T01:05:24.289698+00:00', '2026-11-24T01:05:24.289698+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
create table demo_admin.fitness_programs_seed_profiles as select * from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles with no data;
insert into demo_admin.fitness_programs_seed_profiles ("id", "name", "email", "image_url", "is_sample", "photo_url", "avatar_url", "created_at", "updated_at", "auth_user_id", "display_name") values ('4cc0344a-109c-4a3d-8d4b-361980e0bf4e', 'Help & Support', null, 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/ef4c97be10c46a7f21c038c616a4b373222271dd33c67914b0fd50d183e59b2e.webp', true, null, null, '2026-11-22T15:12:34.206398+00:00', '2026-11-22T15:12:34.206398+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc', null);
insert into demo_admin.fitness_programs_seed_profiles ("id", "name", "email", "image_url", "is_sample", "photo_url", "avatar_url", "created_at", "updated_at", "auth_user_id", "display_name") values ('5442aa25-b3aa-4edf-aa40-27e94a4996f9', 'Manage Subscription', null, 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/44f05c4cedb3d408d747df613f55076c323d7ea60d5544c52ffcac6034850132.webp', true, null, null, '2026-11-22T15:12:34.206398+00:00', '2026-11-22T15:12:34.206398+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc', null);
insert into demo_admin.fitness_programs_seed_profiles ("id", "name", "email", "image_url", "is_sample", "photo_url", "avatar_url", "created_at", "updated_at", "auth_user_id", "display_name") values ('c8916941-7e52-434b-a43f-853de01d9836', 'Privacy Policy', null, 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/f88d200260f329619a21ecf6189cec6fcae1304a2fc9937f1d83c2f4c864ff3d.webp', true, null, null, '2026-11-22T15:12:34.206398+00:00', '2026-11-22T15:12:34.206398+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc', null);
insert into demo_admin.fitness_programs_seed_profiles ("id", "name", "email", "image_url", "is_sample", "photo_url", "avatar_url", "created_at", "updated_at", "auth_user_id", "display_name") values ('f95bce48-c10a-4755-ab2c-0969ef89074a', 'Notifications', null, 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/ff478c09c6d9fe8d52ecb5a1e132982232071e4c3862d9fac71a162e1e0c07ba.webp', true, null, null, '2026-11-22T15:12:34.206398+00:00', '2026-11-22T15:12:34.206398+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc', null);
create table demo_admin.fitness_programs_seed_programs as select * from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs with no data;
insert into demo_admin.fitness_programs_seed_programs ("id", "name", "category", "duration", "overload", "subtitle", "image_url", "is_sample", "created_at", "updated_at", "auth_user_id") values ('1d3bd546-28d7-4252-9182-96089b06eafa', '50 min', null, 'Hypertrophy focus', 'Upper Body Push', null, null, true, '2026-11-24T01:05:27.407328+00:00', '2026-11-24T01:05:27.407328+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
insert into demo_admin.fitness_programs_seed_programs ("id", "name", "category", "duration", "overload", "subtitle", "image_url", "is_sample", "created_at", "updated_at", "auth_user_id") values ('225654d2-87f4-4bb3-8251-0f5035eaae8b', '50 min', null, 'Deadlift & rows focus', 'Pull Day Strength', null, null, true, '2026-11-24T01:05:27.407328+00:00', '2026-11-24T01:05:27.407328+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
insert into demo_admin.fitness_programs_seed_programs ("id", "name", "category", "duration", "overload", "subtitle", "image_url", "is_sample", "created_at", "updated_at", "auth_user_id") values ('84c40e02-66ee-4ff2-b6ff-28bda4090769', '55 min', null, 'Squat progression', 'Lower Body Strength', null, null, true, '2026-11-24T01:05:27.407328+00:00', '2026-11-24T01:05:27.407328+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
create table demo_admin.fitness_programs_seed_subscriptions as select * from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions with no data;
insert into demo_admin.fitness_programs_seed_subscriptions ("id", "date", "name", "price", "is_sample", "created_at", "updated_at", "auth_user_id", "payment_method") values ('1d723488-93a1-4f0a-8c02-0416cc3d0a60', null, 'Sep 23, 2026', '$14.99', true, '2026-11-24T01:05:27.729736+00:00', '2026-11-24T01:05:27.729736+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc', 'Monthly Premium');
insert into demo_admin.fitness_programs_seed_subscriptions ("id", "date", "name", "price", "is_sample", "created_at", "updated_at", "auth_user_id", "payment_method") values ('5fc8db30-827a-4d6a-a62d-65d82cd16fa8', null, 'Jul 23, 2026', '$14.99', true, '2026-11-24T01:05:27.729736+00:00', '2026-11-24T01:05:27.729736+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc', 'Monthly Premium');
insert into demo_admin.fitness_programs_seed_subscriptions ("id", "date", "name", "price", "is_sample", "created_at", "updated_at", "auth_user_id", "payment_method") values ('807f3b05-4911-4276-a2f8-5349117e214d', null, 'Aug 23, 2026', '$14.99', true, '2026-11-24T01:05:27.729736+00:00', '2026-11-24T01:05:27.729736+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc', 'Monthly Premium');
create table demo_admin.fitness_programs_seed_workouts as select * from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts with no data;
insert into demo_admin.fitness_programs_seed_workouts ("id", "name", "status", "program", "category", "icon_url", "subtitle", "image_url", "is_sample", "photo_url", "created_at", "updated_at", "auth_user_id") values ('4719283d-ba9c-4f41-afa4-a11fbc29164f', '4 sets × 8 reps', null, 'Bench Press', null, null, 'Chest & Triceps', 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/bd5e328d9b2129241873ea8348636e29faebc0aa22851fcebb1b55909a5b01ef.png', true, null, '2026-11-24T01:05:26.658823+00:00', '2026-11-24T01:05:26.658823+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
insert into demo_admin.fitness_programs_seed_workouts ("id", "name", "status", "program", "category", "icon_url", "subtitle", "image_url", "is_sample", "photo_url", "created_at", "updated_at", "auth_user_id") values ('c10b5e47-875b-4386-913b-c04f08d40874', '3 sets × 12 reps', null, 'Dumbbell Shoulder Press', null, null, 'Shoulders', 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/d08216fc2c12e3a7c4645a0002a4684fef7084250ac2ec0299fdc24002152736.png', true, null, '2026-11-24T01:05:26.658823+00:00', '2026-11-24T01:05:26.658823+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
insert into demo_admin.fitness_programs_seed_workouts ("id", "name", "status", "program", "category", "icon_url", "subtitle", "image_url", "is_sample", "photo_url", "created_at", "updated_at", "auth_user_id") values ('c7b1e323-2697-4867-8234-9aa34443c971', '3 sets × 45s', null, 'Plank', null, null, 'Core Stability', 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/24a5b6dbda7e9d49b607033a3d50ca2530b2f1801814beb614b352fc580acdeb.png', true, null, '2026-11-24T01:05:26.658823+00:00', '2026-11-24T01:05:26.658823+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
insert into demo_admin.fitness_programs_seed_workouts ("id", "name", "status", "program", "category", "icon_url", "subtitle", "image_url", "is_sample", "photo_url", "created_at", "updated_at", "auth_user_id") values ('c993d065-b21f-4674-9a70-52e3dfd80284', '3 sets × 10 reps', null, 'Lat Pulldown', null, null, 'Lats & Upper Back', 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/b107ea9e5e47cc1e9e70cc9ba06188cd6cb728bc6204531201d2553c2e2d7bd0.png', true, null, '2026-11-24T01:05:26.658823+00:00', '2026-11-24T01:05:26.658823+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
insert into demo_admin.fitness_programs_seed_workouts ("id", "name", "status", "program", "category", "icon_url", "subtitle", "image_url", "is_sample", "photo_url", "created_at", "updated_at", "auth_user_id") values ('d7538e58-de9c-4633-baf6-bc58f90ad582', '3 sets × 8 reps', null, 'Barbell Squat', null, null, 'Quads & Glutes', 'https://wjvpjyvyavyapvrrmvjq.supabase.co/storage/v1/object/public/demo-assets/fitness-programs/98780fe44a1118308369c9dc97b4c1ee04a26b26b44caad90727e8d06b015c33.png', true, null, '2026-11-24T01:05:26.658823+00:00', '2026-11-24T01:05:26.658823+00:00', 'dc9b81c8-0d95-4fec-9aeb-7bdb5a3f36dc');
create or replace function demo_admin.reset_fitness_programs()
 returns void language plpgsql security definer set search_path to ''
as $function$
begin
  delete from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes;
  delete from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.paywalls;
  delete from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles;
  delete from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs;
  delete from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.progresses;
  delete from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions;
  delete from symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts;
  insert into symplr_40e052eb_ddad_4cb4_8511_14277574b27e.homes select * from demo_admin.fitness_programs_seed_homes order by created_at;
  insert into symplr_40e052eb_ddad_4cb4_8511_14277574b27e.profiles select * from demo_admin.fitness_programs_seed_profiles order by created_at;
  insert into symplr_40e052eb_ddad_4cb4_8511_14277574b27e.programs select * from demo_admin.fitness_programs_seed_programs order by created_at;
  insert into symplr_40e052eb_ddad_4cb4_8511_14277574b27e.subscriptions select * from demo_admin.fitness_programs_seed_subscriptions order by created_at;
  insert into symplr_40e052eb_ddad_4cb4_8511_14277574b27e.workouts select * from demo_admin.fitness_programs_seed_workouts order by created_at;
end $function$;
revoke all on function demo_admin.reset_fitness_programs() from public, anon, authenticated;
select demo_admin.reset_fitness_programs();
select cron.schedule('fitness-programs-reset', '*/30 * * * *', 'select demo_admin.reset_fitness_programs()');
