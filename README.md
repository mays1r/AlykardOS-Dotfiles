# AlykardOS · Nocturne

CachyOS · Niri · Quickshell | mays1r

Requires system-wide Niri, Quickshell and desktop dependencies. Run from your regular login.

```sh
git clone https://github.com/mays1r/AlykardOS-Dotfiles.git
cd AlykardOS-Dotfiles
./install.sh --create
```

Confirm with `CREATE` and set a password for the new local user. Log out and select **alykard → Niri (AlykardOS)**. Log back into your original account to return.

Existing account missing its session? Run `./install.sh --session` from your regular login.

Separate home, app data and user services. System packages and drivers are shared. No display manager replacement.

`--audit` checks prior installer logs and Niri without installing. `--resume` retries interrupted provisioning of the dedicated account. For updates, run `git pull --ff-only && ./install.sh` inside the dedicated user's clone.
