<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/red-dark.png"><img src="readme-assets/app-icons/red.png" width="128" alt="red app icon"></picture>
</p>

<h1 align="center">my-preview</h1>

<p align="center">
  A simple JPEG photo browser for iOS.<br>
  Browse JPEG files in a folder, view Exif metadata, and save photos to your iOS photo library.
</p>

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/green-dark.png"><img src="readme-assets/app-icons/green.png" width="56" alt="green app icon"></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/yellow-dark.png"><img src="readme-assets/app-icons/yellow.png" width="56" alt="yellow app icon"></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/blue-dark.png"><img src="readme-assets/app-icons/blue.png" width="56" alt="blue app icon"></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/pink-dark.png"><img src="readme-assets/app-icons/pink.png" width="56" alt="pink app icon"></picture>
</p>

<p align="center">
  <img src="readme-assets/screenshots/iphone-list.png" width="240" alt="Folder grid"> <img src="readme-assets/screenshots/iphone-rating.png" width="240" alt="Rating and color labels"> <img src="readme-assets/screenshots/iphone-exif.png" width="240" alt="Exif info">
</p>

## Features

- Pick a folder and list JPEG files
- Full-screen viewer with pinch-to-zoom and double-tap zoom
- Exif metadata display (ISO, focal length, exposure, f-number, shutter speed)
- Save photos to the iOS photo library without re-encoding

## Requirements

- iOS 26+
- Xcode 27+

## Setup

1. Copy `Config/Local.xcconfig.template` to `Config/Local.xcconfig`
2. Fill in your `DEVELOPMENT_TEAM` and `PRODUCT_BUNDLE_IDENTIFIER`
3. Open `my-preview-2.xcodeproj` and run
