# Binary debug capture font

The debug log (`/dbm debug`, then `/dbm dlog`) uses its usual human-readable font
by default. **Binary capture font** switches only the capture panel; clicking
**Human-readable font** restores it. The choice is saved in `DebugLogBinaryFont`.
It does not change logging, callbacks, event registrations, or stored text.
On first enable, DBM registers the file through a native `Font` object before
applying it to the capture FontStrings. This load sequence was confirmed on
Forever/macOS, and one Windows user confirmed that the updated separate-pool
toggle works in game. This is not broad compatibility validation and does not
read any displayed text. The object is reused on later toggles and scale
changes. FontStrings receive the registered object's `GetFont()` configuration
rather than resubmitting the original path. `GetFont()` reads only font
configuration, never the debug log's displayed text.

Both font modes preserve the panel's size. Binary mode adds a binary page header.
Switching back explicitly restores the human font's file, size, and flags as
well as its Font object; this reads only font configuration, not displayed text.
Capture the **entire panel**, including the header and both ends of every line.
Keep screenshots at their original resolution, preferably PNG. The usual page
buttons still advance by fully visible rows, with a bottom safety row.

The viewer groups encounter pulls by boss and places events between pulls in
separate General segments. Completed pull labels include the time between
encounter start and end in `m:ss` format (for example, `3:31`). The storage menu retains up to 10 segments
across all categories by default; 5, 20, and unlimited are also available.
The oldest eligible entries are removed first, while the current segment and
an ongoing capture are protected. Individual segments have no line limit.
Turning debug mode off clears the retained logs. **Clear All** clears every
entry, while **Clear Pull** or **Clear Segment** clears the selected entry.
An active pull or writable General segment remains available for new lines.

While debug mode is enabled, all supported debug events are recorded regardless
of `DebugLevel`. The **Log filter** menu uses the separate `LogFilterLevel`
setting (default 1): level 1 shows the basic log, level 2 also shows unit flags
and boss spellcast channels, and level 3 also shows target channels, cast
start/stop/succeeded, and verbose timeline diagnostics. Changing the filter reveals or hides retained
rows without inspecting their text or discarding them. Manual and automatic
screenshots use the selected filter; opening the filter menu interrupts capture.
`DebugLevel` retains its existing chat/callback verbosity and non-viewer behavior.

The debug viewer's **Automatic screenshots** checkbox is off by default. When
enabled, DBM captures the completed encounter after `ENCOUNTER_END`. The
**Capture** button also captures the selected pull or segment manually. Capture
opens the viewer and plays a message before waiting four seconds for automatic
capture or two seconds for manual capture so you can move your cursor.
It raises the viewer for each page and waits for screenshot
confirmation before advancing. Automatic capture then closes the viewer;
manual capture leaves it open. Pages advance by fully visible rows without
overlap. This works with either font. DBM temporarily sets `screenshotFormat` to
lossless PNG and `screenshotQuality` to 10, then restores the previous values
on completion, interruption, failure, or logout. Quality affects JPEG, not PNG;
if the client cannot set it, DBM reports the issue and continues PNG capture.
DBM does not overwrite changes made by another party during capture. If PNG
cannot be selected, capture stops. The client must be checked in game to
confirm the actual saved format.

A new encounter or manual viewer interaction interrupts an in-progress capture.
Screenshot failure or timeout leaves the captured log open for manual review;
closing the viewer does not clear retained logs. Screenshots include
the surrounding game UI and may contain player names. Check the captures before
sharing them. Screenshot completion events do not identify their originating
request, so avoid taking other screenshots while automatic capture is running.
Actual image completeness and timing still require in-game verification.

## Encoding (v1)

`DBMBinary.ttf` is an original geometric TrueType font. No source font or copied
letter outlines are used. It is distributed under the project's license.
The font explicitly declares its Windows Latin code page, regular style, and
unrestricted embedding metadata. Client acceptance must still be verified;
successful FreeType/CoreText loading alone does not establish WoW compatibility.

Each printable ASCII character (32 through 126, including space) has:

- Seven data bits, preserving case, digits, and punctuation.
- Four Hamming check bits and an overall parity bit (12 cells total).
- A solid vertical locator bar, separate from the data cells.

In cell units, the locator occupies `x=0..1, y=0..7`. Data cells are at columns
`x=2,4,6` and rows `y=6,4,2,0` (top to bottom). The character advance is 8;
the em size is 12. Data positions in the Hamming word are 3,5,6,7,9,10,11,
least-significant ASCII bit first. Check positions are 1,2,4,8; position 12
provides even overall parity. Cells are solid or empty, not text shapes.

Every rendered row has public `~DBM1~` / `~END~` framing. A separate public header
contains `#DBMP1:<visible-row-count>`, with the same framing. The decoder verifies
the framing, parity, three threshold results, and page row count. It rejects
errors rather than guessing or silently running English OCR on a detected
damaged binary page. Parity is not a cryptographic checksum and cannot detect
every possible multi-cell corruption.

Lua does not encode, split, inspect, or calculate checksums over secret text:
the native font renderer maps characters to glyphs. Existing native color markup
remains in effect. Non-ASCII names, embedded textures, and other non-font content
are **not supported** by this version; use ordinary text captures for these.

## Decoder and verification

The workspace's `Agent Tools/ocr_logs.py` supports ordinary text, binary, and
mixed screenshot folders. For a known binary folder use
`--capture-format binary`; unlike auto detection, this also rejects pages with
no recognizable binary glyphs. `--capture-format text` explicitly retains the
original English/Tesseract path. Existing reviewed caches are still preserved.

Raster tests cover all printable ASCII at 12/24/36/48 pixel font sizes, native
debug colors, PNG/JPEG, corruption, clipping, page counts, and mixed English OCR.
Row detection tolerates a one-pixel locator-edge difference across colored spans
while retaining shared data-cell geometry and all three threshold/parity checks.
One Forever/macOS capture with white framing and cyan text has passed these
checks; this is not broad in-game capture validation.
Fractional pixel sizing/resampling can fail; capture without resizing. Binary
mode compensates for the frame's effective UI scale to target a 12-pixel font
and adjusts row spacing/pagination accordingly. Render scaling and the native
font backend still need verification on the capture client.
Cells need sufficient physical pixels; a successful desktop test does not
certify WoW's renderer or secret-value handling. In-game verification on the
target client is required before relying on this experimental capture method.
No near-100% accuracy claim is made.

The font is reproducibly generated from the workspace tool:

```sh
.venv/bin/python "Agent Tools/dbm_binary_font.py" \
  --build-font "DBM-Retail/DBM-Core/fonts/DBMBinary.ttf"
.venv/bin/python "Agent Tools/test_dbm_binary_font.py"
```

Decoding requires Pillow; regeneration additionally requires fontTools. These
are developer dependencies, not addon runtime dependencies.
