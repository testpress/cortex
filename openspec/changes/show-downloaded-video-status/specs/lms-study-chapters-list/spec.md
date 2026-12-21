## ADDED Requirements

### Requirement: Downloaded Video Indicator

The filtered lesson list SHALL display a localized download indicator on videos with a completed download on the current device.

#### Scenario: A video is already downloaded
- **WHEN** a student views the filtered lesson list containing a previously downloaded video
- **THEN** its row displays the download indicator

#### Scenario: Download state changes
- **WHEN** a video download completes while its row is visible
- **THEN** its row displays the download indicator without a refresh
- **AND** the indicator disappears if the download is deleted

#### Scenario: No completed download
- **WHEN** a lesson is not a video or its video download is missing, incomplete, paused, or failed
- **THEN** its row does not display the download indicator
