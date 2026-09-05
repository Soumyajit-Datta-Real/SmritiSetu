Upgrade instructions and automation

Run the provided PowerShell script to attempt upgrades for both the Flutter app and the server.

Quick run (from repo root):

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\upgrade-deps.ps1
```

To also attempt a Gradle wrapper update (Android) run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\upgrade-deps.ps1 -RunGradleWrapper
```

Notes:
- This script only attempts the commands; it requires `flutter`, `dart` and `npm` to be installed and available on `PATH`.
- After running the script, test builds locally: run `flutter build apk` and run the server with `node src/index.js`.
- If you prefer manual control, see `app/pubspec.yaml` and `server/package.json` and use `flutter pub upgrade` / `npm update` directly.

Web and local database notes
- This upgrade adds a cross-platform local database abstraction using `sembast` for native and `sembast_web` for web builds. See `app/lib/core/local_db` for the implementation and usage.
- To build the Flutter app for web (so it can be served as a website):

```bash
cd app
flutter build web
# The output will be in build/web — you can serve it with any static host or the included `server`.
```

- The `server` can serve the Flutter web build by copying `app/build/web` into `server/public` (create that folder) and adding a static route in `server/src/index.js` or by deploying the `build/web` folder to any static host.

Minimal example to serve the web build (add to `server/src/index.js`):

```js
import express from 'express';
import path from 'path';
import fs from 'fs';

const app = express();
const publicPath = path.join(process.cwd(), 'public');
app.use(express.static(publicPath));

// ... API routes ...

// SPA fallback:
app.get('*', (req, res, next) => {
  if (req.path.startsWith('/api') || req.path === '/health') return next();
  const indexPath = path.join(publicPath, 'index.html');
  if (fs.existsSync(indexPath)) {
    res.sendFile(indexPath);
  } else {
    next();
  }
});

app.listen(process.env.PORT || 3000);
```

Make sure to copy `app/build/web` to `server/public` after building the web output.
You can use the helper script from the repo root to copy the build:

```powershell
.\scripts\deploy-web.ps1
```
