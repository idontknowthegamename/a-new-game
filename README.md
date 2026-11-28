# Roblox game website

Static site (GitHub Pages) + Supabase (accounts, database, game API).

## 1. Put the site on GitHub

1. Create a new GitHub repository.
2. Upload `index.html`, `admin.html`, `style.css`, `common.js` and `config.js` to the repo root. Keep the `roblox/` folder too if you want the scripts stored with it.
3. In the repo go to **Settings > Pages**, choose **Deploy from a branch**, pick `main` and `/ (root)`, and save.
4. Your site will be live at `https://YOUR-USERNAME.github.io/YOUR-REPO/` after a minute or two.

Edit `GAME_NAME` in `config.js` to your game's name.

## 2. Tell Supabase your site address

In the Supabase dashboard go to **Authentication > URL Configuration**:

- **Site URL:** your GitHub Pages address from step 1.
- **Redirect URLs:** add the same address with `/**` on the end.

Without this, email confirmation links won't return to your site.

## 3. Make yourself the owner

1. Open your site and create an account, then confirm the email.
2. Tell Claude which email you used. It will set that account as the owner. Roles can't be changed from the website itself, which is what keeps them safe.
3. Reload the site. An "Admin panel" link will appear.

## 4. Connect the game

1. In the Roblox game's **Game Settings > Security**, turn on **Allow HTTP Requests**.
2. On the admin panel, create a key and copy it (it's shown once).
3. In Roblox Studio:
   - Put `roblox/GameApi.server.lua` in **ServerScriptService** as a Script and paste your key into `GAME_KEY`.
   - Put `roblox/LinkCommand.client.lua` in **StarterPlayer > StarterPlayerScripts** as a LocalScript.
4. Publish the game and join. The admin panel should show "Game connected" within about 30 seconds.

## How it works

- The game reports its player list every 30 seconds. A player counts as **in game** only if they were reported in the last 90 seconds, so crashed servers don't leave ghosts.
- Players link accounts by getting a code on the site and typing `/link CODE` in game chat.
- Never share your game key. If it leaks, revoke it in the admin panel and make a new one.
