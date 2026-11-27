(function () {
  const SUPABASE_URL = 'https://kwctskgvroiypdgnmmyl.supabase.co';
  const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_7LSBSo3HOcd7wyZ-oueKww_z7_21mhc';

  window.cedrisSupabaseUrl = SUPABASE_URL;
  window.supabaseClient = null;
  window.cedrisSupabaseReady = new Promise(resolve => {
    const script = document.createElement('script');
    script.src = 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2';
    script.async = true;
    script.onload = function () {
      try {
        if (!window.supabase || typeof window.supabase.createClient !== 'function') {
          throw new Error('The Supabase JavaScript client did not initialize.');
        }

        window.supabaseClient = window.supabase.createClient(
          SUPABASE_URL,
          SUPABASE_PUBLISHABLE_KEY,
          {
            auth: {
              autoRefreshToken: true,
              detectSessionInUrl: true,
              persistSession: true
            }
          }
        );
        resolve(window.supabaseClient);
      } catch (error) {
        console.error('Unable to initialize the Supabase client:', error);
        resolve(null);
      }
    };
    script.onerror = function () {
      console.error('Unable to load Supabase JS from jsDelivr.');
      resolve(null);
    };
    document.head.appendChild(script);
  });
})();
