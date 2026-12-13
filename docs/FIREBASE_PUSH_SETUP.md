# Firebase push setup

- The service account file stays outside `Server`. Both the root and server Git ignore rules exclude Firebase Admin SDK JSON keys.
- Local `.env` contains `FIREBASE_SERVICE_ACCOUNT_PATH` as an absolute path and keeps `PUSH_ENABLED=false`.
- `npm run worker` starts the notification worker. Set `PUSH_ENABLED=true` only when ready for real device notifications, then restart the worker.
- The driver app must register a native FCM token through the authenticated token endpoint and create Android channels `new_orders` and `updates`.
- `NEW_ORDER` uses high priority and a TTL no longer than 120 seconds. Other updates use normal priority. All FCM data values are strings and contain only event and entity IDs.
- The worker checks current session token ownership, retries transient Firebase errors, and clears an invalid token only if the same driver still owns that exact token and session.

Firebase Admin initialization and worker logic were tested locally with an injected sender. No live device push was sent during setup.
