# Order Management App

A web app for IT teams that order equipment for offices and job sites. It follows every item from the purchase order, to the serial number recorded when it arrives, to the desk or site where it's deployed, so nothing gets lost between the order and the user.

![Home page with order, confirmed and deployed counts](docs/screenshots/home.png)

## How it works

1. **Order.** Pick products from the catalogue, add them to a cart and submit one order with a PO number and comment.
2. **Receive.** When the delivery arrives, confirm each item against its order and record its serial number.
3. **Deploy.** Scan or type a serial number, then record who received it and where it went.
4. **Track.** The inventory page shows what's ordered, in stock and deployed for each product, and the All Orders page shows the full history.

## Screenshots

| Products and cart | Receiving an order |
|---|---|
| ![Product list with categories, prices and add-to-cart](docs/screenshots/products.png) | ![Orders waiting to be received, grouped by PO number](docs/screenshots/order-details.png) |

| Inventory summary | Deployed items |
|---|---|
| ![Ordered, in-stock and deployed counts per product](docs/screenshots/inventory.png) | ![Deployed items with serial number, location and date](docs/screenshots/deployed.png) |

![All orders with remaining, confirmed and deployed counts per PO](docs/screenshots/all-orders.png)

*Screenshots use the built-in sample data. All names, orders and serial numbers are made up.*

## Features

- Order, receive and deploy workflow with serial number tracking
- Barcode scanner support on the Scan page (a scanner types the serial number for you)
- Search, date filters, selectable table columns and CSV export
- Order and item comments
- Inventory summary and dashboard counts
- Sign-in with Supabase Auth, and row level security on the data

## Tech stack

- **Front end:** React 18, Material UI, React Router
- **Data and sign-in:** Supabase (Postgres, Auth, Storage), with database functions for the summary pages
- **Back end:** a small Node.js and Express API
- **Tooling:** Docker Compose, GitHub Actions build on every push to `main`

## Try it without a database (demo mode)

Demo mode runs the whole app on built-in sample data. No Supabase project, no sign-in and nothing to set up. Changes you make stay in the browser until you reload.

```bash
cd frontend
npm install

# Windows (Command Prompt)
set REACT_APP_DEMO=true&& npm start

# macOS / Linux
REACT_APP_DEMO=true npx react-scripts start
```

The sample data lives in `frontend/src/demo/sampleData.js`. To publish a demo as a static site (for example on Cloudflare Pages), set `REACT_APP_DEMO=true` as a build variable and run `npm run build` in `frontend`.

## Run it with Supabase

```bash
# Install everything
npm run install-all

# Start the front end (port 3008) and back end (port 3007)
npm start
```

1. In a new Supabase project, run `supabase/demo_setup.sql` (tables, dashboard functions, row level security and the picture bucket), then `supabase/demo_seed.sql` for made-up sample data (Supabase > SQL Editor). The older `.sql` files in the repo root are kept for reference.
2. Copy `frontend/env.example` to `frontend/.env` and fill in your project URL and anon key. `.env` files are ignored by git and should never be committed.

**Before using real company data**, lock the database down. The front end uses the public anon key, so row level security is what keeps data private:

1. Run `enable_row_level_security.sql`, so only signed-in users can read or change data.
2. In Supabase > Authentication, turn off public sign-ups and add staff accounts yourself.

More detail is in [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md).

To put a working copy online behind a login (Cloudflare Pages + Cloudflare Access), follow [docs/DEMO_DEPLOY.md](docs/DEMO_DEPLOY.md).

## Documentation

- [User manual](docs/USER_MANUAL.md)
- [Quick start guide](docs/QUICK_START_GUIDE.md)
- [Technical manual](docs/TECHNICAL_MANUAL.md)
- [Database diagram](docs/DATABASE_DIAGRAM.md)
- [API reference](docs/API_REFERENCE.md)
- [Deployment guide](docs/DEPLOYMENT_GUIDE.md)

## License

MIT
