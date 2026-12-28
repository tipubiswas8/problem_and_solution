# SSH Setup Guide — openssh-client, openssh-server & gitlab-runner

## 1. Package Roles

| Package | Purpose | Key Command | Direction |
|---|---|---|---|
| `openssh-client` | Connect **out** to other machines | `ssh`, `scp`, `ssh-keygen`, `ssh-keyscan` | Outbound |
| `openssh-server` | Accept **incoming** connections | `sshd` daemon (port 22) | Inbound |

Both can be installed on the same machine with no conflict — they serve opposite directions.

```bash
sudo apt update
sudo apt install openssh-client openssh-server -y
sudo systemctl enable --now ssh
```

---

## 2. SSH Components — Who Creates What

| Component | Created By | Lives On | Role |
|---|---|---|---|
| **Private key** | `ssh-keygen` | Client machine (never shared) | Proves client identity |
| **Public key** | `ssh-keygen` (paired with private) | Copied to target server | Matched against `authorized_keys` |
| **authorized_keys** | Manually / `ssh-copy-id` | Server side, per user | Whitelist of allowed public keys |
| **known_hosts** | `ssh-keyscan` or first-connect prompt | Client side | Verifies server identity (anti-MITM) |

**Rule of thumb:** Private key, public key, and `known_hosts` are **client-side**. `authorized_keys` is **server-side**.

---

## 3. Auto-Created vs Manual Paths

| Path | Auto-created on install? | Created by |
|---|---|---|
| `/etc/ssh/ssh_host_*` | ✅ Yes | `openssh-server` (server's own host identity) |
| `/etc/ssh/sshd_config` | ✅ Yes | `openssh-server` |
| `~/.ssh/` (any user) | ❌ No | You, manually, or `ssh-keygen`/`ssh-copy-id` |
| `~/.ssh/authorized_keys` | ❌ No | You, manually, or `ssh-copy-id` |

> Installing `openssh-server` only generates the **server's own host keys** — it does *not* create `~/.ssh` for any user account.

---

## 4. Key Principle: `authorized_keys` Belongs to the Direction of Connection

`authorized_keys` is tied to **whichever user is being logged into**, not to whoever holds the private key.

```
[gitlab-runner machine]  ── client ──►  [target machine]
  private key  ✅ here                     authorized_keys ✅ here
  known_hosts  ✅ here                      (under the login user, e.g. deployuser)
  public key   (generated here, placed on target)
```

- If `gitlab-runner` only **initiates** SSH connections (e.g. to deploy), it does **not** need its own `authorized_keys`.
- `authorized_keys` is only needed on `gitlab-runner`'s own account if something else needs to SSH **into** it.
- This holds even when deploying to the **same physical machine** under a different Linux user — client/server roles apply per connection, not per machine.

---

## 5. Setup Steps

### On the client (gitlab-runner machine)
```bash
# Generate key pair
sudo -u gitlab-runner ssh-keygen -t ed25519 -f /home/gitlab-runner/.ssh/id_ed25519 -N ""

# Trust the target server's host key
sudo -u gitlab-runner ssh-keyscan -H target-server.com >> /home/gitlab-runner/.ssh/known_hosts
```

### On the target/server (whichever user gitlab-runner logs in as)
```bash
sudo -u deployuser mkdir -p /home/deployuser/.ssh
sudo -u deployuser touch /home/deployuser/.ssh/authorized_keys
sudo chmod 700 /home/deployuser/.ssh
sudo chmod 600 /home/deployuser/.ssh/authorized_keys

# Paste gitlab-runner's public key into authorized_keys
```

Or in one step from the client side:
```bash
ssh-copy-id -i /home/gitlab-runner/.ssh/id_ed25519.pub deployuser@target-server
```

### Permissions checklist (sshd silently rejects if wrong)
- `.ssh` directory → `700`
- `authorized_keys` → `600`
- Home directory must not be group/world-writable

---

## 6. GitLab CI Snippet

```yaml
before_script:
  - mkdir -p ~/.ssh
  - echo "$SSH_PRIVATE_KEY" | tr -d '\r' > ~/.ssh/id_ed25519
  - chmod 600 ~/.ssh/id_ed25519
  - ssh-keyscan -H target-server.com >> ~/.ssh/known_hosts
```

- `SSH_PRIVATE_KEY` is stored as a masked/protected CI/CD variable.
- `ssh-keyscan` avoids the interactive host-verification prompt that would hang a pipeline.

---

## 7. Quick Checks

```bash
# Is openssh-client / openssh-server installed?
dpkg -l | grep openssh

# Is the SSH service running?
sudo systemctl status ssh

# Is port 22 listening?
sudo ss -tuln | grep :22
```
