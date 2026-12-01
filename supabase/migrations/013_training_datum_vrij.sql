-- 013: trainingen mogen op elke datum in het verleden (tot en met vandaag) worden ingevuld of verplaatst
drop policy if exists "activities insert" on public.activities;
create policy "activities insert" on public.activities for insert
  with check (user_id = auth.uid() and public.is_member(group_id) and activity_date <= public.today_nl());

drop policy if exists "activities update" on public.activities;
create policy "activities update" on public.activities for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create or replace function public.guard_activity_update() returns trigger
language plpgsql set search_path = public as $$
begin
  if new.group_id <> old.group_id then
    raise exception 'Een training kan niet naar een andere groep';
  end if;
  if new.activity_date <> old.activity_date and new.activity_date > public.today_nl() then
    raise exception 'Je kunt een training niet in de toekomst zetten';
  end if;
  return new;
end; $$;
