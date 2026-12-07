# Put a working demo online (Supabase + Cloudflare Pages + Cloudflare Access)

This puts the real app online with a real database, behind a login only approved people can pass.
Everything is free for a small team. It takes about 45 minutes.

```
Browser ──► Cloudflare Access (email code) ──► Cloudflare Pages (the React app) ──► Supabase (database + sign-in)
```

Use **made-up data only** (`supabase/demo_seed.sql`). Never put real company or client data in this demo project.

---

## 1. Create the database (Supabase, ~15 min)

1. Go to [supabase.com](https://supabase.com) > **New project**. Name it `oma-demo`, pick the **Canada (Central)** region and save the database password in your password manager.
2. When it's ready, open **SQL Editor > New query**, paste all of `supabase/demo_setup.sql` and click **Run**.
   The result at the bottom should list 4 tables, each with `rls_on = true` and `4` policies.
3. New query again, paste `supabase/demo_seed.sql`, click **Run**. It should show 8 products, 10 order lines, 12 received and 6 deployed.
4. **Turn off public sign-ups:** **Authentication > Sign In / Providers** > turn off **Allow new users to sign up**. Otherwise anyone could make an account.
5. **Add the demo logins:** **Authentication > Users > Add user > Create new user**. Tick **Auto Confirm User**. Make one for yourself and one shared demo login, for example `demo@yourdomain.ca` with a strong password.
6. Copy two values from **Project Settings > API** (or **Connect**):
   - **Project URL** (`https://xxxx.supabase.co`)
   - **anon public** key. Never copy the `service_role` key anywhere.

## 2. Put the app online (Cloudflare Pages, ~15 min)

1. Cloudflare dashboard > **Workers & Pages > Create > Pages > Connect to Git**, pick `order-management-app`.
2. Build settings:

   | Setting | Value |
   |---|---|
   | Framework preset | Create React App |
   | Build command | `npm run build` |
   | Build output directory | `build` |
   | Root directory | `frontend` |

3. **Environment variables** (Production):

   | Name | Value |
   |---|---|
   | `REACT_APP_SUPABASE_URL` | your Project URL |
   | `REACT_APP_SUPABASE_ANON_KEY` | your anon public key |
   | `NODE_VERSION` | `18` |

   Do **not** set `REACT_APP_DEMO`: that switches the app back to built-in sample data with no database.
4. **Save and Deploy.** After 2–3 minutes you get an address like `oma-demo.pages.dev`. Open it and sign in with the demo login to check it works.
5. In Supabase, **Authentication > URL Configuration**, set **Site URL** to that address.

Every push to `main` rebuilds the site automatically.

## 3. Put a login gate in front (Cloudflare Access, ~10 min)

The app already needs a Supabase login, and the database refuses signed-out visitors. Access adds a second gate, so strangers can't even load the page.

1. Cloudflare dashboard > **Zero Trust** (pick the free plan if asked) > **Access > Applications > Add an application > Self-hosted**.
2. Name: `Order Management demo`. Domain: your `xxxx.pages.dev` address. Add a second entry for `*.xxxx.pages.dev` so preview builds are covered too.
3. Policy: **Allow**, rule **Emails**, and list the people who may open it (yours plus your coworkers').
   Login method: **One-time PIN**. They type their email and get a code; no account needed.
4. Save, then open the address in a private window: you should see the Cloudflare email-code page first.

## 4. Before the demo

- **The day before:** open the app and sign in. Free Supabase projects pause after 7 days without use; if it says paused, click **Restore** in the Supabase dashboard (takes a few minutes).
- **Reset the data:** run `supabase/demo_seed.sql` again to put the sample data back the way it started.
- **Backup on your laptop** in case the Wi-Fi fails: in `frontend`, create `.env` from `env.example` with the same URL and anon key, then run `npm install` and `npm start` (it opens on port 3008). With no internet at all, `set REACT_APP_DEMO=true&& npm start` runs on built-in sample data.

## A suggested demo flow (about 10 minutes)

1. **Products:** pick a few items, set quantities, submit an order.
2. **Order Details:** confirm items as they arrive by typing or scanning serial numbers.
3. **Inventory:** what's in stock per product; deploy accessories straight from stock.
4. **Scan:** look up any item by serial number and deploy it to a person and location.
5. **Deployed / All Orders:** the full history of every item, searchable. Confirmed items can be exported to CSV.

## If the company wants to use it for real

Agree on ownership and hosting with your manager first. Then move it to a company-owned Supabase project (paid plan, no pausing, backups) or company hosting, add staff through Microsoft sign-in, and only then add real data.
