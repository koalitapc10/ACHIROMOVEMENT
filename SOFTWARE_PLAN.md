# Exam & Movement Screen Software: Plan

**Goal:** Every patient sees their problem on day one and their progress at every re-test. That proof is the retention engine.
**Cost:** $0. It runs in the browser on an iPad or phone. Video never leaves the device.
**Status:** Plan only. The draft in `movement-screen/` will be rebuilt to match this plan once it's approved.

---

## Why on-device (not "upload videos to an AI")
The idea base (the gym-trainer prompt) has Claude run Python on each uploaded video. For patients, that means sending identifiable video of a patient's body to an outside service. That's a HIPAA problem without a signed business associate agreement. Running the same tracking (MediaPipe) **inside the browser** gets the same analysis while the video stays on your iPad.

---

## Exam flow (what the app walks you through)

| # | Step | Who | Ideas taken from the idea base |
|---|---|---|---|
| 1 | **Intake profile:** goal, sport/activity, training days per week, equipment at home/gym, injuries/pain history, height | Patient on the tablet | "Ask up to 6 questions, save as profile" |
| 2 | Pain 0–10 + 3 PSFS goals | Patient | |
| 3 | **Region questionnaire** (ODI / NDI / LEFS / QuickDASH; more than one allowed) → auto-score + severity band | Patient | |
| 4 | **Movement screen on video** (below) | You | Most of the idea base |
| 5 | Ortho/neuro + goniometer | You (documented in the chart) | |
| 6 | Strength L/R (dynamometer) → asymmetry flag over 10% | You enter the numbers | |
| 7 | **Report of findings** | You + patient | "2-page report per video" |

---

## Movement screen engine

### Tracking
- MediaPipe Pose Landmarker: 33 body points per frame, run on-device.
- **Model:** "full" by default (good speed on iPad); "heavy" optional on a laptop for best accuracy.
- **Tracking quality:** Report the % of frames where the body was found. **Under 95% → tell you how to film better** (step back, better light, whole body in frame, phone at hip height, plain background).
- **Calibrate to cm** using the patient's height from intake, so it can report distances (e.g., knee moved 4 cm inward, weight shifted 3 cm left).

### Setup reminder + automatic setup check

**1. Reminder: a checklist before the first recording of every session** (tap each to confirm):
- [ ] iPad on the **tripod**, rear camera, not handheld
- [ ] Camera at **hip height**, iPad level (use the tripod's bubble level)
- [ ] Patient on the **tape mark**, camera 2–3 m away (same spot as last time)
- [ ] **Step/box (15–20 cm)** ready for the step-down test
- [ ] Good light from the front or side, no bright window behind the patient
- [ ] Fitted clothing or shorts so the knees and hips are visible; shoes on or off, the same as last time

On a re-exam, the checklist also shows **last visit's setup** ("last time: shoes off, patient filled 70% of the frame").

**2. Automatic check: the app warns you when the setup is wrong, right after each recording:**

| Problem | How the app detects it | Message |
|---|---|---|
| **Camera handheld / moving** | The background (outside the patient) shifts between frames | "Camera is moving. Put the iPad on the tripod and re-record." |
| **Camera too high or low** | Hip position vs. the frame center, and head/foot proportions | "Camera looks too high. Lower it to hip height." |
| **Too close / body cut off** | Head or feet missing, or the body fills more than 95% of the frame | "Feet are cut off. Step back or move the iPad back." |
| **Too far** | The body fills less than 45% of the frame height | "Too far away. Move closer for accurate angles." |
| **Distance changed from last visit** | Body size in the frame differs more than 10% from the last session for the same test | "Patient isn't on the same mark as last visit. Check the tape mark." |
| **Wrong view** | A front test recorded from the side, or vice versa (shoulder/hip width) | "This test needs a front view. Turn the patient to face the camera." |
| **Patient turned at an angle** | Left/right depth difference at the shoulders and hips | "Patient is rotated. Square them to the camera." |
| **Step too low or high** | Step height estimated in cm (calibrated from the patient's height) | "Step looks about 10 cm. Use 15–20 cm." |
| **Too dark / backlit** | Average brightness and contrast of the frame | "Too dark (or window behind the patient). Improve the lighting." |
| **Tracking under 95%** | % of frames with the body found | "Body was tracked in 82% of frames: [specific fix]." |

**Two levels:**
- **Stop (red):** "Re-record". The result is not usable: camera moving, body cut off, wrong view, tracking under 80%.
- **Warning (amber):** "Use with caution". You can keep it, and the warning prints in the report's "How it was measured" section (e.g., distance changed from last visit).

The setup data from each session is saved so the next re-exam can match it.

### Per-rep analysis (new)
The app detects each rep automatically and measures every rep, not just the deepest frame:
- Joint angles at the key position of each rep
- Range of motion per rep
- **Tempo:** seconds down, pause, seconds up
- **Left vs. right** wherever both sides are visible
- **Fatigue/breakdown across the set:** does the knee cave more on rep 3 than rep 1? Does tempo slow?

### Judging: four ratings per check (from the idea base)
| Rating | Color | Meaning |
|---|---|---|
| On target | **Teal** | Within normal range |
| Borderline | **Amber** | Close to the limit; watch it |
| Error | **Magenta** | Outside the range: a finding |
| Variant | Grey | **You** mark it as intended (e.g., wide-stance squat, prior surgery, hypermobile). Measured but never flagged as an error. |

- **Rep score out of 100:** each check on target = full points, borderline = half, error = 0, averaged. Use it for patient motivation ("62 → 88"), not for documentation.
- **Sanity check:** any extreme reading (e.g., 40° knee valgus) is re-checked against the neighbouring frames before it's reported. If it was a tracking glitch, the app says so and shows what it corrected.
- **Cut-off body part:** estimated from the nearest points and marked "estimated."

### Tests (front + side views)
| Test | Checks |
|---|---|
| Standing posture, front | Head tilt, shoulder height, pelvis level |
| Standing posture, side | Head position (forward head), trunk lean |
| Double-leg squat, front | Knee track L/R (inward in cm and degrees), weight shift |
| Double-leg squat, side | Depth, trunk vs. shin angle, tempo |
| Single-leg squat L and R | Knee track, opposite hip drop, trunk lean, L vs. R comparison |
| Overhead reach, side | Shoulder flexion, back arch / lean compensation |
| **Forward lunge L and R** (front view) | Front knee track, pelvis level, trunk lean, L vs. R |
| **Lateral step-down L and R** (front view, 15–20 cm step) | Knee track vs. 2nd toe, pelvic drop, trunk lean, arm use, stability, giving a 0–6 quality score (Piva lateral step-down scoring) |
| **Single-leg balance L and R** (front view, eyes open 30 s, then eyes closed) | Time until touchdown; sway of the hips and shoulders in cm; L vs. R; compare to age norms (verify the reference values) |

**Full screen:** 10 tests (13 recordings with L/R), about 10–12 minutes.
**Tent / quick version** (about 3 minutes): single-leg squat L/R + overhead reach + single-leg balance L/R.

**Not measured:** the lumbar spine curve. MediaPipe gives hips and shoulders, not the spine, so a reliable low-back angle isn't possible from these points. Low back stays a hands-on exam finding.

### Video overlay (from the idea base)
- Plays the patient's video with skeleton lines in **teal / amber / magenta** per check
- **White "ghost":** the ideal position drawn on the patient's own proportions (e.g., where the knee *should* track, over the second toe, or a level pelvis line). The patient sees the gap between their movement and the target.
- Traced path of the knee or hip through the movement
- **Timeline chart along the bottom with a stamp per rep** (score + color)
- **Phase 2:** export the annotated video as a file the patient can keep (depends on the browser; test on your iPad)

---

## Basic range-of-motion screen (about 10 minutes)

Normal values are commonly used references (AAOS and AMA Guides; spine by dual inclinometer). Verify them against the edition you document with. 📷 = the app can measure it from video (the motion happens in the camera's plane); 📏 = goniometer/inclinometer, entered by hand.

| Region | Motion | Normal | How | Camera view |
|---|---|---|---|---|
| **Cervical** | Flexion / extension | 50° / 60° | 📷 estimate · 📏 inclinometer for the chart | Side |
| | Lateral flexion L/R | 45° | 📷 · 📏 | Front |
| | Rotation L/R | 80° | 📏 (motion is toward or away from the camera) | — |
| **Thoracic** | Seated rotation L/R | ~30–45° | 📏 | — |
| **Lumbar** | Flexion | 60° (inclinometer) | 📷 **fingertip-to-floor in cm** · 📏 | Side |
| | Extension | 25° | 📷 estimate · 📏 | Side |
| | Lateral flexion L/R | 25° | 📷 **fingertip slide down the leg, in cm, L vs. R** · 📏 | Front |
| **Shoulder** | Flexion L/R | 180° | 📷 | Side |
| | Abduction L/R | 180° | 📷 | Front |
| | ER / IR at 90° abduction | 90° / 70° | 📏 | — |
| | Back-scratch reach L/R | Gap in cm | 📷 | Back |
| **Hip** | Flexion (supine, knee bent) | 120° | 📷 | Side |
| | Straight-leg raise L/R | 70–90° | 📷 | Side |
| | Extension (Thomas test) | Thigh flat on the table | 📷 thigh angle to the table | Side |
| | IR / ER seated L/R | 45° / 45° | 📷 shin angle from vertical | Front |
| **Knee** | Flexion / extension L/R | 135° / 0° | 📷 | Side |
| **Ankle** | Dorsiflexion, knee-to-wall L/R | about 10 cm or more / shin angle about 35° or more | 📷 | Side |

**For each motion, also record:** pain (none / end-range / through range), end feel, and **L vs. R difference** (flagged when over 10°, or 10% for the cm tests).

**Ratings use the same scale as the movement screen:** on target (teal), borderline 75–90% of normal (amber), limited under 75% (magenta), variant (grey).

**Documentation:** For PIP and impairment ratings, the chart uses the inclinometer/goniometer numbers (the AMA Guides call for dual inclinometry on the spine). The camera numbers are for patient visuals and tracking progress.

**Add-on regions** (only when they're the complaint): elbow flexion/extension (150°/0°), wrist flexion/extension (80°/70°), ankle plantarflexion (50°), hip abduction/adduction (45°/30°).

## Report of findings (one per session)
1. Header: patient, date, visit type
2. **One-paragraph verdict in plain language:** "Your left knee caves in on single-leg squats and your hip drops. That's the pattern behind your knee pain. We'll fix it with…"
3. Questionnaire score + severity, pain, PSFS
4. Per test: key frame with overlay, rep scores, and a **table of every check rep by rep** (value, target, rating)
5. "How it was measured" footnote (camera angle, tracking %, estimates)
6. Strength asymmetry
7. Saved/shared as an image or PDF for the patient

## Progress (the retention piece)
- Every session saved: questionnaire scores, pain, PSFS, strength, every check, rep scores
- **Each new session is compared to the last session and to the best session**
- Each measure is labelled **improving / stalled / getting worse**
- **Meaningful change:** questionnaire improvements past the published threshold (ODI ~10, NDI ~5–7, LEFS 9, QuickDASH ~15, pain 2) are called out as "meaningful improvement"
- **Personal-best flags** (e.g., "best single-leg squat score yet") keep patients engaged
- Before/after side by side: images and overlay

---

## Not included (from the idea base) and why
| Idea | Decision |
|---|---|
| Auto-identify any gym exercise | Not needed: you pick the test. This keeps it accurate and fast. |
| Bar path / speed in m/s | For lifting performance, not a clinical screen. Could be added later for rehab-to-performance patients. |
| Build training plans automatically | You prescribe. The app can attach your exercise list to the report later. |

---

## Relationship to pi-notes (decided: separate for now)
- Built and tested as its own app first, with **made-up patients only** until the practice opens (same rule as pi-notes).
- Designed so a later merge is easy:
  - The same scoring and change thresholds as `pi_notes/outcomes/scoring.py` (NDI 7.5 points on the percent scale, ODI 10, NPRS 2, PSFS 2; LEFS 9 and QuickDASH added here)
  - Questionnaires stored as **item scores only** (no copyrighted wording), the same as pi-notes
  - Each session exportable as a structured JSON file that pi-notes can import later (via USB, matching its offline rule)
- When merged later: analysis moves to the offline computer, and results flow into the SOAP Objective section and the PIP re-exam check.

## Build phases
| Phase | What | Result |
|---|---|---|
| 1 ✅ built | Intake + questionnaires + movement screen (key frame, 4-level ratings, colors, tracking %) + report | Usable for exams |
| 2 ✅ built | Per-rep detection, tempo, fatigue, rep scores, timeline stamps, ghost overlay on video | The "wow" visual |
| 3 | Progress engine: last vs. best, improving/stalled/worse, meaningful-change flags, personal bests | Retention |
| 4 | Export: patient copy (image/PDF), annotated video, backup | Take-home proof |

### Phase 2: how it works (as built)
- **Reps:** the app follows one number per frame (hip height for front-view tests, knee bend for the side squat, arm angle for overhead reach). Each dip is a rep. Analyzed at 8 frames a second (up to 15 s of video).
- **Tempo:** seconds down, pause, and up, from movement speed. Accurate to about ⅛ s. "Lowering is fast" note when the median descent is under 1 s.
- **Rep score:** same 100/50/0 scoring per check. The test score is the average of the reps. The picture and checks show the **worst rep** by default; tap any rep chip or timeline stamp to see that one.
- **Breaks down across the set:** flagged (amber, and listed in Findings) when a check gets worse from rep 1 to the last rep by more than the gap between its target and its error limit and isn't on target, or when the last rep takes 40% longer.
- **Double-check:** each rep's bottom frame is compared with the 2–4 frames around it. A reading far from its neighbours (or impossible, such as more than 35° of knee valgus while the neighbours agree on less) is treated as a tracking glitch, and the neighbouring frame is used. The card, report and PDF say what was corrected.
- **Ghost:** white dashes show where the knee should be (on the hip-to-ankle line), a level pelvis, a vertical trunk, arms fully overhead, and the plumb line in side views.
- **Player:** "Play with overlay" plays the video with the coloured skeleton, ghost and joint trail, at 1×, ½× or ¼× speed, with the timeline underneath (tap to jump).
- **Videos** are stored on the iPad (IndexedDB) so you can replay them at the re-exam. They are not in the JSON backup. Patients tab shows space used and has "Delete videos" per session, which keeps all results and pictures.
- **Tested:** with a generated video and stand-in tracker of known positions: 4/4 reps found, the planted glitch caught, breakdown flagged, tempo within ⅛ s. **Not yet tested:** real patients on the iPad (MediaPipe accuracy, Safari video storage).

## Decisions needed
1. ~~Tests~~: **Decided:** all 10 (lunge, step-down, and balance added).
2. ~~Device~~: **Decided:** iPad. The layout is designed for an iPad in landscape and portrait, with the rear camera, on a tripod at hip height, 2–3 m from the patient.
3. ~~Patient copy~~: **Decided:** PDF. The app builds the PDF on the iPad and saves it to Files; from there you AirDrop, text, or email it, or print it.
4. **Questionnaire licenses (action item for you before launch):**
   - **ODI:** Mapi Research Trust gives clinical users a no-charge license for ODI v2.1a. Request it through Mapi's ePROVIDE site. Fees may apply to healthcare organizations and IT products, so describe your use as individual clinical practice and confirm.
   - **QuickDASH:** Owned by the Institute for Work & Health (with AAOS). Reported free for non-commercial use, and the wording can't be changed. Confirm on the IWH site.
   - **NDI, LEFS:** No clear terms found online. Email the rights holders (NDI: Vernon & Mior; LEFS: Binkley et al.) or check with your master's program library.
   - **Until confirmed:** the app enters each questionnaire's **total score** (patient fills in paper), so you're covered from day one. The tap-to-answer version switches on per questionnaire once its license is confirmed.
