# GitHub Setup Guide for AirtemiumKit

This guide explains how to set up and manage the AirtemiumKit package on GitHub.

## Initial Setup

### 1. Create GitHub Repository

1. Go to [GitHub](https://github.com) and sign in
2. Click "New repository" or go to https://github.com/new
3. Repository name: `AirtemiumKit`
4. Description: `A comprehensive Swift package providing essential utilities for iOS and macOS development`
5. Set to **Public** (for open source) or **Private** (for internal use)
6. **Do NOT** initialize with README, .gitignore, or license (we already have these)
7. Click "Create repository"

### 2. Connect Local Repository to GitHub

```bash
# Add GitHub remote (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/AirtemiumKit.git

# Set main branch
git branch -M main

# Push to GitHub
git push -u origin main

# Push tags
git push origin --tags
```

### 3. Verify Setup

- Go to your GitHub repository
- Verify all files are present
- Check that the tag `v1.0.0` is visible in the "Releases" section

## Creating New Releases

### Method 1: Using Git Commands

```bash
# 1. Make your changes and commit them
git add .
git commit -m "Your changes description"

# 2. Create a new tag (replace with appropriate version)
git tag -a v1.0.1 -m "Release version 1.0.1 - Bug fixes and improvements"

# 3. Push commits and tags
git push origin main
git push origin v1.0.1
```

### Method 2: Using GitHub Web Interface

1. Go to your repository on GitHub
2. Click "Releases" → "Create a new release"
3. Click "Choose a tag" → "Create new tag"
4. Enter tag name: `v1.0.1`
5. Add release title: `AirtemiumKit v1.0.1`
6. Add release notes describing changes
7. Click "Publish release"

## Version Management Workflow

### For Bug Fixes (Patch Release: 1.0.1)

```bash
# 1. Update version in README.md
# Change: [![Version](https://img.shields.io/badge/version-1.0.1-blue.svg)]
# Change: from: "1.0.1"

# 2. Update CHANGELOG.md
# Add new section under [Unreleased] and move to [1.0.1]

# 3. Commit changes
git add .
git commit -m "Prepare for v1.0.1 release"

# 4. Create and push tag
git tag -a v1.0.1 -m "Release v1.0.1 - Bug fixes"
git push origin main
git push origin v1.0.1
```

### For New Features (Minor Release: 1.1.0)

```bash
# 1. Update version in README.md
# Change: [![Version](https://img.shields.io/badge/version-1.1.0-blue.svg)]
# Change: from: "1.1.0"

# 2. Update CHANGELOG.md
# Add new section under [Unreleased] and move to [1.1.0]

# 3. Commit changes
git add .
git commit -m "Prepare for v1.1.0 release"

# 4. Create and push tag
git tag -a v1.1.0 -m "Release v1.1.0 - New features"
git push origin main
git push origin v1.1.0
```

### For Breaking Changes (Major Release: 2.0.0)

```bash
# 1. Update version in README.md
# Change: [![Version](https://img.shields.io/badge/version-2.0.0-blue.svg)]
# Change: from: "2.0.0"

# 2. Update CHANGELOG.md
# Add new section under [Unreleased] and move to [2.0.0]

# 3. Commit changes
git add .
git commit -m "Prepare for v2.0.0 release"

# 4. Create and push tag
git tag -a v2.0.0 -m "Release v2.0.0 - Major update with breaking changes"
git push origin main
git push origin v2.0.0
```

## GitHub Actions (Optional)

Create `.github/workflows/release.yml` for automated releases:

```yaml
name: Release

on:
  push:
    tags:
      - 'v*'

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Create Release
        uses: actions/create-release@v1
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        with:
          tag_name: ${{ github.ref }}
          release_name: Release ${{ github.ref }}
          draft: false
          prerelease: false
```

## Package Distribution

### Swift Package Manager

Once your package is on GitHub, users can add it to their projects:

```swift
dependencies: [
    .package(url: "https://github.com/YOUR_USERNAME/AirtemiumKit.git", from: "1.0.0")
]
```

### CocoaPods (Optional)

If you want to support CocoaPods, create a `AirtemiumKit.podspec` file:

```ruby
Pod::Spec.new do |spec|
  spec.name = "AirtemiumKit"
  spec.version = "1.0.0"
  spec.summary = "A comprehensive Swift package providing essential utilities"
  spec.homepage = "https://github.com/YOUR_USERNAME/AirtemiumKit"
  spec.license = "MIT"
  spec.author = { "Your Name" => "your.email@example.com" }
  spec.source = { :git => "https://github.com/YOUR_USERNAME/AirtemiumKit.git", :tag => "#{spec.version}" }
  spec.source_files = "Sources/AirtemiumKit/**/*.swift"
  spec.ios.deployment_target = "15.0"
  spec.osx.deployment_target = "12.0"
  spec.dependency "Firebase/Core"
  spec.dependency "Firebase/Auth"
  spec.dependency "Firebase/Firestore"
  spec.dependency "Firebase/Analytics"
  spec.dependency "Firebase/RemoteConfig"
  spec.dependency "Alamofire"
  spec.dependency "SwiftyStoreKit"
end
```

## Best Practices

1. **Always test** before creating a release
2. **Write clear release notes** in GitHub releases
3. **Follow semantic versioning** strictly
4. **Keep CHANGELOG.md updated**
5. **Use conventional commit messages**
6. **Tag releases immediately** after pushing
7. **Document breaking changes** clearly

## Quick Commands Reference

```bash
# Check current status
git status

# Check current tags
git tag -l

# Check current version
git describe --tags

# Create new release
git tag -a v1.0.1 -m "Release v1.0.1"
git push origin main
git push origin v1.0.1

# Update remote URL (if needed)
git remote set-url origin https://github.com/YOUR_USERNAME/AirtemiumKit.git
```
