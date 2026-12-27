-- Optional private deployment only. Requires pg_net and trusted operator-only inputs.
-- Populate inputs with reviewed public URLs only. Schedule fetch then individual checks
-- using pg_cron. Keep batch IDs unique. Never treat these signals as employee receipts.
begin;
create schema rip_checks;
revoke all on schema rip_checks from public,anon,authenticated;
create table rip_checks.inputs(batch uuid, label text, url text, request_id bigint, primary key(batch,label));
create table rip_checks.results(batch uuid,role_key text,finished timestamptz default clock_timestamp(),job_pid int default pg_backend_pid(),facts jsonb,primary key(batch,role_key));
create function rip_checks.run(b uuid,k text) returns void language plpgsql security invoker set search_path='' as $$
declare pages jsonb; f jsonb; deps jsonb;
begin
 if exists(select 1 from rip_checks.results where batch=b and role_key=k) then return; end if;
 if k='fetch' then
 update rip_checks.inputs set request_id=net.http_get(url,timeout_milliseconds:=25000) where batch=b and request_id is null;
 return;
 end if;
 if k not in ('strategy','coordination') then
 select jsonb_object_agg(i.label,lower(r.content)) into pages from rip_checks.inputs i join net._http_response r on r.id=i.request_id where i.batch=b and (k='qa' or i.label=case k when 'research' then 'peer' when 'ads' then 'sale' when 'tech' then 'home' when 'seo' then 'store' end) and r.status_code=200 and length(r.content)>5000;
 end if;
 select jsonb_object_agg(role_key,facts) into deps from rip_checks.results where batch=b;
 case k
 when 'research' then f=jsonb_build_object('peer_delivery',strpos(pages->>'peer','delivery')>0,'peer_next_day', (pages->>'peer') ~ 'next.day delivery');
 when 'ads' then f=jsonb_build_object('extra_discount',(pages->>'sale') like '%20%','exclusions',(pages->>'sale') like '%floor models%');
 when 'tech' then f=jsonb_build_object('tag_manager_markup',(pages->>'home') like '%googletagmanager.com%');
 when 'seo' then f=jsonb_build_object('telephone_link',(pages->>'store') like '%tel:%','map_reference',(pages->>'store') like '%maps%');
 when 'qa' then f=jsonb_build_object('sale_threshold', (pages->>'sale') like '%1,499%', 'store_threshold',(pages->>'store') like '%1,999%', 'timer_hide_rule',(pages->>'home') like '%section.style.display = ''none''%');
 when 'strategy' then
 if not coalesce(deps ?& array['qa','ads','seo','tech','research'],false) then return; end if;
 f=jsonb_build_object('priority',case when deps->'qa' @> '{"sale_threshold":true,"store_threshold":true}' then 'Verify delivery eligibility by ZIP' else 'Review promotion terms manually' end);
 when 'coordination' then
 if not coalesce(deps ?& array['strategy','qa','ads','seo','tech','research'],false) then return; end if;
 f=jsonb_build_object('prerequisite_checks',6,'open','Ad delivery, purchase events, checkout and model execution unverified');
 else raise exception 'unknown check';
 end case;
 if f::text like '%: null%' then return; end if;
 insert into rip_checks.results(batch,role_key,facts) values(b,k,f) on conflict do nothing;
end $$;
revoke all on function rip_checks.run(uuid,text) from public,anon,authenticated;
do $test$
declare b uuid:=gen_random_uuid();
begin
 perform rip_checks.run(b,'strategy');
 perform rip_checks.run(b,'coordination');
 perform rip_checks.run(b,'ads');
 if exists(select from rip_checks.results where batch=b) then raise exception 'missing prerequisites'; end if;
 begin
 perform rip_checks.run(b,'invalid');
 raise exception 'accepted invalid';
 exception when raise_exception then if sqlerrm <> 'unknown check' then raise; end if;
 end;
end $test$;
commit;
-- Verify scheduler attribution:
-- select role_key,jobid,runid,status,finished,facts from rip_checks.results r join cron.job_run_details d on r.job_pid=d.job_pid and finished between start_time and end_time order by finished;
