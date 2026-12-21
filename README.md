# Weilliptic Receipts — Cursor Plugin for Linux

AI code provenance on [WeilChain](https://console.weilliptic.ai/dashboard). Every AI-generated code change is cryptographically receipted and persisted on-chain for audit, compliance, and knowledge reuse. This is the Linux build, for Cursor on Linux and **Cursor working in WSL**, on x86_64 and arm64; on macOS use [`cursor-receipts-plugin`](https://github.com/weilliptic-public/cursor-receipts-plugin), on Windows [`cursor-receipts-plugin-windows`](https://github.com/weilliptic-public/cursor-receipts-plugin-windows).

## Install

On the machine where Cursor runs the agent. **For a folder in WSL**, that is inside WSL: Cursor runs the hooks there, with WSL's `~/.cursor/hooks.json`, not the Windows plugin.

```bash
git clone https://github.com/weilliptic-public/cursor-receipts-plugin-linux.git ~/.weilliptic/cursor-receipts-plugin-linux
sh ~/.weilliptic/cursor-receipts-plugin-linux/install.sh
```

The installer merges the hooks into `~/.cursor/hooks.json`, for this machine's processor (`x86_64` or `aarch64`). Other hooks in that file are kept, and re-running the installer replaces only the entries it added. The previous file is kept as `hooks.json.receipts-backup`. Merging into an existing file needs `python3`; without it, the installer only writes a new file. (Cursor has no plugin marketplace; this installer and the `hooks.json` entries are the whole mechanism.)

Cursor reloads `hooks.json` on save; start a new Agent chat. Keep the cloned folder: the hooks run from it.

## Prerequisites

- Linux on x86_64 or arm64 (any distribution: the hooks are static binaries), or WSL 2 on Windows
- Cursor
- `git`; `python3` if `~/.cursor/hooks.json` already exists
- Your Weilliptic wallet, exported from the browser extension as `wallet.wc`

**Where the wallet goes:** the hooks look for `wallet.wc` in your Downloads folder (`~/Downloads`, or the one your desktop names). **In WSL** they also find it in your **Windows** Downloads folder, where the browser on Windows saves it. Cursor doesn't pass variables from `~/.bashrc` or `~/.profile` to its hooks in WSL, so to keep the wallet elsewhere, link it into Downloads: `ln -s /path/to/wallet.wc ~/Downloads/wallet.wc`.

## Update

```bash
git -C ~/.weilliptic/cursor-receipts-plugin-linux pull
```

## Remove

```bash
sh ~/.weilliptic/cursor-receipts-plugin-linux/uninstall.sh
```

This removes only these hooks from `hooks.json`. Then delete the folder.

## What It Does

Every time you use Cursor's **Agent mode** (not Ask/Chat — that's read-only and never triggers these hooks) to write or edit a file:

1. **preToolUse** — checks your token balance (blocks if exhausted)
2. **postToolUse** — builds a TraceRecord, uploads it to cloud storage, posts the receipt hash on-chain
3. **stop** — debits tokens using the real usage Cursor reports for the completed turn
4. **git commit** — consolidates all receipts under the commit hash on-chain

Hook output and errors: **View → Output**, then **Hooks** in the drop-down.

## Viewing Receipts

Open the [Weilliptic block explorer](https://console.weilliptic.ai/dashboard) or the [Codensics](https://codensics.weilliptic.ai) dashboard to view receipted changes and token usage.

## Hooks

| Event | Purpose |
|---|---|
| sessionStart | Install the git hooks (`post-commit`, `reference-transaction`) for the current project |
| beforeSubmitPrompt | Cache the prompt for later linkage |
| preToolUse | Balance gating (free-tier cap / org token balance) |
| postToolUse | Receipt creation (TraceRecord → cloud storage → on-chain) |
| stop | Collect receipts, debit tokens from the turn's real usage |
| sessionEnd | Currently a no-op |

The hooks are in `bin/x86_64/` and `bin/aarch64/`; `bin/<arch>/SHA256SUMS.txt` lists their SHA-256. Add `.weilliptic/` to your projects' `.gitignore`.

## Known limitation: model name under Auto

If Cursor's model selector is set to Auto, receipts and token debits show the name Cursor reports for Auto instead of the model that actually ran. Pin a specific model to get accurate per-model attribution and billing.

## License

Proprietary — Copyright (c) Weilliptic Inc. All rights reserved.
