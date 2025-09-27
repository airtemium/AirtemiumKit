# Versioning Guide for AirtemiumKit

This document explains how to manage versions and releases for the AirtemiumKit Swift package.

## Current Version

**v1.0.0** - Initial release

## Versioning Strategy

We follow [Semantic Versioning (SemVer)](https://semver.org/) principles:

- **MAJOR** (1.0.0): Breaking changes that require code changes in dependent projects
- **MINOR** (1.1.0): New features that are backward compatible
- **PATCH** (1.0.1): Bug fixes that are backward compatible

## How to Create a New Release

### 1. Update Version Numbers

#### Update Package.swift
```swift
// Update the version in dependencies if needed
.package(url: "https://github.com/your-username/AirtemiumKit.git", from: "1.0.0")
```

#### Update README.md
```markdown
[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/your-username/AirtemiumKit)
```

### 2. Create Git Tag

```bash
# For patch release (bug fixes)
git tag -a v1.0.1 -m "Release version 1.0.1 - Bug fixes and improvements"

# For minor release (new features)
git tag -a v1.1.0 -m "Release version 1.1.0 - New features and improvements"

# For major release (breaking changes)
git tag -a v2.0.0 -m "Release version 2.0.0 - Major update with breaking changes"
```

### 3. Push to GitHub

```bash
# Push commits
git push origin main

# Push tags
git push origin --tags
```

### 4. Create GitHub Release

1. Go to your GitHub repository
2. Click "Releases" → "Create a new release"
3. Select the tag you just created (e.g., `v1.0.1`)
4. Add release title: `AirtemiumKit v1.0.1`
5. Add release notes describing changes
6. Click "Publish release"

## Release Checklist

- [ ] Update version numbers in Package.swift
- [ ] Update version badge in README.md
- [ ] Update CHANGELOG.md (if exists)
- [ ] Test the package builds successfully
- [ ] Create Git tag with appropriate version
- [ ] Push commits and tags to GitHub
- [ ] Create GitHub release with notes

## Example Release Notes

### v1.0.1 - Bug Fixes
- Fixed authentication error in Authentication.swift
- Improved error handling in RemoteConfig
- Updated documentation

### v1.1.0 - New Features
- Added new UserDefaults wrapper for arrays
- Enhanced REST client with retry logic
- Added batch processing for Remote Config
- Improved analytics tracking

### v2.0.0 - Major Update
- **BREAKING**: Changed BaseEntity initialization API
- **BREAKING**: Updated REST client response format
- Added new authentication methods
- Removed deprecated methods

## Automated Versioning (Optional)

For automated versioning, you can use tools like:

- **GitHub Actions** with semantic-release
- **Fastlane** for automated releases
- **Swift Package Manager** with automated tagging

## Best Practices

1. **Always test** before creating a release
2. **Write clear release notes** describing what changed
3. **Follow semantic versioning** strictly
4. **Tag releases** immediately after pushing
5. **Keep a CHANGELOG.md** file updated
6. **Use conventional commits** for better automation

## Quick Commands

```bash
# Check current tags
git tag -l

# Check current version
git describe --tags

# Create and push a new release
git tag -a v1.0.1 -m "Release v1.0.1"
git push origin main
git push origin v1.0.1
```
