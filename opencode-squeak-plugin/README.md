# opencode-squeak-plugin

A TUI plugin for OpenCode 2 that tells Squeak which session an XR OpenCode terminal shows.

The OpenCode server does not know which session a TUI displays; only the TUI does. `SROpenCode`
starts its TUI with `SQUEAKXR_TERMINAL=<id>`. This plugin does nothing without that variable. With
it, the plugin writes the TUI's current route to

    ~/.local/state/opencode/squeakxr/<id>.json

```json
{"terminal":"…","pid":1234,"route":"session","sessionID":"ses_…","directory":"C:\\…","updated":1764240000000}
```

`route` is `session`, `home` or a plugin route; `sessionID` is `null` outside a session. The file is
rewritten on every change and at least every 5 s, so a file older than that belongs to a TUI that
is gone. Squeak reads it in `OpenCodeService class>>terminalState:`.

## Install

Add the directory to the global CLI config, `~/.config/opencode/cli.json`:

```json
{ "plugins": ["C:/Users/jensL/lively4/SqueakXR-Tools/opencode-squeak-plugin"] }
```

A TUI loads its plugins when it starts, so restart the OpenCode TUI in the XR terminal afterwards.
