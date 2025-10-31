// Use browser-friendly ESM build from CDN so pages can run without a bundler.

import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js/+esm';

// Try Vite-style env first (import.meta.env), then window globals, then meta tags (for static pages).
let supabaseUrl;
let supabaseAnonKey;

try {
	// If running under a bundler that exposes import.meta.env (Vite), this will work.
	supabaseUrl = import.meta.env?.VITE_SUPABASE_URL;
	supabaseAnonKey = import.meta.env?.VITE_SUPABASE_ANON_KEY;
} catch (err) {
	// import.meta may throw in some parsers/environments when accessed dynamically — ignore.
	supabaseUrl = undefined;
	supabaseAnonKey = undefined;
}

// Fallbacks for static pages
supabaseUrl = supabaseUrl || window.SUPABASE_URL || document.querySelector('meta[name="supabase-url"]')?.content;
supabaseAnonKey = supabaseAnonKey || window.SUPABASE_ANON_KEY || document.querySelector('meta[name="supabase-anon-key"]')?.content;

if (!supabaseUrl || !supabaseAnonKey) {
	console.error('Supabase URL or ANON KEY not found. Set them via VITE env, window.SUPABASE_URL / window.SUPABASE_ANON_KEY, or meta tags in the HTML (name="supabase-url" and name="supabase-anon-key").');
}

// Basic validation: URL must be http(s) and anon key should be non-empty and not the placeholder text.
const looksLikeUrl = typeof supabaseUrl === 'string' && /^(https?:)\/\//i.test(supabaseUrl);
const looksLikeKey = typeof supabaseAnonKey === 'string' && supabaseAnonKey.length > 10 && !supabaseAnonKey.includes('YOUR_');

function makeUnconfiguredProxy(message) {
	// Return an object that throws a helpful error when any property is accessed or called.
	return new Proxy(function () {}, {
		get() {
			throw new Error(message);
		},
		apply() {
			throw new Error(message);
		}
	});
}

// We'll assign into this variable and export it at the end (ES module export must be top-level).
let _supabase = null;

if (!looksLikeUrl || !looksLikeKey) {
	const msg = `Supabase not configured correctly. supabaseUrl=${supabaseUrl} supabaseAnonKey=${supabaseAnonKey ? '[REDACTED]' : 'MISSING'}.\n` +
		'Set a valid URL (https://<project>.supabase.co) and a real anon key via import.meta.env, window globals, or meta tags. See project README or Supabase dashboard.';

	console.error(msg);
	// Provide a proxy so using `supabase` later throws a helpful error.
	_supabase = makeUnconfiguredProxy(msg);
} else {
	try {
		_supabase = createClient(supabaseUrl, supabaseAnonKey);
	} catch (err) {
		console.error('Failed to create Supabase client:', err);
		const msg = 'Failed to create Supabase client. ' + (err && err.message ? err.message : String(err));
		_supabase = makeUnconfiguredProxy(msg);
	}
}

export const supabase = _supabase;
