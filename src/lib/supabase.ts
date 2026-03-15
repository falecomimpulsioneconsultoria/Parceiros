import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || 'https://oebbudihmgmvvndvngdx.supabase.co';
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9lYmJ1ZGlobWdtdnZuZHZuZ2R4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM1OTc0NDQsImV4cCI6MjA4OTE3MzQ0NH0.Y9rPg1VETFg-swqX81UxqXuw3_u90BiEUeIElfcYOdM';

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
