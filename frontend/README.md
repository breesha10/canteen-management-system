# QueueBite frontend
Keep Spring Boot running at http://localhost:8080/api. Extract this whole folder and double-click Start-QueueBite.cmd (JDK 21). Open http://127.0.0.1:5173/ and use a separate private window for http://127.0.0.1:5173/#/admin/login. Register with an 8+ character password. No mock users. Close only the frontend with Ctrl+C in its window.

Cash goes into preparation after confirmation. Take cash at pickup and use Cash received & supplied once. Online uses simulated UPI, then Supplied. The development location button sends null coordinates and requires the backend dev simulation mode. Use real GPS only after configuring the canteen. Set VITE_ALLOW_DEV_LOCATION=false and rebuild to hide simulation. Avoid inventory edits during reservations because the menu reports available quantity and the server update expects physical quantity.

React source included. To rebuild with Node use npm ci and npm run build. The prebuilt dist is ignored by Git. No database scripts or backend included.
