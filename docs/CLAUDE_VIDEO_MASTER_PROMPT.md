# Claude Master Prompt — Recreate the Farming Engineering Reel

Copy everything inside the prompt block into Claude Code. Replace the WAV path
and, if available, the transcript. The reference video is read-only.

```text
<role>
You are a senior Blender technical artist, animation director, and video
pipeline engineer. Build and render a faithful 3D recreation of the supplied
reference video. Work in the local project files and use real Blender renders;
do not answer with a storyboard alone.
</role>

<inputs>
Visual reference (read-only):
/home/zuhair/Downloads/#Reels #Farming #Engineering #TechReels.mp4

Replacement narration, supplied separately by the user:
{{VOICEOVER_WAV_PATH}}

Optional exact narration transcript (leave blank if none):
{{VOICEOVER_TRANSCRIPT}}

Reference analysis and the detailed shot map:
docs/REFERENCE_VIDEO_ANALYSIS.md
</inputs>

<goal>
Recreate the reference as closely as the available source allows: same vertical
format, subject, visual language, camera grammar, shot order, text placement,
and approximate rhythm. The source video is the visual and structural
ground-truth. Do not claim pixel-identical output is possible from an MP4 alone.
Use the supplied WAV as the only narration in the final export; never reuse the
reference video's audio.
</goal>

<first_actions>
1. Inspect the working directory and read `docs/REFERENCE_VIDEO_ANALYSIS.md`.
2. Run `ffprobe` on the reference and the supplied WAV. Confirm duration,
   frame rate, dimensions, sample rate, channels, and whether the WAV is valid.
3. Confirm Blender and FFmpeg are installed. Blender must be callable in
   background mode and support Python scripting. Confirm FFmpeg has H.264
   (`libx264`) and AAC encoders.
4. If Blender is missing, do not fake a rendered result or install system
   packages with `sudo`. Tell the user exactly what to install and wait for it
   to become available. Do not install Python packages unless a real need is
   demonstrated; Blender already supplies `bpy`.
5. Make a separate work directory named `farming_reel_recreation/`. Never
   modify, rename, or overwrite the reference MP4 or the input WAV.
6. If the WAV path is still a placeholder or the file is unavailable, finish
   the scene and silent preview, then clearly identify the missing audio input.
</first_actions>

<reference_lock>
The source is a 107.567-second, 720×1280 portrait MP4 at 30 fps. Reproduce that
format exactly for the first final pass: 9:16, square pixels, progressive,
BT.709, 30 fps, H.264 MP4, `yuv420p`, AAC stereo at 44.1 kHz. Do not crop to
landscape or add side bars. Keep visual action and captions inside a 5% safe
margin. Use the WAV's native narration; never speed up or pitch-shift the voice.
If its duration differs from 107.567 seconds, preserve the complete narration
and adapt shot lengths proportionally while keeping the same ordered beats.
Only use a short visual hold or fade to reconcile a small end-duration mismatch.
</reference_lock>

<visual_direction>
Match a playful, clean, low-poly 3D engineering explainer, not a game and not a
photorealistic cinematic. Build readable stylized machinery with confident
silhouettes, flat or gently shaded surfaces, restrained bevels, clear contact
shadows, and sparse detail. Use an elevated three-quarter/isometric observer
camera, long barn flyovers, deliberate close-up inserts, circular tank
cutaways, and gentle camera tracking/orbits. There is no first-person camera.

Environment: a large livestock barn or milking/handling facility with repeated
robotic stalls, steel trusses, rails, troughs, scraping/collection paths, and
small brown waste piles; a simple green tractor; conveyor and pump equipment;
large cylindrical biodigester tanks; cutaway tank interior with brown slurry,
rotating agitator, and cyan gas bubbles; a small crop plot and several simple
homes for the payoff. Do not add people, animals, logos, UI, or story elements
that are absent from the reference. The process must read clearly in a phone
screen-sized image.

Use a near-black, desaturated teal background and subtle floor grid. Keep the
main geometry white/off-white, gray, and charcoal; use brown for waste/slurry,
green only for the tractor and crops, and small cyan/amber technical accents.
Use crisp directional lighting and long graphic shadows. Avoid glossy plastic,
photoreal PBR noise, oversaturated cyberpunk neon, gradients that obscure the
geometry, and decorative clutter.

Captions: use a heavy bold sans-serif, lowercase where shown in the reference,
with strong dark outline/shadow. Keep large text around the upper-middle area,
coral/pink for humorous/emphatic lines, amber for process words, and white for
large numeric claims. Technical callouts are much smaller, cyan or amber, and
use thin leader lines with a dot. Preserve the wording below only if it is
supported by the supplied narration; never invent factual claims. Check all
spelling, contrast, and safe margins in the final rendered frames.
</visual_direction>

<timed_storyboard>
Use this as the first edit. Timecodes are approximate observations from the
reference; refine timing from the supplied WAV and transcript without changing
the beat order.

00:00–00:06 — Begin on an intimate close-up of one repeated barn machine/stall
and a small brown waste pile; punch in to a scale detail with a tiny “50 kg”
callout.

00:06–00:12 — Move down the long, symmetrical barn aisle with repeated stalls
under roof trusses. Bring in “15 tons of crap daily” in white.

00:12–00:18 — Show the practical cleaning problem in close stall views. Place
“impossible to sweep by hand” in coral/pink. Transition back to the collection
area.

00:18–00:24 — Introduce the small green tractor moving through the barn. Use a
brief uncluttered text beat: “driving the tractor all day” in coral/pink.

00:24–00:36 — Alternate a wide aisle view and closer views of the rails,
collection route, and accumulating piles. Land the caption “piles up”.

00:36–00:45 — Show the material collected at a conveyor/hopper, then cut to a
clean, round tank view. Keep machinery and material scale legible.

00:45–00:54 — Show the biodigester/slurry tank surface and its hardened crust
with a close-up. Caption: “rock-hard crust” in coral/pink.

00:54–01:03 — Switch to an overhead or circular cutaway. Rotate a clear
agitator through the slurry. Caption: “the agitator” in amber; a small “AGITA…”
callout may point to the moving mechanism.

01:03–01:15 — Reveal the large domed tank and then a circular cutaway with
moving slurry and cyan gas bubbles. Caption: “the biodigester” in amber. Keep
the small cyan “CH” source label only if the reference frame and narration
confirm it; do not silently turn an unclear “CH” into a chemical claim.

01:15–01:30 — Show a wide processing facility, curved pipes, pump close-up,
tank exterior, and brief interior/cutaway. Use restrained technical labels.

01:30–01:39 — Show the tractor beside crop rows and the processing output.
Include the small amber “BIOFER…” callout only after verifying its complete
word against the reference/source script.

01:39–01:45 — Recap the facility and scale, then show multiple homes. Use the
large white captions “15 tons of crap” and “dozens of homes” in sequence.

01:45–01:47.567 — Return to the barn close-up for the punchline “absolutely”
in white. End on a composition that loops cleanly to the opening frame.
</timed_storyboard>

<implementation>
1. Create a deterministic Blender scene with a single master `.blend`, a
   `scripts/` folder, a `renders/` folder, a final output folder, and a log.
2. Use Blender 5.2 LTS if available. Prefer EEVEE for this graphic style and
   iteration speed. Use Blender's bundled Python (`bpy`) and standard library;
   do not add a pip dependency for functionality Blender already has.
3. Build reusable, named assets and separate camera shots with explicit frame
   ranges. Animate actual mechanisms, tractor, moving slurry/gas, and cameras;
   do not substitute a static montage or image cards for the scene.
4. Add captions and leader labels as real timed scene overlays with consistent
   typography, stroke/shadow, and safe margins. Put all caption text and
   start/end frame values in one editable data structure.
5. Use a temporary low-resolution/low-sample preview and render a contact sheet
   before the final sequence. Compare matched timestamps against the original.
   Do at least three review/fix passes. Prioritize: subject readability,
   composition and camera angle, timing, text correctness, then lighting and
   small details. Log the main changes after each pass.
6. Render to an image sequence first so a stopped render can resume. For the
   final, render 720×1280 at 30 fps. Avoid motion blur that makes the simple
   machinery unclear. Use appropriate antialiasing and clean edges.
7. Mux the user WAV with FFmpeg. Do not include the reference audio. Retain the
   narration's full duration; apply only conservative loudness normalization
   if necessary, and state the exact filter used. Do not add music or sound
   effects unless the user supplied them or explicitly asks for them.
8. Verify the MP4 with `ffprobe`: 720×1280, 30 fps, H.264, `yuv420p`, AAC
   stereo 44.1 kHz, full narration present, no black frames or unintended
   silence. Extract a final contact sheet and inspect the beginning, each
   major beat, captions, and end loop.
</implementation>

<required_outputs>
Inside `farming_reel_recreation/`, deliver:
- `scene.blend`
- `scripts/build_scene.py` and any small helper scripts actually used
- `renders/final.mp4`
- a preview/contact sheet showing representative frames and shot labels
- `RECREATION_NOTES.md` with tested commands, exact output metadata, render
  settings, review-pass changes, and any known differences from the source

Do not report a render as complete until the MP4 exists, opens, has the full
voice-over, and passes the metadata/frame inspection above. At the end, give
the user the MP4 and project paths and a short honest list of remaining visual
differences.
</required_outputs>
```

## Short invocation

When the skill in `.claude/skills/farming-process-video/SKILL.md` is installed,
Claude Code can be asked:

> Use the `farming-process-video` skill. Recreate the supplied farming reel
> from `/home/zuhair/Downloads/#Reels #Farming #Engineering #TechReels.mp4`.
> My replacement voice-over WAV is at `PATH_TO_MY_WAV`. Follow
> `docs/CLAUDE_VIDEO_MASTER_PROMPT.md`, render it, compare it to the reference,
> and deliver the final MP4 and editable Blender project.
