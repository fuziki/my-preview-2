<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/red-dark.png"><img src="readme-assets/app-icons/red.png" width="128" alt="red app icon"></picture>
</p>

<h1 align="center">my-preview</h1>

<p align="center">
  <b>Pick your keepers after the shoot.</b><br>
  A simple JPEG photo browser for iOS.
</p>

<p align="center">
  Browse JPEGs in a folder, rate and label them, check the Exif,
  and save only the ones you chose to your photo library.
</p>

<!-- 画像の列幅を &nbsp; で確保して、狭い画面では縮まず横スクロールさせる -->
<table>
  <tr>
    <th>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</th>
    <th>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</th>
    <th>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</th>
    <th>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</th>
  </tr>
  <tr>
    <td><img src="readme-assets/screenshots/iphone-list.png" width="240" alt="Folder grouped by capture date"></td>
    <td><img src="readme-assets/screenshots/iphone-filter.png" width="240" alt="Filter by stars and color labels"></td>
    <td><img src="readme-assets/screenshots/iphone-rating.png" width="240" alt="Rating and color labels"></td>
    <td><img src="readme-assets/screenshots/iphone-exif.png" width="240" alt="Exif info"></td>
  </tr>
</table>

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/red-dark.png"><img src="readme-assets/app-icons/red.png" width="56" alt="red app icon"></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/green-dark.png"><img src="readme-assets/app-icons/green.png" width="56" alt="green app icon"></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/yellow-dark.png"><img src="readme-assets/app-icons/yellow.png" width="56" alt="yellow app icon"></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/blue-dark.png"><img src="readme-assets/app-icons/blue.png" width="56" alt="blue app icon"></picture> <picture><source media="(prefers-color-scheme: dark)" srcset="readme-assets/app-icons/pink-dark.png"><img src="readme-assets/app-icons/pink.png" width="56" alt="pink app icon"></picture><br>
  <sub>Pick your favorite app icon color</sub>
</p>

## Features

- Pick a folder and list its JPEG files, grouped by capture date
- Grid and list views, sorted oldest or newest first
- Rate photos with 1–5 stars and 6 color labels, then filter by them
- Full-screen viewer with pinch-to-zoom and double-tap zoom
- Exif metadata display (ISO, focal length, exposure, f-number, shutter speed)
- Save photos to the iOS photo library without re-encoding
- Five app icon colors to choose from

## Requirements

- iOS 26+
- Xcode 27+

## Setup

1. Copy `Config/Local.xcconfig.template` to `Config/Local.xcconfig`
2. Fill in your `DEVELOPMENT_TEAM` and `PRODUCT_BUNDLE_IDENTIFIER`
3. Open `my-preview-2.xcodeproj` and run
