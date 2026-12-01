# PC-Free on GitHub Codespaces (2 vCPU / 8 GB RAM)

This configuration is tuned for a Codespace with 2 virtual CPUs and 8 GB RAM. Windows is allocated 6 GB RAM, 2 CPU cores, and a 32 GB virtual disk. The remaining memory is reserved for Linux, Docker, and Codespaces.

## 1. Configure credentials locally

In the Codespace terminal, from the repository root:

```bash
cp .env.example .env
nano .env
```

Change `WINDOWS_USERNAME` and `WINDOWS_PASSWORD`. Use a unique password that you do not use elsewhere. The `.env` file is ignored by Git. Never paste credentials into chat, commit them, or publish them in screenshots.

## 2. Check Docker

```bash
docker info
```

If you configured Docker's data root earlier, confirm `Docker Root Dir: /tmp/docker-data`. If it still shows another path, the daemon configuration has not taken effect.

## 3. Start Windows

```bash
bash scripts/start-windows.sh
```

The script checks the local `.env`, Docker Compose, and daemon. It adds `/dev/kvm` only when the device exists. Without KVM, the container may fall back to software emulation and be extremely slow; some Codespaces hosts may not support this workload at all.

## 4. Open the desktop

In the Codespaces **Ports** panel, open port **8006**. Keep its visibility **Private**. This setup does not publish RDP port 3389.

## 5. Stop Windows

```bash
bash scripts/stop-windows.sh
```

The named Docker volume `windows-data` stores the Windows disk separately from Docker's own data-root.

## Important limits

- This is not a guaranteed supported workload on GitHub Codespaces. Nested virtualization/KVM availability depends on the host.
- A 2-vCPU/8-GB Codespace is a constrained environment; Windows performance will be limited, especially without KVM.
- Codespaces quotas, storage limits, and billing/usage policies still apply. This is not an unlimited free cloud PC.
- Do not expose port 8006 publicly. Anyone with access to an exposed desktop may control the Windows session.
- Windows activation/licensing remains the user's responsibility.
