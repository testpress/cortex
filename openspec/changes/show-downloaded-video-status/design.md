## Context

Study renders video lessons in chapter rows and filtered lesson rows. The video player already observes local download records keyed by the video asset UUID.

## Goals / Non-Goals

- Show the same download status in both row layouts. Existing playback and download controls are outside the scope.

## Decisions

- Share a status widget that observes the existing per-asset download stream. This gives visible rows live updates and uses the same identifier as the player.
- Place the existing localized “Downloaded” label and a download icon below the lesson metadata. The label is readable by assistive technology and can wrap on narrow screens.

## Risks / Trade-offs

- Lessons without an asset UUID cannot be matched to a download. Omit the status until an asset UUID is available.
