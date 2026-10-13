alter table public.tasks
add column if not exists checklist_items jsonb not null default '[]'::jsonb;
