
# Palm Mystic Light — Web demo (no p5)

This demo creates a "mystical light" at the center of your palm when your palm is detected by the webcam for more than 5 seconds. The implementation now uses plain JavaScript and an HTML canvas (no p5.js).

Files
- `index.html` — website entry, canvas and controls
- `app.js` — main application: MediaPipe Hands integration, palm detection persistence, and canvas rendering (glow, particles)

How it works
- Uses MediaPipe Hands (via CDN) to detect hand landmarks in the browser.
- Palm center approximated from wrist/palm landmarks (0,1,5,9,13,17). X is mirrored to match the canvas mirror.
- If the palm is continuously detected for 5 seconds, a light spawns at the palm center. Multiple lights can exist and fade after ~9s.

Run locally (recommended)

Browsers require a secure context for camera access. Serve from localhost or over HTTPS.

Using Python (PowerShell):

```powershell
# from repository root
python -m http.server 8000
# open http://localhost:8000 and allow camera access
```

Using Node (http-server):

```powershell
npm install -g http-server
http-server -p 8000
# open http://localhost:8000
```

Notes
- Allow the camera permission when prompted.
- If you see 'Camera access denied or unavailable' the page may be served via file:// or camera permissions were denied.
- For best results, put your palm near the center of the webcam view and keep it relatively steady for 5 seconds.

Privacy
- The camera stream is used only locally in your browser. No data is sent to external servers by the demo code.

Next improvements you might want
- Add UI controls (color picker, persistence time, particle intensity).
- Smooth palm coordinates over time to reduce jitter when spawning lights.
- Support multiple hands to spawn multiple simultaneous lights.

Enjoy!
