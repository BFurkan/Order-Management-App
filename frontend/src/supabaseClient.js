import { createClient } from '@supabase/supabase-js';
import { mockSupabase } from './demo/mockSupabase';

const supabaseUrl = process.env.REACT_APP_SUPABASE_URL;
const supabaseAnonKey = process.env.REACT_APP_SUPABASE_ANON_KEY;

// REACT_APP_DEMO=true runs the app on built-in sample data, with no database.
export const isDemo = process.env.REACT_APP_DEMO === 'true';

export const supabase = isDemo ? mockSupabase : createClient(supabaseUrl, supabaseAnonKey);
