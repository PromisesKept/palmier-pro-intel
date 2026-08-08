# Palmier Pro — Motion Design & Compositing Suite

> **Architecture**: Swift 6.2 · SwiftUI + AppKit · AVFoundation · Metal · Core Image · Vision AI  
> **Target**: macOS 26.0+ · Apple Silicon arm64 · Non-sandboxed

---

## Feature Status Matrix

| # | Feature | Status | Tier |
| :---: | :--- | :---: | :---: |
| 01 | Motion Tracking | ✅ Done | — |
| 02 | Motion Paths (Bézier) | ✅ Done | — |
| 03 | Graph Editor 2.0 | ✅ Done | — |
| 04 | Shape Layers & Primitives | ✅ Done | — |
| 05 | Shape Animation & Repeaters | ✅ Done | — |
| 06 | Parenting, Null Objects & IK | ✅ Done | — |
| 07 | Expressions & Procedural Animation | ✅ Done | — |
| 08 | Per-Layer Motion Blur & Shutter | ✅ Done | — |
| 09 | Advanced Vector Masks | ✅ Done | — |
| 10 | AI Rotoscoping (person segmentation) | ✅ Done | — |
| 11 | 2D Particle System | ✅ Done | — |
| 12 | Advanced Text Animator & Text-on-Path | ✅ Done | — |
| 13 | AI Motion Agent (Chat Tools) | ✅ Done | — |
| 14 | 2.5D / 3D Compositing & Camera System | 🔴 Not started | Tier 1 |
| 15 | Advanced Effects Engine | 🔴 Not started | Tier 1 |
| 16 | Advanced Compositing Stack | 🔴 Not started | Tier 1 |
| 17 | Audio-Reactive Motion | 🟠 Not started | Tier 2 |
| 18 | Advanced Rotoscoping (arbitrary objects) | 🟠 Not started | Tier 2 |
| 19 | 3D Particle System | 🟠 Not started | Tier 2 |
| 20 | Shape Modifier Stack | 🟡 Not started | Tier 3 |
| 21 | Advanced Text Engine (variable fonts, warp) | 🟡 Not started | Tier 3 |
| 22 | Deformers & Puppet Rigging | 🟡 Not started | Tier 3 |
| 23 | AI Motion Director | 🟡 Not started | Tier 3 |

---

## Completed (01–13)

### 01 · Motion Tracking & Stabilization
* Point, Planar, Object Tracking via Vision Framework
* Auto Stabilization (Translation / Scale / Rotation)
* Link any clip or Null Object to tracked point
* **Agent Tool**: `track_motion`

### 02 · Bezier Motion Paths & Auto-Orient
* Custom Bézier spatial paths with tangent handle editing
* Auto-orient along curve direction (`orientToPath`)
* Loop / Ping-Pong path evaluation & keyframe baking
* **Agent Tool**: `set_motion_path`

### 03 · Graph Editor 2.0
* Speed Graph & Value Graph dual modes
* Cubic Bézier curve handles (C1, C2)
* Easing presets: Easy Ease, Ease In, Ease Out, Linear, Hold
* Curve Copy & Paste across parameters

### 04 · Shape Layers & Primitives
* Rectangle, Ellipse, Polygon, Star
* Solid Fill, Linear / Radial Gradient, Custom Stroke
* Dash & Gap stroke patterns, Round Corners
* **Agent Tool**: `add_shape`

### 05 · Shape Animation & Repeaters
* Shape-to-Shape Bézier Path Morphing
* Trim Paths & Stroke Reveal (`start`, `end`, `offset`)
* Linear, Radial, Grid Repeaters with per-instance transforms
* **Agent Tool**: `animate_shape`

### 06 · Parenting, Null Objects & IK
* Unlimited multi-level parent-child hierarchy
* Position / Scale / Rotation / Anchor Point inheritance
* Invisible Null Object clips for rig control
* 2-Bone Analytical IK Solver
* **Agent Tools**: `set_parent`, `add_null_object`, `solve_ik`

### 07 · Expressions & Procedural Animation
* `wiggle(freq, amp)`, `loopOut(type)`, `bounce()`, `oscillate(speed, amp)`, `random()`, `noise()`
* Inspector Expression Controls: Slider, Angle, Checkbox, Color, Point
* **Agent Tools**: `set_expression`, `add_expression_control`

### 08 · Per-Layer Motion Blur & Shutter
* Per-clip toggle + global render switch
* Shutter Angle 0°–720°, Shutter Phase offset
* Adaptive Sampling (up to 32 samples/frame)
* Core Image `CIMotionBlur` directional pipeline
* **Agent Tool**: `apply_motion_blur`

### 09 · Advanced Vector Masks
* Multiple Bézier vector masks per clip
* Feathering (`CIGaussianBlur`) & Expansion (±px)
* Boolean blend modes: Add, Subtract, Intersect
* Animated Mask Path keyframing
* **Agent Tool**: `add_mask`

### 10 · AI Rotoscoping — Person Segmentation
* `VNGeneratePersonSegmentationRequest` frame-by-frame
* Edge refinement: Erosion / Dilation, Gaussian edge softness
* **Agent Tool**: `apply_rotoscoping`

### 11 · 2D Particle System
* Physics: Emitter rate, velocity, gravity, wind, turbulence, attraction, collision
* Ramps: Size / Opacity / Color over Life
* Presets: Dust, Smoke, Sparks, Confetti, Snow, Rain, Fireflies
* **Agent Tool**: `add_particle_system`

### 12 · Advanced Text Animator & Text-on-Path
* Character Animator, Character Offset, Per-Character Randomizer
* Letter Spacing & Line Spacing keyframing
* Text-on-Path along Bézier curves & mask paths
* Kinetic Typography Presets: Word Reveal, Pop, Highlight, Warp, Morph
* **Agent Tool**: `set_text_animation`

### 13 · AI Motion Agent — Chat Tools
* 14 agent tools dispatched over GLM / Claude / GPT via BYOK
* Tools: `get_timeline`, `set_keyframes`, `set_clip_properties`, `add_shape`, `animate_shape`, `set_expression`, `apply_motion_blur`, `track_motion`, `set_motion_path`, `add_mask`, `apply_rotoscoping`, `add_particle_system`, `set_text_animation`, `solve_ik`
* Unrestricted model selection when any BYOK key is configured

---

## Roadmap

### 🔴 Tier 1 — Largest Missing Blocks

#### 14 · 2.5D / 3D Compositing & Camera System
The most significant architectural gap.

* 3D Layer toggle (X/Y/Z position, rotation, anchor)
* Perspective Camera with FOV & Zoom
* Camera DOF / Focus Distance
* Z-depth sorting & layer ordering
* 2.5D parallax
* 3D Null Objects
* Camera Shake, Camera Rig
* Multiple simultaneous cameras

#### 15 · Advanced Effects Engine
A composable FX architecture where every effect supports keyframes → curves → expressions → presets → AI:

```
Clip
 └── Effects[]
       ├── Blur
       ├── Glow / Bloom
       ├── Drop Shadow / Inner Shadow
       ├── Colorize
       ├── Displacement / Turbulence
       ├── Noise / Fractal Noise
       ├── Ripple / Wave
       ├── Pixelate / Posterize / Sharpen
       ├── Chromatic Aberration / RGB Split
       ├── Lens Distortion / Vignette
       ├── Film Grain / Glitch / Scanlines
       └── Light Rays / Lens Flare
```

#### 16 · Advanced Compositing Stack
Non-destructive, full compositing pipeline:

* Alpha Matte, Luma Matte, Track Matte, Inverted Matte
* Blend Modes: Multiply, Screen, Overlay, Soft Light, Hard Light, Color Dodge, Difference, Add
* Pre-compose / Compound Composition
* Adjustment Layers
* Nested Compositions
* Clipping, Alpha In / Alpha Out, Holdout Layers

---

### 🟠 Tier 2 — High Priority

#### 17 · Audio-Reactive Motion
Key for Shorts/Reels workflows:

* Beat Detection & BPM Sync
* Bass / Mid / Treble band analysis
* Voice Energy extraction
* Amplitude Envelope
* Audio → Keyframes bake
* Audio → Expression Control drive
* Audio → Particle Emission
* Audio → Camera Shake
* Audio → Text Animation

**Presets**: Beat Zoom, Beat Shake, Pulse, Bass Glow, Audio Typography

#### 18 · Advanced Rotoscoping — Arbitrary Objects
Extends person segmentation to any subject:

* Arbitrary object segmentation (cars, products, animals)
* Object tracking + roto combined
* Hair & edge-aware matting
* Motion-aware temporally consistent masks
* Manual brush correction
* Foreground / Background refinement
* AI object selection by click

#### 19 · 3D Particle System
Extends the 2D system into Z-space:

* Z-velocity, Z-depth, gravity, turbulence, attraction, collision
* Particle trails, sprite textures, depth fade
* Camera interaction & parallax
* Full presets: Smoke, Fire, Sparks, Dust, Magic, Energy, Rain

---

### 🟡 Tier 3 — Premium Differentiators

#### 20 · Shape Modifier Stack
Ordered, non-destructive modifier pipeline:

```
Shape → Round Corners → Trim Paths → Turbulence
      → Repeater → Twist → Transform → Stroke → Fill
```

Modifiers: Wiggle Paths, Roughen Paths, Offset Paths, Twist, Pucker & Bloat, Zig Zag, Merge Paths

#### 21 · Advanced Text Engine
* Text Box / Paragraph layout engine
* Text Warp: Arc, Perspective, Fisheye
* Per-letter 3D rotation
* Per-line transforms & baseline animation
* Text reveal by geometry (path clip)
* Variable Fonts & font interpolation animation
* RTL support & multilingual typography
* Automatic caption layout engine

#### 22 · Deformers & Puppet Rigging
* Puppet Pins & Mesh Warp
* Bézier Warp & Bend Modifier
* Spring Joints, FK / IK switching
* Twist Deformer
* Enables character animation & organic motion

#### 23 · AI Motion Director
Converts natural language into a fully editable keyframe graph — not baked video:

> *"Make this logo enter from the left with elastic overshoot in 12 frames."*  
> → Position + Scale keyframes + Bézier curves + Motion Blur — all remain editable.

> *"Make the camera movement cinematic."*  
> → Camera path + easing + DOF values.

> *"Animate this illustration like a premium tech commercial."*  
> → Multi-layer keyframe structure with timing and curves.

This is the core differentiator that separates Palmier Pro from traditional video editors.

---

## Completion Summary

```
✅ Done (01–13)       13 / 23   56%
🔴 Tier 1 (14–16)     3 systems  — Camera · FX Engine · Compositing
🟠 Tier 2 (17–19)     3 systems  — Audio Reactive · Roto · 3D Particles
🟡 Tier 3 (20–23)     4 systems  — Modifiers · Text · Deformers · AI Director
```

> [!IMPORTANT]
> The recommended next build sequence: **3D Camera System → Effects Engine → Advanced Compositing → Audio Reactive → 3D Particles → Deformers → AI Motion Director.**
> These 7 systems transform Palmier Pro from "good editor with motion tools" into a full **Motion Design & Compositing Suite**.
