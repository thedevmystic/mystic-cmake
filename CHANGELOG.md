# CHANGELOG.md

All the notable changes in the project `mystic-framework/cmake` will be documented here.

## [1.4.0] - [Unreleased]

### Added

- "latest" tag for versions in `MysticDependency`.
- Test framework only getting imported when tests are enabled.
- Static library macro in `MysticExports`.

### Changed

- Dependency importer disables ASCII banner.

### Fixed

- Errors when version was empty or a single digit in `MysticVersion`.
- Visibility issue for Linux in `MysticExports`.
- Current source dir instead of list dir for default `project.json` in `MysticTest`.
- `FORCE_FIND_PACKAGE` getting ignored when `USE_SYSTEM=OFF`.

## [1.3.0] - 2026-11-27

### Added

- Automatic third-party dependency options setup in `MysticSetupOptions`.
- Automatic test framework detection in `MysticTest`.

### Fixed

- Logging inconsistencies in `MysticDependency`.
- Major errors in `MysticLint`.

### Removed

- Duplicate addition of `project.json` to `CMAKE_CONFIGURE_DEPENDS` in `MysticDependency` (`MysticProject` already adds it).

## [1.2.0] - 2026-11-26

### Added

- `MysticDependency`: Centralizes dependency management into the `project.json` file.

### Changed

- `MysticProject`: Offloaded JSON parsing to a Python script.

### Removed

- **BREAKING:** `MysticImportModule`, `MysticIncludeModules`, `MysticThirdPartyConfig`, and `MysticIncludeThirdParty`.

## [1.1.0] - 2026-11-25

### Added

- `MysticVersion`: Exposes version information as a header file for the Version library to read.
- `MysticExports`: Export control helper for libraries.
- `cxx_std_X` flag in `MysticCompileOptions`.

### Fixed

- Undefined `VALID_TEST_FRAMEWORK` error in `MysticTest`.
- CXX standard variable in `MysticCompileOptions`.
- Setup options variable expansion error in `MysticSetupOptions`.
- Catch2 CMake helper modules path in `MysticTest`.
- Multiple errors in `MysticLint`.
- Scoping issues in `MysticProject`.
- Scoping issue in `MysticThirdPartyConfig`.
- Incorrect job name in the pre-commit action.
- DLL errors on Windows in `MysticTest`.
- `MysticTest` not respecting control options.

## [1.0.0] - 2026-09-26

### Added

- `MysticProject`: Configures the project.
- `MysticCompileOptions`: Configures compiler options.
- `MysticInstall`: Configures installation options.
- `MysticSetupOptions`: Sets up project options.
- `MysticTest`: Configures testing options.
- `MysticCoverage`: Configures code coverage options.
- `MysticLint`: Configures linting options (`clang-format` and `clang-tidy`).
- `MysticSanitizers`: Configures sanitizer options (`AddressSanitizer`, `ThreadSanitizer`, etc.).
- `MysticImportModule`: Imports a first-party (from MFW) module.
- `MysticIncludeModules`: Includes every module from the `modules/` directory.
- `MysticThirdPartyConfig`: Configures third-party dependencies.
- `MysticIncludeThirdParty`: Includes third-party dependencies from the `third_party/` directory.
- `MysticAsciiBanner`: Displays an ASCII banner (makes boring CI interesting!).
- `MysticMessage`: Wraps the `message()` function to control output verbosity and prefixing.
