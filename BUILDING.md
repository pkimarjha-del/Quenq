# Quenq webOS TV wrapper

This project is a small webOS web app that opens `https://quenq.com/` in a full-screen frame. The site's response policy may prohibit framing; if so, use **Open Quenq directly** from the app controls. The wrapper does not bypass X-Frame-Options or other browser security policy.

## Build

Install the LG webOS TV CLI (`ares-package`), then run:

```sh
./build.sh
```

The app-only package is written to `dist/com.custom.quenq_1.0.0_all.ipk` and checked to be smaller than 2 MiB.

## Device storage and permissions

The wrapper requests persistent storage for its own origin and displays the browser's estimate for that origin. It cannot grant persistence to `quenq.com` from a different origin or call `persist()` inside the cross-origin frame. In direct mode, Quenq itself must request persistence from its own page; the wrapper has no supported mechanism to make that request on the site's behalf. Browser support and user-agent policy decide whether a request is granted.

`supportMouse` and `supportGamepad` declare pointer/gamepad input support. The on-screen keyboard-navigation toggle adds or removes the embedded page from the wrapper's Tab order and focuses it when the panel closes; webOS may show its keyboard when a supported editable field receives focus. It does not emulate a cursor or force the system keyboard to appear.

The app requests the webOS `all` service permission group through `requiredPermissions`. This is a broad Luna-service privilege request and may be restricted by the TV's WebAppManager. It is not a storage quota grant and is not required for normal iframe loading. Chromium-style `storage` and `unlimitedStorage` permission names are not webOS appinfo permission grants; storage remains governed by the webOS browser and origin-level Storage API. App metadata cannot grant root filesystem access. The app also cannot prevent the TV's system screensaver unless the specific webOS version provides a supported mechanism.

The root-only `setup_mega_cache.sh` migrates `/var/palm/data/com.custom.quenq` to `/tmp/mega_storage/tv_cache/quenq` and leaves the original directory as a timestamped backup. Close the app first and run the script only after verifying that `/tmp/mega_storage` is the actual writable MEGA mount; `/tmp` is ordinarily volatile. The script does not modify the installed application directory under `/media/cryptofs/apps`.
