-- Allow Eva and Marzena in the tracker
alter table public.ticks
  drop constraint ticks_person_check,
  add  constraint ticks_person_check
       check (person in ('aleksandr','eva','jadvyga','marzena','tadeusz','viktor')),
  drop constraint ticks_updated_by_check,
  add  constraint ticks_updated_by_check
       check (updated_by in ('aleksandr','eva','jadvyga','marzena','tadeusz','viktor'));
