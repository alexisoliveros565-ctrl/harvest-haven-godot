# Quality gates

1. Source review: inspect changed files and references.
2. Static checks: verify required files, scene/script paths, configuration keys, and basic syntax patterns.
3. Godot validation: import project and run the main scene in the target Godot version.
4. Android validation: install APK and verify touch input, orientation, performance, suspend/resume, and save persistence.

A gate may only be marked passed when its check was actually executed. Static review is not a substitute for runtime validation. Self-review must not be described as independent review.
