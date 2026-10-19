# Order Management System

A modern order management application built with React and Material-UI.

## 🛠️ Tech Stack

- **Frontend**: React 18, Material-UI, React Router
- **Data and sign-in**: Supabase (Postgres, Auth, Storage), with row level security
- **Backend**: Node.js and Express (a small API; the data now lives in Supabase)
- **UI Framework**: Material-UI (@mui/material)
- **Styling**: Material-UI components with sx props

## 📦 Installation

```bash
# Install all dependencies
npm run install-all

# Or install individually
npm install --prefix backend
npm install --prefix frontend
```

## 🚀 Running the Application

```bash
# Start both frontend and backend
npm start

# Or start individually
npm run start --prefix frontend
npm run start --prefix backend
```

## 📱 Features

- **Product Management**: Add, view, and categorize products
- **Order Processing**: Create and manage orders
- **Comment System**: Add/edit comments for orders
- **Column Selection**: Toggle visibility of table columns
- **Responsive Design**: Works on desktop and mobile
- **Modern UI**: Clean, professional Material-UI interface

## 🔧 Development

### Port Configuration
- **Backend Server**: Port **3007**
- **Frontend Development Server**: Port **3008**

### API Endpoints
All API calls use the backend server at `http://localhost:3007`

## 📊 Database Setup

The app uses a Supabase project for its data and sign-in.

1. Create the tables and dashboard functions with the `.sql` files in the repo root
   (Supabase > SQL Editor). `insert_products.sql` adds sample products.
2. Copy `frontend/env.example` to `frontend/.env` and fill in your project URL and anon key.
   `.env` files are ignored by git and should never be committed.

### Demo database and real use

The demo runs on a test database with sample data only, kept open so anyone trying the app can
add and change records.

To use the app with real company data, lock the database down first. The front end uses the
public anon key, so row level security is what keeps data private:

1. Run `enable_row_level_security.sql`, so only signed-in users can read or change data.
2. In Supabase > Authentication, turn off public sign-ups and add staff accounts yourself.

More detail is in [docs/SUPABASE_SETUP.md](docs/SUPABASE_SETUP.md).

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License. 