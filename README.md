# Picture in Picture App

[![CI](https://github.com/halilozel1903/PictureinPictureApp/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/PictureinPictureApp/actions/workflows/ci.yml)

Plays a video in your own player and moves it into the floating window of Picture in Picture. Written in SwiftUI with AVKit.

| In the app | Picture in Picture |
| :---: | :---: |
| <img src="docs/screenshots/inline.png" width="220" alt="In the app"> | <img src="docs/screenshots/floating.png" width="220" alt="Picture in Picture"> |

## How it works

- [`Player.swift`](PictureinPictureApp/Player.swift) connects an `AVPictureInPictureController` to the `AVPlayerLayer` that shows the video. It waits until `isPictureInPicturePossible` is true.
- The audio session uses the playback category, and `UIBackgroundModes` has `audio`. Picture in Picture does not start without both.
- `canStartPictureInPictureAutomaticallyFromInline` starts it when the user goes to the Home Screen while the video plays.
- [`PlayerScreen.swift`](PictureinPictureApp/PlayerScreen.swift) puts the layer in SwiftUI with a `UIViewRepresentable`.

If you don't need your own controls, use `AVPlayerViewController`. It has a Picture in Picture button already.

The simulator supports Picture in Picture only on the iPad. On a real iPhone it works since iOS 14.

## Build

Open `PictureinPictureApp.xcodeproj` in Xcode 27 and run the app on iOS 17 or later. There are no dependencies.

## Read more

- [How to use Picture in Picture (PiP) in Swift](https://medium.com/@halilozel1903/how-to-use-picture-in-picture-pip-in-swift-585a59f6cc8c), a blog post about the first version of this app
- [Adopting Picture in Picture in a custom player](https://developer.apple.com/documentation/avkit/adopting_picture_in_picture_in_a_custom_player)

## Support

If this project helps you, you can [buy me a coffee](https://www.buymeacoffee.com/halilozel1903).

## License

[MIT](LICENSE). The video is [Tears of Steel](https://mango.blender.org), (CC) Blender Foundation, licensed under CC BY 3.0. The app streams it and does not include it.
