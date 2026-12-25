# Foya under systemd

`sudo foya install --domain northwind.com` does all of this for you: the `foya` user,
`/var/lib/foya`, the settings in `/etc/foya/foya.env`, the secrets, and this unit. Use these
steps only if you'd rather set it up by hand.

```sh
sudo useradd --system --home /var/lib/foya --shell /usr/sbin/nologin foya
sudo install -d -o foya -g foya -m 0750 /var/lib/foya
sudo install -d -m 0750 -g foya /etc/foya /etc/foya/secrets
openssl rand -base64 32 | sudo tee /etc/foya/secrets/kek >/dev/null
openssl rand -hex 32 | sudo tee /etc/foya/secrets/pepper >/dev/null
openssl rand -hex 32 | sudo tee /etc/foya/secrets/jwt_seed >/dev/null
sudo chgrp foya /etc/foya/secrets/* && sudo chmod 0440 /etc/foya/secrets/*
sudo install -m 0640 -g foya foya.env.example /etc/foya/foya.env   # then edit it
sudo install -m 0644 foya.service /etc/systemd/system/foya.service
sudo systemctl daemon-reload && sudo systemctl enable --now foya
journalctl -u foya     # the /setup link is here
sudo -u foya env FOYA_CONFIG_FILE=/etc/foya/foya.env foya doctor
```

Back up `/etc/foya/secrets/kek` somewhere safe: if it's lost, nothing stored can be read.
