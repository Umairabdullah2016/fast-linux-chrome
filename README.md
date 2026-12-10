# Fast Graphical Linux + Chromium on Render

Deploys a lightweight Debian virtual desktop (**Xvfb + Openbox + x11vnc + noVNC + Chromium**) as a **Render Web Service** over HTTPS and WebSockets.

## Deploy on Render

1. Push `Dockerfile`, `start.sh`, and `README.md` to a GitHub repository.
2. In the Render Dashboard, click **New +** -> **Web Service** and connect your repository.
3. Keep **Language / Runtime** set to **Docker** and select the **Free** instance type (512 MB RAM / 0.1 CPU).
4. Under **Environment Variables**, add `VNC_PASSWORD` so your public `.onrender.com` URL is protected.
5. Click **Create Web Service** and open your `https://<your-service>.onrender.com` URL once live.
