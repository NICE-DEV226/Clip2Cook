const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

// Supabase URL from environment (no hardcoded values)
const supabaseUrl = process.env.SUPABASE_URL;
const supabaseKey = process.env.ANON_KEY;

if (!supabaseUrl) {
  throw new Error('SUPABASE_URL is required for Supabase connection');
}

if (!supabaseKey) {
  throw new Error('ANON_KEY is required for Supabase connection');
}

const supabase = createClient(supabaseUrl, supabaseKey);

module.exports = supabase;