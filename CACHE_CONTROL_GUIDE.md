# Cache Control Guide for 8KDVD Menu Builder

## Browser Cache Prevention

All HTML step files now include cache-control meta tags to prevent browser caching:
- `Cache-Control: no-cache, no-store, must-revalidate`
- `Pragma: no-cache`
- `Expires: 0`

## Cloudflare Cache Settings

If you're hosting this application behind Cloudflare, configure these settings:

### 1. Page Rules (Recommended)
Create page rules for your HTML files:
- **URL Pattern**: `*yourdomain.com/Step*.html`
- **Settings**:
  - Cache Level: **Bypass**
  - Browser Cache TTL: **Respect Existing Headers**

### 2. Cloudflare Dashboard Settings
1. Go to **Caching** → **Configuration**
2. Set **Browser Cache TTL** to **Respect Existing Headers**
3. For development, set **Caching Level** to **Bypass**

### 3. Cloudflare Workers (Advanced)
If using Workers, add this to your worker script:
```javascript
addEventListener('fetch', event => {
  event.respondWith(handleRequest(event.request))
})

async function handleRequest(request) {
  const response = await fetch(request)
  const newHeaders = new Headers(response.headers)
  newHeaders.set('Cache-Control', 'no-cache, no-store, must-revalidate')
  newHeaders.set('Pragma', 'no-cache')
  newHeaders.set('Expires', '0')
  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers: newHeaders
  })
}
```

### 4. .htaccess (Apache) or web.config (IIS)
If you have server access, add these headers:

**Apache (.htaccess)**:
```apache
<FilesMatch "\.(html|js|css)$">
    Header set Cache-Control "no-cache, no-store, must-revalidate"
    Header set Pragma "no-cache"
    Header set Expires "0"
</FilesMatch>
```

**IIS (web.config)**:
```xml
<system.webServer>
  <httpProtocol>
    <customHeaders>
      <add name="Cache-Control" value="no-cache, no-store, must-revalidate" />
      <add name="Pragma" value="no-cache" />
      <add name="Expires" value="0" />
    </customHeaders>
  </httpProtocol>
</system.webServer>
```

## Testing Cache Prevention

1. Open browser DevTools (F12)
2. Go to Network tab
3. Check "Disable cache" checkbox
4. Reload page
5. Verify files show `Cache-Control: no-cache` in response headers

## For Development

Always use **Hard Refresh**:
- **Chrome/Edge**: Ctrl+Shift+R (Windows) or Cmd+Shift+R (Mac)
- **Firefox**: Ctrl+F5 (Windows) or Cmd+Shift+R (Mac)
- **Safari**: Cmd+Option+R

## Note

If you're running locally (file:// protocol), browser caching may still occur. The meta tags help, but for best results:
- Use a local web server (e.g., `python -m http.server` or `npx serve`)
- Or use browser DevTools with "Disable cache" enabled during development
