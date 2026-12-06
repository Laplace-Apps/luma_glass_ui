# Public gallery hosting

The interactive Flutter web gallery lives in `example/`. It belongs to the dedicated Firebase project `luma-glass-ui-laplaceapps`; it is independent of the NoteTogether Firebase project and website.

## One-time setup

The project `luma-glass-ui-laplaceapps` and its default Hosting site are live at <https://luma-glass-ui-laplaceapps.web.app/>.

The custom domain `luma-glass-ui.laplaceapps.com` has been added in Firebase. Cloudflare has a DNS-only CNAME named `luma-glass-ui` pointing to `luma-glass-ui-laplaceapps.web.app`. Wait for Firebase DNS verification and SSL provisioning before sharing the custom URL.

## Build and deploy

From the repository root in PowerShell:

```powershell
Push-Location example
try {
  C:\flutter_3.47.9\bin\flutter.bat pub get
  C:\flutter_3.47.9\bin\flutter.bat build web --release
} finally {
  Pop-Location
}
firebase deploy --project luma-glass-ui-laplaceapps --only hosting
```

The build is static and needs no Firebase client SDK credentials. The package's `example/` source is included on pub.dev, but pub.dev does not host the running gallery.

After the custom domain works, switch this package's README and `homepage` from the live `web.app` URL to the custom URL before publishing to pub.dev.
