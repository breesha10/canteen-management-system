// The backend is authoritative for time. When an order is created we compare the
// server's createdAt with our local clock so countdowns are not thrown off by a
// wrong laptop clock.
let offsetMs = 0;
export const syncClock = (serverIso) => {
  const t = new Date(serverIso).getTime();
  if (!Number.isNaN(t)) offsetMs = Date.now() - t;
};
export const serverNow = () => Date.now() - offsetMs;
