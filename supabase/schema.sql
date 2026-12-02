-- ============================================================================
--  تقارير البناء — مخطط قاعدة البيانات الكامل (Supabase / PostgreSQL 15+)
-- ----------------------------------------------------------------------------
--  طريقة التشغيل:
--    Supabase Dashboard → SQL Editor → New query → الصق الملف كاملاً → Run
--
--  الملف قابل لإعادة التشغيل: الجداول تُنشأ إن لم تكن موجودة، والدوال والـ View
--  تُستبدل، والسياسات تُحذف ثم تُنشأ من جديد.
-- ============================================================================


-- ============================================================================
-- 0) تنظيف كامل (اختياري)
--    أزل التعليق عن الأسطر التالية فقط إذا أردت بناء قاعدة البيانات من الصفر.
-- ============================================================================
-- drop view  if exists public.floor_monthly_summary;
-- drop table if exists public.report_photos, public.report_workers,
--                       public.daily_reports, public.floors, public.buildings cascade;
-- drop function if exists public.create_building_floors();
-- drop function if exists public.sync_report_workers_count();
-- drop function if exists public.set_updated_at();


-- ============================================================================
-- 1) الجداول
-- ============================================================================

-- العمارات ------------------------------------------------------------------
create table if not exists public.buildings (
  id            uuid primary key default gen_random_uuid(),
  name          text        not null check (length(btrim(name)) between 1 and 120),
  floors_count  integer     not null check (floors_count between 1 and 100),
  created_by    uuid        not null default auth.uid()
                            references auth.users (id) on delete cascade,
  created_at    timestamptz not null default now()
);

comment on table  public.buildings is 'العمارات تحت الإنشاء. كل عمارة يملكها المستخدم الذي أنشأها.';
comment on column public.buildings.floors_count is 'عدد الطوابق؛ الطوابق تُنشأ تلقائياً بأرقام من 0 (الأرضي) إلى floors_count-1.';

-- الطوابق ------------------------------------------------------------------
create table if not exists public.floors (
  id           uuid primary key default gen_random_uuid(),
  building_id  uuid        not null references public.buildings (id) on delete cascade,
  number       integer     not null check (number >= 0),
  created_at   timestamptz not null default now(),

  constraint floors_building_number_unique unique (building_id, number)
);

comment on table  public.floors is 'طوابق العمارة. الرقم 0 هو الطابق الأرضي.';
comment on column public.floors.number is 'رقم الطابق داخل العمارة: 0 = الأرضي، 1 = الأول، ...';

-- التقارير اليومية ---------------------------------------------------------
create table if not exists public.daily_reports (
  id                uuid primary key default gen_random_uuid(),
  floor_id          uuid        not null references public.floors (id) on delete cascade,
  report_date       date        not null,
  work_done         text        not null default '' check (length(work_done) <= 4000),
  progress_percent  integer     not null default 0 check (progress_percent between 0 and 100),
  -- يُحسب تلقائياً من مجموع تقرير العمال (Trigger في القسم 3).
  workers_count     integer     not null default 0 check (workers_count >= 0),
  notes             text        check (notes is null or length(notes) <= 4000),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),

  constraint daily_reports_floor_date_unique unique (floor_id, report_date)
);

comment on table  public.daily_reports is 'تقرير واحد لكل يوم لكل طابق.';
comment on column public.daily_reports.workers_count is 'إجمالي العمال ذلك اليوم — يُحدَّث آلياً من مجموع report_workers.';
comment on column public.daily_reports.updated_at is 'يُستخدم في المزامنة لمعرفة آخر تعديل.';

-- عمال التقرير حسب المهنة ---------------------------------------------------
create table if not exists public.report_workers (
  id         uuid primary key default gen_random_uuid(),
  report_id  uuid    not null references public.daily_reports (id) on delete cascade,
  trade      text    not null check (trade in (
                       'builder',      -- بنّاء
                       'blacksmith',   -- حدّاد
                       'carpenter',    -- نجّار
                       'electrician',  -- كهربائي
                       'assistant',    -- مساعد
                       'other'         -- أخرى
                     )),
  count      integer not null default 0 check (count >= 0),

  constraint report_workers_report_trade_unique unique (report_id, trade)
);

comment on table public.report_workers is 'عدد العمال في كل مهنة داخل التقرير اليومي.';

-- صور التقرير ---------------------------------------------------------------
create table if not exists public.report_photos (
  id         uuid primary key default gen_random_uuid(),
  report_id  uuid        not null references public.daily_reports (id) on delete cascade,
  -- حالياً: مسار الصورة المحلي على الجهاز (الصور لا تُرفع للسحابة).
  -- عند تفعيل الرفع لاحقاً: يُخزَّن هنا مسار الملف داخل حاوية التخزين.
  url        text        not null check (length(btrim(url)) > 0),
  created_at timestamptz not null default now()
);

comment on table public.report_photos is 'صور التقرير. التخزين محلي في هذه المرحلة.';


-- ============================================================================
-- 2) الفهارس
-- ============================================================================
create index if not exists buildings_created_by_idx
  on public.buildings (created_by, created_at desc);

create index if not exists floors_building_id_idx
  on public.floors (building_id, number);

create index if not exists daily_reports_floor_date_idx
  on public.daily_reports (floor_id, report_date desc);

create index if not exists report_workers_report_id_idx
  on public.report_workers (report_id);

create index if not exists report_photos_report_id_idx
  on public.report_photos (report_id);


-- ============================================================================
-- 3) الدوال والـ Triggers
-- ============================================================================

-- 3.1 إنشاء الطوابق تلقائياً عند إضافة عمارة -------------------------------
create or replace function public.create_building_floors()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  insert into public.floors (building_id, number)
  select new.id, series.number
  from generate_series(0, new.floors_count - 1) as series(number);

  return new;
end;
$$;

comment on function public.create_building_floors() is
  'ينشئ طوابق العمارة فور إضافتها: من 0 (الأرضي) إلى floors_count-1.';

drop trigger if exists buildings_after_insert_create_floors on public.buildings;
create trigger buildings_after_insert_create_floors
  after insert on public.buildings
  for each row
  execute function public.create_building_floors();


-- 3.2 مزامنة workers_count مع مجموع المهن --------------------------------
create or replace function public.sync_report_workers_count()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  target_report_id uuid := coalesce(new.report_id, old.report_id);
begin
  update public.daily_reports
  set workers_count = coalesce(
        (select sum(w.count) from public.report_workers w
         where w.report_id = target_report_id),
        0
      )
  where id = target_report_id;

  return null;
end;
$$;

comment on function public.sync_report_workers_count() is
  'يجمع عدد العمال في كل المهن ويضعه في daily_reports.workers_count.';

drop trigger if exists report_workers_after_change_sync_count on public.report_workers;
create trigger report_workers_after_change_sync_count
  after insert or update or delete on public.report_workers
  for each row
  execute function public.sync_report_workers_count();


-- 3.3 تحديث updated_at ----------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists daily_reports_before_update_set_updated_at on public.daily_reports;
create trigger daily_reports_before_update_set_updated_at
  before update on public.daily_reports
  for each row
  execute function public.set_updated_at();


-- ============================================================================
-- 4) الـ View: الملخص الشهري لكل طابق
-- ----------------------------------------------------------------------------
--  ملاحظة: الطابق الذي لا تقارير له في الشهر لا يظهر هنا إطلاقاً،
--  والتطبيق يعرضه رمادياً (نسبة 0). هذا يمنع توليد صفوف لا نهائية.
-- ============================================================================
create or replace view public.floor_monthly_summary
with (security_invoker = true)
as
select
  f.id                                   as floor_id,
  f.building_id                          as building_id,
  f.number                               as floor_number,
  date_trunc('month', d.report_date)::date as month_start,
  count(*)::integer                      as work_days,
  coalesce(sum(d.workers_count), 0)::integer as total_workers,
  coalesce(round(avg(d.progress_percent)), 0)::integer as avg_progress
from public.floors f
join public.daily_reports d on d.floor_id = f.id
group by f.id, f.building_id, f.number, date_trunc('month', d.report_date)::date;

comment on view public.floor_monthly_summary is
  'ملخص شهري لكل طابق: عدد أيام العمل، مجموع العمال، متوسط نسبة الإنجاز.';


-- ============================================================================
-- 5) تفعيل RLS وسياساته
-- ----------------------------------------------------------------------------
--  التطبيق لمستخدم واحد: كل مستخدم يرى ويكتب بياناته فقط.
--  الملكية تُستنتج من buildings.created_by، وتنتقل للطوابق والتقارير بالتسلسل.
-- ============================================================================
alter table public.buildings      enable row level security;
alter table public.floors         enable row level security;
alter table public.daily_reports  enable row level security;
alter table public.report_workers enable row level security;
alter table public.report_photos  enable row level security;

-- 5.1 العمارات -------------------------------------------------------------
drop policy if exists buildings_owner_access on public.buildings;
create policy buildings_owner_access
  on public.buildings
  for all
  to authenticated
  using  (created_by = auth.uid())
  with check (created_by = auth.uid());

-- 5.2 الطوابق --------------------------------------------------------------
drop policy if exists floors_owner_access on public.floors;
create policy floors_owner_access
  on public.floors
  for all
  to authenticated
  using (
    exists (
      select 1 from public.buildings b
      where b.id = floors.building_id
        and b.created_by = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.buildings b
      where b.id = floors.building_id
        and b.created_by = auth.uid()
    )
  );

-- 5.3 التقارير اليومية -----------------------------------------------------
drop policy if exists daily_reports_owner_access on public.daily_reports;
create policy daily_reports_owner_access
  on public.daily_reports
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.floors f
      join public.buildings b on b.id = f.building_id
      where f.id = daily_reports.floor_id
        and b.created_by = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.floors f
      join public.buildings b on b.id = f.building_id
      where f.id = daily_reports.floor_id
        and b.created_by = auth.uid()
    )
  );

-- 5.4 عمال التقرير ---------------------------------------------------------
drop policy if exists report_workers_owner_access on public.report_workers;
create policy report_workers_owner_access
  on public.report_workers
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.daily_reports d
      join public.floors f       on f.id = d.floor_id
      join public.buildings b    on b.id = f.building_id
      where d.id = report_workers.report_id
        and b.created_by = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.daily_reports d
      join public.floors f       on f.id = d.floor_id
      join public.buildings b    on b.id = f.building_id
      where d.id = report_workers.report_id
        and b.created_by = auth.uid()
    )
  );

-- 5.5 صور التقرير ----------------------------------------------------------
drop policy if exists report_photos_owner_access on public.report_photos;
create policy report_photos_owner_access
  on public.report_photos
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.daily_reports d
      join public.floors f       on f.id = d.floor_id
      join public.buildings b    on b.id = f.building_id
      where d.id = report_photos.report_id
        and b.created_by = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.daily_reports d
      join public.floors f       on f.id = d.floor_id
      join public.buildings b    on b.id = f.building_id
      where d.id = report_photos.report_id
        and b.created_by = auth.uid()
    )
  );


-- ============================================================================
-- 6) الصلاحيات
--    RLS يقيّد الصفوف، والصلاحيات تسمح بالوصول للجدول أصلاً.
--    لا صلاحيات للزائر (anon): التطبيق يتطلب تسجيل دخول.
-- ============================================================================
grant usage on schema public to authenticated;

grant select, insert, update, delete
  on public.buildings, public.floors, public.daily_reports,
     public.report_workers, public.report_photos
  to authenticated;

grant select on public.floor_monthly_summary to authenticated;

revoke all on public.buildings       from anon;
revoke all on public.floors          from anon;
revoke all on public.daily_reports   from anon;
revoke all on public.report_workers  from anon;
revoke all on public.report_photos   from anon;
revoke all on public.floor_monthly_summary from anon;
