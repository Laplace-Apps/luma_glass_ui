# Public gallery hosting

The interactive Flutter web gallery lives in `example/`. It belongs to the dedicated Firebase project `luma-glass-ui-laplaceapps`; it is independent of the NoteTogether Firebase project and website.

## One-time setup

1. Create the Firebase project `luma-glass-ui-laplaceapps` under the Laplace Apps Google account. If this globally unique project ID is unavailable, update `.firebaserc` to the ID actually created.
2. Enable Firebase Hosting in that project, creating its default Hosting site.
3. In Firebase Hosting, add `luma-glass-ui.laplaceapps.com` as a custom domain. Add the exact DNS records shown by Firebase at the domain's DNS provider. Wait for verification and SSL provisioning before sharing the custom URL.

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

After the custom domain works, link it in this package's README and `homepage` before publishing to pub.dev.
