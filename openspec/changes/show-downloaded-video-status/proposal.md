## Why

Students need to know which videos are saved on their device without opening each lesson or trying to download it again.

## What Changes

- Show a localized download indicator beside completed video downloads in Study lesson lists.
- Update the indicator when downloads complete or are deleted.

## Capabilities

### New Capabilities

### Modified Capabilities

- `chapter-detail` gains download indicators on video rows.
- `lms-study-chapters-list` gains download indicators on filtered video rows.

## Impact

The courses package reads existing local download state for video lesson rows.
