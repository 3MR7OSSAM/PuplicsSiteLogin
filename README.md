# Start

Signs in to your GitHub account and starts your private installer from it. For Ubuntu 24.04 or newer.

```bash
curl -fsSLO https://raw.githubusercontent.com/3MR7OSSAM/PuplicsSiteLogin/main/install.sh
less install.sh
bash install.sh
```

It looks for a **private** repository called `PrivateSiteScript` in the account that signs in. For another one:

```bash
AXIO_REPO=owner/name bash install.sh
```

Nothing secret is in this repository, and the sign-in is kept in memory only while the script runs.
