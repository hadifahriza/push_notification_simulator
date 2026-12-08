# Notification Types

The simulator supports four notification types. Every type shares the common
fields (title, subtitle, body, additional info, delay, sound and priority),
described in the [README](../README.md#common-fields-all-types).

## Feature support: Android vs iOS

| Feature | Android | iOS | Notes |
| --- | --- | --- | --- |
| Title and body | ✅ | ✅ | |
| Subtitle | ✅ (sub-text in header) | ✅ (subtitle line) | |
| Image on a normal notification | ✅ (large icon thumbnail) | ✅ (attachment) | Needs an https URL that can be downloaded. |
| Action buttons (1 to 3) | ✅ shown below the notification | ✅ shown on long-press or expand | iOS categories are registered at runtime. |
| `open_app` action | ✅ | ✅ | |
| `dismiss` action | ✅ | ✅ | |
| `custom` background action | ✅ | ✅ | Logged only while the app process is alive. |
| Native progress bar | ✅ | ❌ | iOS shows the percentage in the body. |
| Indeterminate progress | ✅ (animated bar) | ⚠️ text only | |
| Cancel progress from the notification | ✅ | ✅ (long-press action) | |
| Big picture | ✅ (`BigPictureStyle`) | ✅ (attachment) | |
| Inline reply | ✅ (`RemoteInput`) | ✅ (text input action) | |
| Expandable text | ✅ (`BigTextStyle`) | ✅ (long body expands) | |
| Scheduled | ✅ | ✅ | Android may be inexact without the exact alarm permission. |
| Grouped | ✅ (group plus summary) | ✅ (thread identifier) | |
| Custom payload | ✅ | ✅ | |
| Sound toggle | ✅ (per channel) | ✅ | Android `low` priority is always silent. |
| Priority | ✅ channel importance | ⚠️ interruption level | iOS `max` uses *time sensitive*, which needs a capability. Without it, iOS falls back to *active*. |

---

## 1. Normal push notification (`normal`)

A standard notification with a title, optional subtitle and a body.

| Input | Required | Notes |
| --- | --- | --- |
| title | Yes | ≤ 60 characters |
| body | Yes | ≤ 240 characters |
| subtitle | No | ≤ 80 characters |
| image_url | No | Valid https URL |

**Behavior:** the notification is shown immediately (or after the delay).
Tapping it opens the app and logs a **tapped** event, including the payload
(additional info).

**Example input**

```
type:     normal
title:    Order shipped
subtitle: Order #1042
body:     Your package is on its way and should arrive Friday.
image:    https://picsum.photos/id/1080/600/300
priority: high
```

**Expected result:** a heads-up notification titled *Order shipped*. On
Android, *Order #1042* appears in the header and the image as a thumbnail. On
iOS, *Order #1042* appears as the subtitle and the image as an attachment.
History shows `sent`, then `tapped` after you tap it.

---

## 2. Push notification with options (`with_options`)

A notification with 1 to 3 action buttons.

| Option field | Rules |
| --- | --- |
| label | Required, ≤ 20 characters |
| action_id | Required, unique, `^[a-z_]+$`, must not start with `pns_` (reserved) |
| action_type | `open_app`, `dismiss` or `custom` |

| Action type | What happens | Logged event |
| --- | --- | --- |
| `open_app` | Opens the app. | `action pressed`: *Action "Open" (open_app) pressed. App opened.* |
| `dismiss` | Closes the notification without opening the app. | `action pressed`: *… Notification dismissed.* |
| `custom` | Runs a custom handler in the background. The app does not open. | `action pressed`: *… Custom handler executed.* |

**Example input**

```
type:  with_options
title: New friend request
body:  Alex wants to connect with you.
options:
  - label: Accept   action_id: accept_request   action_type: custom
  - label: Open     action_id: open_profile     action_type: open_app
  - label: Ignore   action_id: ignore_request   action_type: dismiss
```

**Expected result:** a notification with three buttons (on iOS, long-press to
see them). Pressing **Accept** logs the custom action without opening the app.
**Open** opens the app. **Ignore** removes the notification.

---

## 3. Push notification with progress estimation (`with_progress`)

A notification whose progress bar moves from 0 to 100% over an estimated
duration.

| Input | Required | Rules |
| --- | --- | --- |
| estimated_duration_seconds | Yes | 1 to 3600 |
| progress_mode | No | `determinate` (default) or `indeterminate` |
| update_interval_ms | No | 200 to 10000, default 500 |
| completion_text | No | ≤ 120 characters, default *Completed* |

**Behavior**

- Progress is `elapsed / duration`, refreshed every `update_interval_ms`.
- At 100% the notification switches to `completion_text` and a **completed**
  entry is logged.
- Cancelling (from History or the notification's **Cancel** action) stops the
  timer, shows *Cancelled* and logs **cancelled**.
- The timer runs on the UI isolate with lightweight periodic callbacks, so the
  app stays responsive. Updates are serialized, so a late update can never
  overwrite the final state.

**Platform notes:** Android shows a native progress bar (animated when
indeterminate) as an ongoing notification. iOS has no progress bar, so the body
shows `Progress: 42%` and the notification is replaced silently on each update.

**Example input**

```
type:  with_progress
title: Uploading video
body:  holiday.mp4
estimated_duration_seconds: 20
progress_mode: determinate
update_interval_ms: 500
completion_text: Upload complete
```

**Expected result:** the bar fills over about 20 seconds (iOS shows a
percentage), then the notification reads *Upload complete*. History shows
`sent`, then `completed`.

---

## 4. Advanced push notification (`advanced`)

Select **one or more** sub-types. Extra fields appear for the selected ones.

### 4.1 `big_picture`

- **Fields:** image URL (https, required).
- **Result:** Android shows the image in `BigPictureStyle` when expanded. iOS
  shows it as an attachment thumbnail that grows when expanded.
- **Example:** `image_url = https://picsum.photos/id/1015/1200/600` shows a
  landscape image under the text.

### 4.2 `inline_reply`

- **Fields:** none.
- **Result:** a **Reply** action with a text field. The typed reply is sent
  back and logged as **replied** with the text.
- **Example:** reply "On my way" to log *Reply received: "On my way"*.

### 4.3 `expandable_text`

- **Fields:** expanded text (optional, ≤ 1000 characters. If empty, the body
  is used).
- **Result:** Android `BigTextStyle` shows the full text when expanded. On
  iOS, the long text becomes the body and expands on long-press.
- **Example:** a 600-character release note collapses to one line and
  expands fully.

### 4.4 `scheduled`

- **Fields:** date and time (must be in the future). If none is picked,
  `delay_seconds` must be above 0.
- **Result:** delivered at that time using `zonedSchedule`. The log shows
  **scheduled** immediately, then **sent** when the time passes (if the app is
  still running).
- **Example:** schedule 2 minutes ahead, lock the phone, and the notification
  appears 2 minutes later.

### 4.5 `grouped`

- **Fields:** group key (required, ≤ 40 characters), message count (2 to 5,
  default 3).
- **Result:** the simulator posts *count* notifications (`body (1/3)`,
  `body (2/3)`, …). Android stacks them under a summary notification. iOS groups
  them by thread identifier.
- **Example:** `group_key = chat_team`, count 3 gives one stacked group of
  three messages.

### 4.6 `custom_payload`

- **Fields:** JSON object (required, must be valid JSON).
- **Result:** the JSON is merged into the payload, appended to the expanded
  body, and logged in full when the notification is tapped.
- **Example:** `{"deeplink": "app://orders/1042", "campaign": "spring"}`.
  Tapping logs *Tapped. Payload: {"deeplink": …}*.

### Combining sub-types

Sub-types are applied together. For example, `big_picture` + `inline_reply` +
`grouped` posts a group of image notifications, each with a Reply action. On
Android, `big_picture` takes precedence over `expandable_text` because both use
the expanded style.

**Example input**

```
type: advanced
sub_types: [big_picture, inline_reply]
title: Photo from Sam
body:  Look at this view!
image_url: https://picsum.photos/id/1036/1200/600
```

**Expected result:** an expandable image notification with a **Reply** action.
Replying logs the text in History.
