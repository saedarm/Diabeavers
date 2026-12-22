# Diabeavers

## Commands
- Run: `run.bat` (or `godot --path .`)
- Test: `test.bat` (or `godot --headless --path . -s tests/run_tests.gd`)
- Check scripts: `godot --headless --path . --quit`

## Conventions
- Godot 4, GDScript, typed variables where it's easy.
- Every tunable number lives in `scripts/tuning.gd`.
- Game logic that doesn't need nodes (blood sugar) is a `RefCounted` class with tests in `tests/`.
- Placeholder meshes are made in one `_make_*` function per object so Blender glTFs (in `assets/`) can replace them.
- Blender exports follow the blender-to-godot skill (`-col`, `-loop` name suffixes, glTF binary).

## Things to not do
- Don't add addons, C#, or extra projects.
- Don't rebuild the level as hand-edited .tscn files; it is built in `main.gd`.
- Don't joke at people with diabetes; the jokes are about Gary's situation.

## Verifying your work
Run build and tests before saying a task is done, and paste the output.
If a test fails, fix the code, not the test.
