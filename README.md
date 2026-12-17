# WriteOS (work in progress)

**A tiny computer system just for writing.**

WriteOS turns an old laptop, or a little window on your current one, into a quiet place to write. It looks like a black-and-white desktop from the 1980s. Underneath it runs modern tools. It takes up megabytes, not gigabytes, and it never grows past 1 GB.

> 🚧 **Heads up:** WriteOS is still being built. Things will change and some things may break. Please keep a copy of anything important somewhere else too.

## What you get

- **A writing app** with tabs, word wrap and a big, clear font. It is [Geany](https://www.geany.org/), the closest Linux cousin of Notepad++.
- **A file browser** for your `Documents` folder.
- **A calm desktop.** Black and white, one menu bar, no pop-ups and no app store.
- **Coming later:** a light web browser just for email. It will keep web pages from using more than 2 GB of memory. See the [roadmap](docs/ROADMAP.md).

## What it looks like

![Writing in WriteOS: a plain page with black text and a thin menu bar](docs/screenshots/writing.png)

| The menu | Your files |
|---|---|
| ![The WriteOS menu: Write, My Files, Terminal, Install, Restart, Shut Down](docs/screenshots/menu.png) | ![The file browser showing the Documents folder](docs/screenshots/files.png) |

*These are real screenshots. Our automatic test starts WriteOS in a virtual machine, types a little and opens each app every time the code changes.*

## Get WriteOS

WriteOS comes as one file ending in `.iso`. Think of it as a CD inside a file.

- **For now:** open the [Actions page](../../actions/workflows/build-iso.yml), click the newest run with a green tick ✅, and download **writeos-iso** at the bottom. You need to be signed in to GitHub for this. Unzip it to get the `.iso` file.
- **Soon:** a ready download on the [Releases page](../../releases).

---

## Option 1: Try it in a window (easiest, recommended)

This runs WriteOS inside a window on your normal computer, using a free app called VirtualBox. Nothing on your computer changes. No restarting, no "dual boot" headaches.

1. **Install VirtualBox** from [virtualbox.org](https://www.virtualbox.org/wiki/Downloads). Choose "Windows hosts" or "macOS hosts".
2. Open VirtualBox and click **New**.
3. Fill it in like this:
   - **Name:** `WriteOS`
   - **ISO Image:** pick the `alpine-writeos-….iso` file you downloaded
   - **Type:** `Linux`, **Version:** `Other Linux (64-bit)`
   - Tick **Skip Unattended Installation** if you see it.
4. Click **Next**. Give it **1024 MB** of memory and **1** CPU.
5. Click **Next**. Create a virtual hard disk of **4 GB**.
6. Click **Finish**, then **Start**.

After a minute you will see the white WriteOS desktop and the writing app. 🎉

**Keep your writing after you close the window:** click anywhere on the grey desktop. Choose **Install WriteOS to this disk…** and pick `/dev/sda`. Inside VirtualBox that is the 4 GB virtual disk, not your real one. Type `ERASE`, choose a password, and wait. Then close the window. In VirtualBox go to **Settings → Storage** and remove the ISO, then press **Start** again.

![The installer listing the 4 GB virtual disk and asking which disk to use](docs/screenshots/installer.png)

## Option 2: Run it on an old computer

### 2a. Run it from a USB stick (nothing is installed)

Good for trying WriteOS on real hardware. Your old computer's disk is not touched. Anything you save is lost when you switch off, so save your writing to a **second** USB stick.

1. Get a USB stick of 2 GB or more. **It will be wiped.**
2. On your normal computer, install [balenaEtcher](https://etcher.balena.io/).
3. Open Etcher. Choose the WriteOS `.iso`, choose the USB stick, and click **Flash!**
4. Plug the stick into the old computer and switch it on. Straight away, keep tapping the **boot menu key**. It is often **F12**, **F11**, **F9** or **Esc**. The maker's logo screen usually says which one.
5. Pick the USB stick from the list. WriteOS starts.

If the computer starts Windows anyway, search the web for "boot menu key" plus your computer's brand and model.

### 2b. Make it the computer's main system

Do step 2a first. Then click the grey desktop, choose **Install WriteOS to this disk…**, and pick the computer's own disk.

> ⚠️ **This erases everything on that disk, including Windows.** Use it on a spare computer, or copy your files off first.

### 2c. Keep Windows *and* WriteOS (dual boot)

This means choosing Windows or WriteOS each time you switch on. **The installer can't do this yet.** It is high on the [roadmap](docs/ROADMAP.md). Until then, Option 1 (the window) gives you both without the risk.

---

## Using WriteOS

| To do this | Do this |
|---|---|
| Open the menu | Click the grey desktop, or press ⊞ Windows key + Space |
| Start writing | Menu → **Write**, or press ⊞ Windows key + E |
| Find your files | Menu → **My Files** |
| Switch windows | Alt + Tab |
| Turn off | Menu → **Shut Down** |

Your writing is kept in the **Documents** folder.

## For tinkerers

WriteOS is [Alpine Linux](https://alpinelinux.org/) with a small desktop: Openbox, tint2, Geany and PCManFM, plus a black-and-white theme. To build the ISO yourself (needs Docker):

```sh
docker run --rm -v "$PWD":/src -w /src alpine:3.23 sh build/build.sh
```

The ISO appears in `out/`. Here is what each part of the repo holds:

| Folder | What's in it |
|---|---|
| `build/` | The build recipe |
| `build/packages.txt` | The app list |
| `overlay/` | Everything that makes it look and feel like WriteOS |

## Licence

MIT. See [LICENSE](LICENSE). WriteOS is not connected with Apple. It only borrows the general feel of early black-and-white desktops.
