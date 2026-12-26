-- Private deployment prerequisite: mighty_dot.rip_owners(kind, employee)
-- and rip_tasks(subject, run_day, work_type, owner_name, brief, status default 'assigned').
-- Unique key (subject,run_day,work_type). Restrict both tables to trusted operators.
-- rip-routing-v1: research ads tech seo strategy qa coordination leads
create function mighty_dot.rip_assign(target text, day_key date, modes text[], evidence text)
returns integer language plpgsql security invoker set search_path = '' as $$
declare n integer;
begin
 if target is null or target !~ '^[a-z0-9][a-z0-9./_-]{1,240}$' or day_key is null or coalesce(length(trim(evidence)),0)<10 or coalesce(cardinality(modes),0)=0 or array_position(modes,null) is not null or not (modes <@ array['research','ads','tech','seo','strategy','qa','coordination','leads']) then
 raise exception 'Invalid research assignment';
 end if;
 insert into mighty_dot.rip_tasks(subject,run_day,work_type,owner_name,brief)
 select target,day_key,kind,employee,evidence from mighty_dot.rip_owners where kind=any(modes)
 on conflict(subject,run_day,work_type) do nothing;
 get diagnostics n = row_count;
 return n;
end $$;
revoke all on function mighty_dot.rip_assign(text,date,text[],text) from public,anon,authenticated;
