# ECG module rebuild — technical baseline

## Status and safety boundary

This document defines the implementation baseline for the ECG module in the SMР reference app. The existing image classifier is **experimental and not clinically validated**. Its class scores must not be presented as diagnostic probabilities or used to rule in or rule out acute coronary occlusion, STEMI, arrhythmia, or any other condition.

No existing clinical order, protocol text, medication dose, or treatment algorithm may be changed as part of the ECG rebuild without a separate explicit review.

The module is a decision-support and educational aid. It must never delay emergency care, reperfusion pathways, escalation, or clinician review. A low model score must never be used to exclude a dangerous diagnosis.

## Product decisions

- Platforms: Android, iPhone/iPad (Safari/PWA), Windows browser, and later Windows desktop if needed.
- Primary mode: on-device analysis, available offline.
- Secondary mode: optional server analysis when connectivity exists.
- Server analysis is additive. It must not silently replace local results.
- Patient data must not be uploaded without an explicit user action and a clear privacy notice. Do not send patient identifiers by default.
- The app must remain useful when the server is unreachable.
- The same input normalization and result schema must be used across platforms.
- A photograph of six limb leads must never be described as a complete 12-lead ECG.

## Proposed processing pipeline

1. **Input capture**
   - Camera/gallery image.
   - Prefer a native digital ECG export when available (for example SCP-ECG or vendor export); format support must be implemented and tested separately.
   - Record user-selected paper speed (25/50 mm/s), gain (10 mm/mV or explicitly selected alternative), and lead layout when known.

2. **Image quality and lead-layout validation**
   - Detect page bounds, perspective, rotation, grid, calibration pulse, lead labels and trace regions.
   - Identify missing, clipped, blurred, shadowed, reflective, or obscured leads.
   - Return unreadable or incomplete rather than guessing when quality or lead coverage is insufficient.
   - Never infer absent precordial leads.

3. **Digitization**
   - Convert trace pixels into calibrated voltage-versus-time samples.
   - Preserve the original image and the digitized signal separately.
   - Store calibration, sample rate, lead mapping, and quality metrics with the signal.
   - Flag uncertain baseline, grid detection, trace overlap, and segmentation.

4. **Deterministic measurements**
   - R-R and heart rate, rhythm regularity, PR, QRS, QT/QTc, axis, and ST/T measurements only when the signal quality and calibration support them.
   - Every measurement carries units, method, confidence/quality status, and a validity flag.
   - Do not silently substitute default calibration.

5. **Interpretation**
   - Separate rhythm/conduction, interval, axis, morphology, and ischemia/injury findings.
   - State the leads and measured evidence supporting each finding.
   - Treat rule-based criteria as transparent support, not as a substitute for expert interpretation.
   - Model output is one input to the interpretation, never the sole basis for a critical alert.

6. **Result and escalation**
   - Show image quality and lead coverage first.
   - Show measured values with unavailable/uncertain fields explicitly marked.
   - Show findings, evidence, limitations, and recommended protocol references.
   - Critical alerts must be designed around sensitivity and safety review; no negative result may claim that ACS or another emergency is excluded.

7. **Optional server second opinion**
   - User explicitly initiates upload after seeing a privacy notice.
   - Use authenticated HTTPS, short-lived upload authorization, strict size/type limits, rate limiting, encryption at rest, access audit, and defined deletion/retention.
   - Do not log ECG images, patient identifiers, access tokens, or request bodies.
   - Return a separately labelled server result with model/version and timestamp.
   - Show disagreements between local and server results; do not merge scores into a misleading single probability.

## Cross-platform runtime

The runtime decision is intentionally not locked to a library until a proof-of-concept is tested on real target devices.

Candidate approach:
- A common model format/runtime interface (ONNX Runtime is a candidate).
- Android/iOS: native runtime where stable and supported.
- Safari and Windows browsers: WebAssembly CPU fallback as the baseline; acceleration is optional and feature-detected.
- The same preprocessing implementation and model version must be used or numerically cross-validated across platforms.

The existing TFLite model is not assumed compatible, valid, or clinically useful. It must be audited before any conversion or reuse.

## Model governance and validation gate

Before a model is enabled for clinical-facing interpretation:
- Obtain provenance, intended use, training cohort description, label definitions, inclusion/exclusion criteria, and licensing.
- Validate on an independent, patient-level separated dataset, with external-site/device representation where possible.
- Report sensitivity, specificity, PPV, NPV, calibration, confidence intervals, subgroup performance, and failure cases for each target finding.
- Evaluate dangerous false negatives separately (including STEMI/occlusion patterns and serious arrhythmias).
- Use blinded expert adjudication and document disagreements.
- Test image acquisition variation, paper speed, gain, lead layouts, devices, and image quality.
- Lock model and preprocessing versions for each validation report.
- Do not claim diagnostic accuracy from training/validation data alone.
- Keep a documented rollback path and disable remote model updates unless signed and verified.

No numerical performance threshold is set in this document: it must be defined prospectively with qualified clinical reviewers for each intended use and risk class.

## Initial implementation milestones

### Milestone 0 — repository and safety baseline
- Isolated development branch.
- CI for analyze, tests, and web compilation without deploying to production.
- Document model limitations and target architecture.

### Milestone 1 — ECG domain model and test fixtures
- Typed entities for ECG image, lead coverage, calibration, quality, digitized signal, measurement, finding, and analysis result.
- Deterministic unit tests with synthetic signals and known measurements.
- No clinical conclusion generated from unvalidated model output.

### Milestone 2 — capture and quality assessment
- Reliable image orientation/cropping and quality feedback.
- Explicit lead-layout selection/verification.
- Reject unsupported or incomplete images safely.

### Milestone 3 — measurement and atlas
- Validated measurement engine.
- Educational ECG atlas with source attribution and reviewed examples.
- Link findings to existing protocols without editing protocol content.

### Milestone 4 — local model proof-of-concept
- Compare candidate runtimes on iPhone/iPad Safari, Windows Chrome/Edge, and Android.
- Benchmark memory, latency, offline behavior, and numerical consistency.
- Only integrate a model with known provenance and a validation plan.

### Milestone 5 — optional server second opinion
- Privacy/security review, API, authentication, monitoring, deletion policy, and failure handling.
- Server output remains visibly separate from local output.

## Test and release requirements

- Flutter analyze and unit/widget tests pass.
- Web release build succeeds.
- Safari iOS, Windows Chrome/Edge, and Android physical-device smoke tests.
- Offline tests after first successful asset/model download.
- Interrupted-download and corrupted-model tests.
- Cross-platform golden fixtures for preprocessing and measurements.
- No regression to protocol data, search, existing offline cache, or navigation.
- ECG module release must not deploy automatically from this development branch.
