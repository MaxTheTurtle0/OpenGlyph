# OpenGlyph landing site

Static [Astro](https://astro.build) site for <https://openglyph.ma2.dev>, deployed as a Cloudflare Worker with static assets. It lives in `site/` and does not touch the app code.

Product details come from the repository’s `README.md`, `docs/BUILDING.md` and `CHANGELOG.md`. The site and macOS app share the blue text viewfinder design. The app adds a light tile for Finder and Spotlight. Fonts and artwork are served locally.

## Run locally

Requires Node 20 or later.

```sh
cd site
npm install
npm run dev        # http://localhost:4330 (also bound on the LAN/tailnet)
npm run build      # outputs dist/
npm run preview    # serve the built dist/
```

## Deploy

`wrangler.jsonc` defines the Worker `site-openglyph`, serves `dist/` as static assets, and attaches the custom domain `openglyph.ma2.dev` (Wrangler creates that DNS record; no other records are touched).

```sh
cd site
export CLOUDFLARE_API_TOKEN=...   # or: source ~/.config/cloudflare/agents.env
export CLOUDFLARE_ACCOUNT_ID=...
npm run deploy                    # astro build && wrangler deploy
curl -I https://openglyph.ma2.dev # expect HTTP 200
```

## Structure

- `src/pages/index.astro` – the landing page
- `src/pages/404.astro` – not-found page (served via `not_found_handling`)
- `src/styles/global.css` – shared layout and light and dark themes
- `src/components/Ticket.astro` – interactive sample ticket on a simulated Mac desktop
- `src/components/Capture.astro` – selection overlay, keyboard shortcut and clipboard feedback
- `public/viewfinder.svg` – site mark and favicon, also exported as a 512 px PNG for share previews and touch icons
- `public/menu.png` – copy of `docs/images/menu.png`
- `public/alps.webp` – generated illustration for the desktop wallpaper

## Check the capture demo

Click a ticket field to copy its value. To capture a region, press ⌘⇧2 (Ctrl+Shift+2 elsewhere) or click “Try it here”, then drag across text. Escape, right-click, and Cancel dismiss the overlay. The demo reads text already on the page. It needs no screen access and performs no OCR.
