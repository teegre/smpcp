# stopafteralbum

## Description

**stopafteralbum** is a plugin for smpcp.

It stops playback when the end of an album is reached.

In `song` mode, `stopafteralbum` can be used only when in *temporary* `album` mode
(meaning a `playalbum`/`insertalbum` command was previously issued).

## Usage

`smpcp stopafteralbum`
`smpcp stopafteralbum on|off`

If no parameter is given, the current status is shown or `nothing to do` if
the command cannot be invoked in the current playback context.
