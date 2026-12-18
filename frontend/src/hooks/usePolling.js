import { useCallback, useEffect, useRef, useState } from 'react';

// Calls `fetcher` immediately and then every `interval` ms (default 3 s).
// Never overlaps requests and always clears its timer on unmount.
export function usePolling(fetcher, { interval = 3000, enabled = true, deps = [] } = {}) {
  const [data, setData] = useState(null);
  const [error, setError] = useState(null);
  const [loading, setLoading] = useState(true);
  const fetcherRef = useRef(fetcher);
  fetcherRef.current = fetcher;
  const busy = useRef(false);
  const alive = useRef(true);

  const run = useCallback(async () => {
    if (busy.current) return;
    busy.current = true;
    try {
      const d = await fetcherRef.current();
      if (alive.current) { setData(d); setError(null); }
    } catch (e) {
      if (alive.current) setError(e);
    } finally {
      busy.current = false;
      if (alive.current) setLoading(false);
    }
  }, []);

  useEffect(() => {
    alive.current = true;
    if (!enabled) return undefined;
    run();
    const id = setInterval(run, interval);
    return () => { alive.current = false; clearInterval(id); };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [enabled, interval, run, ...deps]);

  return { data, error, loading, refresh: run, setData };
}
