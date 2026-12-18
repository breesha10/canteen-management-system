import { useEffect, useState } from 'react';
import { serverNow } from '../utils/clock.js';

// Re-renders every `ms` with the server-adjusted current time.
export function useNow(ms = 1000) {
  const [now, setNow] = useState(serverNow());
  useEffect(() => {
    const id = setInterval(() => setNow(serverNow()), ms);
    return () => clearInterval(id);
  }, [ms]);
  return now;
}
