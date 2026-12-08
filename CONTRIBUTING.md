# Contributing

Thanks for your interest in improving the Push Notification Simulator! This
guide explains how to propose changes.

## Workflow

1. **Fork** the repository on GitHub and clone your fork:

   ```bash
   git clone https://github.com/<you>/push_notification_simulator.git
   cd push_notification_simulator
   git remote add upstream <original-repository-url>
   ```

2. **Create a branch** from an up-to-date `main`:

   ```bash
   git fetch upstream
   git checkout -b feature/short-description upstream/main
   ```

   Use prefixes: `feature/`, `fix/`, `docs/`, `refactor/`, `test/`.

3. **Make your change.** Keep it focused. One topic per pull request.

4. **Commit** using [Conventional Commits](https://www.conventionalcommits.org/):

   ```
   feat(form): add sample presets for advanced notifications
   fix(service): keep iOS categories after re-initialization
   docs: explain exact alarm fallback
   ```

5. **Run the checks** (see below) and push:

   ```bash
   git push origin feature/short-description
   ```

6. **Open a pull request** against `main`. Describe what changed, why, and how
   you tested it (device, OS version). Add screenshots for UI changes.

7. Address review comments by pushing new commits to the same branch.

## Code standards

All of these **must pass without errors** before a pull request can be merged:

```bash
dart format .                   # no files should change
flutter analyze                 # no errors, warnings or infos
flutter test                    # all tests green
```

Also:

- **Language:** code identifiers, comments, UI text and documentation are in
  English.
- **UI strings:** add new user-facing text to `lib/core/strings.dart`. Never
  hard-code it in widgets.
- **Architecture:** keep business logic out of widgets. Put rules in `domain/`,
  data sources in `data/`, and state in Riverpod `Notifier`s under
  `presentation/`. Riverpod is the only state management approach.
- **Models:** immutable, with `copyWith`, `==` and `hashCode`.
- **Documentation:** every public class, interface and function needs a `///`
  dartdoc comment that describes its purpose, parameters and return value.
- **Tests:** add or update tests for validators, models and services you
  touch. Add widget tests for new form behavior.
- **No leftover `TODO`s** in `lib/`.
- **Docs:** update `README.md`, `docs/` and `CHANGELOG.md` (under
  *Unreleased*) when behavior changes.

## Reporting issues

Open an issue with:

- Device, OS version and Flutter version (`flutter --version`).
- Steps to reproduce, expected and actual results.
- The relevant History log entries or console output.
