# aircargo

Send files between your computers and phones from a departures-board terminal app.
End-to-end encrypted. No accounts, no cloud: computers on the same Wi-Fi find each other, and phones join by scanning a QR code.

![aircargo demo: two stations chat and send a file](demo/demo.gif)

## Quick start

Run this on every computer on the same network:

```sh
uvx --from git+https://github.com/mateuszoleksy/aircargo aircargo
```

Enter the same **shared secret** on each one. Your hostname becomes your callsign.

| Do | How |
|---|---|
| Chat | type and press Enter |
| Send files | click **📎**, drag files onto the terminal, or `/send ~/Photos/*.jpg` |
| Add a phone | **F2**, scan the QR code, then tap **📎** to send or tap an arrival to save |
| Open a received file | Enter on its row · **F5** opens the downloads folder |
| Change colours | **F4** (amber / green / blue / white) or **Ctrl+P** → *theme* |
| Quit | **F10** or **Ctrl+Q** |

Received files land in `~/Downloads/aircargo/<sender>/`.

## Options

| Option | Meaning |
|---|---|
| `--peer HOST[:PORT]` | connect to a station directly when the network blocks discovery |
| `--relay ws://HOST:8765` | go through a relay instead of the LAN (e.g. over the internet) |
| `aircargo relay --port 8765` | run a relay |
| `--name` · `--downloads` · `--port` · `--theme` · `--no-splash` | callsign · arrivals folder · listen port · colours · skip the take-off screen |

`AIRCARGO_SECRET`, `AIRCARGO_RELAY`, `AIRCARGO_DOWNLOADS` and `AIRCARGO_THEME` work as environment variables.

### Docker

```sh
# relay: headless, runs on any server
docker run -d -p 8765:8765 ghcr.io/mateuszoleksy/aircargo relay

# station: Linux only (needs host networking for discovery and phones)
docker run -it --network host -v ~/Downloads/aircargo:/downloads ghcr.io/mateuszoleksy/aircargo
```

## How it works

- **Discovery:** stations broadcast encrypted UDP beacons on the LAN. Whoever hears one connects over WebSocket, and both sides prove they know the secret before anything flows.
- **Phones:** a phone joins as a guest of the station whose QR code it scanned. The key travels in the URL fragment, which browsers never send over the network.
- **Relay (optional):** stations connect to a relay instead of each other. It only forwards ciphertext.
- **Files:** sent to everyone in the room in 64 KB chunks, then checked with SHA-256 on arrival. A file that doesn't match is discarded.

```mermaid
flowchart LR
    S["shared secret"] --> D["PBKDF2-SHA256"]
    D --> K["AES-256-GCM key"]
    D --> R["room id"]
    K --> Q["phone QR code"]
```

## Security

The encryption covers file contents, file names, chat and callsigns. Every frame is authenticated, and only someone who knows the secret can join.

Limits:
- **Weak secrets can be guessed offline.** Use 4 or more random words.
- **Everyone in the room is trusted.** Files are saved automatically and callsigns can be spoofed.
- **There is no forward secrecy.** If the secret leaks, recorded traffic can be decrypted.
- **The phone page is served over plain HTTP,** so someone on the same Wi-Fi could tamper with it.
- **Metadata is visible.** IP addresses, timing and file sizes are not hidden.

It hasn't been audited. It's fine for your own devices on your own network, but don't rely on it against a determined attacker.

## Development

The code lives in `src/aircargo/`: `app.py` is the TUI, `session.py` the protocol, `crypto.py` the key and frame handling, `discovery.py` the beacons, `relay.py` the relay, and `web/` the phone page.

To re-record the demo, install [vhs](https://github.com/charmbracelet/vhs) and tmux, run `uv sync`, then `vhs demo/demo.tape`.
