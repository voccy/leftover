LEFTOVER V4
Fresh database: run setup.sql then upgrade.sql in Supabase SQL Editor.
Existing V2/V3 database: run upgrade.sql only, once.
Register your own account, confirm email, then use SQL Editor to grant admin:
insert into public.admins(id) select id from auth.users where email = 'YOUR_EMAIL' on conflict do nothing;
Never grant admin to untrusted accounts. Admin tab appears after refresh.
Review vendor applications manually; contact and address are public business details after approval. Do not collect identity documents here. Review food safety and business legitimacy independently.
Deploy index.html only to Cloudflare Pages. Configure Supabase Authentication URL Configuration with the deployed HTTPS site URL and allowed redirect URL. Email confirmation uses Supabase Auth. No real payments; pay at pickup. No live backend testing performed.
